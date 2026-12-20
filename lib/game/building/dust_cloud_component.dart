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
import 'crane_component.dart';
import 'sequence_timeline.dart';
import 'stages/paint_stage.dart';
import 'stages/stage_shapes.dart';
import 'truck_component.dart';

/// Pixels above the plot diamond center the dust hides between [from] and
/// [to]: the taller of both stages. No building ([from] null) counts 0.
double dustCoverHeight(BuildingStage? from, BuildingStage to) =>
    math.max(from == null ? 0 : stageTopHeight(from), stageTopHeight(to));

/// Whether the dust also hides the crane: when it stands in [from] or [to].
bool dustCoversCrane(BuildingStage? from, BuildingStage to) =>
    stageHasCrane(from) || stageHasCrane(to);

/// One circle of the dust cloud, in plot diamond coordinates.
@immutable
class DustCircle {
  const DustCircle(this.center, this.radius, this.color);

  final Offset center;
  final double radius;

  /// Opaque dust tone; the component adds the opacity of the frame.
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is DustCircle &&
      other.center == center &&
      other.radius == radius &&
      other.color == color;

  @override
  int get hashCode => Object.hash(center, radius, color);

  @override
  String toString() => 'DustCircle($center, $radius, $color)';
}

/// The circles of the cloud at [spread] (0 to 1) of [phase], from back to
/// front. The peak hides the plot, [coverHeight] px above its center and,
/// with [coverCrane], the whole crane.
List<DustCircle> dustCircles(
  DustPhase phase,
  double spread, {
  required double coverHeight,
  required bool coverCrane,
}) => switch (phase) {
  DustPhase.none => const [],
  DustPhase.rising => _circlesAt(_wheelPuffs(), phase, spread),
  DustPhase.peak || DustPhase.fading => _circlesAt(
    _cloudPuffs(coverHeight, coverCrane),
    phase,
    spread,
  ),
};

/// What the seed decides about a circle, the same in every frame.
typedef _Puff = ({Offset center, double size, double rise, Color color});

const _cloudSeed = 19;
const _wheelSeed = 7;

const _tones = [
  SceneColors.dustLight,
  SceneColors.dustLightAlt,
  SceneColors.dustShadow,
  SceneColors.dustShadowAlt,
];

// Smallest diameter of each phase. The seeded size and the spread add up to
// half of the 8 px range each.
const _risingDiameter = 11.0;
const _peakDiameter = 60.0;
const _fadingDiameter = 70.0;
const _halfRange = 4.0;

// Grid of the cloud. The farthest a point gets from its nearest center is
// hypot(16 + 3, 20 + 2) = 29.1 px, under the smallest peak radius (30).
const _columns = [-48.0, -16.0, 16.0, 48.0];
const _maxRowGap = 40.0;
const _jitterX = 3.0;
const _jitterY = 2.0;

/// Center of the lowest full row; the front corner of the plot, below it,
/// has its own two circles at [_frontRowY].
const _groundRowY = -4.0;
const _frontRowY = 16.0;

/// How far under the top of the covered zone the highest row is centered.
const _topInset = 16.0;

/// The circles that stay the same from the peak to the end of the fade:
/// rows of four from the top down to the ground, then the front corner.
List<_Puff> _cloudPuffs(double coverHeight, bool coverCrane) {
  final top = coverCrane
      ? math.max(coverHeight, -craneExtent.top)
      : coverHeight;
  final topRowY = math.min(_groundRowY, _topInset - top);
  final gaps = ((_groundRowY - topRowY) / _maxRowGap).ceil();
  final random = SeededRandom(_cloudSeed);
  return [
    for (var row = gaps; row >= 0; row--)
      ..._rowPuffs(
        random,
        _columns,
        gaps == 0 ? _groundRowY : lerpDouble(_groundRowY, topRowY, row / gaps)!,
      ),
    ..._rowPuffs(random, const [-16, 16], _frontRowY),
  ];
}

/// One row of the cloud. Its tones are a seeded shuffle, so a row of four
/// always shows all of them.
List<_Puff> _rowPuffs(SeededRandom random, List<double> columns, double y) {
  final tones = [..._tones];
  for (var i = tones.length - 1; i > 0; i--) {
    final j = (random.nextDouble() * (i + 1)).floor();
    final tone = tones[i];
    tones[i] = tones[j];
    tones[j] = tone;
  }
  return [
    for (final (i, x) in columns.indexed)
      (
        center: Offset(
          x + _between(random, -_jitterX, _jitterX),
          y + _between(random, -_jitterY, _jitterY),
        ),
        size: random.nextDouble(),
        rise: _between(random, 7.5, 10.5),
        color: tones[i],
      ),
  ];
}

/// Five small circles along the visible side of the parked truck, where its
/// wheels touch the grass.
List<_Puff> _wheelPuffs() {
  final random = SeededRandom(_wheelSeed);
  return [
    for (var i = 0; i < 5; i++)
      (
        center: tile(
          truckParkedUV.dx + 0.3 + _between(random, -0.1, 0.1),
          truckParkedUV.dy + (i - 2) * 0.25 + _between(random, -0.05, 0.05),
        ),
        size: random.nextDouble(),
        rise: 0,
        color: _tones[i % _tones.length],
      ),
  ];
}

double _between(SeededRandom random, double min, double max) =>
    min + random.nextDouble() * (max - min);

List<DustCircle> _circlesAt(List<_Puff> puffs, DustPhase phase, double spread) {
  final smallest = switch (phase) {
    DustPhase.rising => _risingDiameter,
    DustPhase.fading => _fadingDiameter,
    DustPhase.none || DustPhase.peak => _peakDiameter,
  };
  // Floats up fast at first and slows down as it vanishes.
  final lift = phase == DustPhase.fading ? spread * (2 - spread) : 0.0;
  return [
    for (final puff in puffs)
      DustCircle(
        puff.center.translate(0, -puff.rise * lift),
        (smallest + _halfRange * (puff.size + spread)) / 2,
        puff.color,
      ),
  ];
}

/// The dust cloud that hides the stage change. It only draws the frame it
/// is given: the sequence sets its priority, adds and removes it.
class DustCloudComponent extends PositionComponent {
  DustCloudComponent({
    required this.plot,
    required BuildingStage? from,
    required BuildingStage to,
  }) : coverHeight = dustCoverHeight(from, to),
       coverCrane = dustCoversCrane(from, to) {
    final center = tileToWorld(
      Point(plot.x + MapConfig.plotSize / 2, plot.y + MapConfig.plotSize / 2),
    );
    position.setValues(center.x, center.y);
  }

  final Plot plot;

  @visibleForTesting
  final double coverHeight;

  @visibleForTesting
  final bool coverCrane;

  // The seeded layouts never change: they are built once per cloud, and
  // each frame only moves and scales them.
  late final _wheels = _wheelPuffs();
  late final _cloud = _cloudPuffs(coverHeight, coverCrane);

  /// One paint per tone, shared by its circles.
  final _paints = {for (final tone in _tones) tone: fill(tone)};

  List<DustCircle> _circles = const [];

  /// Shows the cloud at [spread] (0 to 1) of [phase] with [opacity].
  void apply(DustPhase phase, double spread, double opacity) {
    if (phase == DustPhase.none || opacity == 0) {
      _circles = const [];
      return;
    }
    _circles = _circlesAt(
      phase == DustPhase.rising ? _wheels : _cloud,
      phase,
      spread,
    );
    for (final MapEntry(key: tone, value: paint) in _paints.entries) {
      paint.color = tone.withValues(alpha: opacity);
    }
  }

  @override
  void render(Canvas canvas) {
    for (final circle in _circles) {
      canvas.drawCircle(circle.center, circle.radius, _paints[circle.color]!);
    }
  }
}
