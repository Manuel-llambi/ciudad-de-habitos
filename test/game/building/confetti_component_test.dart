import 'dart:io';
import 'dart:math' show Point;
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/confetti_component.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

const counts = [40, 12];

final double buildingTop = stageTopHeight(BuildingStage.inaugurated);

/// Mounts the confetti at time 0. The engine is paused, so only
/// `game.update(dt)` moves its time.
Future<(FlameGame, ConfettiComponent)> mountConfetti(
  WidgetTester tester, {
  int pieces = 40,
}) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  game.pauseEngine();
  final confetti = ConfettiComponent(plot: const Plot(7, 7), pieces: pieces);
  game.world.add(confetti);
  await tester.runAsync(game.ready);
  return (game, confetti);
}

/// One drawing call per piece, centered where the piece is at [t].
void expectPiecesAt(ConfettiComponent confetti, double t) {
  final calls = callsOf(confetti.render);
  final layout = confettiLayout(confetti.pieces);
  expect(calls, hasLength(layout.length));
  for (var i = 0; i < layout.length; i++) {
    final expected = confettiPieceAt(layout[i], t);
    expect(calls[i].method, anyOf(#drawRect, #drawPath));
    final center = calls[i].bounds!.center;
    expect(center.dx, closeTo(expected.dx, 0.5), reason: 'piece $i');
    expect(center.dy, closeTo(expected.dy, 0.5), reason: 'piece $i');
    expect(calls[i].color, argb(layout[i].color), reason: 'piece $i');
  }
}

void main() {
  test('8.3 40 pieces, 12 when reducing motion, for 1.5 s', () {
    expect(confettiPieces, 40);
    expect(reducedConfettiPieces, 12);
    expect(confettiDuration, 1.5);
  });

  group('layout', () {
    test('3.1 takes the five confetti colors in turn', () {
      for (final count in counts) {
        final layout = confettiLayout(count);
        expect(layout, hasLength(count));
        for (final (i, piece) in layout.indexed) {
          expect(piece.color, SceneColors.confettiColors[i % 5]);
        }
        expect(
          layout.map((p) => p.color).toSet(),
          SceneColors.confettiColors.toSet(),
        );
      }
    });

    test('3.1 starts over the plot, above the finished building', () {
      for (final count in counts) {
        for (final ConfettiPiece(:start) in confettiLayout(count)) {
          expect(start.dx, inInclusiveRange(-64, 64));
          expect(start.dy, greaterThanOrEqualTo(-buildingTop - 48));
          expect(start.dy, lessThan(-buildingTop));
        }
      }
    });

    test('the same count gives equal pieces', () {
      for (final count in counts) {
        expect(confettiLayout(count), confettiLayout(count));
        expect(
          Object.hashAll(confettiLayout(count)),
          Object.hashAll(confettiLayout(count)),
        );
      }
    });
  });

  group('fall', () {
    test('3.1 always goes down and stays over the plot', () {
      for (final count in counts) {
        for (final piece in confettiLayout(count)) {
          // Every 1/80 of the fall, which includes the five sample times.
          final path = [
            for (var i = 0; i <= 80; i++) confettiPieceAt(piece, 1.5 * i / 80),
          ];
          expect(path.first, piece.start);
          for (var i = 0; i < path.length; i++) {
            expect(path[i].dx, inInclusiveRange(-64, 64), reason: '$piece');
            if (i > 0) expect(path[i].dy, greaterThan(path[i - 1].dy));
          }
        }
      }
    });

    test('3.1 reaches the ground at 1.5 s, inside the framing', () {
      for (final count in counts) {
        for (final piece in confettiLayout(count)) {
          final end = confettiPieceAt(piece, 1.5);
          expect(
            end.dy - piece.start.dy,
            inInclusiveRange(buildingTop, buildingTop + 82),
          );
          expect(end.dy, lessThanOrEqualTo(34));
        }
      }
    });

    test('the time is clamped to the fall', () {
      for (final piece in confettiLayout(40)) {
        expect(confettiPieceAt(piece, 2), confettiPieceAt(piece, 1.5));
        expect(confettiPieceAt(piece, -1), piece.start);
      }
    });
  });

  group('component', () {
    testWidgets('3.1 draws each piece where it is falling', (tester) async {
      final (game, confetti) = await mountConfetti(tester);
      final center = tileToWorld(const Point(8.0, 8.0));
      expect(confetti.position, Vector2(center.x, center.y));
      expect(confetti.plot, const Plot(7, 7));

      expectPiecesAt(confetti, 0);
      game.update(0.75);
      expectPiecesAt(confetti, 0.75);
      game.update(0.25);
      expectPiecesAt(confetti, 1);
    });

    testWidgets('8.3 draws as many pieces as asked', (tester) async {
      for (final count in counts) {
        final (_, confetti) = await mountConfetti(tester, pieces: count);
        expect(confetti.pieces, count);
        expect(callsOf(confetti.render), hasLength(count));
      }
    });

    testWidgets('3.1 palette: the five colors, opaque, fill only', (
      tester,
    ) async {
      for (final count in counts) {
        final (game, confetti) = await mountConfetti(tester, pieces: count);
        game.update(0.75);
        final calls = callsOf(confetti.render);
        expect(
          calls.map((c) => c.color).toSet(),
          SceneColors.confettiColors.map(argb).toSet(),
        );
        for (final c in calls) {
          expect(c.paint!.style, PaintingStyle.fill);
        }
      }
    });

    testWidgets('3.5 removes itself at 1.5 s', (tester) async {
      final (game, confetti) = await mountConfetti(tester);
      game.update(1.49);
      game.update(0);
      expect(confetti.isMounted, isTrue);
      expect(game.world.children, contains(confetti));

      game.update(0.02);
      game.update(0);
      expect(confetti.isMounted, isFalse);
      expect(game.world.children, isNot(contains(confetti)));

      // The sequence may remove it once more when it cleans up.
      confetti.removeFromParent();
      game.update(0.1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.5 can be removed before it ends', (tester) async {
      final (game, confetti) = await mountConfetti(tester);
      game.update(0.5);
      confetti.removeFromParent();
      for (var i = 0; i < 4; i++) {
        game.update(0.5);
      }
      expect(confetti.isMounted, isFalse);
      expect(game.world.children, isNot(contains(confetti)));
      expect(tester.takeException(), isNull);
    });

    testWidgets('two equal confettis draw the same', (tester) async {
      final (gameA, a) = await mountConfetti(tester);
      final (gameB, b) = await mountConfetti(tester);
      for (final dt in [0.0, 0.3, 0.45, 0.6]) {
        gameA.update(dt);
        gameB.update(dt);
        expectSameCalls(callsOf(a.render), callsOf(b.render));
      }
    });
  });

  group('tokens', () {
    test('confetti tokens have the design system values', () {
      expect(SceneColors.confettiOrange, SceneColors.orange);
      expect(SceneColors.confettiYellow, SceneColors.yellow);
      expect(SceneColors.confettiGreen, SceneColors.plotValid);
      expect(SceneColors.confettiRed, SceneColors.coral);

      expect(SceneColors.confettiColors, const [
        Color(0xFFFF8A2B),
        Color(0xFFFFC83D),
        Color(0xFF2A7F47),
        Color(0xFFD6452F),
        Color(0xFF4F8FB0),
      ]);
      expect(SceneColors.confettiColors, const [
        SceneColors.confettiOrange,
        SceneColors.confettiYellow,
        SceneColors.confettiGreen,
        SceneColors.confettiRed,
        SceneColors.confettiBlue,
      ]);
    });

    test('blue is the only literal of the confetti', () {
      final lines = File('lib/game/terrain/scene_colors.dart')
          .readAsLinesSync();
      expect(lines.where((l) => l.contains('0xFF4F8FB0')), hasLength(1));
      expect(
        lines.where((l) => l.contains('confetti') && l.contains('0x')),
        hasLength(1),
      );
    });
  });
}
