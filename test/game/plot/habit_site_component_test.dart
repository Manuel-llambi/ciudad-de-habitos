import 'dart:async';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/confetti_component.dart';
import 'package:ciudad_de_habitos/game/building/construction_sequence.dart';
import 'package:ciudad_de_habitos/game/building/dust_cloud_component.dart';
import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:ciudad_de_habitos/game/building/truck_component.dart';
import 'package:ciudad_de_habitos/game/building/truck_route.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/habit_site_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:flame/components.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// The frames of both worker layers of [building], back layer first.
List<WorkerFrame> framesOf(BuildingComponent building) => [
  ...building.backWorkers.frames,
  ...building.frontWorkers.frames,
];

/// The layers of [building] hold exactly [ids], each once: their frames at
/// the building clock read now, or their still frames when [still].
void expectCrew(
  BuildingComponent building,
  List<WorkerId> ids, {
  bool still = false,
}) {
  final frames = framesOf(building);
  final seconds = building.workerSeconds;
  expect(frames, hasLength(ids.length));
  for (final id in ids) {
    final expected = still ? workerStillFrame(id) : workerFrameAt(id, seconds);
    expect(frames.where((f) => f == expected), hasLength(1), reason: '$id');
  }
}

const _groundWorkers = [WorkerId.groundA, WorkerId.groundB];

void main() {
  const plot = Plot(12, 3);
  late FakeHabitRepository fake;

  /// The truck's travel time (V) for [plot], next to the south-east edge:
  /// 2.05 / 3 s.
  final travel = truckRouteFor(plot).travelTime;

  /// Seconds that [kind] lasts in full on [plot].
  double lengthOf(StageTransition kind) =>
      sequenceLength(kind, SequenceStyle.full, travel: travel).inMicroseconds /
      Duration.microsecondsPerSecond;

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

  // Today is not one of the completed days, so toggleToday() ticks.
  final now = DateTime(2026, 12, 20, 10);

  /// A saved habit with [days] completed days, from yesterday backwards.
  Habit habitWith(int days) => Habit.restore(
    name: 'Leer',
    purpose: '',
    reminder: ReminderTime(21, 0),
    plot: plot,
    seed: 1,
    completedDates: {
      for (var i = 1; i <= days; i++) CalendarDate(2026, 12, 20 - i),
    },
  );

  /// The scene mounted with a saved habit of [days] days, ready to tick.
  Future<_Site> pumpSite(WidgetTester tester, int days) async {
    fake = FakeHabitRepository();
    final game = await pumpCityGame(
      tester,
      overrides: [
        habitRepositoryProvider.overrideWithValue(fake),
        initialHabitProvider.overrideWithValue(habitWith(days)),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    // The building mounts one frame after its async onLoad completes.
    await tester.pump();
    return _Site(game, containerOf(tester));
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
    game.update(0);
    expect(game.world.children.whereType<ConstructionSequence>(), isEmpty);
    expect(game.world.children.whereType<TruckComponent>(), isEmpty);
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
      // The whole start, up to the step that crosses its end.
      game.update(0);
      for (var t = 0.0; t < lengthOf(StageTransition.start); t += 0.01) {
        game.update(0.01);
      }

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
      game.update(0);
      expect(game.world.children.whereType<ConstructionSequence>(), isEmpty);
      expect(game.world.children.whereType<TruckComponent>(), isEmpty);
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
      expect(building.reduceMotion, isTrue);
      game.update(0.5);
      expectCrew(building, _groundWorkers, still: true);

      notifier.set(false);
      await tester.pump();
      expect(building.reduceMotion, isFalse);
      final before = building.workerSeconds;
      game.update(0.5);
      expect(
        building.workerSeconds,
        closeTo((before + 0.5) % workerLoopSeconds, 1e-9),
      );
      expectCrew(building, _groundWorkers);
    });

    testWidgets('8.2 already on at mount, the building is born with it', (
      tester,
    ) async {
      final game = await pumpSaved(tester, reduceMotionOnMount: true);
      final building = buildingOf(game);

      expect(building.reduceMotion, isTrue);
      expectCrew(building, _groundWorkers, still: true);
      game.update(0.5);
      expectCrew(building, _groundWorkers, still: true);
    });

    void setReduceMotion(WidgetTester tester, bool value) =>
        containerOf(tester).read(reduceMotionProvider.notifier).set(value);

    /// No truck, no bounce and no jib swing.
    void expectStill(_Site site, BuildingComponent building) {
      site.expectNoTruck();
      expect(building.stagePicture.scale, Vector2(1, 1));
      expect(building.crane!.jib.angle, 0);
    }

    testWidgets('8.1 ticking plays the reduced advance, with no truck', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      setReduceMotion(tester, true);

      await site.toggle();

      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.advance);
      expect(sequences.single.to, BuildingStage.lowerFloors);
      void still() => expectStill(site, building);
      still();
      site.playTo(0.14, eachStep: still);
      expect(building.stage, BuildingStage.structure);
      site.playTo(0.16, eachStep: still);
      expect(building.stage, BuildingStage.lowerFloors);
      site.playPast(0.3, eachStep: still);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<DustCloudComponent>(), isEmpty);
      expect(building.stage, BuildingStage.lowerFloors);
      expect(site.habit.stage, BuildingStage.lowerFloors);
      site.playTo(0.5, eachStep: still);
    });

    testWidgets('8.1 unticking plays the reduced correction', (tester) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      setReduceMotion(tester, true);
      await site.toggle();
      site.playPast(0.3);

      await site.toggle();

      final sequence = site.sequence!;
      expect(sequence.kind, StageTransition.correction);
      expect(sequence.to, BuildingStage.structure);
      void still() => expectStill(site, building);
      still();
      // A full correction would still be playing until 0.6 s.
      site.playPast(0.3, eachStep: still);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<DustCloudComponent>(), isEmpty);
      expect(building.stage, BuildingStage.structure);
      site.expectSettled();
    });

    testWidgets('8.1 creating the habit plays the reduced start', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      setReduceMotion(tester, true);
      await createHabit(tester);
      // The building mounts one frame after its async onLoad completes.
      await tester.pump();
      final site = _Site(game, containerOf(tester));
      final building = site.building;

      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.start);
      expect(sequences.single.to, BuildingStage.plotMarked);
      site.expectNoTruck();
      site.playTo(0.14, eachStep: site.expectNoTruck);
      expect(building.stage, isNull);
      site.playTo(0.16, eachStep: site.expectNoTruck);
      expect(building.stage, BuildingStage.plotMarked);
      expect(building.reduceMotion, isTrue);
      expectCrew(building, _groundWorkers, still: true);
      site.playPast(0.3, eachStep: site.expectNoTruck);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<DustCloudComponent>(), isEmpty);
      site.playTo(0.5, eachStep: site.expectNoTruck);
    });

    testWidgets('8.3 the reduced inauguration throws the short confetti', (
      tester,
    ) async {
      final site = await pumpSite(tester, 6);
      setReduceMotion(tester, true);

      await site.toggle();

      expect(site.sequence!.kind, StageTransition.inauguration);
      site.expectNoTruck();
      site.playTo(0.14, eachStep: site.expectNoTruck);
      expect(site.inWorld<ConfettiComponent>(), isEmpty);
      site.playTo(0.16, eachStep: site.expectNoTruck);
      final confetti = site.inWorld<ConfettiComponent>();
      expect(confetti, hasLength(1));
      expect(confetti.single.pieces, reducedConfettiPieces);
      site.playTo(2, eachStep: site.expectNoTruck);
    });

    testWidgets('8.3 / 3.5 the reduced inauguration lasts 1.65 s', (
      tester,
    ) async {
      final site = await pumpSite(tester, 6);
      final building = site.building;
      setReduceMotion(tester, true);

      await site.toggle();

      site.playTo(1.64);
      expect(site.inWorld<ConfettiComponent>(), hasLength(1));
      expect(site.inWorld<ConstructionSequence>(), hasLength(1));
      site.playPast(1.65);
      expect(site.inWorld<ConfettiComponent>(), isEmpty);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(building.stage, BuildingStage.inaugurated);
      expect(site.habit.stage, BuildingStage.inaugurated);
    });

    testWidgets('turning it on mid-advance keeps the full advance', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      site.playTo(0.2);

      setReduceMotion(tester, true);

      expect(site.inWorld<TruckComponent>(), hasLength(1));
      site.playTo(travel + 0.59);
      expect(building.stage, BuildingStage.structure);
      site.playTo(travel + 0.61);
      expect(building.stage, BuildingStage.lowerFloors);
      final full = sequenceLength(
        StageTransition.advance,
        SequenceStyle.full,
        travel: travel,
      );
      site.playPast(full.inMicroseconds / Duration.microsecondsPerSecond);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<TruckComponent>(), isEmpty);
    });

    testWidgets('turning it off mid-advance keeps the reduced advance', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      setReduceMotion(tester, true);
      await site.toggle();
      site.expectNoTruck();
      site.playTo(0.1, eachStep: site.expectNoTruck);

      setReduceMotion(tester, false);

      site.playPast(0.3, eachStep: site.expectNoTruck);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      site.playTo(0.5, eachStep: site.expectNoTruck);
    });
  });

  group('stage changes', () {
    for (final (days, stage) in [
      (0, BuildingStage.plotMarked),
      (3, BuildingStage.structure),
      (7, BuildingStage.inaugurated),
    ]) {
      testWidgets('1.2 / 3.3 a saved habit of $days days plays nothing', (
        tester,
      ) async {
        final site = await pumpSite(tester, days);

        expect(site.building.stage, stage);
        site.expectNoSequencePieces();
        site.playFor(3);
        site.expectNoSequencePieces();
        site.expectSettled();
      });
    }

    testWidgets('1.4 the same stage published again plays nothing', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;

      site.publish(habitWith(3));
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<TruckComponent>(), isEmpty);
      site.playFor(1);
      expect(site.building, same(building));
      expect(building.stage, BuildingStage.structure);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<TruckComponent>(), isEmpty);
      site.expectSettled();
    });

    testWidgets('2.1 ticking plays the advance on the same building', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;

      await site.toggle();

      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      final sequence = sequences.single;
      expect(sequence.kind, StageTransition.advance);
      expect(sequence.to, BuildingStage.lowerFloors);
      expect(site.inWorld<TruckComponent>(), hasLength(1));
      site.playPast(lengthOf(StageTransition.advance));
      expect(site.building, same(building));
      expect(building.stage, BuildingStage.lowerFloors);
      site.expectNoSequencePieces();
      site.expectSettled();
    });

    testWidgets('4.1 unticking after the advance plays the correction', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      site.playPast(lengthOf(StageTransition.advance));

      await site.toggle();

      final sequence = site.sequence!;
      expect(sequence.kind, StageTransition.correction);
      expect(sequence.to, BuildingStage.structure);
      site.expectNoTruck();
      site.playPast(0.6, eachStep: site.expectNoTruck);
      expect(building.stage, BuildingStage.structure);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      site.expectSettled();
    });

    testWidgets('1.4 the same stage published mid-advance does not cut it', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      final sequence = site.sequence!;
      site.playTo(0.5);

      final ticked = site.habit;
      site.publish(
        Habit.restore(
          name: ticked.name,
          purpose: ticked.purpose,
          reminder: ticked.reminder,
          plot: ticked.plot,
          seed: ticked.seed,
          completedDates: ticked.completedDates,
        ),
      );
      // Same clock as the sequence, which keeps playing from 0.5 s.
      site.t = 0.5;

      expect(site.inWorld<ConstructionSequence>().single, same(sequence));
      expect(building.stage, BuildingStage.structure);
      site.playTo(travel + 0.59);
      expect(site.inWorld<ConstructionSequence>().single, same(sequence));
      expect(building.stage, BuildingStage.structure);
      site.playPast(lengthOf(StageTransition.advance));
      expect(building.stage, BuildingStage.lowerFloors);
      site.expectNoSequencePieces();
      site.expectSettled();
    });

    testWidgets('7.1 / 7.2 unticking mid-advance plays the correction', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      site.playTo(0.5);

      await site.toggle();

      // finishNow of the advance, before any update.
      expect(building.stage, BuildingStage.lowerFloors);
      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.correction);
      expect(sequences.single.to, BuildingStage.structure);
      expect(site.inWorld<TruckComponent>(), isEmpty);
      site.playPast(0.6);
      expect(building.stage, BuildingStage.structure);
      expect(site.habit.stage, BuildingStage.structure);
      site.expectSettled();
    });

    testWidgets('7.2 a jump shows the new stage at once, with no sequence', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;

      site.publish(habitWith(5));
      expect(building.stage, BuildingStage.upperFloors);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      site.expectSettled();

      site.publish(habitWith(3));
      expect(building.stage, BuildingStage.structure);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      site.expectSettled();
    });

    testWidgets('7.2 a jump mid-advance ends it and shows the new stage', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      site.playTo(0.5);

      site.publish(habitWith(6));

      expect(building.stage, BuildingStage.roofAndGlass);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<TruckComponent>(), isEmpty);
      expect(site.inWorld<DustCloudComponent>(), isEmpty);
      site.playFor(2);
      expect(building.stage, BuildingStage.roofAndGlass);
      site.expectSettled();

      // The next change starts from the jump, not from the ended advance.
      await site.toggle();
      expect(site.sequence!.kind, StageTransition.inauguration);
    });

    testWidgets('7.3 quick taps never stack trucks, dust or sequences', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      void atMostOneOfEach() {
        expect(site.inWorld<TruckComponent>().length, lessThanOrEqualTo(1));
        expect(site.inWorld<DustCloudComponent>().length, lessThanOrEqualTo(1));
        expect(
          site.inWorld<ConstructionSequence>().length,
          lessThanOrEqualTo(1),
        );
      }

      await site.toggle();
      site.playTo(0.2, eachStep: atMostOneOfEach);
      await site.toggle();
      site.playTo(0.2, eachStep: atMostOneOfEach);
      await site.toggle();
      final last = site.sequence!;
      site.playPast(
        lengthOf(StageTransition.advance),
        eachStep: atMostOneOfEach,
      );

      expect(last.isMounted, isFalse);
      expect(building.stage, BuildingStage.lowerFloors);
      expect(site.habit.stage, BuildingStage.lowerFloors);
      site.expectSettled();
    });

    testWidgets('7.4 a save failing before any update ends in a correction', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      fake.failNext = true;

      await expectLater(site.toggle(), throwsA(isA<HabitStorageException>()));

      expect(site.habit.completedCount, 3);
      // The advance ended with finishNow before it was ever mounted.
      expect(building.stage, BuildingStage.lowerFloors);
      site.step();
      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.correction);
      expect(sequences.single.to, BuildingStage.structure);
      site.expectNoTruck();
      site.playPast(0.6, eachStep: site.expectNoTruck);
      expect(building.stage, BuildingStage.structure);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.inWorld<DustCloudComponent>(), isEmpty);
      site.expectSettled();
    });

    testWidgets('7.4 a save failing mid-advance ends in a correction', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      final pending = fake.pending = Completer<void>();

      final saving = site.toggle();
      site.playTo(0.5);
      pending.completeError(const HabitStorageException('test'));
      await expectLater(saving, throwsA(isA<HabitStorageException>()));
      site.t = 0;

      expect(building.stage, BuildingStage.lowerFloors);
      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.correction);
      expect(sequences.single.to, BuildingStage.structure);
      site.expectNoTruck();
      site.playPast(0.6);
      expect(building.stage, BuildingStage.structure);
      expect(site.habit.stage, BuildingStage.structure);
      site.expectNoSequencePieces();
      site.expectSettled();
    });

    testWidgets('3.2 every new inauguration throws its confetti again', (
      tester,
    ) async {
      final site = await pumpSite(tester, 6);
      final building = site.building;

      await site.toggle();
      site.playPast(travel + 0.8);
      expect(site.inWorld<ConfettiComponent>(), hasLength(1));
      site.playPast(lengthOf(StageTransition.inauguration));
      expect(site.inWorld<ConfettiComponent>(), isEmpty);
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(building.stage, BuildingStage.inaugurated);

      await site.toggle();
      void noConfetti() => expect(site.inWorld<ConfettiComponent>(), isEmpty);
      noConfetti();
      site.playTo(1, eachStep: noConfetti);
      expect(building.stage, BuildingStage.roofAndGlass);
      site.expectSettled();

      await site.toggle();
      site.playPast(travel + 0.8);
      expect(site.inWorld<ConfettiComponent>(), hasLength(1));
      site.playPast(lengthOf(StageTransition.inauguration));
      expect(building.stage, BuildingStage.inaugurated);
      expect(site.habit.stage, BuildingStage.inaugurated);
      site.expectNoSequencePieces();
      site.expectSettled();
    });
  });

  group('start', () {
    /// Creates the habit and pumps the frame that mounts its building; [t]
    /// starts at the creation.
    Future<_Site> createSite(WidgetTester tester) async {
      final game = await pumpGame(tester);
      await createHabit(tester);
      // The building mounts one frame after its async onLoad completes.
      await tester.pump();
      return _Site(game, containerOf(tester));
    }

    void expectEmpty(BuildingComponent building) {
      expect(building.stage, isNull);
      expect(building.stagePicture.stage, isNull);
      expect(building.crane, isNull);
      expect(building.backWorkers.frames, isEmpty);
      expect(building.frontWorkers.frames, isEmpty);
    }

    testWidgets('5.1 creating the habit starts the works on its plot', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      await createHabit(tester);
      // While the building loads, its sequence waits behind it: the sequence
      // is never in the world before its building.
      game.update(0);
      expect(
        game.world.children.whereType<ConstructionSequence>().length,
        lessThanOrEqualTo(
          game.world.children.whereType<BuildingComponent>().length,
        ),
      );
      await tester.pump();
      final site = _Site(game, containerOf(tester));
      game.update(0);

      expect(decorOf(game).where((c) => touchesPlot(c.decor, plot)), isEmpty);
      // tileToWorld(13, 4), the middle of the plot.
      expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));
      final buildings = site.inWorld<BuildingComponent>();
      expect(buildings, hasLength(1));
      expect(buildings.single.plot, plot);
      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.start);
      expect(sequences.single.to, BuildingStage.plotMarked);
      site.step();
      expect(site.inWorld<TruckComponent>(), hasLength(1));
      expect(site.inWorld<DustCloudComponent>(), hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.2 the building is empty until the truck unloads', (
      tester,
    ) async {
      final site = await createSite(tester);
      // Not updated yet by the test.
      final building = site.game.world.children
          .whereType<BuildingComponent>()
          .single;

      expectEmpty(building);
      site.playTo(0.5);
      expectEmpty(building);
      site.playTo(travel + 0.59);
      expectEmpty(building);
    });

    testWidgets('5.3 the plot is marked when the truck unloads', (
      tester,
    ) async {
      final site = await createSite(tester);
      final building = site.building;

      site.playTo(travel + 0.61);
      expect(building.stage, BuildingStage.plotMarked);
      site.playPast(lengthOf(StageTransition.start));
      expect(site.building, same(building));
      expect(building.stage, BuildingStage.plotMarked);
      expect(site.habit.stage, BuildingStage.plotMarked);
      expectCrew(building, _groundWorkers);
      site.expectNoSequencePieces();
      site.expectSettled();
    });

    testWidgets('3.4 the start throws no confetti', (tester) async {
      final site = await createSite(tester);
      void noConfetti() => expect(site.inWorld<ConfettiComponent>(), isEmpty);

      noConfetti();
      site.playPast(lengthOf(StageTransition.start), eachStep: noConfetti);
      site.expectSettled();
    });

    testWidgets('ticking mid-start starts from the marked plot', (
      tester,
    ) async {
      final site = await createSite(tester);
      final building = site.building;
      site.playTo(0.5);

      await site.toggle();

      // finishNow of the start, before any update.
      expect(building.stage, BuildingStage.plotMarked);
      final sequences = site.inWorld<ConstructionSequence>();
      expect(sequences, hasLength(1));
      expect(sequences.single.kind, StageTransition.advance);
      expect(sequences.single.to, BuildingStage.excavation);
      site.playPast(lengthOf(StageTransition.advance));
      expect(building.stage, BuildingStage.excavation);
      site.expectNoSequencePieces();
      site.expectSettled();
    });
  });

  group('walking workers', () {
    const allWorkers = [
      WorkerId.groundA,
      WorkerId.groundB,
      WorkerId.roof1,
      WorkerId.roof2,
    ];

    /// The building clock moved on exactly one step from [prev], the value
    /// read before the step.
    void expectOneStepFrom(BuildingComponent building, double prev) => expect(
      building.workerSeconds,
      closeTo((prev + 0.01) % workerLoopSeconds, 1e-9),
    );

    testWidgets('5.1 the ground workers keep walking through the advance', (
      tester,
    ) async {
      final site = await pumpSite(tester, 0);
      final building = site.building;
      expect(building.stage, BuildingStage.plotMarked);

      await site.toggle();

      expect(site.inWorld<ConstructionSequence>(), hasLength(1));
      var prev = building.workerSeconds;
      final firstA = workerFrameAt(WorkerId.groundA, prev);
      var sawTruck = false;
      var sawDust = false;
      var sawBounce = false;
      var movedA = false;
      void check() {
        expectOneStepFrom(building, prev);
        expectCrew(building, _groundWorkers);
        final seconds = building.workerSeconds;
        movedA |= workerFrameAt(WorkerId.groundA, seconds) != firstA;
        sawTruck |= site.inWorld<TruckComponent>().isNotEmpty;
        sawDust |= site.inWorld<DustCloudComponent>().isNotEmpty;
        sawBounce |= building.bounceY != 1;
        prev = seconds;
      }

      site.playPast(lengthOf(StageTransition.advance), eachStep: check);
      expect(sawTruck, isTrue, reason: 'truck');
      expect(sawDust, isTrue, reason: 'dust');
      expect(sawBounce, isTrue, reason: 'bounce');
      expect(movedA, isTrue, reason: 'A moved');
      expect(building.stage, BuildingStage.excavation);

      // After the sequence, one more step keeps both rules.
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
      expect(site.building, same(building));
      expect(building.bounceY, 1);
      prev = building.workerSeconds;
      site.step();
      expectOneStepFrom(building, prev);
      expectCrew(building, _groundWorkers);
    });

    testWidgets('5.2 the stage change does not reset the clock', (
      tester,
    ) async {
      final site = await pumpSite(tester, 0);
      final building = site.building;

      await site.toggle();

      var prev = building.workerSeconds;
      var before = building.stage;
      var changes = 0;
      site.playPast(
        lengthOf(StageTransition.advance),
        eachStep: () {
          final seconds = building.workerSeconds;
          expectOneStepFrom(building, prev);
          if (before == BuildingStage.plotMarked &&
              building.stage == BuildingStage.excavation) {
            changes++;
            expect(site.t, closeTo(travel + 0.6, 0.02));
            expect(seconds, isNot(closeTo(0, 1e-9)));
            expect(seconds, isNot(closeTo(0.01, 1e-9)));
            expectCrew(building, _groundWorkers);
          }
          before = building.stage;
          prev = seconds;
        },
      );
      expect(changes, 1);
      expect(building.stage, BuildingStage.excavation);
    });

    testWidgets('5.3 the roof workers join on the ground workers clock', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      expect(building.stage, BuildingStage.structure);

      await site.toggle();

      var prev = building.workerSeconds;
      var stepsOnStructure = 0;
      var stepsOnLowerFloors = 0;
      var sawTruck = false;
      var sawBounce = false;
      site.playPast(
        lengthOf(StageTransition.advance),
        eachStep: () {
          expectOneStepFrom(building, prev);
          final seconds = building.workerSeconds;
          if (building.stage == BuildingStage.structure) {
            // Never back to structure once the roof workers joined.
            expect(stepsOnLowerFloors, 0);
            stepsOnStructure++;
            expectCrew(building, _groundWorkers);
          } else {
            expect(building.stage, BuildingStage.lowerFloors);
            stepsOnLowerFloors++;
            expectCrew(building, allWorkers);
            final front = building.frontWorkers.frames;
            expect(front, contains(workerFrameAt(WorkerId.roof1, seconds)));
            expect(front, contains(workerFrameAt(WorkerId.roof2, seconds)));
          }
          sawTruck |= site.inWorld<TruckComponent>().isNotEmpty;
          sawBounce |= building.bounceY != 1;
          prev = seconds;
        },
      );
      expect(stepsOnStructure, greaterThan(0));
      expect(stepsOnLowerFloors, greaterThan(0));
      expect(sawTruck, isTrue, reason: 'truck');
      expect(sawBounce, isTrue, reason: 'bounce');
    });

    testWidgets('5.4 / 5.2 unticking, the roof workers leave', (
      tester,
    ) async {
      final site = await pumpSite(tester, 3);
      final building = site.building;
      await site.toggle();
      site.playPast(lengthOf(StageTransition.advance));
      expect(building.stage, BuildingStage.lowerFloors);
      expectCrew(building, allWorkers);

      await site.toggle();

      expect(site.sequence!.kind, StageTransition.correction);
      var prev = building.workerSeconds;
      var stepsOnLowerFloors = 0;
      var stepsOnStructure = 0;
      site.playPast(
        0.6,
        eachStep: () {
          expectOneStepFrom(building, prev);
          if (building.stage == BuildingStage.lowerFloors) {
            // Never back to lower floors once the roof workers left.
            expect(stepsOnStructure, 0);
            stepsOnLowerFloors++;
            expectCrew(building, allWorkers);
          } else {
            expect(building.stage, BuildingStage.structure);
            stepsOnStructure++;
            expectCrew(building, _groundWorkers);
          }
          prev = building.workerSeconds;
        },
      );
      expect(stepsOnLowerFloors, greaterThan(0));
      expect(stepsOnStructure, greaterThan(0));
      expect(site.inWorld<ConstructionSequence>(), isEmpty);
    });
  });
}

/// The scene of a saved habit, driven by hand: [t] counts the seconds
/// played since the last change of the store, step by step like the
/// sequence does, so both cross every threshold in the same step.
class _Site {
  _Site(this.game, this.container);

  final CityGame game;
  final ProviderContainer container;
  double t = 0;

  HabitStore get store => container.read(habitStoreProvider.notifier);
  Habit get habit => container.read(habitStoreProvider)!;

  /// The [T] children of the world, once additions and removals are done.
  List<T> inWorld<T extends Component>() {
    game.update(0);
    return game.world.children.whereType<T>().toList();
  }

  BuildingComponent get building => inWorld<BuildingComponent>().single;

  /// The only sequence in the world, or null.
  ConstructionSequence? get sequence =>
      inWorld<ConstructionSequence>().singleOrNull;

  /// Ticks or unticks today, and restarts [t].
  Future<void> toggle() {
    t = 0;
    return store.toggleToday();
  }

  /// Publishes [habit] as is, and restarts [t].
  void publish(Habit habit) {
    t = 0;
    store.state = habit;
  }

  void step() {
    game.update(0.01);
    t += 0.01;
  }

  /// Plays until [seconds], to the nearest step, calling [eachStep] after
  /// every step.
  void playTo(double seconds, {void Function()? eachStep}) {
    while (t < seconds - 0.005) {
      step();
      eachStep?.call();
    }
  }

  /// Plays up to the step that crosses [seconds], calling [eachStep] after
  /// every step.
  void playPast(double seconds, {void Function()? eachStep}) {
    while (t < seconds) {
      step();
      eachStep?.call();
    }
  }

  void expectNoTruck() => expect(inWorld<TruckComponent>(), isEmpty);

  /// Plays [seconds] more.
  void playFor(double seconds) => playTo(t + seconds);

  void expectNoSequencePieces() {
    expect(inWorld<ConstructionSequence>(), isEmpty);
    expect(inWorld<TruckComponent>(), isEmpty);
    expect(inWorld<DustCloudComponent>(), isEmpty);
    expect(inWorld<ConfettiComponent>(), isEmpty);
  }

  /// Out of a sequence the only building shows the habit's stage.
  void expectSettled() {
    expect(inWorld<ConstructionSequence>(), isEmpty);
    expect(inWorld<BuildingComponent>(), hasLength(1));
    expect(building.stage, habit.stage);
  }
}
