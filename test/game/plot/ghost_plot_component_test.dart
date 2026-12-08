import 'dart:math';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/ground_layer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../city_game_harness.dart';

GhostPlotComponent ghostOf(CityGame game) =>
    game.world.children.whereType<GhostPlotComponent>().single;

/// True if the ghost outline contains the world point of [tile].
bool outlineContainsTile(GhostPlotComponent ghost, Point<double> tile) {
  final p = tileToWorld(tile);
  return ghost.outline.contains(Offset(p.x, p.y));
}

void main() {
  const valid = Plot(4, 7);
  const background = Plot(-4, 19);

  PlotSelection notifier(WidgetTester tester) =>
      containerOf(tester).read(plotSelectionProvider.notifier);

  testWidgets('is mounted once and hidden with no plot', (tester) async {
    final game = await pumpCityGame(tester);

    final ghosts = game.world.children.whereType<GhostPlotComponent>();
    expect(ghosts, hasLength(1));
    expect(ghosts.single.isMounted, isTrue);
    expect(ghosts.single.isVisible, isFalse);
    expect(containerOf(tester).read(plotSelectionProvider), const NoPlot());
  });

  testWidgets('shows a valid plot as a 2x2 diamond', (tester) async {
    final game = await pumpCityGame(tester);

    notifier(tester).select(valid);
    await tester.pump();

    final ghost = ghostOf(game);
    expect(ghost.isVisible, isTrue);
    expect(ghost.plot, valid);
    expect(ghost.isValid, isTrue);
    expect(outlineContainsTile(ghost, const Point(5, 8)), isTrue);
    // Inside the 2x2 but outside a 1-tile diamond, whose corner is (5, 8).
    expect(outlineContainsTile(ghost, const Point(5.5, 8.5)), isTrue);
    expect(outlineContainsTile(ghost, const Point(3.8, 8)), isFalse);
    expect(outlineContainsTile(ghost, const Point(5, 9.2)), isFalse);
  });

  testWidgets('moves with the selection', (tester) async {
    final game = await pumpCityGame(tester);

    notifier(tester).select(valid);
    await tester.pump();
    notifier(tester).select(const Plot(10, 2));
    await tester.pump();

    final ghost = ghostOf(game);
    expect(ghost.plot, const Plot(10, 2));
    expect(outlineContainsTile(ghost, const Point(11, 3)), isTrue);
    expect(outlineContainsTile(ghost, const Point(5, 8)), isFalse);
  });

  testWidgets('shows an invalid plot and turns valid when moved inside', (
    tester,
  ) async {
    final game = await pumpCityGame(tester);

    notifier(tester).select(background);
    await tester.pump();

    final ghost = ghostOf(game);
    expect(ghost.isVisible, isTrue);
    expect(ghost.plot, background);
    expect(ghost.isValid, isFalse);

    notifier(tester).select(valid);
    await tester.pump();

    expect(ghost.isVisible, isTrue);
    expect(ghost.plot, valid);
    expect(ghost.isValid, isTrue);
  });

  group('cancel hides the ghost', () {
    for (final plot in [valid, background]) {
      testWidgets('from $plot', (tester) async {
        final game = await pumpCityGame(tester);

        notifier(tester).select(plot);
        await tester.pump();
        expect(ghostOf(game).isVisible, isTrue);

        notifier(tester).cancel();
        await tester.pump();

        expect(ghostOf(game).isVisible, isFalse);
      });
    }
  });

  testWidgets('stays visible and valid once confirmed', (tester) async {
    final game = await pumpCityGame(tester);

    notifier(tester)
      ..select(valid)
      ..confirm();
    await tester.pump();

    final ghost = ghostOf(game);
    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ConfirmedPlot(valid),
    );
    expect(ghost.isVisible, isTrue);
    expect(ghost.plot, valid);
    expect(ghost.isValid, isTrue);
  });

  testWidgets('is drawn above the ground and every decor', (tester) async {
    final game = await pumpCityGame(tester);

    final ghost = ghostOf(game);
    expect(ghost.priority, ghostPriority);
    final others = [
      ...game.world.children.whereType<DecorComponent>(),
      ...game.world.children.whereType<GroundLayer>(),
    ];
    expect(others, isNotEmpty);
    for (final other in others) {
      expect(ghost.priority, greaterThan(other.priority));
    }
  });

  testWidgets('confirming a plot does not remove the decor on it', (
    tester,
  ) async {
    final game = await pumpCityGame(tester);

    notifier(tester)
      ..select(const Plot(12, 3))
      ..confirm();
    await tester.pump();

    expect(
      containerOf(tester).read(plotSelectionProvider),
      const ConfirmedPlot(Plot(12, 3)),
    );
    expect(game.world.children.whereType<DecorComponent>(), hasLength(45));
  });
}
