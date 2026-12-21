import 'dart:math' as math;
import 'dart:math' show Point;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../terrain/scene_colors.dart';
import 'stages/stage_shapes.dart';

/// Center of the truck footprint at progress 0: off the plot, up and to
/// the right of its right corner (plot `(u, v)`, 0 to 2 per axis).
const truckStartUV = Offset(2.3, -0.9);

/// Center of the truck footprint at progress 1: parked on the grass beside
/// the front-right side of the plot (`u = 2`).
const truckParkedUV = Offset(2.3, 0.55);

/// Center of the truck footprint at [progress], on the straight line from
/// [truckStartUV] (0) to [truckParkedUV] (1). It leaves backwards on the
/// same line when the sequence lowers [progress].
Offset truckUVAt(double progress) =>
    Offset.lerp(truckStartUV, truckParkedUV, progress)!;

/// A point of the truck at footprint offset `(du, dv)` (tiles, from the
/// footprint center) and [h] px above the ground.
Offset _p(double du, double dv, [double h = 0]) =>
    Offset((du - dv) * 32, (du + dv) * 16 - h);

// The footprint is 0.5 tile in u and 1 tile in v; the cab looks to +v
// (down and to the left), the bed is behind it.
const _halfU = 0.25;
const _rear = -0.5;
const _front = 0.5;
const _cabRear = 0.15;
const _bedFront = 0.1;
const _floor = 3.0;
const _bedBottom = 6.0;
const _top = 18.0;

/// The rear end of the bed, the one farthest from the cab: the bed turns
/// around it (footprint coordinates): `_p(0, -0.5, 6)`.
const truckBedHinge = Offset(16, -14);

/// Wheels, chassis and the cab with its windows, with the origin at the
/// footprint center on the ground.
void paintTruckBody(Canvas canvas) {
  const u = _halfU;
  canvas
    // Chassis under the bed, on the visible side.
    ..drawPath(
      polygon([
        _p(u, _rear, _floor),
        _p(u, _cabRear, _floor),
        _p(u, _cabRear, _bedBottom),
        _p(u, _rear, _bedBottom),
      ]),
      fill(SceneColors.truckWheelShadow),
    )
    // Cab: light front, shadow side and top.
    ..drawPath(
      polygon([
        _p(-u, _front, _floor),
        _p(u, _front, _floor),
        _p(u, _front, _top),
        _p(-u, _front, _top),
      ]),
      fill(SceneColors.truckCab),
    )
    ..drawPath(
      polygon([
        _p(u, _cabRear, _floor),
        _p(u, _front, _floor),
        _p(u, _front, _top),
        _p(u, _cabRear, _top),
      ]),
      fill(SceneColors.truckCabShadow),
    )
    ..drawPath(
      polygon([
        _p(-u, _cabRear, _top),
        _p(u, _cabRear, _top),
        _p(u, _front, _top),
        _p(-u, _front, _top),
      ]),
      fill(SceneColors.truckCab),
    )
    // Windshield and side window.
    ..drawPath(
      polygon([
        _p(-0.18, _front, 11),
        _p(0.18, _front, 11),
        _p(0.18, _front, 16),
        _p(-0.18, _front, 16),
      ]),
      fill(SceneColors.truckGlass),
    )
    ..drawPath(
      polygon([
        _p(u, 0.22, 11),
        _p(u, 0.43, 11),
        _p(u, 0.43, 16),
        _p(u, 0.22, 16),
      ]),
      fill(SceneColors.truckGlassShadow),
    );
  // Wheels with their rims, touching the ground.
  for (final dv in [-0.3, 0.32]) {
    final center = _p(u, dv, 3.5);
    canvas
      ..drawOval(
        Rect.fromCenter(center: center, width: 7, height: 7),
        fill(SceneColors.truckWheel),
      )
      ..drawOval(
        Rect.fromCenter(center: center, width: 3, height: 3),
        fill(SceneColors.truckRim),
      );
  }
}

/// The open steel bed, with the origin at [truckBedHinge]: shadow side,
/// light rim on top and the darker inside.
void paintTruckBed(Canvas canvas) {
  const u = _halfU;
  Offset at(double du, double dv, double h) => _p(du, dv, h) - truckBedHinge;
  canvas
    ..drawPath(
      polygon([
        at(u, _rear, _bedBottom),
        at(u, _bedFront, _bedBottom),
        at(u, _bedFront, _top),
        at(u, _rear, _top),
      ]),
      fill(SceneColors.truckBedShadow),
    )
    ..drawPath(
      polygon([
        at(-u, _rear, _top),
        at(u, _rear, _top),
        at(u, _bedFront, _top),
        at(-u, _bedFront, _top),
      ]),
      fill(SceneColors.truckBedLight),
    )
    ..drawPath(
      polygon([
        at(-0.2, -0.45, _top),
        at(0.2, -0.45, _top),
        at(0.2, 0.05, _top),
        at(-0.2, 0.05, _top),
      ]),
      fill(SceneColors.truckBed),
    );
}

// The back view is the front view turned around: the truck heads to -v
// (up and to the right), so the cab takes the -v end of the same footprint
// and the bed the +v end, toward the camera. Same sizes as the front view.
const _backCabFront = -_cabRear;
const _backBedEnd = -_bedFront;

/// The tailgate end of the back view bed, the one farthest from the cab
/// and nearest to the camera: the bed turns around it (footprint
/// coordinates): `_p(0, 0.5, 6)`. A negative (counterclockwise) angle
/// lifts the cab end, which is to the right of it.
const truckBackBedHinge = Offset(-16, 2);

/// The truck seen from behind (heading to -v): wheels, chassis and the cab
/// at the far end, with the origin at the footprint center on the ground.
/// The visible faces are +u (the side) and +v (the back).
void paintTruckBackBody(Canvas canvas) {
  const u = _halfU;
  canvas
    // Cab: back wall with its rear window, shadow side and top.
    ..drawPath(
      polygon([
        _p(-u, _backCabFront, _floor),
        _p(u, _backCabFront, _floor),
        _p(u, _backCabFront, _top),
        _p(-u, _backCabFront, _top),
      ]),
      fill(SceneColors.truckCab),
    )
    ..drawPath(
      polygon([
        _p(-0.18, _backCabFront, 11),
        _p(0.18, _backCabFront, 11),
        _p(0.18, _backCabFront, 16),
        _p(-0.18, _backCabFront, 16),
      ]),
      fill(SceneColors.truckGlass),
    )
    ..drawPath(
      polygon([
        _p(u, _rear, _floor),
        _p(u, _backCabFront, _floor),
        _p(u, _backCabFront, _top),
        _p(u, _rear, _top),
      ]),
      fill(SceneColors.truckCabShadow),
    )
    ..drawPath(
      polygon([
        _p(-u, _rear, _top),
        _p(u, _rear, _top),
        _p(u, _backCabFront, _top),
        _p(-u, _backCabFront, _top),
      ]),
      fill(SceneColors.truckCab),
    )
    // Side window, near the front of the cab.
    ..drawPath(
      polygon([
        _p(u, -0.43, 11),
        _p(u, -0.22, 11),
        _p(u, -0.22, 16),
        _p(u, -0.43, 16),
      ]),
      fill(SceneColors.truckGlassShadow),
    )
    // Chassis under the bed: the visible side and the rear end.
    ..drawPath(
      polygon([
        _p(u, _backCabFront, _floor),
        _p(u, _front, _floor),
        _p(u, _front, _bedBottom),
        _p(u, _backCabFront, _bedBottom),
      ]),
      fill(SceneColors.truckWheelShadow),
    )
    ..drawPath(
      polygon([
        _p(-u, _front, _floor),
        _p(u, _front, _floor),
        _p(u, _front, _bedBottom),
        _p(-u, _front, _bedBottom),
      ]),
      fill(SceneColors.truckWheelShadow),
    );
  // Wheels with their rims, touching the ground.
  for (final dv in [-0.32, 0.3]) {
    final center = _p(u, dv, 3.5);
    canvas
      ..drawOval(
        Rect.fromCenter(center: center, width: 7, height: 7),
        fill(SceneColors.truckWheel),
      )
      ..drawOval(
        Rect.fromCenter(center: center, width: 3, height: 3),
        fill(SceneColors.truckRim),
      );
  }
}

/// The back view bed, with the origin at [truckBackBedHinge]: shadow
/// side, the tailgate toward the camera, light rim on top and the darker
/// inside.
void paintTruckBackBed(Canvas canvas) {
  const u = _halfU;
  Offset at(double du, double dv, double h) =>
      _p(du, dv, h) - truckBackBedHinge;
  canvas
    ..drawPath(
      polygon([
        at(u, _backBedEnd, _bedBottom),
        at(u, _front, _bedBottom),
        at(u, _front, _top),
        at(u, _backBedEnd, _top),
      ]),
      fill(SceneColors.truckBedShadow),
    )
    ..drawPath(
      polygon([
        at(-u, _front, _bedBottom),
        at(u, _front, _bedBottom),
        at(u, _front, _top),
        at(-u, _front, _top),
      ]),
      fill(SceneColors.truckBed),
    )
    ..drawPath(
      polygon([
        at(-u, _backBedEnd, _top),
        at(u, _backBedEnd, _top),
        at(u, _front, _top),
        at(-u, _front, _top),
      ]),
      fill(SceneColors.truckBedLight),
    )
    ..drawPath(
      polygon([
        at(-0.2, -0.05, _top),
        at(0.2, -0.05, _top),
        at(0.2, 0.45, _top),
        at(-0.2, 0.45, _top),
      ]),
      fill(SceneColors.truckBed),
    );
}

/// The dump truck of the advance sequence. It only draws the frame it is
/// given: the sequence sets its priority, adds and removes it.
class TruckComponent extends PositionComponent {
  TruckComponent({required this.plot}) {
    add(_bed);
    apply(0, 0);
  }

  final Plot plot;
  final _bed = _BedComponent();

  @visibleForTesting
  PositionComponent get bed => _bed;

  /// Puts the truck at [progress] of its path (0 off the plot, 1 parked)
  /// with the bed raised [bedTilt] degrees. A positive (clockwise) angle
  /// lifts the cab end of the bed, which points down and to the left.
  void apply(double progress, double bedTilt) {
    _bed.angle = bedTilt * math.pi / 180;
    final center = tileToWorld(
      Point(plot.x + MapConfig.plotSize / 2, plot.y + MapConfig.plotSize / 2),
    );
    final uv = truckUVAt(progress);
    final offset = tile(uv.dx, uv.dy);
    position.setValues(center.x + offset.dx, center.y + offset.dy);
  }

  @override
  void render(Canvas canvas) => paintTruckBody(canvas);
}

class _BedComponent extends PositionComponent {
  _BedComponent()
    : super(position: Vector2(truckBedHinge.dx, truckBedHinge.dy));

  @override
  void render(Canvas canvas) => paintTruckBed(canvas);
}
