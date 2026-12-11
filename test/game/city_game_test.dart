import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/camera/camera_view_provider.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:ciudad_de_habitos/game/map_config.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/ground_layer.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_game_harness.dart';
import 'habit/fake_habit_repository.dart';
import 'iso/point_matchers.dart';

/// Matches a [Vector2] within a small tolerance on each axis.
Matcher isVectorCloseTo(double x, double y) => isA<Vector2>()
    .having((v) => v.x, 'x', closeTo(x, 1e-6))
    .having((v) => v.y, 'y', closeTo(y, 1e-6));

/// Runs one scale gesture: start at [from], one update at [to] with [scale].
void scaleGesture(
  CityGame game, {
  required Offset from,
  required Offset to,
  double scale = 1,
}) {
  game.onScaleStart(
    ScaleStartInfo.fromDetails(
      game,
      ScaleStartDetails(focalPoint: from, localFocalPoint: from),
    ),
  );
  game.onScaleUpdate(
    ScaleUpdateInfo.fromDetails(
      game,
      ScaleUpdateDetails(focalPoint: to, localFocalPoint: to, scale: scale),
    ),
  );
}

/// Sends one mouse-wheel event at [at] with vertical scroll [dy].
void scroll(CityGame game, {required Offset at, required double dy}) {
  game.onScroll(
    PointerScrollInfo.fromDetails(
      game,
      PointerScrollEvent(position: at, scrollDelta: Offset(0, dy)),
    ),
  );
}

List<Decor> decorIn(CityGame game) => game.world.children
    .whereType<DecorComponent>()
    .map((c) => c.decor)
    .toList();

void main() {
  testWidgets('shares the provider container with the widget tree', (
    tester,
  ) async {
    final game = await pumpCityGame(tester);

    containerOf(tester)
        .read(plotSelectionProvider.notifier)
        .select(const Plot(4, 7));

    expect(
      game.ref.read(plotSelectionProvider),
      const ChoosingPlot(Plot(4, 7)),
    );
  });

  testWidgets('starts at the map center with zoom 1', (tester) async {
    final game = await pumpCityGame(tester);

    expect(game.camera.viewfinder.position, Vector2(0, 256));
    expect(game.camera.viewfinder.zoom, 1);
  });

  group('decor', () {
    testWidgets('adds one component per scattered element, in order', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      final decor = game.world.children
          .whereType<DecorComponent>()
          .map((c) => c.decor)
          .toList();
      expect(decor, hasLength(45));
      expect(decor, scatterDecor(MapConfig.terrainSeed));
    });

    testWidgets('orders the elements back to front', (tester) async {
      final game = await pumpCityGame(tester);

      final components = game.world.children
          .whereType<DecorComponent>()
          .toList();
      var previousDepth = double.negativeInfinity;
      for (final c in components) {
        expect(c.priority, depthPriority(c.decor.tile));
        final depth = c.decor.tile.x + c.decor.tile.y;
        expect(depth, greaterThanOrEqualTo(previousDepth));
        previousDepth = depth;
      }
    });
  });

  group('clearPlot', () {
    testWidgets('removes only the elements that touch the plot', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);
      final ground = game.world.children.whereType<GroundLayer>().single;
      const plot = Plot(12, 3);

      game.clearPlot(plot);
      await tester.pump();

      final expected = decorOutsidePlot(
        scatterDecor(MapConfig.terrainSeed),
        plot,
      );
      expect(decorIn(game), expected);
      expect(expected.length, lessThan(45));
      expect(game.world.children.whereType<GroundLayer>().single, ground);
    });

    testWidgets('leaves everything when nothing touches the plot', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);
      final decor = scatterDecor(MapConfig.terrainSeed);
      final emptyPlot = [
        for (var x = 0; x <= 14; x++)
          for (var y = 0; y <= 14; y++) Plot(x, y),
      ].firstWhere((p) => decorOutsidePlot(decor, p).length == decor.length);

      game.clearPlot(emptyPlot);
      await tester.pump();

      expect(decorIn(game), hasLength(45));
    });
  });

  group('ground', () {
    testWidgets('adds a single ground layer to the world', (tester) async {
      final game = await pumpCityGame(tester);

      expect(game.world.children.whereType<GroundLayer>(), hasLength(1));
    });

    testWidgets('paints the map background color', (tester) async {
      final game = await pumpCityGame(tester);

      expect(game.backgroundColor(), SceneColors.mapBackground);
      expect(SceneColors.mapBackground, const Color(0xFFFFF1DD));
    });

    testWidgets('draws the ground before anything else', (tester) async {
      final game = await pumpCityGame(tester);

      expect(game.world.children.first, isA<GroundLayer>());
    });

    testWidgets('keeps the clouds in the world, not on the screen', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      final ground = game.world.children.whereType<GroundLayer>().single;
      expect(ground.parent, game.world);
      expect(game.camera.viewport.children.whereType<GroundLayer>(), isEmpty);
    });
  });

  group('drag and pinch', () {
    testWidgets('a one-finger drag moves the map with the finger', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(100, 100),
        to: const Offset(130, 80),
      );

      expect(game.camera.viewfinder.position, isVectorCloseTo(-30, 276));
      expect(game.camera.viewfinder.zoom, 1);
    });

    testWidgets('a pinch zooms around the point between the fingers', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(300, 400),
        to: const Offset(300, 400),
        scale: 2,
      );

      expect(game.camera.viewfinder.zoom, 2);
      expect(game.camera.viewfinder.position, isVectorCloseTo(50, 256));
    });

    testWidgets('a pinch stops at the zoom limits', (tester) async {
      final game = await pumpCityGame(tester);
      const center = Offset(200, 400);

      scaleGesture(game, from: center, to: center, scale: 10);
      expect(game.camera.viewfinder.zoom, 2.5);

      scaleGesture(game, from: center, to: center, scale: 0.1);
      expect(game.camera.viewfinder.zoom, 0.5);
    });

    testWidgets('an exaggerated drag stops at the map edge', (tester) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(200, 400),
        to: const Offset(5200, 400),
      ); // unclamped center would be (-5000, 256)

      expect(game.camera.viewfinder.position, isVectorCloseTo(-512, 256));
    });

    testWidgets('a zoom-out pinch past the edge stops at the edge', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(200, 0),
        to: const Offset(200, 0),
        scale: 0.5,
      ); // unclamped center would be (0, 656)

      expect(game.camera.viewfinder.zoom, 0.5);
      expect(game.camera.viewfinder.position, isVectorCloseTo(0, 512));
    });
  });

  group('mouse wheel', () {
    const center = Offset(200, 400);

    testWidgets('scrolling up zooms in', (tester) async {
      final game = await pumpCityGame(tester);
      scroll(game, at: center, dy: -100);
      expect(game.camera.viewfinder.zoom, greaterThan(1));
    });

    testWidgets('scrolling down zooms out', (tester) async {
      final game = await pumpCityGame(tester);
      scroll(game, at: center, dy: 100);
      expect(game.camera.viewfinder.zoom, lessThan(1));
    });

    testWidgets('a big scroll stops at the zoom limit', (tester) async {
      final game = await pumpCityGame(tester);
      scroll(game, at: center, dy: -1000); // unclamped zoom would be ~4.48
      expect(game.camera.viewfinder.zoom, 2.5);
    });

    testWidgets('keeps the world point under the pointer', (tester) async {
      final game = await pumpCityGame(tester);

      scroll(game, at: const Offset(300, 400), dy: -100);

      // World point under (300, 400) was (100, 256) before the scroll.
      final viewfinder = game.camera.viewfinder;
      final underPointer =
          viewfinder.position +
          (Vector2(300, 400) - Vector2(200, 400)) / viewfinder.zoom;
      expect(underPointer, isVectorCloseTo(100, 256));
    });
  });

  group('tap', () {
    // Screen point of tile (5.4, 7.6), whose nearest corner gives Plot(4, 7).
    const plotTap = Offset(129.6, 352);
    const expected = ChoosingPlot(Plot(4, 7));

    PlotSelectionState selectionOf(WidgetTester tester) =>
        containerOf(tester).read(plotSelectionProvider);

    testWidgets('selects the plot under the finger', (tester) async {
      await pumpCityGame(tester);
      expect(selectionOf(tester), const NoPlot());

      await tester.tapAt(plotTap);
      await tester.pump();

      expect(selectionOf(tester), expected);
    });

    testWidgets('takes the zoom into account', (tester) async {
      final game = await pumpCityGame(tester);
      game.camera.viewfinder.zoom = 2;

      await tester.tapAt(const Offset(59.2, 304));
      await tester.pump();

      expect(selectionOf(tester), expected); // ignoring zoom: Plot(2, 6)
    });

    testWidgets('takes the camera position into account', (tester) async {
      final game = await pumpCityGame(tester);
      game.camera.viewfinder.position = Vector2(64, 256);

      await tester.tapAt(const Offset(65.6, 352));
      await tester.pump();

      expect(selectionOf(tester), expected); // fixed center: Plot(3, 8)
    });

    testWidgets('a second tap moves the selection', (tester) async {
      await pumpCityGame(tester);

      await tester.tapAt(plotTap);
      await tester.pump();
      expect(selectionOf(tester), expected);

      await tester.tapAt(const Offset(200, 400));
      await tester.pump();

      expect(selectionOf(tester), const ChoosingPlot(Plot(7, 7)));
    });

    testWidgets('a tap does not move the camera', (tester) async {
      final game = await pumpCityGame(tester);

      await tester.tapAt(plotTap);
      await tester.pump();

      expect(game.camera.viewfinder.position, isVectorCloseTo(0, 256));
      expect(game.camera.viewfinder.zoom, 1);
    });

    testWidgets('a drag moves the camera and selects nothing', (tester) async {
      final game = await pumpCityGame(tester);

      await tester.dragFrom(const Offset(200, 400), const Offset(-100, 0));
      await tester.pump();

      expect(game.camera.viewfinder.position, isNot(isVectorCloseTo(0, 256)));
      expect(selectionOf(tester), const NoPlot());
    });

    testWidgets('a drag keeps the current selection', (tester) async {
      final game = await pumpCityGame(tester);
      containerOf(tester)
          .read(plotSelectionProvider.notifier)
          .select(const Plot(4, 7));

      await tester.dragFrom(const Offset(200, 400), const Offset(-100, 0));
      await tester.pump();

      expect(game.camera.viewfinder.position, isNot(isVectorCloseTo(0, 256)));
      expect(selectionOf(tester), expected);
    });

    testWidgets('a pinch zooms and keeps the current selection', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);
      containerOf(tester)
          .read(plotSelectionProvider.notifier)
          .select(const Plot(4, 7));

      final left = await tester.startGesture(const Offset(150, 400));
      final right = await tester.startGesture(
        const Offset(250, 400),
        pointer: 2,
      );
      await tester.pump();
      for (var step = 1; step <= 5; step++) {
        await left.moveTo(Offset(150 - 10.0 * step, 400));
        await right.moveTo(Offset(250 + 10.0 * step, 400));
        await tester.pump();
      }
      await left.up();
      await right.up();
      await tester.pump();

      expect(game.camera.viewfinder.zoom, isNot(1));
      expect(selectionOf(tester), expected);
    });
  });

  group('with a saved habit', () {
    const plot = Plot(12, 3);
    final habit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: plot,
      seed: 1,
    );

    Future<CityGame> pumpWithHabit(WidgetTester tester) => pumpCityGame(
      tester,
      overrides: [initialHabitProvider.overrideWithValue(habit)],
    );

    testWidgets('8.1 starts without the elements on the plot', (tester) async {
      final game = await pumpWithHabit(tester);

      final expected = decorOutsidePlot(
        scatterDecor(MapConfig.terrainSeed),
        plot,
      );
      expect(decorIn(game), expected);
      expect(expected.length, lessThan(45));
    });

    testWidgets('8.1 starts with the camera centered on the plot', (
      tester,
    ) async {
      final game = await pumpWithHabit(tester);

      // tileToWorld(13, 4), the middle of the plot.
      expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));
      expect(game.camera.viewfinder.zoom, MapConfig.initialZoom);
    });

    testWidgets('8.2 a tap shows no plot', (tester) async {
      final game = await pumpWithHabit(tester);

      await tester.tapAt(const Offset(200, 400));
      await tester.pump();

      expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
      expect(
        game.world.children.whereType<GhostPlotComponent>().single.isVisible,
        isFalse,
      );
    });
  });

  group('camera view provider', () {
    const plot = Plot(12, 3);

    CameraView publishedView(WidgetTester tester) =>
        containerOf(tester).read(cameraViewProvider);

    /// Checks that the published view matches the viewfinder, which keeps
    /// position and zoom as 32-bit floats.
    void expectMatchesViewfinder(WidgetTester tester, CityGame game) {
      final view = publishedView(tester);
      final viewfinder = game.camera.viewfinder;
      expect(
        view.center,
        isPointCloseTo(viewfinder.position.x, viewfinder.position.y, 1e-4),
      );
      expect(view.zoom, closeTo(viewfinder.zoom, 1e-6));
    }

    testWidgets('3.3 starts with the map center, like the viewfinder', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      final view = publishedView(tester);
      expect(view.center, isPointCloseTo(0, 256, 1e-6));
      expect(view.zoom, closeTo(1, 1e-6));
      expectMatchesViewfinder(tester, game);
    });

    testWidgets('1.3 starts centered on the saved habit plot', (tester) async {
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

      final view = publishedView(tester);
      // tileToWorld(13, 4), the middle of the plot.
      expect(view.center, isPointCloseTo(288, 272, 1e-6));
      expect(view.zoom, closeTo(1, 1e-6));
      expectMatchesViewfinder(tester, game);
    });

    testWidgets('3.3 a drag publishes the new view at once', (tester) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(100, 100),
        to: const Offset(130, 80),
      );

      final view = publishedView(tester);
      expect(view.center, isPointCloseTo(-30, 276, 1e-6));
      expect(view.zoom, closeTo(1, 1e-6));
    });

    testWidgets('3.3 a pinch publishes the new view at once', (tester) async {
      final game = await pumpCityGame(tester);

      scaleGesture(
        game,
        from: const Offset(300, 400),
        to: const Offset(300, 400),
        scale: 2,
      );

      final view = publishedView(tester);
      expect(view.center, isPointCloseTo(50, 256, 1e-6));
      expect(view.zoom, closeTo(2, 1e-6));
    });

    testWidgets('3.3 a mouse-wheel zoom publishes the new view at once', (
      tester,
    ) async {
      final game = await pumpCityGame(tester);

      scroll(game, at: const Offset(300, 400), dy: -100);

      expectMatchesViewfinder(tester, game);
      expect(publishedView(tester).zoom, greaterThan(1));
    });

    testWidgets('3.3 creating the habit publishes the view centered on it', (
      tester,
    ) async {
      final game = await pumpCityGame(
        tester,
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        ],
      );
      // Set by hand, without going through the camera update.
      game.camera.viewfinder.zoom = 1.7;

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
      await tester.pump();

      final view = publishedView(tester);
      // centeredOnPlot(Plot(12, 3), 1.7): tileToWorld(13, 4).
      expect(view.center, isPointCloseTo(288, 272, 1e-6));
      expect(view.zoom, closeTo(1.7, 1e-6));
    });
  });
}
