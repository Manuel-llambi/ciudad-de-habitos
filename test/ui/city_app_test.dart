import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/city_app.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../game/city_game_harness.dart';
import 'test_text_theme.dart';

const _welcome = 'Elegí una parcela para construir tu hábito';

/// Mounts [CityApp] on a 400 x 800 logical screen with a local test font
/// (no network) and waits for the game to load.
Future<CityGame> pumpCityApp(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    const ProviderScope(child: CityApp(textTheme: testTextTheme)),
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

GhostPlotComponent _ghostOf(CityGame game) =>
    game.world.children.whereType<GhostPlotComponent>().single;

Finder _cardContent() => find.descendant(
  of: find.byType(PlotCard),
  matching: find.byWidgetPredicate(
    (w) => w is Text || w is Icon || w is ButtonStyleButton,
  ),
);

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
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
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
    expect(theme.colorScheme.primary, AppColors.orange);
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
    final ghost = _ghostOf(game);
    expect(ghost.isVisible, isTrue);
    expect(ghost.isValid, isTrue);
    expect(ghost.plot, const Plot(4, 7));

    // 5.3: later taps on the scene change nothing.
    await tester.tapAt(const Offset(200, 400));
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
}
