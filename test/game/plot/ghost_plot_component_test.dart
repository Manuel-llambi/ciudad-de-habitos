import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/plot/ghost_plot_component.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/ground_layer.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../city_game_harness.dart';

GhostPlotComponent ghostOf(CityGame game) =>
    game.world.children.whereType<GhostPlotComponent>().single;

/// True if the ghost outline contains the world point of [tile].
bool outlineContainsTile(GhostPlotComponent ghost, Point<double> tile) {
  final p = tileToWorld(tile);
  return ghost.outline.contains(Offset(p.x, p.y));
}

/// Records every canvas call, in order, with its positional arguments.
class RecordingCanvas implements Canvas {
  final calls = <Invocation>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    return null;
  }
}

Paint paintOf(Invocation call) =>
    call.positionalArguments.whereType<Paint>().single;

/// The recorded calls that take a [Paint], in order.
List<Invocation> drawCalls(RecordingCanvas canvas) => canvas.calls
    .where((c) => c.positionalArguments.any((a) => a is Paint))
    .toList();

/// Checks fill, border, circle and icon of a ghost drawn with [color]
/// around [center]; returns the icon lines as (start, end) pairs.
List<(Offset, Offset)> expectGhostDrawing(
  RecordingCanvas canvas,
  Color color,
  Color otherColor,
  Offset center,
) {
  final calls = drawCalls(canvas);
  expect(calls.length, greaterThanOrEqualTo(5));

  final fill = calls[0];
  expect(fill.memberName, #drawPath);
  expect(paintOf(fill).style, PaintingStyle.fill);
  expect(paintOf(fill).color.withValues(alpha: 1).toARGB32(), color.toARGB32());
  expect(paintOf(fill).color.a, closeTo(0.35, 0.01));

  final border = calls[1];
  expect(border.memberName, #drawPath);
  expect(paintOf(border).style, PaintingStyle.stroke);
  expect(paintOf(border).color.toARGB32(), color.toARGB32());
  expect(paintOf(border).strokeWidth, 2);

  final circle = calls[2];
  expect(circle.memberName, #drawCircle);
  final circleCenter = circle.positionalArguments[0] as Offset;
  expect(circleCenter.dx, closeTo(center.dx, 0.01));
  expect(circleCenter.dy, closeTo(center.dy, 0.01));
  expect(circle.positionalArguments[1], 12);
  expect(paintOf(circle).style, PaintingStyle.fill);
  expect(paintOf(circle).color.toARGB32(), color.toARGB32());

  final icon = calls.skip(3).toList();
  expect(icon, hasLength(2));
  for (final line in icon) {
    expect(line.memberName, #drawLine);
    final paint = paintOf(line);
    expect(paint.style, PaintingStyle.stroke);
    expect(paint.color.toARGB32(), SceneColors.cream.toARGB32());
    expect(paint.strokeWidth, 3);
    expect(paint.strokeCap, StrokeCap.round);
  }

  for (final call in calls) {
    expect(
      paintOf(call).color.withValues(alpha: 1).toARGB32(),
      isNot(otherColor.toARGB32()),
    );
  }

  final lines = [
    for (final line in icon)
      (
        line.positionalArguments[0] as Offset,
        line.positionalArguments[1] as Offset,
      ),
  ];
  for (final (a, b) in lines) {
    expect((a - center).distance, lessThan(12));
    expect((b - center).distance, lessThan(12));
  }
  return lines;
}

/// The two icon lines share an end point: the vertex of the check.
void expectCheck(List<(Offset, Offset)> lines) {
  final [(a1, b1), (a2, b2)] = lines;
  final ends = [a1, b1];
  expect(ends.contains(a2) || ends.contains(b2), isTrue, reason: '$lines');
}

/// The two icon lines cross at [center] and share no end point.
void expectCross(List<(Offset, Offset)> lines, Offset center) {
  final [(a1, b1), (a2, b2)] = lines;
  for (final (a, b) in lines) {
    final mid = (a + b) / 2;
    expect(mid.dx, closeTo(center.dx, 0.01));
    expect(mid.dy, closeTo(center.dy, 0.01));
  }
  expect([a1, b1].contains(a2) || [a1, b1].contains(b2), isFalse);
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

  group('render', () {
    const validCenter = Offset(-96, 208);
    const backgroundCenter = Offset(-736, 272);

    test('scene tokens for the ghost', () {
      expect(SceneColors.plotValid, const Color(0xFF2A7F47));
      expect(SceneColors.plotInvalid, const Color(0xFFD6452F));
    });

    testWidgets('draws nothing with no plot', (tester) async {
      final game = await pumpCityGame(tester);

      final canvas = RecordingCanvas();
      ghostOf(game).render(canvas);

      expect(canvas.calls, isEmpty);
    });

    testWidgets('draws a valid plot in green with a check', (tester) async {
      final game = await pumpCityGame(tester);

      notifier(tester).select(valid);
      await tester.pump();

      final canvas = RecordingCanvas();
      ghostOf(game).render(canvas);

      final lines = expectGhostDrawing(
        canvas,
        SceneColors.plotValid,
        SceneColors.plotInvalid,
        validCenter,
      );
      expectCheck(lines);
    });

    testWidgets('draws an invalid plot in coral with a cross', (tester) async {
      final game = await pumpCityGame(tester);

      notifier(tester).select(background);
      await tester.pump();

      final canvas = RecordingCanvas();
      ghostOf(game).render(canvas);

      final lines = expectGhostDrawing(
        canvas,
        SceneColors.plotInvalid,
        SceneColors.plotValid,
        backgroundCenter,
      );
      expectCross(lines, backgroundCenter);
    });

    testWidgets('draws a confirmed plot in green with a check', (tester) async {
      final game = await pumpCityGame(tester);

      notifier(tester)
        ..select(valid)
        ..confirm();
      await tester.pump();

      final canvas = RecordingCanvas();
      ghostOf(game).render(canvas);

      final lines = expectGhostDrawing(
        canvas,
        SceneColors.plotValid,
        SceneColors.plotInvalid,
        validCenter,
      );
      expectCheck(lines);
    });

    testWidgets('renders on a real canvas without throwing', (tester) async {
      final game = await pumpCityGame(tester);
      final ghost = ghostOf(game);

      for (final plot in [valid, background]) {
        notifier(tester).select(plot);
        await tester.pump();
        final recorder = PictureRecorder();
        ghost.render(Canvas(recorder));
        recorder.endRecording().dispose();
      }
    });
  });
}
