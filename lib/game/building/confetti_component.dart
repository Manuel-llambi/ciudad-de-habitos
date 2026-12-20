import 'dart:math' as math;
import 'dart:math' show Point;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../scatter/seeded_random.dart';
import '../terrain/scene_colors.dart';
import 'stages/paint_stage.dart';
import 'stages/stage_shapes.dart';

/// Pieces of the inauguration confetti.
const confettiPieces = 40;

/// Pieces when the system asks to reduce motion.
const reducedConfettiPieces = 12;

/// Seconds the confetti takes to fall.
const confettiDuration = 1.5;

/// What the seed decides about one paper of the confetti, in plot diamond
/// coordinates.
@immutable
class ConfettiPiece {
  const ConfettiPiece({
    required this.start,
    required this.color,
    required this.size,
    required this.drop,
    required this.pickUp,
    required this.drift,
    required this.sway,
    required this.halfSwings,
    required this.angle,
    required this.spin,
  });

  final Offset start;
  final Color color;
  final Size size;

  /// Pixels it falls in [confettiDuration].
  final double drop;

  /// How much it speeds up on the way down: 0 falls at a constant speed and
  /// below 0 it slows down. Between -1 and 1 it never stops or goes up.
  final double pickUp;

  /// Pixels it ends to the side of [start].
  final double drift;

  /// Widest swing to each side of its way down, in px.
  final double sway;

  /// Swings along the fall. A whole number, so it lands without sway.
  final int halfSwings;

  /// Rotation at the start, and how much it turns while falling (radians).
  final double angle;
  final double spin;

  @override
  bool operator ==(Object other) =>
      other is ConfettiPiece &&
      other.start == start &&
      other.color == color &&
      other.size == size &&
      other.drop == drop &&
      other.pickUp == pickUp &&
      other.drift == drift &&
      other.sway == sway &&
      other.halfSwings == halfSwings &&
      other.angle == angle &&
      other.spin == spin;

  @override
  int get hashCode => Object.hash(
    start,
    color,
    size,
    drop,
    pickUp,
    drift,
    sway,
    halfSwings,
    angle,
    spin,
  );

  @override
  String toString() => 'ConfettiPiece($start, $color, $size)';
}

const _seed = 20;

/// Half the plot diamond, the widest the confetti gets.
const _halfWidth = 64.0;
const _halfHeight = 32.0;

/// Height of the band above the building where the pieces start.
const _startBand = 48.0;

/// The first [count] pieces of the confetti, always the same ones.
List<ConfettiPiece> confettiLayout(int count) {
  final random = SeededRandom(_seed);
  return [for (var i = 0; i < count; i++) _piece(random, i)];
}

ConfettiPiece _piece(SeededRandom random, int index) {
  final drift = _between(random, -10, 10);
  final sway = _between(random, -6, 6);
  // Room for the drift and the sway, so it never leaves the plot sides.
  final reach = _halfWidth - drift.abs() - sway.abs();
  final x = _between(random, -reach, reach);
  final y =
      -stageTopHeight(BuildingStage.inaugurated) -
      _startBand +
      random.nextDouble() * _startBand;
  // It lands on the front half of the plot diamond.
  final frontEdge = _halfHeight * (1 - (x + drift).abs() / _halfWidth);
  final landing = random.nextDouble() * frontEdge;
  return ConfettiPiece(
    start: Offset(x, y),
    color:
        SceneColors.confettiColors[index % SceneColors.confettiColors.length],
    size: Size(_between(random, 4.5, 6.5), _between(random, 2.5, 4)),
    drop: landing - y,
    pickUp: _between(random, -0.6, 0.8),
    drift: drift,
    sway: sway,
    halfSwings: 2 + (random.nextDouble() * 3).floor(),
    angle: _between(random, 0, math.pi),
    spin: _between(random, -1.5 * math.pi, 1.5 * math.pi),
  );
}

double _between(SeededRandom random, double min, double max) =>
    min + random.nextDouble() * (max - min);

/// Share of the fall done [t] seconds after it started, from 0 to 1.
double _progress(double t) => (t / confettiDuration).clamp(0.0, 1.0);

/// Center of [piece] [t] seconds after the confetti started.
Offset confettiPieceAt(ConfettiPiece piece, double t) {
  final p = _progress(t);
  final fall = p * (1 - piece.pickUp + piece.pickUp * p);
  final swing = piece.sway * math.sin(piece.halfSwings * math.pi * p);
  return piece.start.translate(piece.drift * p + swing, piece.drop * fall);
}

/// The confetti that falls over the finished building and removes itself
/// when it lands. The sequence adds it, sets its priority and may remove it
/// earlier.
class ConfettiComponent extends PositionComponent {
  ConfettiComponent({required this.plot, required this.pieces}) {
    final center = tileToWorld(
      Point(plot.x + MapConfig.plotSize / 2, plot.y + MapConfig.plotSize / 2),
    );
    position.setValues(center.x, center.y);
  }

  final Plot plot;
  final int pieces;

  late final _layout = confettiLayout(pieces);

  /// One paint per color, in the order the pieces take them.
  final _paints = [for (final color in SceneColors.confettiColors) fill(color)];

  /// Reused by every piece of every frame.
  final _path = Path();

  double _elapsed = 0;

  @override
  void update(double dt) {
    _elapsed += dt;
    if (_elapsed >= confettiDuration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final progress = _progress(_elapsed);
    for (var i = 0; i < _layout.length; i++) {
      final piece = _layout[i];
      _tracePiece(
        confettiPieceAt(piece, _elapsed),
        piece.size,
        piece.angle + piece.spin * progress,
      );
      canvas.drawPath(_path, _paints[i % _paints.length]);
    }
  }

  /// Leaves in [_path] the rectangle of [size] around [center], turned
  /// [angle] radians.
  void _tracePiece(Offset center, Size size, double angle) {
    final cos = math.cos(angle), sin = math.sin(angle);
    // Half of each side, already turned.
    final ax = cos * size.width / 2, ay = sin * size.width / 2;
    final bx = -sin * size.height / 2, by = cos * size.height / 2;
    _path
      ..reset()
      ..moveTo(center.dx - ax - bx, center.dy - ay - by)
      ..lineTo(center.dx + ax - bx, center.dy + ay - by)
      ..lineTo(center.dx + ax + bx, center.dy + ay + by)
      ..lineTo(center.dx - ax + bx, center.dy - ay + by)
      ..close();
  }
}
