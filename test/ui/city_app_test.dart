import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/construction_sequence.dart';
import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:ciudad_de_habitos/game/building/truck_route.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/game/map_config.dart';
import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/ui/app_root.dart';
import 'package:ciudad_de_habitos/ui/bottom_panel.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:ciudad_de_habitos/ui/building_badge_layer.dart';
import 'package:ciudad_de_habitos/ui/city_app.dart';
import 'package:ciudad_de_habitos/ui/dev_tools_button.dart';
import 'package:ciudad_de_habitos/ui/habit_card.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer_provider.dart';
import 'package:ciudad_de_habitos/ui/habit_form_sheet.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:ciudad_de_habitos/ui/reduce_motion_sync.dart';
import 'package:ciudad_de_habitos/ui/toast_host.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flame/game.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/city_game_harness.dart';
import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

const _welcome = 'Elegí una parcela para construir tu hábito';

/// Mounts [CityApp] on a 400 x 800 logical screen with a local test font
/// (no network), with optional provider [overrides], and waits for the game
/// to load. [showDevTools] is false by default, so the dev tools button is
/// left out as in a release build.
Future<CityGame> pumpCityApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  bool showDevTools = false,
}) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: CityApp(textTheme: testTextTheme, showDevTools: showDevTools),
    ),
  );
  final game = tester
      .widget<RiverpodAwareGameWidget<CityGame>>(
        find.byType(RiverpodAwareGameWidget<CityGame>),
      )
      .game!;
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

CityGame _gameOf(WidgetTester tester) => tester
    .widget<RiverpodAwareGameWidget<CityGame>>(
      find.byType(RiverpodAwareGameWidget<CityGame>),
    )
    .game!;

/// Mounts [AppRoot] over [repo] on a 400 x 800 logical screen with a local
/// test font and the dev tools button on, and waits for the game to load.
Future<CityGame> pumpAppRoot(
  WidgetTester tester, {
  required FakeHabitRepository repo,
  Habit? initialHabit,
}) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    AppRoot(
      repository: repo,
      initialHabit: initialHabit,
      showDevTools: true,
      textTheme: testTextTheme,
    ),
  );
  final game = _gameOf(tester);
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

/// Chooses "Reiniciar" in the dev tools menu, lets the restart run and
/// returns the [CityGame] in the tree once loaded: a new one after a
/// restart, the same one if nothing restarted. No pumpAndSettle: the Flame
/// scene asks for frames forever, so the menu motion (300 ms) gets fixed
/// pumps.
Future<CityGame> restartFromMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(LucideIcons.wrench));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text('Reiniciar'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  final game = _gameOf(tester);
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

GhostPlotComponent _ghostOf(CityGame game) =>
    game.world.children.whereType<GhostPlotComponent>().single;

/// Matches a [Vector2] within a small tolerance on each axis.
Matcher isVectorCloseTo(double x, double y) => isA<Vector2>()
    .having((v) => v.x, 'x', closeTo(x, 1e-6))
    .having((v) => v.y, 'y', closeTo(y, 1e-6));

/// The button ([ButtonStyleButton]) that shows [label].
Finder _buttonOf(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Iterable<DecorComponent> _decorOf(CityGame game) =>
    game.world.children.whereType<DecorComponent>();

Finder _cardContent() => find.descendant(
  of: find.byType(PlotCard),
  matching: find.byWidgetPredicate(
    (w) => w is Text || w is Icon || w is ButtonStyleButton,
  ),
);

/// Creates the habit 'Leer' on the plot at (4, 7) with real taps.
Future<void> createWithTaps(WidgetTester tester) async {
  await tester.tapAt(const Offset(129.6, 352));
  await tester.pump();
  await tester.tap(_buttonOf('Construir acá'));
  await tester.pump();
  await tester.enterText(find.byType(TextField).at(0), 'Leer');
  await tester.pump();
  await tester.ensureVisible(_buttonOf('Empezar obra'));
  await tester.pump();
  await tester.tap(_buttonOf('Empezar obra'));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('the city scene fills the whole screen', (tester) async {
    await pumpCityApp(tester);

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final gameWidget = find.byType(RiverpodAwareGameWidget<CityGame>);
    expect(
      find.descendant(of: find.byType(ProviderScope), matching: gameWidget),
      findsOneWidget,
    );
    expect(tester.getSize(gameWidget), screen);
  });

  testWidgets('ships with the performance overlay off', (tester) async {
    await pumpCityApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.showPerformanceOverlay, isFalse);
  });

  testWidgets('opens with the welcome card and no plot', (tester) async {
    await pumpCityApp(tester);

    expect(find.text(_welcome), findsOneWidget);
    expect(find.byIcon(LucideIcons.mapPin), findsOneWidget);
    expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
  });

  testWidgets('the card sits at the bottom of the screen', (tester) async {
    await pumpCityApp(tester);

    final card = tester.getRect(find.byType(PlotCard));
    expect(card.bottom, 800);
    expect(card.top, greaterThan(400));
  });

  testWidgets('the card uses the app theme with the given text theme', (
    tester,
  ) async {
    await pumpCityApp(tester);

    final theme = Theme.of(tester.element(find.byType(PlotCard)));
    expect(theme.colorScheme.primary, DsColors.light.brandDefault);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'TestFont');
  });

  testWidgets('tap, confirm, then further taps change nothing', (tester) async {
    final game = await pumpCityApp(tester);

    // 1.2: a real tap on the scene selects a plot and updates the card.
    await tester.tapAt(const Offset(129.6, 352));
    await tester.pump();
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ChoosingPlot(Plot(4, 7)),
    );
    expect(find.text('Parcela lista'), findsOneWidget);
    expect(find.text('Construir acá'), findsOneWidget);
    expect(find.text(_welcome), findsNothing);

    // 5.1: confirming hides the card and keeps the ghost green.
    await tester.tap(
      find.ancestor(
        of: find.text('Construir acá'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    await tester.pump();
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ConfirmedPlot(Plot(4, 7)),
    );
    expect(_cardContent(), findsNothing);
    expect(find.text('Nuevo hábito'), findsOneWidget);
    final ghost = _ghostOf(game);
    expect(ghost.isVisible, isTrue);
    expect(ghost.isValid, isTrue);
    expect(ghost.plot, const Plot(4, 7));

    // 5.3: later taps on the scene change nothing. The tap goes above the
    // form so it reaches the scene.
    expect(tester.getRect(find.byType(HabitFormSheet)).top, greaterThan(250));
    await tester.tapAt(const Offset(200, 250));
    await tester.pump();
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ConfirmedPlot(Plot(4, 7)),
    );
    expect(_ghostOf(game).plot, const Plot(4, 7));
    expect(_cardContent(), findsNothing);
  });

  testWidgets('a scene tap goes through while the plot card is shown', (
    tester,
  ) async {
    await pumpCityApp(tester);

    await tester.tapAt(const Offset(129.6, 352));
    await tester.pump();
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ChoosingPlot(Plot(4, 7)),
    );
    expect(find.text('Parcela lista'), findsOneWidget);

    // 1.2 / 2.4: the card with its buttons and Material does not swallow a
    // tap above it (the card starts below y = 400).
    await tester.tapAt(const Offset(200, 400));
    await tester.pump();
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ChoosingPlot(Plot(7, 7)),
    );
  });

  group('habit form', () {
    const plot = Plot(12, 3);
    final savedHabit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: plot,
      seed: 1,
    );

    /// Taps the plot at (4, 7) and confirms it, which opens the form.
    Future<void> openForm(WidgetTester tester) async {
      await tester.tapAt(const Offset(129.6, 352));
      await tester.pump();
      await tester.tap(_buttonOf('Construir acá'));
      await tester.pump();
    }

    /// Selects [plot] through the container (its center is off screen),
    /// confirms it and taps "Empezar obra" with the name 'Leer'.
    Future<void> createOnPlot(WidgetTester tester) async {
      containerOf(tester).read(plotSelectionProvider.notifier).select(plot);
      await tester.pump();
      await tester.tap(_buttonOf('Construir acá'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.pump();
      await tester.ensureVisible(_buttonOf('Empezar obra'));
      await tester.pump();
      await tester.tap(_buttonOf('Empezar obra'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('1.1: confirming the plot opens the form', (tester) async {
      await pumpCityApp(tester);

      await openForm(tester);

      expect(find.byType(HabitFormSheet), findsOneWidget);
      expect(find.text('Nuevo hábito'), findsOneWidget);
      expect(_buttonOf('Volver'), findsOneWidget);
      expect(_buttonOf('Empezar obra'), findsOneWidget);
      expect(find.text('Parcela lista'), findsNothing);
      expect(find.text(_welcome), findsNothing);
      expect(tester.takeException(), isNull);

      // Drags above the form still move the camera and select nothing.
      final game = _gameOf(tester);
      await tester.dragFrom(const Offset(200, 250), const Offset(-100, 0));
      await tester.pump();
      expect(game.camera.viewfinder.position, isNot(isVectorCloseTo(0, 256)));
      expect(
        containerOf(tester).read(plotSelectionProvider),
        const ConfirmedPlot(Plot(4, 7)),
      );
    });

    testWidgets('1.3: "Volver" brings back the plot card', (tester) async {
      final game = await pumpCityApp(tester);
      await openForm(tester);

      await tester.tap(_buttonOf('Volver'));
      await tester.pump();

      expect(find.byType(HabitFormSheet), findsNothing);
      expect(find.text('Parcela lista'), findsOneWidget);
      expect(find.text('Construir acá'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(
        containerOf(tester).read(plotSelectionProvider),
        const ChoosingPlot(Plot(4, 7)),
      );
      final ghost = _ghostOf(game);
      expect(ghost.isVisible, isTrue);
      expect(ghost.plot, const Plot(4, 7));
    });

    testWidgets('6.5 / 6.6 / 6.8: creating the habit clears and centers', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      final game = await pumpCityApp(
        tester,
        overrides: [habitRepositoryProvider.overrideWithValue(fake)],
      );

      await createOnPlot(tester);

      expect(fake.saved, isNotNull);
      expect(find.byType(HabitFormSheet), findsNothing);
      expect(find.byType(PlotCard), findsNothing);
      expect(find.text(_welcome), findsNothing);
      expect(_decorOf(game).where((c) => touchesPlot(c.decor, plot)), isEmpty);
      expect(_ghostOf(game).isVisible, isFalse);
      expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));
      expect(game.camera.viewfinder.zoom, MapConfig.initialZoom);

      // 6.8: taps on the scene choose nothing any more.
      await tester.tapAt(const Offset(200, 400));
      await tester.pump();
      expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
      expect(_ghostOf(game).isVisible, isFalse);
      expect(find.text(_welcome), findsNothing);
      expect(find.text('Parcela lista'), findsNothing);
      expect(find.byType(HabitFormSheet), findsNothing);
    });

    testWidgets('7.2: a failed save keeps the form and the scene', (
      tester,
    ) async {
      final fake = FakeHabitRepository()..failNext = true;
      final game = await pumpCityApp(
        tester,
        overrides: [habitRepositoryProvider.overrideWithValue(fake)],
      );

      await createOnPlot(tester);

      expect(find.byType(HabitFormSheet), findsOneWidget);
      expect(find.text('No se pudo guardar. Probá de nuevo.'), findsOneWidget);
      expect(containerOf(tester).read(habitStoreProvider), isNull);
      expect(
        containerOf(tester).read(plotSelectionProvider),
        const ConfirmedPlot(plot),
      );
      expect(_decorOf(game), hasLength(45));
      expect(game.camera.viewfinder.position, isVectorCloseTo(0, 256));
    });

    testWidgets('8.1 / 8.2: a saved habit opens clear, centered, no card', (
      tester,
    ) async {
      final game = await pumpCityApp(
        tester,
        overrides: [initialHabitProvider.overrideWithValue(savedHabit)],
      );

      expect(find.text(_welcome), findsNothing);
      expect(_cardContent(), findsNothing);
      expect(find.byType(HabitFormSheet), findsNothing);
      expect(_decorOf(game).where((c) => touchesPlot(c.decor, plot)), isEmpty);
      expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));

      await tester.tapAt(const Offset(200, 400));
      await tester.pump();
      expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
      expect(find.text('Parcela lista'), findsNothing);
    });
  });

  group('building badge', () {
    final savedHabit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
    );

    final badge = find.byType(BuildingBadge);

    Iterable<BuildingComponent> buildingsOf(CityGame game) =>
        game.world.children.whereType<BuildingComponent>();

    /// The middle of the badge's top edge, in screen coordinates.
    Offset topCenterOf(WidgetTester tester) =>
        (tester.getTopLeft(badge) + tester.getTopRight(badge)) / 2;

    void expectOffsetClose(Offset actual, Offset expected) {
      expect(actual.dx, closeTo(expected.dx, 0.5));
      expect(actual.dy, closeTo(expected.dy, 0.5));
    }

    testWidgets('1.1 / 2.1: no habit, no building and no badge', (
      tester,
    ) async {
      final game = await pumpCityApp(tester);

      expect(badge, findsNothing);
      expect(buildingsOf(game), isEmpty);
      expect(find.text(_welcome), findsOneWidget);
    });

    testWidgets('1.2 / 2.2: creating the habit shows building and badge', (
      tester,
    ) async {
      final game = await pumpCityApp(
        tester,
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        ],
      );

      await createWithTaps(tester);
      // The whole start, up to the step that crosses its end.
      final travel = truckRouteFor(const Plot(4, 7)).travelTime;
      final start = sequenceLength(
        StageTransition.start,
        SequenceStyle.full,
        travel: travel,
      );
      final end = start.inMicroseconds / Duration.microsecondsPerSecond;
      game.update(0);
      for (var t = 0.0; t < end; t += 0.01) {
        game.update(0.01);
      }

      final building = buildingsOf(game).single;
      expect(building.plot, const Plot(4, 7));
      expect(building.stage, BuildingStage.plotMarked);
      expect(badge, findsOneWidget);
      final widget = tester.widget<BuildingBadge>(badge);
      expect(widget.name, 'Leer');
      expect(widget.checked, isFalse);
      expect(
        find.descendant(of: badge, matching: find.text('Leer')),
        findsOneWidget,
      );
      expect(find.text('Parcela marcada'), findsNothing);
      expect(
        find.descendant(of: badge, matching: find.byType(Icon)),
        findsNothing,
      );
      // Centered on the plot at zoom 1: south corner 32 below the center (400),
      // plus the 8 px gap.
      expectOffsetClose(topCenterOf(tester), const Offset(200, 440));
    });

    testWidgets('1.3 / 4.2: a saved habit opens with building and badge', (
      tester,
    ) async {
      final game = await pumpCityApp(
        tester,
        overrides: [initialHabitProvider.overrideWithValue(savedHabit)],
      );

      expect(tester.takeException(), isNull);
      final building = buildingsOf(game).single;
      expect(building.plot, const Plot(12, 3));
      expect(building.stage, BuildingStage.plotMarked);
      expect(badge, findsOneWidget);
      expect(tester.widget<BuildingBadge>(badge).name, 'Leer');
      // Centered on the plot at zoom 1: south corner 32 below the center (400),
      // plus the 8 px gap.
      expectOffsetClose(topCenterOf(tester), const Offset(200, 440));
    });

    testWidgets('3.3: dragging the map moves the badge with the plot', (
      tester,
    ) async {
      final game = await pumpCityApp(
        tester,
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        ],
      );
      await createWithTaps(tester);

      final viewfinder = game.camera.viewfinder;
      final oldCenter = viewfinder.position.clone();
      final oldBadge = topCenterOf(tester);

      await tester.dragFrom(const Offset(200, 500), const Offset(-100, 0));
      await tester.pump();

      final newCenter = viewfinder.position.clone();
      final zoom = viewfinder.zoom;
      expect(newCenter, isNot(isVectorCloseTo(oldCenter.x, oldCenter.y)));
      final moved = topCenterOf(tester) - oldBadge;
      final expected = Offset(
        (oldCenter.x - newCenter.x) * zoom,
        (oldCenter.y - newCenter.y) * zoom,
      );
      expect(moved.distance, greaterThan(0.5));
      expectOffsetClose(moved, expected);
    });

    testWidgets(
      'the badge layer sits between the game and the panel, the toast on top',
      (tester) async {
        await pumpCityApp(tester);

        final stack = tester.widget<Stack>(
          find
              .ancestor(
                of: find.byType(RiverpodAwareGameWidget<CityGame>),
                matching: find.byType(Stack),
              )
              .first,
        );
        expect(stack.children, hasLength(4));
        expect(
          stack.children[0],
          isA<ReduceMotionSync>().having(
            (s) => s.child,
            'child',
            isA<RiverpodAwareGameWidget<CityGame>>(),
          ),
        );
        expect(
          stack.children[1],
          isA<Positioned>().having(
            (p) => p.child,
            'child',
            isA<BuildingBadgeLayer>(),
          ),
        );
        expect(
          stack.children[2],
          isA<Align>().having((a) => a.child, 'child', isA<BottomPanel>()),
        );
        expect(stack.children[3], isA<ToastHost>());
      },
    );
  });

  group('day change on resume', () {
    final habit = Habit.restore(
      name: 'Leer',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
      completedDates: {CalendarDate(2020, 12, 15)},
    );
    late DateTime now;

    BuildingBadge badgeOf(WidgetTester tester) =>
        tester.widget<BuildingBadge>(find.byType(BuildingBadge));

    /// Mounts the app on 2020-12-15 10:00 with [habit] done today.
    Future<void> pumpOnDay(WidgetTester tester) async {
      now = DateTime(2020, 12, 15, 10);
      await pumpCityApp(
        tester,
        overrides: [
          clockProvider.overrideWithValue(() => now),
          initialHabitProvider.overrideWithValue(habit),
        ],
      );
    }

    // Valid transitions only: AppLifecycleListener asserts the order
    // resumed <-> inactive <-> hidden <-> paused. Frames stop while hidden
    // or paused, so pump only after coming back to resumed.
    void toBackground(WidgetTester tester) {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    void toForeground(WidgetTester tester) {
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    testWidgets('3.3: coming back on a new day refreshes the badge', (
      tester,
    ) async {
      await pumpOnDay(tester);
      expect(badgeOf(tester).checked, isTrue);
      expect(badgeOf(tester).onToggle, isNotNull);

      now = DateTime(2020, 12, 16, 1);
      toBackground(tester);
      toForeground(tester);
      await tester.pump();

      expect(
        containerOf(tester).read(todayProvider),
        CalendarDate(2020, 12, 16),
      );
      expect(badgeOf(tester).checked, isFalse);
      expect(badgeOf(tester).onToggle, isNotNull);
    });

    testWidgets('3.3: the date does not change until the app comes back', (
      tester,
    ) async {
      await pumpOnDay(tester);

      now = DateTime(2020, 12, 16, 1);
      toBackground(tester);
      expect(
        containerOf(tester).read(todayProvider),
        CalendarDate(2020, 12, 15),
      );

      toForeground(tester);
      await tester.pump();
      expect(
        containerOf(tester).read(todayProvider),
        CalendarDate(2020, 12, 16),
      );
    });

    testWidgets('3.3: coming back from inactive only also refreshes', (
      tester,
    ) async {
      await pumpOnDay(tester);

      now = DateTime(2020, 12, 16, 1);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(
        containerOf(tester).read(todayProvider),
        CalendarDate(2020, 12, 16),
      );
      expect(badgeOf(tester).checked, isFalse);
    });

    testWidgets('the listener is released when the app is disposed', (
      tester,
    ) async {
      await pumpOnDay(tester);

      await tester.pumpWidget(const SizedBox());
      toBackground(tester);
      toForeground(tester);

      expect(tester.takeException(), isNull);
    });
  });

  group('language', () {
    Finder inDialog(String text) => find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.text(text),
    );

    /// Opens the form on the plot at (4, 7) and then the time picker from
    /// the reminder field, found by its 21:00 text in the current locale.
    Future<void> openPicker(WidgetTester tester) async {
      await tester.tapAt(const Offset(129.6, 352));
      await tester.pump();
      await tester.tap(_buttonOf('Construir acá'));
      await tester.pump();
      final field = find.text(
        const TimeOfDay(
          hour: 21,
          minute: 0,
        ).format(tester.element(find.byType(HabitFormSheet))),
      );
      await tester.ensureVisible(field);
      await tester.pump();
      await tester.tap(field);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('4.5: the time picker speaks Spanish', (tester) async {
      await pumpCityApp(tester);
      await openPicker(tester);

      expect(find.byType(TimePickerDialog), findsOneWidget);
      expect(inDialog('Cancelar'), findsOneWidget);
      expect(inDialog('ACEPTAR'), findsOneWidget);
      expect(inDialog('Seleccionar hora'), findsOneWidget);
      for (final english in ['Cancel', 'OK', 'Select time']) {
        expect(find.text(english), findsNothing);
      }
      expect(
        Localizations.localeOf(tester.element(find.byType(HabitFormSheet))),
        const Locale('es'),
      );

      await tester.tap(inDialog('Cancelar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(TimePickerDialog), findsNothing);
      expect(find.text('Nuevo hábito'), findsOneWidget);
    });

    testWidgets('4.4: the time shows in 24 h even on a 12 h device', (
      tester,
    ) async {
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = false;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      await pumpCityApp(tester);
      await tester.tapAt(const Offset(129.6, 352));
      await tester.pump();
      await tester.tap(_buttonOf('Construir acá'));
      await tester.pump();

      expect(find.text('21:00'), findsOneWidget);
      expect(find.textContaining('PM'), findsNothing);
      expect(find.textContaining('AM'), findsNothing);

      await tester.ensureVisible(find.text('21:00'));
      await tester.pump();
      await tester.tap(find.text('21:00'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pump();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '7');
      await tester.pump();
      await tester.enterText(fields.at(1), '30');
      await tester.pump();
      await tester.tap(inDialog('ACEPTAR'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(TimePickerDialog), findsNothing);
      expect(find.text('7:30'), findsOneWidget);
      expect(find.text('07:30'), findsNothing);
      expect(find.text('21:00'), findsNothing);
      expect(find.textContaining('PM'), findsNothing);
      expect(find.textContaining('AM'), findsNothing);
    });
  });

  group('checkbox flow', () {
    const errorTitle = 'No pudimos guardar los cambios.';
    const errorDescription = 'Probá de nuevo en un rato.';
    // The whole DS chip is the tap target.
    final tapZone = find.byKey(DsCheckboxChip.pillKey);
    final toast = find.byType(DsToast);
    late DateTime now;
    late FakeHabitRepository repo;

    Habit habitWith(Set<CalendarDate> done) => Habit.restore(
      name: 'Leer',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
      completedDates: done,
    );

    BuildingBadge badgeOf(WidgetTester tester) =>
        tester.widget<BuildingBadge>(find.byType(BuildingBadge));

    Habit storeOf(WidgetTester tester) =>
        containerOf(tester).read(habitStoreProvider)!;

    /// Mounts the app at [at] with [habit] loaded, as main does, and taps
    /// going to [repo] instead of the real storage.
    Future<void> pumpWith(
      WidgetTester tester, {
      required DateTime at,
      required Habit? habit,
    }) async {
      now = at;
      await pumpCityApp(
        tester,
        overrides: [
          clockProvider.overrideWithValue(() => now),
          habitRepositoryProvider.overrideWithValue(repo),
          initialHabitProvider.overrideWithValue(habit),
        ],
      );
    }

    setUp(() => repo = FakeHabitRepository());

    testWidgets('4.2 / 4.3: a failed save shows the error toast for 4 s', (
      tester,
    ) async {
      repo.failNext = true;
      await pumpWith(
        tester,
        at: DateTime(2020, 12, 15, 10),
        habit: habitWith({CalendarDate(2020, 12, 14)}),
      );
      expect(toast, findsNothing);

      await tester.tap(tapZone);
      await tester.pump();

      expect(badgeOf(tester).checked, isFalse);
      expect(badgeOf(tester).onToggle, isNotNull);
      expect(
        storeOf(tester).completedDates,
        isNot(contains(CalendarDate(2020, 12, 15))),
      );
      expect(toast, findsOneWidget);
      expect(find.text(errorTitle), findsOneWidget);
      expect(find.text(errorDescription), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(
        ToastNotifier.visibleFor - const Duration(milliseconds: 1),
      );
      expect(toast, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(toast, findsNothing);
      expect(find.text(errorTitle), findsNothing);
      expect(find.text(errorDescription), findsNothing);

      await tester.tap(tapZone);
      await tester.pump();
      expect(badgeOf(tester).checked, isTrue);
      expect(toast, findsNothing);
    });

    testWidgets('1.1 / 3.1: checking today, then midnight frees the box', (
      tester,
    ) async {
      await pumpWith(
        tester,
        at: DateTime(2020, 12, 15, 23, 59, 59),
        habit: habitWith({}),
      );
      expect(badgeOf(tester).checked, isFalse);
      expect(badgeOf(tester).onToggle, isNotNull);

      await tester.tap(tapZone);
      await tester.pump();
      expect(badgeOf(tester).checked, isTrue);
      expect(
        storeOf(tester).completedDates,
        contains(CalendarDate(2020, 12, 15)),
      );
      await tester.pump();
      expect(repo.saved, same(storeOf(tester)));

      now = DateTime(2020, 12, 16);
      await tester.pump(const Duration(seconds: 1));

      expect(
        containerOf(tester).read(todayProvider),
        CalendarDate(2020, 12, 16),
      );
      expect(badgeOf(tester).checked, isFalse);
      expect(badgeOf(tester).onToggle, isNotNull);
      expect(
        storeOf(tester).completedDates,
        contains(CalendarDate(2020, 12, 15)),
      );
    });

    testWidgets('1.4: reopening keeps today checked without saving', (
      tester,
    ) async {
      repo.saved = habitWith({CalendarDate(2020, 12, 15)});
      await pumpWith(
        tester,
        at: DateTime(2020, 12, 15, 10),
        habit: repo.load(),
      );

      expect(badgeOf(tester).checked, isTrue);
      expect(badgeOf(tester).onToggle, isNotNull);
      expect(repo.saveCount, 0);
    });
  });

  group('habit drawer', () {
    // The longest purpose allowed. The card no longer shows the purpose, so
    // it does not make the drawer taller; it stays as a realistic habit.
    const longPurpose =
        'Quiero leer todas las noches, antes de dormir, para descansar mejor '
        'y aprender algo nuevo.';
    final badgePill = find.descendant(
      of: find.byType(BuildingBadge),
      matching: find.byKey(DsCheckboxChip.pillKey),
    );
    late DateTime now;
    late FakeHabitRepository repo;

    /// Mounts the app on 2020-12-15 10:00 with the habit 'Leer' on (4, 7),
    /// [done] as its completed days and [purpose] as its purpose.
    Future<CityGame> pumpWith(
      WidgetTester tester, {
      Set<CalendarDate>? done,
      String purpose = longPurpose,
    }) {
      now = DateTime(2020, 12, 15, 10);
      return pumpCityApp(
        tester,
        overrides: [
          clockProvider.overrideWithValue(() => now),
          habitRepositoryProvider.overrideWithValue(repo),
          initialHabitProvider.overrideWithValue(
            Habit.restore(
              name: 'Leer',
              purpose: purpose,
              reminder: ReminderTime(21, 0),
              // Not (12, 3): its camera stops at the map edge before the
              // badge clears the expanded drawer.
              plot: const Plot(4, 7),
              seed: 1,
              completedDates: done ?? {CalendarDate(2020, 12, 14)},
            ),
          ),
        ],
      );
    }

    Rect drawerRect(WidgetTester tester) =>
        tester.getRect(find.byType(DsDrawer));

    bool drawerState(WidgetTester tester) =>
        containerOf(tester).read(habitDrawerProvider);

    /// Expands the drawer through the provider and waits out its motion.
    /// No pumpAndSettle: the Flame scene asks for frames forever.
    Future<void> expandDrawer(WidgetTester tester) async {
      containerOf(tester).read(habitDrawerProvider.notifier).expand();
      await tester.pump();
      await tester.pump(HabitDrawer.motionDuration);
      final rect = drawerRect(tester);
      await tester.pump();
      expect(drawerRect(tester), rect);
    }

    /// Drags the map up until the whole badge sits above the drawer.
    Future<void> liftBadgeAboveDrawer(WidgetTester tester) async {
      final top = drawerRect(tester).top;
      final bottom = tester.getRect(badgePill).bottom;
      if (bottom >= top - 16) {
        await tester.dragFrom(
          Offset(200, top / 2),
          // A little extra covers the drag slop.
          Offset(0, -(bottom - top + 16 + 20)),
        );
        await tester.pump();
      }
      expect(
        tester.getRect(badgePill).bottom,
        lessThan(drawerRect(tester).top),
      );
    }

    Vector2 centerOf(CityGame game) => game.camera.viewfinder.position.clone();

    setUp(() => repo = FakeHabitRepository());

    testWidgets('collapsed: the badge already sits above the drawer', (
      tester,
    ) async {
      await pumpWith(tester);

      expect(drawerState(tester), isFalse);
      expect(
        drawerRect(tester).top,
        greaterThan(tester.getRect(badgePill).bottom),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('expanded: the drawer leaves part of the screen free', (
      tester,
    ) async {
      await pumpWith(tester);
      await expandDrawer(tester);

      expect(drawerState(tester), isTrue);
      expect(drawerRect(tester).top, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    for (final expanded in [false, true]) {
      final state = expanded ? 'expanded' : 'collapsed';

      Future<CityGame> pumpInState(WidgetTester tester) async {
        final game = await pumpWith(tester);
        if (expanded) await expandDrawer(tester);
        return game;
      }

      testWidgets('2.8 $state: a drag above the drawer moves the map', (
        tester,
      ) async {
        final game = await pumpInState(tester);
        final rect = drawerRect(tester);
        final before = centerOf(game);

        await tester.dragFrom(Offset(200, rect.top / 2), const Offset(-100, 0));
        await tester.pump();

        expect(centerOf(game), isNot(isVectorCloseTo(before.x, before.y)));
        expect(drawerState(tester), expanded);
        expect(drawerRect(tester), rect);
        expect(tester.takeException(), isNull);
      });

      testWidgets('2.8 $state: a pinch above the drawer zooms the map', (
        tester,
      ) async {
        final game = await pumpInState(tester);
        final rect = drawerRect(tester);
        final zoom = game.camera.viewfinder.zoom;
        final y = rect.top / 2;

        final left = await tester.startGesture(Offset(150, y), pointer: 1);
        final right = await tester.startGesture(Offset(250, y), pointer: 2);
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          await left.moveBy(const Offset(-10, 0));
          await right.moveBy(const Offset(10, 0));
          await tester.pump();
        }
        await left.up();
        await right.up();
        await tester.pump();

        expect(game.camera.viewfinder.zoom, greaterThan(zoom));
        expect(drawerState(tester), expanded);
        expect(drawerRect(tester), rect);
        expect(tester.takeException(), isNull);
      });

      testWidgets('2.8 $state: the badge checkbox above the drawer checks', (
        tester,
      ) async {
        await pumpInState(tester);
        await liftBadgeAboveDrawer(tester);

        await tester.tap(badgePill);
        await tester.pump();

        expect(
          containerOf(tester).read(habitStoreProvider)!.completedDates,
          contains(CalendarDate(2020, 12, 15)),
        );
        expect(
          tester.widget<BuildingBadge>(find.byType(BuildingBadge)).checked,
          isTrue,
        );
        expect(drawerState(tester), expanded);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('expanded: a drag on the grab handle folds the drawer, '
        'not the map', (tester) async {
      final game = await pumpWith(tester);
      await expandDrawer(tester);
      final center = centerOf(game);
      final zoom = game.camera.viewfinder.zoom;

      await tester.dragFrom(
        tester.getCenter(find.byKey(DsDrawer.grabberKey)),
        const Offset(0, 200),
      );
      await tester.pump();
      await tester.pump(HabitDrawer.motionDuration);

      expect(drawerState(tester), isFalse);
      expect(centerOf(game), isVectorCloseTo(center.x, center.y));
      expect(game.camera.viewfinder.zoom, zoom);
      expect(tester.takeException(), isNull);
    });

    group('5.4 badge and card agree', () {
      const twoDays = 'Día 2 de 7 · pendiente hoy';
      const threeDays = 'Día 3 de 7 · cumplido hoy';
      final done = {CalendarDate(2020, 12, 13), CalendarDate(2020, 12, 14)};
      final card = find.byType(HabitCard);
      final cardCheckbox = find.descendant(
        of: card,
        matching: find.byType(DsCheckbox),
      );
      final cardBox = find.descendant(
        of: cardCheckbox,
        matching: find.byKey(DsCheckbox.boxKey),
      );

      Habit storeOf(WidgetTester tester) =>
          containerOf(tester).read(habitStoreProvider)!;

      /// Mounts with two days done and an empty purpose, then expands.
      Future<void> pumpExpanded(WidgetTester tester) async {
        await pumpWith(tester, done: done, purpose: '');
        await expandDrawer(tester);
      }

      Future<void> tapBadge(WidgetTester tester) async {
        await liftBadgeAboveDrawer(tester);
        await tester.tap(badgePill);
        await tester.pump();
      }

      Future<void> tapCard(WidgetTester tester) async {
        await tester.tap(cardBox);
        await tester.pump();
      }

      /// Both checkboxes, the chip, the percent, the meter, the footer and
      /// the border of the card, for [days] completed days.
      void expectState(
        WidgetTester tester, {
        required bool checked,
        required String stage,
        required String percent,
        required int days,
        required String footer,
        required String otherFooter,
        required DsCardTone tone,
      }) {
        expect(
          tester.widget<BuildingBadge>(find.byType(BuildingBadge)).checked,
          checked,
        );
        expect(tester.widget<DsCheckbox>(cardCheckbox).value, checked);
        final chip = find.descendant(of: card, matching: find.byType(DsBadge));
        expect(
          find.descendant(of: chip, matching: find.text(stage)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(percent)),
          findsOneWidget,
        );
        final meter = tester.widget<DsMeter>(
          find.descendant(of: card, matching: find.byType(DsMeter)),
        );
        expect(meter.value, closeTo(days / 7, 1e-9));
        expect(meter.valueText, percent);
        expect(
          find.descendant(of: card, matching: find.text(footer)),
          findsOneWidget,
        );
        expect(find.text(otherFooter), findsNothing);
        expect(
          tester
              .widget<DsCard>(
                find.descendant(of: card, matching: find.byType(DsCard)),
              )
              .tone,
          tone,
        );
        expect(
          tester.widget<HabitCard>(card).detail,
          same(containerOf(tester).read(habitDetailProvider)),
        );
      }

      void expectTwoDayState(WidgetTester tester) => expectState(
        tester,
        checked: false,
        stage: 'Cimientos',
        percent: '29%',
        days: 2,
        footer: twoDays,
        otherFooter: threeDays,
        tone: DsCardTone.neutral,
      );

      void expectThreeDayState(WidgetTester tester) => expectState(
        tester,
        checked: true,
        stage: 'Estructura',
        percent: '43%',
        days: 3,
        footer: threeDays,
        otherFooter: twoDays,
        tone: DsCardTone.success,
      );

      testWidgets('precondition: expanded, in the 2-day state', (tester) async {
        await pumpExpanded(tester);

        expect(drawerState(tester), isTrue);
        expectTwoDayState(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('badge → card: checking the badge updates the card', (
        tester,
      ) async {
        await pumpExpanded(tester);

        await tapBadge(tester);

        expectThreeDayState(tester);
        expect(storeOf(tester).completedCount, 3);
        expect(drawerState(tester), isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('card → badge: checking the card updates the badge', (
        tester,
      ) async {
        await pumpExpanded(tester);

        await tapCard(tester);

        expectThreeDayState(tester);
        expect(storeOf(tester).completedCount, 3);
        expect(drawerState(tester), isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('checked on the badge, unchecked on the card', (
        tester,
      ) async {
        await pumpExpanded(tester);
        await tapBadge(tester);
        expectThreeDayState(tester);

        await tapCard(tester);

        expectTwoDayState(tester);
        expect(storeOf(tester).completedDates, done);
        expect(tester.takeException(), isNull);
      });

      testWidgets('checked on the card, unchecked on the badge', (
        tester,
      ) async {
        await pumpExpanded(tester);
        await tapCard(tester);
        expectThreeDayState(tester);

        await tapBadge(tester);

        expectTwoDayState(tester);
        expect(storeOf(tester).completedDates, done);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a failed save on the card leaves both unchecked', (
        tester,
      ) async {
        await pumpExpanded(tester);
        final before = storeOf(tester);
        repo.failNext = true;

        await tapCard(tester);

        expectTwoDayState(tester);
        expect(storeOf(tester), same(before));
        expect(find.text('No pudimos guardar los cambios.'), findsOneWidget);
        expect(find.text('Probá de nuevo en un rato.'), findsOneWidget);

        await tester.pump(ToastNotifier.visibleFor);
        expect(find.byType(DsToast), findsNothing);

        await tapBadge(tester);

        expectThreeDayState(tester);
        expect(tester.takeException(), isNull);
      });
    });
  });

  group('reduce motion', () {
    testWidgets('8.1 the system setting reaches the provider', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpCityApp(tester);

      expect(containerOf(tester).read(reduceMotionProvider), isTrue);
      expect(find.byType(ReduceMotionSync), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(RiverpodAwareGameWidget<CityGame>),
          matching: find.byType(ReduceMotionSync),
        ),
        findsOneWidget,
      );
    });

    testWidgets('stays off when the system does not ask for it', (
      tester,
    ) async {
      await pumpCityApp(tester);

      expect(containerOf(tester).read(reduceMotionProvider), isFalse);
    });
  });

  group('dev tools button', () {
    final savedHabit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
    );

    final devTools = find.byType(DevToolsButton);

    /// The tappable button inside [DevToolsButton]; the whole widget fills
    /// the screen because of its Align.
    Finder iconButton() =>
        find.descendant(of: devTools, matching: find.byType(IconButton));

    testWidgets('1.1: shown top right without a habit', (tester) async {
      await pumpCityApp(tester, showDevTools: true);

      expect(tester.takeException(), isNull);
      expect(find.text(_welcome), findsOneWidget);
      expect(devTools, findsOneWidget);
      final rect = tester.getRect(iconButton());
      expect(rect.right, 400 - DsSpacing.s8);
      expect(rect.top, DsSpacing.s8);
    });

    testWidgets('1.1: shown with a habit', (tester) async {
      await pumpCityApp(
        tester,
        showDevTools: true,
        overrides: [initialHabitProvider.overrideWithValue(savedHabit)],
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(BuildingBadge), findsOneWidget);
      expect(devTools, findsOneWidget);
    });

    testWidgets('1.2: left out by default and when showDevTools is false', (
      tester,
    ) async {
      await pumpCityApp(tester);

      expect(tester.takeException(), isNull);
      expect(devTools, findsNothing);
      expect(find.byIcon(LucideIcons.wrench), findsNothing);

      await pumpCityApp(tester, showDevTools: false);

      expect(tester.takeException(), isNull);
      expect(devTools, findsNothing);
      expect(find.byIcon(LucideIcons.wrench), findsNothing);
    });

    testWidgets('sits above the badge layer and below the bottom panel', (
      tester,
    ) async {
      await pumpCityApp(tester, showDevTools: true);

      final stack = tester.widget<Stack>(
        find
            .ancestor(
              of: find.byType(RiverpodAwareGameWidget<CityGame>),
              matching: find.byType(Stack),
            )
            .first,
      );
      final types = [
        for (final child in stack.children)
          switch (child) {
            Positioned(:final child) => child.runtimeType,
            Align(:final child?) => child.runtimeType,
            _ => child.runtimeType,
          },
      ];
      expect(types, [
        ReduceMotionSync,
        BuildingBadgeLayer,
        DevToolsButton,
        BottomPanel,
        ToastHost,
      ]);
    });

    group('1.4: does not overlap', () {
      final drawer = find.descendant(
        of: find.byType(HabitDrawer),
        matching: find.byType(DsDrawer),
      );

      /// The rect of the single widget [other] finds, checked to be there.
      Rect rectOf(WidgetTester tester, Finder other) {
        expect(other, findsOneWidget);
        final rect = tester.getRect(other);
        expect(rect.height, greaterThan(0));
        return rect;
      }

      void expectNoOverlap(WidgetTester tester, Finder other) {
        final button = tester.getRect(iconButton());
        expect(button.overlaps(rectOf(tester, other)), isFalse);
      }

      Future<void> choosePlot(WidgetTester tester) async {
        containerOf(
          tester,
        ).read(plotSelectionProvider.notifier).select(const Plot(4, 7));
        await tester.pump();
        expect(find.text('Parcela lista'), findsOneWidget);
      }

      Future<void> pumpWithHabit(WidgetTester tester) => pumpCityApp(
        tester,
        showDevTools: true,
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
          initialHabitProvider.overrideWithValue(savedHabit),
        ],
      );

      testWidgets('the welcome card', (tester) async {
        await pumpCityApp(tester, showDevTools: true);

        expect(find.text(_welcome), findsOneWidget);
        expectNoOverlap(tester, find.byType(PlotCard));
        expect(tester.takeException(), isNull);
      });

      testWidgets('the card with a plot chosen', (tester) async {
        await pumpCityApp(tester, showDevTools: true);
        await choosePlot(tester);

        expectNoOverlap(tester, find.byType(PlotCard));
        expect(tester.takeException(), isNull);
      });

      testWidgets('the open habit form', (tester) async {
        await pumpCityApp(tester, showDevTools: true);
        await choosePlot(tester);
        await tester.tap(_buttonOf('Construir acá'));
        await tester.pump();

        expect(find.text('Nuevo hábito'), findsOneWidget);
        expectNoOverlap(tester, find.byType(HabitFormSheet));
        expect(tester.takeException(), isNull);
      });

      testWidgets('the folded drawer', (tester) async {
        await pumpWithHabit(tester);

        expect(containerOf(tester).read(habitDrawerProvider), isFalse);
        expectNoOverlap(tester, drawer);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the unfolded drawer', (tester) async {
        await pumpWithHabit(tester);
        containerOf(tester).read(habitDrawerProvider.notifier).expand();
        await tester.pump();
        await tester.pump(HabitDrawer.motionDuration);
        final rect = rectOf(tester, drawer);
        await tester.pump();
        expect(tester.getRect(drawer), rect);

        expect(containerOf(tester).read(habitDrawerProvider), isTrue);
        expectNoOverlap(tester, drawer);
        expect(tester.takeException(), isNull);
      });
    });
  });

  group('AppRoot restart', () {
    const plot = Plot(12, 3);
    final habit = Habit.restore(
      name: 'Leer',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: plot,
      seed: 1,
      completedDates: {CalendarDate(2026, 12, 13), CalendarDate(2026, 12, 14)},
    );

    testWidgets('3.1 / 3.2 / 3.7: restarting with a habit rebuilds the app '
        'as on the first launch', (tester) async {
      final repo = FakeHabitRepository()..saved = habit;
      final old = await pumpAppRoot(tester, repo: repo, initialHabit: habit);

      // Before: the habit is on screen and its plot has no trees.
      expect(find.byType(BuildingBadge), findsOneWidget);
      expect(find.byType(HabitDrawer), findsOneWidget);
      expect(find.text(_welcome), findsNothing);
      expect(_decorOf(old).where((c) => touchesPlot(c.decor, plot)), isEmpty);

      final game = await restartFromMenu(tester);

      // 3.1: no confirmation and the menu is closed.
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Avanzar un día'), findsNothing);
      expect(find.text('Reiniciar'), findsNothing);

      // 3.1: a new game, as on the first launch.
      expect(game, isNot(same(old)));
      expect(_decorOf(game), hasLength(45));
      expect(
        _decorOf(game).where((c) => touchesPlot(c.decor, plot)),
        isNotEmpty,
      );
      expect(game.world.children.whereType<BuildingComponent>(), isEmpty);
      expect(_ghostOf(game).isVisible, isFalse);
      expect(game.camera.viewfinder.position, isVectorCloseTo(0, 256));
      expect(game.camera.viewfinder.zoom, MapConfig.initialZoom);

      // 3.1: the welcome card, no badge, no drawer and no toast.
      expect(find.text(_welcome), findsOneWidget);
      expect(find.byType(BuildingBadge), findsNothing);
      expect(find.byType(HabitDrawer), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ToastHost),
          matching: find.byType(DsToast),
        ),
        findsNothing,
      );
      expect(containerOf(tester).read(toastProvider), isNull);
      expect(containerOf(tester).read(habitStoreProvider), isNull);

      // 3.2: the saved habit is gone.
      expect(repo.saved, isNull);
      expect(repo.clearCount, 1);

      // 3.7: the dev tools button is still there.
      expect(find.byType(DevToolsButton), findsOneWidget);
      expect(find.byIcon(LucideIcons.wrench), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('3.4: restarting with a plot chosen clears the choice', (
      tester,
    ) async {
      final old = await pumpAppRoot(tester, repo: FakeHabitRepository());
      await tester.tapAt(const Offset(129.6, 352));
      await tester.pump();
      expect(find.text('Parcela lista'), findsOneWidget);
      expect(
        containerOf(tester).read(plotSelectionProvider),
        const ChoosingPlot(Plot(4, 7)),
      );

      final game = await restartFromMenu(tester);

      expect(game, isNot(same(old)));
      expect(find.text(_welcome), findsOneWidget);
      expect(find.text('Parcela lista'), findsNothing);
      expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
      expect(_ghostOf(game).isVisible, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.4: restarting with the form open closes it', (tester) async {
      final old = await pumpAppRoot(tester, repo: FakeHabitRepository());
      await tester.tapAt(const Offset(129.6, 352));
      await tester.pump();
      await tester.tap(_buttonOf('Construir acá'));
      await tester.pump();
      expect(find.byType(HabitFormSheet), findsOneWidget);

      // The wrench sits under the form's veil, which ignores pointers.
      final game = await restartFromMenu(tester);

      expect(game, isNot(same(old)));
      expect(find.byType(HabitFormSheet), findsNothing);
      expect(find.text(_welcome), findsOneWidget);
      expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.5: restarting with no habit works and shows no toast', (
      tester,
    ) async {
      final repo = FakeHabitRepository();
      expect(repo.saved, isNull);
      final old = await pumpAppRoot(tester, repo: repo);

      final game = await restartFromMenu(tester);

      expect(game, isNot(same(old)));
      expect(find.text(_welcome), findsOneWidget);
      expect(repo.clearCount, 1);
      expect(containerOf(tester).read(toastProvider), isNull);
      expect(
        find.descendant(
          of: find.byType(ToastHost),
          matching: find.byType(DsToast),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.3: after a restart a new habit can be created', (
      tester,
    ) async {
      final repo = FakeHabitRepository()..saved = habit;
      await pumpAppRoot(tester, repo: repo, initialHabit: habit);

      final game = await restartFromMenu(tester);
      await createWithTaps(tester);

      final saved = repo.saved;
      expect(saved, isNotNull);
      expect(saved!.name, 'Leer');
      expect(saved.plot, const Plot(4, 7));
      expect(saved.completedDates, isEmpty);
      expect(repo.saveCount, 1);
      expect(
        containerOf(tester).read(habitDetailProvider)!.stage,
        BuildingStage.plotMarked,
      );

      // A new building shows no stage until its start sequence has run.
      final travel = truckRouteFor(const Plot(4, 7)).travelTime;
      final start = sequenceLength(
        StageTransition.start,
        SequenceStyle.full,
        travel: travel,
      );
      final end = start.inMicroseconds / Duration.microsecondsPerSecond;
      game.update(0);
      for (var t = 0.0; t < end; t += 0.01) {
        game.update(0.01);
      }

      final building = game.world.children
          .whereType<BuildingComponent>()
          .single;
      expect(building.plot, const Plot(4, 7));
      expect(building.stage, BuildingStage.plotMarked);
      expect(find.byType(BuildingBadge), findsOneWidget);
      expect(
        tester.widget<BuildingBadge>(find.byType(BuildingBadge)).name,
        'Leer',
      );
      expect(find.byType(HabitDrawer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.6: a failed delete keeps the habit and shows a toast', (
      tester,
    ) async {
      final repo = FakeHabitRepository()
        ..saved = habit
        ..failNextClear = true;
      final old = await pumpAppRoot(tester, repo: repo, initialHabit: habit);

      final game = await restartFromMenu(tester);

      expect(game, same(old));
      expect(find.byType(BuildingBadge), findsOneWidget);
      expect(find.byType(HabitDrawer), findsOneWidget);
      expect(find.text(_welcome), findsNothing);
      expect(containerOf(tester).read(habitStoreProvider), isNotNull);
      expect(repo.saved, same(habit));
      expect(repo.clearCount, 1);
      final toast = find.descendant(
        of: find.byType(ToastHost),
        matching: find.byType(DsToast),
      );
      expect(
        find.descendant(
          of: toast,
          matching: find.text('No pudimos guardar los cambios.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: toast,
          matching: find.text('Probá de nuevo en un rato.'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Lets the toast timer run out.
      await tester.pump(ToastNotifier.visibleFor);
    });
  });

  group('advance a day', () {
    const plot = Plot(4, 7);
    final badgePill = find.descendant(
      of: find.byType(BuildingBadge),
      matching: find.byKey(DsCheckboxChip.pillKey),
    );
    final card = find.byType(HabitCard);
    final cardCheckbox = find.descendant(
      of: card,
      matching: find.byType(DsCheckbox),
    );
    final cardChip = find.descendant(of: card, matching: find.byType(DsBadge));
    final hostToast = find.descendant(
      of: find.byType(ToastHost),
      matching: find.byType(DsToast),
    );
    late FakeHabitRepository repo;

    Habit habitWith(Set<CalendarDate> done) => Habit.restore(
      name: 'Leer',
      purpose: '',
      reminder: ReminderTime(21, 0),
      // As in 'habit drawer': with the drawer expanded the badge is not at
      // the map edge.
      plot: plot,
      seed: 1,
      completedDates: done,
    );

    /// Mounts the app on 2026-12-14 10:00 with [habit], the dev tools on and
    /// "reduce motion" turned on by the system (not by overriding the
    /// provider: ReduceMotionSync would publish the system value over it).
    Future<CityGame> pumpWith(WidgetTester tester, {Habit? habit}) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final game = await pumpCityApp(
        tester,
        showDevTools: true,
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 14, 10)),
          habitRepositoryProvider.overrideWithValue(repo),
          initialHabitProvider.overrideWithValue(habit),
        ],
      );
      expect(containerOf(tester).read(reduceMotionProvider), isTrue);
      return game;
    }

    BuildingComponent buildingOf(CityGame game) =>
        game.world.children.whereType<BuildingComponent>().single;

    Iterable<ConstructionSequence> sequencesOf(CityGame game) =>
        game.world.children.whereType<ConstructionSequence>();

    /// Runs the scene until no construction sequence is left, failing after
    /// 10 simulated seconds instead of looping forever.
    void settleScene(CityGame game) {
      game.update(0);
      var elapsed = 0.0;
      while (sequencesOf(game).isNotEmpty) {
        if (elapsed >= 10) fail('a construction sequence ran past 10 s');
        game.update(0.01);
        elapsed += 0.01;
      }
    }

    /// Chooses "Avanzar un día" in the dev tools menu. No pumpAndSettle: the
    /// Flame scene asks for frames forever. The last update(0) mounts what
    /// world.add left pending, so a new sequence would be in world.children.
    Future<void> advanceDayFromMenu(WidgetTester tester, CityGame game) async {
      await tester.tap(find.byIcon(LucideIcons.wrench));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Avanzar un día'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      game.update(0);
      await tester.pump();
    }

    /// Expands the drawer through the provider and waits out its motion.
    Future<void> expandDrawer(WidgetTester tester) async {
      containerOf(tester).read(habitDrawerProvider.notifier).expand();
      await tester.pump();
      await tester.pump(HabitDrawer.motionDuration);
    }

    BuildingBadge badgeOf(WidgetTester tester) =>
        tester.widget<BuildingBadge>(find.byType(BuildingBadge));

    DsCheckbox cardBoxOf(WidgetTester tester) =>
        tester.widget<DsCheckbox>(cardCheckbox);

    Habit storeOf(WidgetTester tester) =>
        containerOf(tester).read(habitStoreProvider)!;

    HabitDetail detailOf(WidgetTester tester) =>
        containerOf(tester).read(habitDetailProvider)!;

    setUp(() => repo = FakeHabitRepository());

    testWidgets('2.1: advancing frees both checkboxes', (tester) async {
      final game = await pumpWith(
        tester,
        habit: habitWith({
          CalendarDate(2026, 12, 13),
          CalendarDate(2026, 12, 14),
        }),
      );
      await expandDrawer(tester);

      expect(badgeOf(tester).checked, isTrue);
      expect(cardBoxOf(tester).value, isTrue);
      expect(
        find.descendant(
          of: card,
          matching: find.text('Día 2 de 7 · cumplido hoy'),
        ),
        findsOneWidget,
      );

      await advanceDayFromMenu(tester, game);

      expect(badgeOf(tester).checked, isFalse);
      expect(badgeOf(tester).onToggle, isNotNull);
      expect(cardBoxOf(tester).value, isFalse);
      expect(cardBoxOf(tester).onChanged, isNotNull);
      expect(
        find.descendant(
          of: card,
          matching: find.text('Día 2 de 7 · pendiente hoy'),
        ),
        findsOneWidget,
      );
      expect(find.text('Día 2 de 7 · cumplido hoy'), findsNothing);
      expect(storeOf(tester).completedDates, {
        CalendarDate(2026, 12, 12),
        CalendarDate(2026, 12, 13),
      });
      expect(containerOf(tester).read(toastProvider), isNull);
      expect(hostToast, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.2: advancing plays no animation', (tester) async {
      final game = await pumpWith(
        tester,
        habit: habitWith({
          CalendarDate(2026, 12, 13),
          CalendarDate(2026, 12, 14),
        }),
      );
      await expandDrawer(tester);
      final building = buildingOf(game);

      expect(sequencesOf(game), isEmpty);
      expect(building.stage, BuildingStage.foundations);

      await advanceDayFromMenu(tester, game);
      await tester.pump(const Duration(milliseconds: 100));
      game.update(0);
      await tester.pump(const Duration(milliseconds: 100));
      game.update(0);

      expect(sequencesOf(game), isEmpty);
      expect(buildingOf(game), same(building));
      expect(building.stage, BuildingStage.foundations);
      expect(detailOf(tester).stage, BuildingStage.foundations);
      expect(storeOf(tester).completedCount, 2);
      expect(
        find.descendant(of: cardChip, matching: find.text('Cimientos')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.6: a finished habit stays locked after advancing', (
      tester,
    ) async {
      final game = await pumpWith(
        tester,
        habit: habitWith({
          for (var day = 7; day <= 13; day++) CalendarDate(2026, 12, day),
        }),
      );
      await expandDrawer(tester);

      void expectLocked() {
        expect(badgeOf(tester).checked, isTrue);
        expect(badgeOf(tester).onToggle, isNull);
        expect(cardBoxOf(tester).value, isTrue);
        expect(cardBoxOf(tester).onChanged, isNull);
      }

      expectLocked();

      await advanceDayFromMenu(tester, game);

      expectLocked();
      expect(storeOf(tester).completedDates, {
        for (var day = 6; day <= 12; day++) CalendarDate(2026, 12, day),
      });
      expect(storeOf(tester).isCompleted, isTrue);
      expect(buildingOf(game).stage, BuildingStage.inaugurated);
      expect(detailOf(tester).stage, BuildingStage.inaugurated);
      expect(sequencesOf(game), isEmpty);
      expect(
        find.descendant(of: cardChip, matching: find.text('Inaugurado')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.10: checking and advancing seven times goes from 0 to 7', (
      tester,
    ) async {
      final game = await pumpWith(tester);
      await createWithTaps(tester);
      // A new building shows no stage until its start sequence has run.
      settleScene(game);
      expect(buildingOf(game).stage, BuildingStage.plotMarked);

      final shown = <BuildingStage?>[];
      for (var i = 1; i <= 7; i++) {
        await tester.tap(badgePill);
        await tester.pump();
        expect(detailOf(tester).stage, BuildingStage.values[i]);

        settleScene(game);
        expect(buildingOf(game).stage, BuildingStage.values[i]);
        shown.add(buildingOf(game).stage);

        await advanceDayFromMenu(tester, game);
        expect(sequencesOf(game), isEmpty);
        expect(buildingOf(game).stage, BuildingStage.values[i]);
        if (i < 7) {
          expect(badgeOf(tester).checked, isFalse);
          expect(badgeOf(tester).onToggle, isNotNull);
        }
      }

      expect(shown, BuildingStage.values.sublist(1));
      expect(storeOf(tester).isCompleted, isTrue);
      expect(badgeOf(tester).checked, isTrue);
      expect(badgeOf(tester).onToggle, isNull);
      expect(repo.saveCount, 15);
      expect(tester.takeException(), isNull);
    });
  });
}
