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
  // B has no route of its own: it is A half a loop later (1.6).
  WorkerId.groundB => _groundFrame(seconds + groundBOffsetSeconds),
  WorkerId.roof1 => _roof1Frame(seconds),
  WorkerId.roof2 => _roof2Frame(seconds),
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

// Hammer strikes (2.2): three strikes per stop, the first one raised
// 0.1 s in, one every 0.45 s, the arm up 0.2 s each.
const _strikeCount = 3;
const _firstStrikeSeconds = 0.1;
const _strikeEverySeconds = 0.45;
const _armUpSeconds = 0.2;

// Sparkle (2.3): born when the hammer comes down, it lasts 0.24 s.
const _sparkleSeconds = 0.24;

/// Hammer strikes and sparkle (2.2, 2.3; `gpa`/`gpb`/`gpop`) [tau] seconds
/// into a 1.5 s stop (0 <= tau < 1.5): the arm is up for 0.2 s from
/// 0.1 + 0.45k (k = 0, 1, 2) and down the rest of the stop; each time it
/// comes down (b = 0.3 + 0.45k) a sparkle runs from 0 to 1 over 0.24 s,
/// always inside the arm-down part. Shared by every worker that hammers.
({WorkerPose pose, double? sparkle}) _strike(double tau) {
  for (var k = 0; k < _strikeCount; k++) {
    final up = _firstStrikeSeconds + _strikeEverySeconds * k;
    final down = up + _armUpSeconds;
    if (tau >= up && tau < down) {
      return (pose: WorkerPose.hammerUp, sparkle: null);
    }
    if (tau >= down && tau < down + _sparkleSeconds) {
      return (
        pose: WorkerPose.hammerDown,
        sparkle: (tau - down) / _sparkleSeconds,
      );
    }
  }
  return (pose: WorkerPose.hammerDown, sparkle: null);
}

/// Scale and opacity of a sparkle at [progress] (0..1) of its 0.24 s
/// (`gpop`, linear): scale 0.5 -> 1.3 at full opacity over the first 0.1 s,
/// then scale 1.3 -> 0.4 while the opacity goes 1 -> 0.
({double scale, double opacity}) sparkleLook(double progress) {
  const peak = 0.1;
  const fade = _sparkleSeconds - peak;
  final u = progress * _sparkleSeconds;
  if (u < peak) return (scale: 0.5 + 0.8 * u / peak, opacity: 1.0);
  final f = (u - peak) / fade;
  return (scale: 1.3 - 0.9 * f, opacity: 1 - f);
}

/// One piece of the route: from [from] to [to] (equal on a stop) from
/// [start] to [end] seconds, looking to [facing], drawn on [layer] and
/// bobbing [halfBobs] half bounces (0 on a stop). Both edges are stored so
/// that exact edges (3.4, 4.9...) are not shifted by a sum.
class _Leg {
  const _Leg(
    this.start,
    this.end,
    this.from,
    this.to,
    this.facing,
    this.layer,
    this.halfBobs,
  );

  final double start;
  final double end;
  final Offset from;
  final Offset to;
  final WorkerFacing facing;
  final WorkerLayer layer;
  final int halfBobs;

  double get duration => end - start;

  /// A stop: it does not move.
  bool get isStop => from == to;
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
    legs.add(_Leg(t, t + duration, from, to, facing, layer, halfBobs));
    t += duration;
  }

  void stop(Offset at, WorkerLayer layer) {
    final facing = at.dx > 0 ? WorkerFacing.left : WorkerFacing.right;
    legs.add(_Leg(t, t + _stopSeconds, at, at, facing, layer, 0));
    t += _stopSeconds;
  }

  const back = WorkerLayer.back;
  const front = WorkerLayer.front;
  walk(_top, _p1, back, 7);
  stop(_p1, back);
  walk(_p1, _right, back, 7);
  walk(_right, _p2, front, 8);
  stop(_p2, front);
  walk(_p2, _bottom, front, 6);
  walk(_bottom, _left, front, 15);
  walk(_left, _p3, back, 6);
  stop(_p3, back);
  walk(_p3, _top, back, 8);
  return legs;
}();

// The three ground stops.
final _p1 = Offset.lerp(_top, _right, 0.5)!;
final _p2 = Offset.lerp(_right, _bottom, 0.55)!;
final _p3 = Offset.lerp(_left, _top, 0.45)!;

/// The ground stop leg at [at].
_Leg _groundStop(Offset at) =>
    _groundLegs.firstWhere((leg) => leg.isStop && leg.from == at);

// Waiting at the top corner after the last leg: looking right, behind.
WorkerFrame _groundFrame(double seconds) => _legFrame(
  seconds % workerLoopSeconds,
  _groundLegs,
  waitAt: _top,
  waitFacing: WorkerFacing.right,
  waitLayer: WorkerLayer.back,
);

// Roof worker 1 (4.3; `t1*`): hammers at Q1, walks to Q2, hammers there,
// walks back and waits at Q1, on a 7.42 s cycle. Positions from the roof
// origin. The edges of the cycle are exact.
const _q1 = Offset(-4.8, -15.2);
const _q2 = Offset(24, -0.8);
const _roof1HalfBobs = 11;

const List<_Leg> _roof1Legs = [
  _Leg(0, 1.5, _q1, _q1, WorkerFacing.left, WorkerLayer.front, 0),
  _Leg(
    1.5,
    3.4,
    _q1,
    _q2,
    WorkerFacing.right,
    WorkerLayer.front,
    _roof1HalfBobs,
  ),
  _Leg(3.4, 4.9, _q2, _q2, WorkerFacing.right, WorkerLayer.front, 0),
  _Leg(
    4.9,
    6.8,
    _q2,
    _q1,
    WorkerFacing.left,
    WorkerLayer.front,
    _roof1HalfBobs,
  ),
];

// From 6.8 to the end of the cycle it waits at Q1, looking left, in front.
// c is taken straight from the seconds (not from the wrapped loop time).
WorkerFrame _roof1Frame(double seconds) => _legFrame(
  seconds % roof1CycleSeconds,
  _roof1Legs,
  waitAt: _q1,
  waitFacing: WorkerFacing.left,
  waitLayer: WorkerLayer.front,
);

// Roof worker 2 (4.4; `t2*`): always at R looking right, it hammers in two
// stops of the loop and stands still with its arm down the rest of it.
// Position from the roof origin. The stop starts are exact.
const _r = Offset(-8, 8.8);
const _roof2StopStarts = [0.90, 9.02];

final List<_Leg> _roof2Legs = [
  for (final s in _roof2StopStarts)
    _Leg(s, s + _stopSeconds, _r, _r, WorkerFacing.right, WorkerLayer.front, 0),
];

// Outside the stops it "waits" at R: walk pose, no bob, no sparkle.
WorkerFrame _roof2Frame(double seconds) => _legFrame(
  seconds % workerLoopSeconds,
  _roof2Legs,
  waitAt: _r,
  waitFacing: WorkerFacing.right,
  waitLayer: WorkerLayer.front,
);

/// The frame [t] seconds into a route of [legs]; outside every leg the
/// worker waits still at [waitAt], with its arm down.
WorkerFrame _legFrame(
  double t,
  List<_Leg> legs, {
  required Offset waitAt,
  required WorkerFacing waitFacing,
  required WorkerLayer waitLayer,
}) {
  var position = waitAt;
  var facing = waitFacing;
  var layer = waitLayer;
  // Still (stops and the wait): no bob.
  var bob = 0.0;
  // Walking and waiting: arm down (1.9).
  var pose = WorkerPose.walk;
  // Only while hammering (2.3).
  double? sparkle;
  for (final leg in legs) {
    if (t >= leg.start && t < leg.end) {
      final tau = t - leg.start;
      final progress = math.min(tau / leg.duration, 1.0);
      position = Offset.lerp(leg.from, leg.to, progress)!;
      facing = leg.facing;
      layer = leg.layer;
      if (leg.halfBobs > 0) bob = _bob(tau, leg.duration, leg.halfBobs);
      if (leg.isStop) (:pose, :sparkle) = _strike(tau);
      break;
    }
  }
  return WorkerFrame(
    position: position,
    facing: facing,
    pose: pose,
    bob: bob,
    layer: layer,
    sparkle: sparkle,
  );
}

/// The fixed frame of [id] with reduce motion on (6.1-6.3): standing at one
/// of its stops, as it looks there, arm down, no bob and no sparkle. A at
/// P2 (front), B at P3 (behind), roof worker 1 at Q1 and roof worker 2 at
/// R. Position, facing and layer come from that stop's leg, so they are the
/// ones [workerFrameAt] gives while it hammers there.
WorkerFrame workerStillFrame(WorkerId id) => _stillFrame(switch (id) {
  WorkerId.groundA => _groundStop(_p2),
  WorkerId.groundB => _groundStop(_p3),
  WorkerId.roof1 => _roof1Legs.first,
  WorkerId.roof2 => _roof2Legs.first,
});

WorkerFrame _stillFrame(_Leg stop) => WorkerFrame(
  position: stop.from,
  facing: stop.facing,
  pose: WorkerPose.hammerDown,
  bob: 0,
  layer: stop.layer,
  sparkle: null,
);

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
