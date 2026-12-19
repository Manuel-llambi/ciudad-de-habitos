import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import '../terrain/scene_colors.dart';
import 'stages/stage_shapes.dart';

/// Whether [stage] shows the crane: from the steel structure until the
/// upper floors are done.
bool stageHasCrane(BuildingStage? stage) => switch (stage) {
  BuildingStage.structure ||
  BuildingStage.lowerFloors ||
  BuildingStage.upperFloors => true,
  _ => false,
};

/// The tower stands on `tile(1.6, 0.1)` = (48, -4.8): behind and right of
/// the footprint, inside the plot.
const _towerX = 48.0;
const _towerFootY = -4.8;
const _towerHalfWidth = 3.0;
const _towerTop = -120.0;
const _capHeight = 2.0;

/// Where the jib turns, near the top of the tower (plot diamond
/// coordinates).
const craneJibPivot = Offset(_towerX, -116);

const _jibLength = 80.0;
const _counterJibLength = 13.0;
const _jibHalfThickness = 1.5;

/// Contains the whole crane with its jib at 0 and at 12 degrees, so the
/// dust cloud can cover it at its peak.
const craneExtent = Rect.fromLTRB(-34, -135.5, 62.5, -3);

/// The tower standing on the ground: light left face, shadow right face
/// and a cap in the middle tone.
void paintCraneTower(Canvas canvas) {
  const x = _towerX, w = _towerHalfWidth;
  canvas
    ..drawRect(
      const Rect.fromLTRB(x - w, _towerTop + _capHeight, x, _towerFootY),
      fill(SceneColors.craneLight),
    )
    ..drawRect(
      const Rect.fromLTRB(x, _towerTop + _capHeight, x + w, _towerFootY),
      fill(SceneColors.craneShadow),
    )
    ..drawRect(
      const Rect.fromLTRB(x - w - 0.5, _towerTop, x + w + 0.5, _towerTop + 2),
      fill(SceneColors.crane),
    );
}

/// Jib to the left, counter-jib and counterweight to the right, with the
/// origin at the pivot.
void paintCraneJib(Canvas canvas) {
  const t = _jibHalfThickness;
  canvas
    ..drawRect(
      const Rect.fromLTRB(-_jibLength, -t, 0, 0),
      fill(SceneColors.craneLight),
    )
    ..drawRect(
      const Rect.fromLTRB(-_jibLength, 0, 0, t),
      fill(SceneColors.craneShadow),
    )
    ..drawRect(
      const Rect.fromLTRB(0, -t, _counterJibLength, t),
      fill(SceneColors.crane),
    )
    ..drawRect(
      const Rect.fromLTRB(6, t, 9.5, 6),
      fill(SceneColors.counterweightLight),
    )
    ..drawRect(
      const Rect.fromLTRB(9.5, t, _counterJibLength, 6),
      fill(SceneColors.counterweightShadow),
    );
}

/// The construction crane of states 3 to 5. The tower is fixed; the jib
/// turns around [craneJibPivot].
class CraneComponent extends PositionComponent {
  CraneComponent() {
    add(_jib);
  }

  final _jib = _JibComponent();

  @visibleForTesting
  PositionComponent get jib => _jib;

  /// Turns the jib [degrees] clockwise: the left tip goes up.
  void setBoomAngle(double degrees) => _jib.angle = degrees * math.pi / 180;

  @override
  void render(Canvas canvas) => paintCraneTower(canvas);
}

class _JibComponent extends PositionComponent {
  _JibComponent()
    : super(position: Vector2(craneJibPivot.dx, craneJibPivot.dy));

  @override
  void render(Canvas canvas) => paintCraneJib(canvas);
}
