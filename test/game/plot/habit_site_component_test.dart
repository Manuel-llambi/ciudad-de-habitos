import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/workers_component.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/habit_site_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import '../city_game_harness.dart';
import '../habit/fake_habit_repository.dart';

/// Reduce motion already on before the scene mounts.
class _ReduceMotionOn extends ReduceMotion {
  @override
  bool build() => true;
}

/// Matches a [Vector2] within a small tolerance on each axis.
Matcher isVectorCloseTo(double x, double y) => isA<Vector2>()
    .having((v) => v.x, 'x', closeTo(x, 1e-6))
    .having((v) => v.y, 'y', closeTo(y, 1e-6));

void main() {
  const plot = Plot(12, 3);
  late FakeHabitRepository fake;

  Future<CityGame> pumpGame(WidgetTester tester) {
    fake = FakeHabitRepository();
    return pumpCityGame(
      tester,
      overrides: [habitRepositoryProvider.overrideWithValue(fake)],
    );
  }

  /// Confirms [plot] and creates the habit on it.
  Future<void> createHabit(WidgetTester tester) async {
    final container = containerOf(tester);
    container.read(plotSelectionProvider.notifier)
      ..select(plot)
      ..confirm();
    await container
        .read(habitStoreProvider.notifier)
        .create(
          name: 'Leer',
          purpose: '',
          reminder: ReminderTime(21, 0),
          plot: plot,
        );
  }

  Iterable<DecorComponent> decorOf(CityGame game) =>
      game.world.children.whereType<DecorComponent>();

  testWidgets('there is exactly one HabitSiteComponent in the world', (
    tester,
  ) async {
    final game = await pumpGame(tester);

    expect(game.world.children.whereType<HabitSiteComponent>(), hasLength(1));
  });

  testWidgets('6.5 creating the habit clears the plot and hides the ghost', (
    tester,
  ) async {
    final game = await pumpGame(tester);

    await createHabit(tester);
    await tester.pump();

    expect(decorOf(game).where((c) => touchesPlot(c.decor, plot)), isEmpty);
    expect(
      game.world.children.whereType<GhostPlotComponent>().single.isVisible,
      isFalse,
    );
  });

  testWidgets('6.6 creating the habit centers the camera, zoom unchanged', (
    tester,
  ) async {
    final game = await pumpGame(tester);
    game.camera.viewfinder.zoom = 1.7;

    await createHabit(tester);
    await tester.pump();

    // tileToWorld(13, 4), the middle of the plot.
    expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));
    // The viewfinder keeps the zoom as a 32-bit float.
    expect(game.camera.viewfinder.zoom, closeTo(1.7, 1e-6));
  });

  testWidgets('7.2 a failed save leaves the scene as it was', (tester) async {
    final game = await pumpGame(tester);
    fake.failNext = true;

    await expectLater(
      createHabit(tester),
      throwsA(isA<HabitStorageException>()),
    );
    await tester.pump();

    expect(decorOf(game), hasLength(45));
    expect(game.camera.viewfinder.position, isVectorCloseTo(0, 256));
  });

  group('building', () {
    Iterable<BuildingComponent> buildingsOf(CityGame game) =>
        game.world.children.whereType<BuildingComponent>();

    void expectOneBuildingOnPlot(CityGame game) {
      final buildings = buildingsOf(game);
      expect(buildings, hasLength(1));
      final building = buildings.single;
      expect(building.plot, plot);
      expect(building.stage, BuildingStage.plotMarked);
      // tileToWorld(13, 4), the middle of the plot's rhombus.
      expect(building.position, isVectorCloseTo(288, 272));
    }

    testWidgets('1.1 without a habit there is no building', (tester) async {
      final game = await pumpGame(tester);

      expect(buildingsOf(game), isEmpty);
    });

    testWidgets('1.2 creating the habit adds one building on its plot', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      await createHabit(tester);
      await tester.pump();

      expectOneBuildingOnPlot(game);
    });

    testWidgets('1.3 a saved habit shows its building on mount', (
      tester,
    ) async {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 0),
        plot: plot,
        seed: 1,
      );
      final game = await pumpCityGame(
        tester,
        overrides: [initialHabitProvider.overrideWithValue(habit)],
      );
      // A component added to a mounted parent mounts one frame after its
      // async onLoad completes.
      await tester.pump();

      expect(tester.takeException(), isNull);
      expectOneBuildingOnPlot(game);
    });

    testWidgets('7.2 a failed save adds no building', (tester) async {
      final game = await pumpGame(tester);
      fake.failNext = true;

      await expectLater(
        createHabit(tester),
        throwsA(isA<HabitStorageException>()),
      );
      await tester.pump();

      expect(buildingsOf(game), isEmpty);
    });
  });

  group('reduce motion', () {
    final saved = Habit.restore(
      name: 'Leer',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: plot,
      seed: 1,
      completedDates: {for (var d = 1; d <= 3; d++) CalendarDate(2026, 12, d)},
    );

    Future<CityGame> pumpSaved(
      WidgetTester tester, {
      bool reduceMotionOnMount = false,
    }) async {
      final game = await pumpCityGame(
        tester,
        overrides: [
          initialHabitProvider.overrideWithValue(saved),
          if (reduceMotionOnMount)
            reduceMotionProvider.overrideWith(_ReduceMotionOn.new),
        ],
      );
      // The building mounts one frame after its async onLoad completes.
      await tester.pump();
      return game;
    }

    BuildingComponent buildingOf(CityGame game) =>
        game.world.children.whereType<BuildingComponent>().single;

    testWidgets('8.2 turning it on and off reaches the saved building', (
      tester,
    ) async {
      final game = await pumpSaved(tester);
      final notifier = containerOf(tester).read(reduceMotionProvider.notifier);
      final building = buildingOf(game);

      notifier.set(true);
      await tester.pump();
      game.update(0.5);
      expect(building.workers!.pose, WorkerPose.a);

      notifier.set(false);
      await tester.pump();
      expect(building.workers!.reduceMotion, isFalse);
      final before = building.workers!.pose;
      game.update(0.5);
      expect(building.workers!.pose, isNot(before));
    });

    testWidgets('8.2 already on at mount, the building is born with it', (
      tester,
    ) async {
      final game = await pumpSaved(tester, reduceMotionOnMount: true);
      final building = buildingOf(game);

      expect(building.reduceMotion, isTrue);
      game.update(0.5);
      expect(building.workers!.pose, WorkerPose.a);
    });
  });
}
