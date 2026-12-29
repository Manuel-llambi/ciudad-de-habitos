import 'dart:math' as math;
import 'dart:ui';

import '../../../domain/building_stage.dart';
import '../stages/stage_shapes.dart';

/// The four workers.
enum WorkerId { groundA, groundB, roof1, roof2 }

/// walk: arm down, bobbing while it moves. hammerUp / hammerDown: the two
/// halves of a strike. walk and hammerDown share the drawing (reference
/// pose "a", no hammer drawn); hammerUp is reference pose "b", the only
/// pose that shows the hammer (7.1).
enum WorkerPose { walk, hammerUp, hammerDown }

enum WorkerFacing { left, right }

/// back: drawn before the stage picture. front: after it.
enum WorkerLayer { back, front }

/// What one worker looks like at one instant.
class WorkerFrame {
  const WorkerFrame({
    required this.position,
    required this.facing,
    required this.pose,
    required this.bob,
    required this.layer,
    required this.sparkle,
  });

  /// Feet, px. Ground: from the plot diamond center. Roof: from the roof
  /// origin (see [roofWorkerHeight]).
  final Offset position;

  final WorkerFacing facing;
  final WorkerPose pose;

  /// px, 0 or negative (up), down to -1.6.
  final double bob;

  final WorkerLayer layer;

  /// Null: no sparkle. 0..1: progress of the sparkle.
  final double? sparkle;

  @override
  bool operator ==(Object other) =>
      other is WorkerFrame &&
      other.position == position &&
      other.facing == facing &&
      other.pose == pose &&
      other.bob == bob &&
      other.layer == layer &&
      other.sparkle == sparkle;

  @override
  int get hashCode => Object.hash(position, facing, pose, bob, layer, sparkle);

  @override
  String toString() =>
      'WorkerFrame(at: $position, facing: $facing, pose: $pose, '
      'bob: $bob, layer: $layer, sparkle: $sparkle)';
}

/// Loop of the ground workers (1.5); also the period of roof worker 2.
const workerLoopSeconds = 14.84;

/// B is A delayed by half a loop (1.6).
const groundBOffsetSeconds = 7.42;

/// Cycle of roof worker 1, played twice per loop (4.3).
const roof1CycleSeconds = 7.42;

/// The frame of [id] at [seconds] of the loop (any value >= 0; it wraps).
WorkerFrame workerFrameAt(WorkerId id, double seconds) => switch (id) {
  WorkerId.groundA => _groundFrame(seconds),
  _ => throw UnimplementedError('workerFrameAt($id)'),
};

// Ground route (1.3, 1.4, 2.1): a diamond 1.3 times the plot, walked
// top -> right -> bottom -> left corner at 36 px/s, with three 1.5 s stops.
const _top = Offset(0, -41.6);
const _right = Offset(83.2, 0);
const _bottom = Offset(0, 41.6);
const _left = Offset(-83.2, 0);
const _walkSpeed = 36.0;
const _stopSeconds = 1.5;

/// Height of the walking bob, px (1.9).
const _bobHeight = 1.6;

/// Walking bob (1.9): a triangle wave of [halfBobs] half bounces over a walk
/// of [duration] seconds, [tau] seconds into it. It starts at 0, goes up to
/// -[_bobHeight] on the even halves and back to 0 on the odd ones.
double _bob(double tau, double duration, int halfBobs) {
  final x = tau / (duration / halfBobs);
  final half = x.floor();
  final rise = x - half;
  final tri = half.isEven ? rise : 1 - rise;
  return -_bobHeight * tri;
}

/// One piece of the route: from [from] to [to] (equal on a stop) starting
/// at [start] seconds and lasting [duration], looking to [facing], drawn
/// on [layer] and bobbing [halfBobs] half bounces (0 on a stop).
class _Leg {
  const _Leg(
    this.start,
    this.duration,
    this.from,
    this.to,
    this.facing,
    this.layer,
    this.halfBobs,
  );

  final double start;
  final double duration;
  final Offset from;
  final Offset to;
  final WorkerFacing facing;
  final WorkerLayer layer;
  final int halfBobs;

  double get end => start + duration;
}

/// Worker A's legs, from the side length and the stop fractions (0.5 of
/// the back-right side, 0.55 of the front-right, 0.45 of the back-left).
/// What is left of the loop after the last leg, it waits at the top corner.
///
/// Walking, it looks the way it moves in x; stopped, at the building (x = 0)
/// (1.8, 2.4). From the right corner to the left corner it walks the front
/// sides, in front of the building; the rest, behind it (3.1-3.3). Each walk
/// bobs the half bounces of the reference (`gbob`) (1.9).
final List<_Leg> _groundLegs = () {
  final legs = <_Leg>[];
  var t = 0.0;
  void walk(Offset from, Offset to, WorkerLayer layer, int halfBobs) {
    final duration = (to - from).distance / _walkSpeed;
    final facing = to.dx > from.dx ? WorkerFacing.right : WorkerFacing.left;
    legs.add(_Leg(t, duration, from, to, facing, layer, halfBobs));
    t += duration;
  }

  void stop(Offset at, WorkerLayer layer) {
    final facing = at.dx > 0 ? WorkerFacing.left : WorkerFacing.right;
    legs.add(_Leg(t, _stopSeconds, at, at, facing, layer, 0));
    t += _stopSeconds;
  }

  const back = WorkerLayer.back;
  const front = WorkerLayer.front;
  final p1 = Offset.lerp(_top, _right, 0.5)!;
  final p2 = Offset.lerp(_right, _bottom, 0.55)!;
  final p3 = Offset.lerp(_left, _top, 0.45)!;
  walk(_top, p1, back, 7);
  stop(p1, back);
  walk(p1, _right, back, 7);
  walk(_right, p2, front, 8);
  stop(p2, front);
  walk(p2, _bottom, front, 6);
  walk(_bottom, _left, front, 15);
  walk(_left, p3, back, 6);
  stop(p3, back);
  walk(p3, _top, back, 8);
  return legs;
}();

WorkerFrame _groundFrame(double seconds) {
  final t = seconds % workerLoopSeconds;
  // Waiting at the top corner after the last leg: looking right, behind.
  var position = _top;
  var facing = WorkerFacing.right;
  var layer = WorkerLayer.back;
  // Still (stops and the wait): no bob.
  var bob = 0.0;
  for (final leg in _groundLegs) {
    if (t >= leg.start && t < leg.end) {
      final tau = t - leg.start;
      final progress = math.min(tau / leg.duration, 1.0);
      position = Offset.lerp(leg.from, leg.to, progress)!;
      facing = leg.facing;
      layer = leg.layer;
      if (leg.halfBobs > 0) bob = _bob(tau, leg.duration, leg.halfBobs);
      break;
    }
  }
  // pose and sparkle are filled in by later tasks.
  return WorkerFrame(
    position: position,
    facing: facing,
    pose: WorkerPose.walk,
    bob: bob,
    layer: layer,
    sparkle: null,
  );
}

/// Whether [stage] shows ground workers A and B (1.1, 1.2): stages 0..6.
bool stageHasGroundWorkers(BuildingStage? stage) =>
    stage != null && stage != BuildingStage.inaugurated;

/// Whether [stage] shows roof workers 1 and 2 (4.1, 4.2): stages 4..6.
bool stageHasRoofWorkers(BuildingStage? stage) =>
    roofWorkerHeight(stage) != null;

/// Height in px of the surface the roof workers stand on, above the plot
/// diamond center (4.1, 5.6); null without roof workers.
double? roofWorkerHeight(BuildingStage? stage) => switch (stage) {
  // The slab on top of three floors.
  BuildingStage.lowerFloors => slabThickness + 3 * floorHeight + slabThickness,
  // The slab on top of five floors.
  BuildingStage.upperFloors => slabThickness + 5 * floorHeight + slabThickness,
  // Top of the five-floor wall, on the half-built roof (no slab).
  BuildingStage.roofAndGlass => slabThickness + 5 * floorHeight,
  _ => null,
};
