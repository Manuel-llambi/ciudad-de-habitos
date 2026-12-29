import 'dart:io';
import 'dart:math' as math;

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every building state, including "no building".
const List<BuildingStage?> _allStates = [...BuildingStage.values, null];

const _roofStages = {
  BuildingStage.lowerFloors,
  BuildingStage.upperFloors,
  BuildingStage.roofAndGlass,
};

const _base = WorkerFrame(
  position: Offset(1, 2),
  facing: WorkerFacing.right,
  pose: WorkerPose.walk,
  bob: 0,
  layer: WorkerLayer.back,
  sparkle: null,
);

WorkerFrame _copy({
  Offset? position,
  WorkerFacing? facing,
  WorkerPose? pose,
  double? bob,
  WorkerLayer? layer,
  double? sparkle,
}) => WorkerFrame(
  position: position ?? _base.position,
  facing: facing ?? _base.facing,
  pose: pose ?? _base.pose,
  bob: bob ?? _base.bob,
  layer: layer ?? _base.layer,
  sparkle: sparkle ?? _base.sparkle,
);

// Ground route of worker A, computed here independently from the code:
// side L = 41.6·√5, 36 px/s, stops of 1.5 s at 0.5 / 0.55 / 0.45 of a side.
final _side = 41.6 * math.sqrt(5);
const _speed = 36.0;
const _stop = 1.5;
final _sideSeconds = _side / _speed;

/// Ends of walk 1, P1, walk 2, walk 3, P2, walk 4, walk 5, walk 6, P3, walk 7.
final _edges = () {
  final edges = <double>[];
  var t = 0.0;
  void add(double seconds) => edges.add(t += seconds);
  add(0.5 * _sideSeconds); // walk 1
  add(_stop); // P1
  add(0.5 * _sideSeconds); // walk 2
  add(0.55 * _sideSeconds); // walk 3
  add(_stop); // P2
  add(0.45 * _sideSeconds); // walk 4
  add(_sideSeconds); // walk 5
  add(0.45 * _sideSeconds); // walk 6
  add(_stop); // P3
  add(0.55 * _sideSeconds); // walk 7
  return edges;
}();

/// The seven walk segments as (start, end), in seconds of the loop.
final _walks = [
  (0.0, _edges[0]),
  (_edges[1], _edges[2]),
  (_edges[2], _edges[3]),
  (_edges[4], _edges[5]),
  (_edges[5], _edges[6]),
  (_edges[6], _edges[7]),
  (_edges[8], _edges[9]),
];

/// The three stops as (start, end, position).
final _stops = [
  (_edges[0], _edges[1], const Offset(41.6, -20.8)),
  (_edges[3], _edges[4], const Offset(37.44, 22.88)),
  (_edges[7], _edges[8], const Offset(-45.76, -18.72)),
];

const _ms = 0.001;
const _eps = 1e-6;

/// Loop samples k / 100, k = 0..1483.
final _samples = [for (var k = 0; k <= 1483; k++) k / 100];

Offset _posA(double t) => workerFrameAt(WorkerId.groundA, t).position;

void _expectAt(double t, Offset expected) {
  final p = _posA(t);
  expect(p.dx, closeTo(expected.dx, _eps), reason: 'dx at $t');
  expect(p.dy, closeTo(expected.dy, _eps), reason: 'dy at $t');
}

bool _same(Offset a, Offset b) => (a - b).distance <= _eps;

WorkerFrame _frameA(double t) => workerFrameAt(WorkerId.groundA, t);

const _left = WorkerFacing.left;
const _right = WorkerFacing.right;
const _back = WorkerLayer.back;
const _front = WorkerLayer.front;

/// Facing on each side of each edge, (before, after), from design.md's
/// table: walk 1 | P1 | walk 2 | walk 3 | P2 | walk 4 | walk 5 | walk 6 |
/// P3 | walk 7 | wait.
const _facingAtEdges = [
  (_right, _left), // walk 1 -> P1
  (_left, _right), // P1 -> walk 2
  (_right, _left), // walk 2 -> walk 3 (right corner)
  (_left, _left), // walk 3 -> P2
  (_left, _left), // P2 -> walk 4
  (_left, _left), // walk 4 -> walk 5 (bottom corner)
  (_left, _right), // walk 5 -> walk 6 (left corner)
  (_right, _right), // walk 6 -> P3
  (_right, _right), // P3 -> walk 7
  (_right, _right), // walk 7 -> wait at the top corner
];

/// Half bounces of walks 1 to 7, from design.md's table (`gbob`).
const _halfBobs = [7, 7, 8, 6, 15, 6, 8];

/// Bob amplitude, px.
const _bobHeight = 1.6;

double _bobA(double t) => _frameA(t).bob;

WorkerPose _poseA(double t) => _frameA(t).pose;

/// Pose changes inside a stop as (seconds after its start, before, after),
/// from design.md ("Martillo y chispa").
const _poseChanges = [
  (0.1, WorkerPose.hammerDown, WorkerPose.hammerUp),
  (0.3, WorkerPose.hammerUp, WorkerPose.hammerDown),
  (0.55, WorkerPose.hammerDown, WorkerPose.hammerUp),
  (0.75, WorkerPose.hammerUp, WorkerPose.hammerDown),
  (1.0, WorkerPose.hammerDown, WorkerPose.hammerUp),
  (1.2, WorkerPose.hammerUp, WorkerPose.hammerDown),
];

double? _sparkleA(double t) => _frameA(t).sparkle;

/// Sparkle length, s (design.md, "Martillo y chispa").
const _sparkleSeconds = 0.24;

/// The hammer comes down (sparkle born) at s + 0.3 + 0.45k, k = 0, 1, 2.
List<double> _downs(double s) => [
  for (var k = 0; k < 3; k++) s + 0.3 + 0.45 * k,
];

WorkerFrame _frameB(double t) => workerFrameAt(WorkerId.groundB, t);

/// "Coincide campo a campo": enums with ==, doubles with closeTo, and the
/// sparkle null in both or a number in both. Never WorkerFrame == across
/// different times (the wrap does not give the same double).
void _expectSameFrame(WorkerFrame actual, WorkerFrame expected, String why) {
  expect(actual.facing, expected.facing, reason: 'facing, $why');
  expect(actual.pose, expected.pose, reason: 'pose, $why');
  expect(actual.layer, expected.layer, reason: 'layer, $why');
  expect(
    actual.position.dx,
    closeTo(expected.position.dx, _eps),
    reason: 'dx, $why',
  );
  expect(
    actual.position.dy,
    closeTo(expected.position.dy, _eps),
    reason: 'dy, $why',
  );
  expect(actual.bob, closeTo(expected.bob, _eps), reason: 'bob, $why');
  final (a, e) = (actual.sparkle, expected.sparkle);
  expect(a == null, e == null, reason: 'sparkle null in both, $why');
  if (a != null && e != null) {
    expect(a, closeTo(e, _eps), reason: 'sparkle, $why');
  }
}

bool _stoppedA(double t) => _frameA(t).pose != WorkerPose.walk;

bool _stoppedB(double t) => _frameB(t).pose != WorkerPose.walk;

/// The two windows with both workers stopped (2.5), from the computed stop
/// starts: A at P2 while B is at P3, then A at P3 while B is at P2.
List<(double, double)> get _bothStoppedWindows {
  final sP2 = _stops[1].$1;
  final sP3 = _stops[2].$1;
  return [
    (sP2, sP3 - groundBOffsetSeconds + _stop),
    (sP2 + groundBOffsetSeconds, sP3 + _stop),
  ];
}

/// Front from the right corner (end of walk 2) to the left corner (end of
/// walk 5).
bool _inFront(double t) {
  final w = t % workerLoopSeconds;
  return w >= _edges[2] && w < _edges[6];
}

// Roof worker 1 (T8): Q1 <-> Q2 on a 7.42 s cycle, twice per loop.
const _q1 = Offset(-4.8, -15.2);
const _q2 = Offset(24, -0.8);
const _roofWalk = 1.9;
const _roofHalfBobs = 11;

WorkerFrame _frame1(double t) => workerFrameAt(WorkerId.roof1, t);

/// Loop samples half a millisecond off the k / 1000 grid, where every
/// roof worker 1 edge falls.
final _halfSamples = [for (var k = 0; k <= 14839; k++) (k + 0.5) / 1000];

/// Where [t] falls in roof worker 1's cycle, computed like the code.
double _c1(double t) => t % roof1CycleSeconds;

/// The edges of c in one cycle (exact, not roundings).
const _cycleEdges = [0.0, 1.5, 3.4, 4.9, 6.8];

/// The ten edges of the loop; the second cycle's as roof1CycleSeconds + b.
final _roof1Edges = [
  ..._cycleEdges,
  for (final b in _cycleEdges) roof1CycleSeconds + b,
];

/// Each edge 1 ms before (14.84 - 1 ms instead of -1 ms) and 1 ms after.
final _roof1EdgesMs = [
  for (final e in _roof1Edges) ...[if (e > 0) e - _ms, e + _ms],
  workerLoopSeconds - _ms,
];

/// Each exact edge and 1e-9 s around it, never below 0.
final _roof1EdgesExact = [
  for (final e in _roof1Edges) ...[if (e > 0) e - 1e-9, e, e + 1e-9],
];

/// The four hammer stops of the loop: start and point.
final _roof1Stops = [
  (0.0, _q1),
  (3.4, _q2),
  (roof1CycleSeconds, _q1),
  (roof1CycleSeconds + 3.4, _q2),
];

/// The four walks of the loop: start, from and to.
final _roof1Walks = [
  (1.5, _q1, _q2),
  (4.9, _q2, _q1),
  (roof1CycleSeconds + 1.5, _q1, _q2),
  (roof1CycleSeconds + 4.9, _q2, _q1),
];

/// Facing by c: right walking out and at Q2; left at Q1, walking back and
/// waiting.
WorkerFacing _facing1(double c) => c >= 1.5 && c < 4.9 ? _right : _left;

/// How many runs of consecutive true values.
int _runs(Iterable<bool> values) {
  var runs = 0;
  var previous = false;
  for (final value in values) {
    if (value && !previous) runs++;
    previous = value;
  }
  return runs;
}

/// WorkerFrame invariants: bob in [-1.6; 0]; no bob while hammering; a
/// sparkle only with the hammer down, in [0; 1).
void _expectInvariants(WorkerFrame frame, String why) {
  expect(
    frame.bob,
    inInclusiveRange(-_bobHeight - 1e-9, 1e-9),
    reason: 'bob, $why',
  );
  if (frame.pose != WorkerPose.walk) {
    expect(frame.bob, closeTo(0, 1e-12), reason: 'still bob, $why');
  }
  final sparkle = frame.sparkle;
  if (sparkle != null) {
    expect(frame.pose, WorkerPose.hammerDown, reason: 'sparkle pose, $why');
    expect(sparkle, greaterThanOrEqualTo(0), reason: 'sparkle >= 0, $why');
    expect(sparkle, lessThan(1), reason: 'sparkle < 1, $why');
  }
}

// Roof worker 2 (T9): always at R looking right, two stops per loop.
const _r = Offset(-8, 8.8);

WorkerFrame _frame2(double t) => workerFrameAt(WorkerId.roof2, t);

/// Starts of roof worker 2's two hammer stops (exact, not roundings).
const _roof2Starts = [0.90, 9.02];

/// Whether [t] falls inside a stop, classified like the code.
bool _inRoof2Stop(double t) {
  final w = t % workerLoopSeconds;
  return _roof2Starts.any((s) => w >= s && w < s + _stop);
}

/// Offsets from a stop start of every edge inside it: start, arm up / down,
/// sparkle end and stop end.
const _stopEdgeOffsets = [
  ...[0.0, 0.1, 0.3, 0.54, 0.55, 0.75],
  ...[0.99, 1.0, 1.2, 1.44, 1.5],
];

/// Every roof worker 2 edge of the loop, as s + offset like the code.
final _roof2Edges = [
  for (final s in _roof2Starts)
    for (final o in _stopEdgeOffsets) s + o,
];

/// Each edge 1 ms before and after, plus 1 ms after 0 and before 14.84.
final _roof2EdgesMs = [
  for (final e in _roof2Edges) ...[e - _ms, e + _ms],
  _ms,
  workerLoopSeconds - _ms,
];

/// Each exact edge and 1e-9 s around it.
final _roof2EdgesExact = [
  for (final e in _roof2Edges) ...[e - 1e-9, e, e + 1e-9],
];

/// Stop starts (computed like the code) where each still frame is taken
/// from: A at P2; B at its P3 (A's P3 half a loop earlier); roof worker 1
/// at Q1 in both cycles; roof worker 2 at R in both stops.
final _stillStopStarts = [
  (WorkerId.groundA, [_stops[1].$1]),
  (WorkerId.groundB, [_stops[2].$1 - groundBOffsetSeconds]),
  (WorkerId.roof1, [0.0, roof1CycleSeconds]),
  (WorkerId.roof2, _roof2Starts),
];

void main() {
  test('computed segment edges match the planned values', () {
    const planned = [
      1.29195, 2.79195, 4.08390, 5.50505, 7.00505, //
      8.16780, 10.75170, 11.91446, 13.41446, 14.83560,
    ];
    for (var i = 0; i < planned.length; i++) {
      expect(_edges[i], closeTo(planned[i], 1e-4), reason: 'edge $i');
    }
  });

  test('A walks the diamond top, right, bottom, left (1.3)', () {
    _expectAt(0, const Offset(0, -41.6));
    _expectAt(_edges[2], const Offset(83.2, 0));
    _expectAt(_edges[5], const Offset(0, 41.6));
    _expectAt(_edges[6], const Offset(-83.2, 0));
    for (final t in _samples) {
      final p = _posA(t);
      expect(
        p.dx.abs() / 83.2 + p.dy.abs() / 41.6,
        closeTo(1, _eps),
        reason: 'on the diamond at $t',
      );
    }
  });

  test('A walks at 36 px/s on every walk segment (1.4)', () {
    for (final (start, end) in _walks) {
      final t1 = start + 0.25 * (end - start);
      final t2 = start + 0.75 * (end - start);
      final speed = (_posA(t2) - _posA(t1)).distance / (t2 - t1);
      expect(speed, closeTo(_speed, _eps), reason: 'walk $start..$end');
    }
  });

  test('A loops every 14.84 s and waits at the top corner (1.5)', () {
    for (final t in _samples) {
      for (final later in [t + workerLoopSeconds, t + 3 * workerLoopSeconds]) {
        final p = _posA(t);
        final q = _posA(later);
        expect(q.dx, closeTo(p.dx, _eps), reason: 'dx at $t vs $later');
        expect(q.dy, closeTo(p.dy, _eps), reason: 'dy at $t vs $later');
      }
    }
    _expectAt(14.837, const Offset(0, -41.6));
    _expectAt(14.8399, const Offset(0, -41.6));
  });

  test('A stops at P1, P2 and P3 and moves everywhere else (2.1)', () {
    for (final (start, end, at) in _stops) {
      for (final t in [
        start + _ms,
        (start + end) / 2,
        end - _ms,
        for (var k = 1; k < 10; k++)
          start + _ms + k * (end - start - 2 * _ms) / 10,
      ]) {
        _expectAt(t, at);
      }
      expect(_same(_posA(start - _ms), at), isFalse, reason: 'before $start');
      expect(_same(_posA(end + _ms), at), isFalse, reason: 'after $end');
    }

    bool resting(double t) =>
        t >= _edges[9] || _stops.any((s) => t >= s.$1 && t < s.$2);
    for (final t in _samples) {
      if (resting(t)) continue;
      expect(_same(_posA(t), _posA(t + _ms)), isFalse, reason: 'moving at $t');
    }
    // The front-left side (bottom to left corner) has no stop.
    final (bottom, left) = (_edges[5] + _ms, _edges[6] - 2 * _ms);
    for (var k = 0; k <= 50; k++) {
      final t = bottom + k * (left - bottom) / 50;
      expect(_same(_posA(t), _posA(t + _ms)), isFalse, reason: 'front-left $t');
    }
  });

  test('A faces the way it walks in x and right while waiting (1.8)', () {
    for (final (start, end) in _walks) {
      for (final t in _samples) {
        if (t <= start + _ms || t >= end - _ms) continue;
        final dx = _posA(t + _ms).dx - _posA(t).dx;
        expect(dx, isNot(closeTo(0, 1e-9)), reason: 'moving in x at $t');
        expect(
          _frameA(t).facing,
          dx > 0 ? _right : _left,
          reason: 'facing at $t',
        );
      }
    }
    expect(_frameA(14.837).facing, _right);
    expect(_frameA(14.8399).facing, _right);
  });

  test('A facing on each side of every edge (1.8, 2.4)', () {
    for (var i = 0; i < _edges.length; i++) {
      final (before, after) = _facingAtEdges[i];
      expect(_frameA(_edges[i] - _ms).facing, before, reason: 'before $i');
      expect(_frameA(_edges[i] + _ms).facing, after, reason: 'after $i');
    }
  });

  test('A faces the building while stopped (2.4)', () {
    for (final (start, end, at) in _stops) {
      for (final t in [start + _ms, (start + end) / 2, end - _ms]) {
        final frame = _frameA(t);
        expect(frame.position.dx, closeTo(at.dx, _eps), reason: 'at $t');
        expect(
          frame.facing,
          at.dx > 0 ? _left : _right,
          reason: 'building side at $t',
        );
      }
    }
  });

  test('A is in front from the right to the left corner (3.1, 3.2)', () {
    expect(_edges[2], closeTo(4.08390, 1e-4));
    expect(_edges[6], closeTo(10.75170, 1e-4));
    for (final t in _samples) {
      expect(
        _frameA(t).layer,
        _inFront(t) ? _front : _back,
        reason: 'layer at $t',
      );
    }
  });

  test('A switches layer exactly at the side corners (3.3)', () {
    for (final shift in [0.0, workerLoopSeconds, 3 * workerLoopSeconds]) {
      final right = _edges[2] + shift;
      final left = _edges[6] + shift;
      expect(_frameA(right - _ms).layer, _back, reason: 'before right $shift');
      expect(_frameA(right + _ms).layer, _front, reason: 'after right $shift');
      expect(_frameA(left - _ms).layer, _front, reason: 'before left $shift');
      expect(_frameA(left + _ms).layer, _back, reason: 'after left $shift');
    }
  });

  test('A key frames from the reference (1.8, 2.4, 3.1, 3.2)', () {
    void key(double t, WorkerFacing facing, WorkerLayer layer, [Offset? at]) {
      final frame = _frameA(t);
      expect(frame.facing, facing, reason: 'facing at $t');
      expect(frame.layer, layer, reason: 'layer at $t');
      if (at != null) _expectAt(t, at);
    }

    key(0.6, _right, _back);
    expect(_same(_posA(0.6), _posA(0.6 + _ms)), isFalse, reason: 'walks');
    key(5.9, _left, _front, const Offset(37.44, 22.88));
    key(_edges[7] + _ms, _right, _back, const Offset(-45.76, -18.72));
    key(14.3, _right, _back);
    expect(_same(_posA(14.3), _posA(14.3 + _ms)), isFalse, reason: 'walks');
  });

  test('A bob stays between -1.6 and 0 (1.9, amplitude)', () {
    for (var k = 0; k <= 14839; k++) {
      final t = k / 1000;
      final bob = _bobA(t);
      expect(bob, greaterThanOrEqualTo(-_bobHeight - 1e-9), reason: 'at $t');
      expect(bob, lessThanOrEqualTo(1e-9), reason: 'at $t');
    }
  });

  test('A bob is a triangle wave of n half bounces per walk (1.9, shape)', () {
    for (var i = 0; i < _walks.length; i++) {
      final (start, end) = _walks[i];
      final n = _halfBobs[i];
      final h = (end - start) / n;
      for (var j = 1; j < n; j++) {
        expect(
          _bobA(start + j * h),
          closeTo(j.isOdd ? -_bobHeight : 0, _eps),
          reason: 'walk ${i + 1}, j = $j',
        );
      }
      for (var j = 0; j < n; j++) {
        expect(
          _bobA(start + (j + 0.5) * h),
          closeTo(-_bobHeight / 2, _eps),
          reason: 'walk ${i + 1}, j = $j + 0.5',
        );
      }
    }
  });

  test('A bob turns n - 1 times on each walk (1.9, bounce count)', () {
    for (var i = 0; i < _walks.length; i++) {
      final (start, end) = _walks[i];
      final bobs = [
        for (var k = 0; k <= 14839; k++)
          if (k / 1000 > start + _ms && k / 1000 < end - _ms) _bobA(k / 1000),
      ];
      var turns = 0;
      var lastSign = 0;
      for (var s = 1; s < bobs.length; s++) {
        final diff = bobs[s] - bobs[s - 1];
        if (diff == 0) continue;
        final sign = diff > 0 ? 1 : -1;
        if (lastSign != 0 && sign != lastSign) turns++;
        lastSign = sign;
      }
      expect(turns, _halfBobs[i] - 1, reason: 'walk ${i + 1}');
    }
  });

  test('A bob starts at 0 and ends up or down by n parity (1.9, edges)', () {
    for (var i = 0; i < _walks.length; i++) {
      final (start, end) = _walks[i];
      final n = _halfBobs[i];
      final step = _bobHeight * _ms / ((end - start) / n);
      final first = _bobA(start + _ms);
      expect(first, greaterThan(-step - 1e-9), reason: 'start of ${i + 1}');
      expect(first, lessThanOrEqualTo(0), reason: 'start of ${i + 1}');
      expect(
        _bobA(end - _ms),
        closeTo(n.isOdd ? -_bobHeight : 0, step + 1e-9),
        reason: 'end of walk ${i + 1}',
      );
    }
    // Walks 1, 2 and 5 are odd: they must actually end up.
    expect(_halfBobs.where((n) => n.isOdd).length, 3);
  });

  test('A does not bob while still (WorkerFrame invariant, 1.9)', () {
    for (final (start, end, _) in _stops) {
      final times = [
        start + _ms,
        end - _ms,
        for (var k = 0; k <= 14839; k++)
          if (k / 1000 > start + _ms && k / 1000 < end - _ms) k / 1000,
      ];
      for (final t in times) {
        expect(_bobA(t), closeTo(0, 1e-12), reason: 'stopped at $t');
      }
    }
    expect(_bobA(14.837), closeTo(0, 1e-12));
    expect(_bobA(14.8399), closeTo(0, 1e-12));
  });

  test('A strikes three times at every stop (2.2, strikes)', () {
    for (final (s, _, _) in _stops) {
      for (final (offset, before, after) in _poseChanges) {
        final t = s + offset;
        expect(_poseA(t - _ms), before, reason: 'before s + $offset ($s)');
        expect(_poseA(t + _ms), after, reason: 'after s + $offset ($s)');
      }
    }
  });

  test('A raises the hammer exactly 3 times per stop (2.2, count)', () {
    for (final (s, end, _) in _stops) {
      var runs = 0;
      var wasUp = false;
      for (var k = 0; k <= 14839; k++) {
        final t = k / 1000;
        if (t < s || t >= end) continue;
        final pose = _poseA(t);
        expect(pose, isNot(WorkerPose.walk), reason: 'stopped at $t');
        final up = pose == WorkerPose.hammerUp;
        if (up && !wasUp) runs++;
        wasUp = up;
      }
      expect(runs, 3, reason: 'stop at $s');
    }
  });

  test('A does not move while hammering (2.2)', () {
    for (var k = 0; k <= 14839; k++) {
      final t = k / 1000;
      if (_poseA(t) == WorkerPose.walk) continue;
      final stop = _stops.where((s) => t >= s.$1 && t < s.$2);
      expect(stop, hasLength(1), reason: 'hammering outside a stop at $t');
      _expectAt(t, stop.single.$3);
    }
  });

  test(
    'A switches between walk and hammerDown at the stop edges (2.2, 1.9)',
    () {
      for (final shift in [0.0, workerLoopSeconds, 3 * workerLoopSeconds]) {
        for (final (s, end, _) in _stops) {
          final (start, stop) = (s + shift, end + shift);
          expect(_poseA(start - _ms), WorkerPose.walk, reason: 'before $start');
          expect(_poseA(start + _ms), WorkerPose.hammerDown, reason: '$start');
          expect(_poseA(stop - _ms), WorkerPose.hammerDown, reason: '$stop');
          expect(_poseA(stop + _ms), WorkerPose.walk, reason: 'after $stop');
        }
      }
    },
  );

  test('A walks with the arm down outside the stops (1.9)', () {
    for (var k = 0; k <= 14839; k++) {
      final t = k / 1000;
      if (_stops.any((s) => t >= s.$1 && t < s.$2)) continue;
      expect(_poseA(t), WorkerPose.walk, reason: 'walking at $t');
    }
    expect(_poseA(14.837), WorkerPose.walk);
    expect(_poseA(14.8399), WorkerPose.walk);
  });

  test('A does not bob while hammering (WorkerFrame invariant)', () {
    final times = [
      for (var k = 0; k <= 14839; k++) k / 1000,
      for (final (s, _, _) in _stops) ...[
        s,
        s - 1e-9,
        s + 1e-9,
        for (final (offset, _, _) in _poseChanges) ...[
          s + offset - _ms,
          s + offset + _ms,
        ],
      ],
    ];
    for (final t in times) {
      final frame = _frameA(t);
      if (frame.pose == WorkerPose.walk) continue;
      expect(frame.bob, closeTo(0, 1e-12), reason: '${frame.pose} at $t');
    }
  });

  test('A sparkle is born at every hammer down, also looped (2.3, born)', () {
    for (final shift in [0.0, workerLoopSeconds, 3 * workerLoopSeconds]) {
      for (final (s, _, _) in _stops) {
        for (final down in _downs(s)) {
          final b = down + shift;
          expect(_sparkleA(b - _ms), isNull, reason: 'arm up before $b');
          final after = _frameA(b + _ms);
          expect(after.pose, WorkerPose.hammerDown, reason: 'after $b');
          expect(
            after.sparkle,
            closeTo(_ms / _sparkleSeconds, _eps),
            reason: 'born at $b',
          );
          expect(_sparkleA(b + 0.12), closeTo(0.5, _eps), reason: 'mid $b');
        }
      }
    }
  });

  test('A sparkle fades out in 0.24 s, also looped (2.3, fades)', () {
    for (final shift in [0.0, workerLoopSeconds, 3 * workerLoopSeconds]) {
      for (final (s, _, _) in _stops) {
        for (final down in _downs(s)) {
          final end = down + _sparkleSeconds + shift;
          final before = _frameA(end - _ms);
          expect(
            before.sparkle,
            closeTo(1 - _ms / _sparkleSeconds, _eps),
            reason: 'before $end',
          );
          expect(before.pose, WorkerPose.hammerDown, reason: 'before $end');
          final after = _frameA(end + _ms);
          expect(after.sparkle, isNull, reason: 'after $end');
          expect(after.pose, WorkerPose.hammerDown, reason: 'after $end');
        }
      }
    }
  });

  test(
    'A shows exactly 3 sparkles per stop and none elsewhere (2.3, count)',
    () {
      for (final (s, end, _) in _stops) {
        var runs = 0;
        double? last;
        for (var k = 0; k <= 14839; k++) {
          final t = k / 1000;
          if (t < s || t >= end) continue;
          final sparkle = _sparkleA(t);
          if (sparkle != null) {
            expect(sparkle, greaterThanOrEqualTo(0), reason: 'at $t');
            expect(sparkle, lessThan(1), reason: 'at $t');
            if (last == null) {
              runs++;
            } else {
              expect(sparkle, greaterThan(last), reason: 'grows at $t');
            }
          }
          last = sparkle;
        }
        expect(runs, 3, reason: 'stop at $s');
      }
      for (var k = 0; k <= 14839; k++) {
        final t = k / 1000;
        if (_stops.any((s) => t >= s.$1 && t < s.$2)) continue;
        expect(_sparkleA(t), isNull, reason: 'no sparkle walking at $t');
      }
      expect(_sparkleA(14.837), isNull);
      expect(_sparkleA(14.8399), isNull);
    },
  );

  test('sparkleLook key values (2.3)', () {
    void look(double progress, double scale, double opacity) {
      final l = sparkleLook(progress);
      expect(l.scale, closeTo(scale, 1e-9), reason: 'scale at $progress');
      expect(l.opacity, closeTo(opacity, 1e-9), reason: 'opacity at $progress');
    }

    look(0, 0.5, 1);
    look(0.05 / 0.24, 0.9, 1);
    look(0.1 / 0.24, 1.3, 1);
    look(0.17 / 0.24, 0.85, 0.5);
    look(1, 0.4, 0);
  });

  test('sparkleLook grows to the peak, then shrinks and fades (2.3)', () {
    const peak = 0.1 / 0.24;
    var previous = sparkleLook(0);
    for (var k = 0; k <= 1000; k++) {
      final progress = k / 1000;
      final l = sparkleLook(progress);
      expect(l.scale, inInclusiveRange(0.4 - 1e-9, 1.3 + 1e-9), reason: '$k');
      expect(l.opacity, inInclusiveRange(-1e-9, 1 + 1e-9), reason: '$k');
      expect(
        l.opacity,
        lessThanOrEqualTo(previous.opacity + 1e-9),
        reason: 'opacity never rises at $k',
      );
      if (progress <= peak) {
        expect(
          l.scale,
          greaterThanOrEqualTo(previous.scale - 1e-9),
          reason: 'grows before the peak at $k',
        );
      } else if (k > 0 && (k - 1) / 1000 >= peak) {
        expect(
          l.scale,
          lessThanOrEqualTo(previous.scale + 1e-9),
          reason: 'shrinks after the peak at $k',
        );
      }
      previous = l;
    }
  });

  test('A sparkles only with the hammer down (WorkerFrame invariant)', () {
    void check(double t, {bool born = false}) {
      final frame = _frameA(t);
      if (frame.sparkle == null) return;
      expect(frame.pose, WorkerPose.hammerDown, reason: 'sparkle at $t');
      if (born) {
        expect(frame.sparkle, inInclusiveRange(0, 1e-6), reason: 'at $t');
      }
    }

    for (var k = 0; k <= 14839; k++) {
      check(k / 1000);
    }
    for (final (s, _, _) in _stops) {
      for (final down in _downs(s)) {
        final end = down + _sparkleSeconds;
        for (final t in [down - _ms, down + _ms, end - _ms, end + _ms]) {
          check(t);
        }
        for (final t in [down, down - 1e-9, down + 1e-9]) {
          check(t, born: true);
        }
      }
    }
  });

  test('B does what A does half a loop later (1.6)', () {
    for (var k = 0; k <= 14839; k++) {
      final t = k / 1000;
      _expectSameFrame(
        _frameB(t),
        _frameA(t + groundBOffsetSeconds),
        'B($t) vs A(t + 7.42)',
      );
      if (t >= 7.42) {
        _expectSameFrame(_frameB(t), _frameA(t - 7.42), 'B($t) vs A(t - 7.42)');
      }
    }
  });

  test('B loops every 14.84 s (1.5 for B)', () {
    for (final t in _samples) {
      for (final later in [t + workerLoopSeconds, t + 3 * workerLoopSeconds]) {
        _expectSameFrame(_frameB(later), _frameB(t), 'B($later) vs B($t)');
      }
    }
  });

  test('B starts on the front-right side, 27 px from the bottom (1.7)', () {
    final p2 = _stops[1].$3;
    const bottom = Offset(0, 41.6);
    final walk4 = 0.45 * _side;
    final d = _speed * (groundBOffsetSeconds - _edges[4]);
    final expected = p2 + (bottom - p2) * (d / walk4);
    final start = _frameB(0);
    expect(start.facing, _left);
    expect(start.layer, _front);
    expect(start.pose, WorkerPose.walk);
    expect(start.sparkle, isNull);
    expect(start.position.dx, closeTo(expected.dx, _eps));
    expect(start.position.dy, closeTo(expected.dy, _eps));
    expect(start.position.dx, closeTo(24.1, 0.05));
    expect(start.position.dy, closeTo(29.6, 0.05));
    expect(d, closeTo(14.94, 0.01));
    expect((start.position - bottom).distance, closeTo(walk4 - d, _eps));
    expect(walk4 - d, closeTo(27, 0.1));
  });

  test('B reaches the bottom corner at ~0.748 s and goes on (1.7)', () {
    const bottom = Offset(0, 41.6);
    final arrival = _edges[5] - groundBOffsetSeconds;
    expect(arrival, closeTo(0.748, _ms));
    final at = _frameB(arrival).position;
    expect(at.dx, closeTo(bottom.dx, _eps));
    expect(at.dy, closeTo(bottom.dy, _eps));
    final before = _frameB(arrival - _ms);
    expect((before.position - bottom).distance, greaterThan(0));
    expect(before.facing, _left);
    final after = _frameB(arrival + _ms);
    expect(_same(after.position, bottom), isFalse, reason: 'left the corner');
    expect(after.facing, _left);
    expect(after.layer, _front);
  });

  test('A and B are both stopped in two short windows (2.5, windows)', () {
    final [(start1, end1), (start2, end2)] = _bothStoppedWindows;
    expect(start1, closeTo(5.505, _ms));
    expect(end1, closeTo(5.994, _ms));
    expect(start2, closeTo(12.925, _ms));
    expect(end2, closeTo(13.414, _ms));
    // B's stops are A's shifted 7.42 s back, wrapped.
    final shifted = [
      for (final (s, _, _) in _stops)
        (s - groundBOffsetSeconds) % workerLoopSeconds,
    ];
    expect(shifted[0], closeTo(8.71195, 1e-4));
    expect(shifted[1], closeTo(12.92505, 1e-4));
    expect(shifted[2], closeTo(4.49446, 1e-4));
  });

  test('A and B stop together exactly inside the windows (2.5, edges)', () {
    final [(start1, end1), (start2, end2)] = _bothStoppedWindows;
    void both(double t) {
      expect(_stoppedA(t), isTrue, reason: 'A stopped at $t');
      expect(_stoppedB(t), isTrue, reason: 'B stopped at $t');
    }

    void only({required bool a, required double t}) {
      expect(_stoppedA(t), a, reason: 'A at $t');
      expect(_stoppedB(t), !a, reason: 'B at $t');
    }

    both(start1 + _ms);
    both(end1 - _ms);
    both(start2 + _ms);
    both(end2 - _ms);
    only(a: false, t: start1 - _ms);
    only(a: true, t: end1 + _ms);
    only(a: true, t: start2 - _ms);
    only(a: false, t: end2 + _ms);

    final (p2, p3) = (_stops[1].$3, _stops[2].$3);
    void positions(double t, Offset a, Offset b) {
      final (pa, pb) = (_frameA(t).position, _frameB(t).position);
      expect(pa.dx, closeTo(a.dx, _eps), reason: 'A dx at $t');
      expect(pa.dy, closeTo(a.dy, _eps), reason: 'A dy at $t');
      expect(pb.dx, closeTo(b.dx, _eps), reason: 'B dx at $t');
      expect(pb.dy, closeTo(b.dy, _eps), reason: 'B dy at $t');
    }

    for (final t in [start1 + _ms, (start1 + end1) / 2, end1 - _ms]) {
      positions(t, p2, p3);
    }
    for (final t in [start2 + _ms, (start2 + end2) / 2, end2 - _ms]) {
      positions(t, p3, p2);
    }
  });

  test('A and B are never both stopped elsewhere (2.5, rest of loop)', () {
    final windows = _bothStoppedWindows;
    var runs = 0;
    var runLength = 0;
    final lengths = <int>[];
    for (var k = 0; k <= 14839; k++) {
      final t = k / 1000;
      final both = _stoppedA(t) && _stoppedB(t);
      final inside = windows.any((w) => t >= w.$1 && t < w.$2);
      final deepInside = windows.any((w) => t >= w.$1 + _ms && t < w.$2 - _ms);
      if (both) {
        expect(inside, isTrue, reason: 'both stopped outside windows at $t');
      }
      if (deepInside) expect(both, isTrue, reason: 'both stopped at $t');
      if (both) {
        if (runLength == 0) runs++;
        runLength++;
      } else if (runLength > 0) {
        lengths.add(runLength);
        runLength = 0;
      }
      final (p1Start, p1End, _) = _stops[0];
      if (t >= p1Start && t < p1End) {
        expect(_stoppedB(t), isFalse, reason: 'B walks during A at P1, $t');
      }
    }
    if (runLength > 0) lengths.add(runLength);
    expect(runs, 2);
    for (final length in lengths) {
      expect(length, lessThan(500));
    }
  });

  test('roof worker 1 hammers at Q1 and Q2 (4.3, hammers in one point)', () {
    for (final (s, q) in _roof1Stops) {
      final inStop = [
        for (final t in _halfSamples)
          if (t >= s && t < s + _stop) t,
      ];
      expect(inStop, hasLength(1500), reason: 'stop at $s');
      for (final t in inStop) {
        final frame = _frame1(t);
        expect(frame.position.dx, closeTo(q.dx, _eps), reason: 'dx at $t');
        expect(frame.position.dy, closeTo(q.dy, _eps), reason: 'dy at $t');
        expect(frame.pose, isNot(WorkerPose.walk), reason: 'pose at $t');
      }
      final frames = inStop.map(_frame1).toList();
      expect(
        _runs(frames.map((f) => f.pose == WorkerPose.hammerUp)),
        3,
        reason: 'hammerUp runs, stop at $s',
      );
      expect(
        _runs(frames.map((f) => f.sparkle != null)),
        3,
        reason: 'sparkle runs, stop at $s',
      );
      for (final up in [0.1, 0.55, 1.0]) {
        expect(_frame1(s + up - _ms).pose, WorkerPose.hammerDown);
        expect(_frame1(s + up + _ms).pose, WorkerPose.hammerUp);
      }
      for (final down in [0.3, 0.75, 1.2]) {
        expect(_frame1(s + down - _ms).pose, WorkerPose.hammerUp);
        expect(_frame1(s + down + _ms).pose, WorkerPose.hammerDown);
      }
      for (final b in _downs(s)) {
        expect(_frame1(b - _ms).sparkle, isNull, reason: 'before $b');
        final born = _frame1(b + _ms);
        expect(born.pose, WorkerPose.hammerDown, reason: 'born at $b');
        expect(born.sparkle, closeTo(_ms / _sparkleSeconds, _eps));
        expect(_frame1(b + 0.12).sparkle, closeTo(0.5, _eps));
        expect(
          _frame1(b + _sparkleSeconds - _ms).sparkle,
          closeTo(1 - _ms / _sparkleSeconds, _eps),
        );
        expect(_frame1(b + _sparkleSeconds + _ms).sparkle, isNull);
      }
    }
  });

  test('roof worker 1 stop edges (4.3)', () {
    for (final (s, _) in _roof1Stops) {
      final before = s == 0 ? workerLoopSeconds - _ms : s - _ms;
      expect(_frame1(before).pose, WorkerPose.walk, reason: 'before $s');
      expect(_frame1(s + _ms).pose, WorkerPose.hammerDown, reason: 'at $s');
      expect(_frame1(s + _stop - _ms).pose, WorkerPose.hammerDown);
      expect(_frame1(s + _stop + _ms).pose, WorkerPose.walk);
    }
  });

  test('roof worker 1 walks to the other point (4.3)', () {
    final speed = (_q2 - _q1).distance / _roofWalk;
    expect(speed, closeTo(16.947, 1e-3));
    for (final (start, from, to) in _roof1Walks) {
      final end = start + _roofWalk;
      final inWalk = [
        for (final t in _halfSamples)
          if (t >= start && t < end) t,
      ];
      expect(inWalk, hasLength(1900), reason: 'walk at $start');
      for (final t in inWalk) {
        final frame = _frame1(t);
        expect(frame.pose, WorkerPose.walk, reason: 'pose at $t');
        expect(frame.sparkle, isNull, reason: 'sparkle at $t');
      }
      for (final f in [0.25, 0.5, 0.75]) {
        final at = _frame1(start + f * _roofWalk).position;
        final expected = Offset.lerp(from, to, f)!;
        expect(at.dx, closeTo(expected.dx, _eps), reason: '$start, $f');
        expect(at.dy, closeTo(expected.dy, _eps), reason: '$start, $f');
      }
      final middle = _frame1(start + 0.5 * _roofWalk).position;
      expect(middle.dx, closeTo(9.6, _eps));
      expect(middle.dy, closeTo(-8, _eps));
      for (final (t1, t2) in [
        (start + 2 * _ms, end - 2 * _ms),
        (start + 0.3, start + 1.2),
      ]) {
        final distance = (_frame1(t2).position - _frame1(t1).position).distance;
        expect(distance / (t2 - t1), closeTo(speed, _eps), reason: '$t1-$t2');
      }
      expect((_frame1(start + _ms).position - from).distance, lessThan(0.02));
      expect((_frame1(end - _ms).position - to).distance, lessThan(0.02));
    }
  });

  test('roof worker 1 waits at Q1 (4.3)', () {
    final times = [
      for (final t in _halfSamples)
        if (_c1(t) >= 6.8) t,
      6.8 + _ms,
      roof1CycleSeconds - _ms,
      roof1CycleSeconds + 6.8 + _ms,
      workerLoopSeconds - _ms,
    ];
    expect(times, hasLength(2 * 620 + 4));
    for (final t in times) {
      final frame = _frame1(t);
      expect(frame.position.dx, closeTo(_q1.dx, _eps), reason: 'dx at $t');
      expect(frame.position.dy, closeTo(_q1.dy, _eps), reason: 'dy at $t');
      expect(frame.facing, _left, reason: 'facing at $t');
      expect(frame.pose, WorkerPose.walk, reason: 'pose at $t');
      expect(frame.sparkle, isNull, reason: 'sparkle at $t');
      expect(frame.bob, closeTo(0, 1e-12), reason: 'bob at $t');
    }
  });

  test('roof worker 1 looks the way it goes (4.3)', () {
    for (final t in _halfSamples) {
      expect(_frame1(t).facing, _facing1(_c1(t)), reason: 'at $t');
    }
    for (final (start, _, _) in _roof1Walks) {
      final end = start + _roofWalk;
      for (final t in _halfSamples) {
        if (t <= start + _ms || t + _ms >= end - _ms) continue;
        final dx = _frame1(t + _ms).position.dx - _frame1(t).position.dx;
        expect(dx > 0, _frame1(t).facing == _right, reason: 'at $t');
      }
    }
    const turns = [
      (1.5, _left, _right),
      (3.4, _right, _right),
      (4.9, _right, _left),
      (6.8, _left, _left),
      (7.42, _left, _left),
    ];
    for (final (b, before, after) in turns) {
      for (final edge in [b, roof1CycleSeconds + b]) {
        expect(_frame1(edge - _ms).facing, before, reason: 'before $edge');
        expect(_frame1(edge + _ms).facing, after, reason: 'after $edge');
      }
    }
  });

  test('roof worker 1 bobs while it walks (4.3, 1.9)', () {
    final h = _roofWalk / _roofHalfBobs;
    for (final (start, _, _) in _roof1Walks) {
      final end = start + _roofWalk;
      for (var j = 1; j <= 10; j++) {
        expect(
          _frame1(start + j * h).bob,
          closeTo(j.isOdd ? -_bobHeight : 0, _eps),
          reason: '$start, j = $j',
        );
      }
      for (var j = 0; j <= 10; j++) {
        expect(
          _frame1(start + (j + 0.5) * h).bob,
          closeTo(-_bobHeight / 2, _eps),
          reason: '$start, j + 0.5 = ${j + 0.5}',
        );
      }
      final bobs = [
        for (final t in _halfSamples)
          if (t > start + _ms && t < end - _ms) _frame1(t).bob,
      ];
      var turns = 0;
      var previousSign = 0;
      for (var i = 1; i < bobs.length; i++) {
        final diff = bobs[i] - bobs[i - 1];
        if (diff.abs() < 1e-12) continue;
        final sign = diff.sign.toInt();
        if (previousSign != 0 && sign != previousSign) turns++;
        previousSign = sign;
      }
      expect(turns, 10, reason: 'walk at $start');
      final slope = _bobHeight * _ms / h;
      expect(
        _frame1(start + _ms).bob,
        inInclusiveRange(-slope - 1e-9, 0),
        reason: 'after $start',
      );
      expect(
        (_frame1(end - _ms).bob + _bobHeight).abs(),
        lessThan(slope + 1e-9),
        reason: 'before $end',
      );
      expect(_frame1(end + _ms).bob, closeTo(0, 1e-12), reason: 'after $end');
    }
  });

  test('roof worker 1 repeats its 7.42 s cycle twice per loop (4.3)', () {
    for (var k = 0; k <= 14839; k++) {
      final t = _halfSamples[k];
      if (k <= 7419) {
        _expectSameFrame(
          _frame1(t + roof1CycleSeconds),
          _frame1(t),
          'roof1(${t + roof1CycleSeconds}) vs roof1($t)',
        );
      }
      for (final later in [t + workerLoopSeconds, t + 3 * workerLoopSeconds]) {
        _expectSameFrame(_frame1(later), _frame1(t), 'roof1($later) vs $t');
      }
    }
  });

  test('roof worker 1 is always in front (4.5, support)', () {
    for (final t in [..._halfSamples, ..._roof1EdgesMs]) {
      expect(_frame1(t).layer, _front, reason: 'at $t');
    }
  });

  test('roof worker 1 keeps the WorkerFrame invariants', () {
    for (final t in [..._halfSamples, ..._roof1EdgesMs, ..._roof1EdgesExact]) {
      _expectInvariants(_frame1(t), 'at $t');
    }
  });

  test('roof worker 2 always stands at R looking right (4.4)', () {
    for (final t in [..._halfSamples, ..._roof2EdgesMs, ..._roof2EdgesExact]) {
      final frame = _frame2(t);
      expect(frame.position.dx, closeTo(_r.dx, _eps), reason: 'dx at $t');
      expect(frame.position.dy, closeTo(_r.dy, _eps), reason: 'dy at $t');
      expect(frame.facing, _right, reason: 'facing at $t');
      expect(frame.bob, closeTo(0, 1e-12), reason: 'bob at $t');
    }
  });

  test('roof worker 2 hammers in two stops per loop (4.4)', () {
    final frames = _halfSamples.map(_frame2).toList();
    expect(_runs(frames.map((f) => f.pose != WorkerPose.walk)), 2);
    for (var k = 0; k < _halfSamples.length; k++) {
      final t = _halfSamples[k];
      final frame = frames[k];
      expect(
        frame.pose != WorkerPose.walk,
        _inRoof2Stop(t),
        reason: 'stopped at $t',
      );
      if (!_inRoof2Stop(t)) {
        expect(frame.sparkle, isNull, reason: 'sparkle at $t');
      }
    }
    for (final s in _roof2Starts) {
      // First sample after s and last before s + 1.5, and their neighbours.
      final first = _halfSamples.firstWhere((t) => t > s);
      final last = _halfSamples.lastWhere((t) => t < s + _stop);
      expect(_frame2(first).pose, isNot(WorkerPose.walk), reason: '$first');
      expect(_frame2(first - _ms).pose, WorkerPose.walk, reason: '$first');
      expect(_frame2(last).pose, isNot(WorkerPose.walk), reason: '$last');
      expect(_frame2(last + _ms).pose, WorkerPose.walk, reason: '$last');
    }
    for (final t in [_ms, workerLoopSeconds - _ms]) {
      expect(_frame2(t).pose, WorkerPose.walk, reason: 'pose at $t');
      expect(_frame2(t).sparkle, isNull, reason: 'sparkle at $t');
    }
  });

  test('roof worker 2 stop edges, also looped (4.4)', () {
    for (final loop in [0.0, workerLoopSeconds]) {
      for (final start in _roof2Starts) {
        final s = loop + start;
        expect(_frame2(s - _ms).pose, WorkerPose.walk, reason: 'before $s');
        expect(_frame2(s + _ms).pose, WorkerPose.hammerDown, reason: 'at $s');
        expect(_frame2(s + _stop - _ms).pose, WorkerPose.hammerDown);
        expect(_frame2(s + _stop + _ms).pose, WorkerPose.walk);
      }
    }
  });

  test('roof worker 2 strikes three times per stop, also looped (4.4)', () {
    for (final loop in [0.0, workerLoopSeconds]) {
      for (final start in _roof2Starts) {
        final s = loop + start;
        for (final up in [0.1, 0.55, 1.0]) {
          expect(_frame2(s + up - _ms).pose, WorkerPose.hammerDown);
          expect(_frame2(s + up + _ms).pose, WorkerPose.hammerUp);
        }
        for (final down in [0.3, 0.75, 1.2]) {
          expect(_frame2(s + down - _ms).pose, WorkerPose.hammerUp);
          expect(_frame2(s + down + _ms).pose, WorkerPose.hammerDown);
        }
        if (loop > 0) continue;
        final inStop = [
          for (final t in _halfSamples)
            if (t >= s && t < s + _stop) t,
        ];
        expect(inStop, hasLength(1500), reason: 'stop at $s');
        final frames = inStop.map(_frame2).toList();
        expect(frames.where((f) => f.pose == WorkerPose.walk), isEmpty);
        expect(_runs(frames.map((f) => f.pose == WorkerPose.hammerUp)), 3);
      }
    }
  });

  test('roof worker 2 sparkles at every hammer down, also looped (4.4)', () {
    for (final loop in [0.0, workerLoopSeconds]) {
      for (final start in _roof2Starts) {
        final s = loop + start;
        for (final b in _downs(s)) {
          expect(_frame2(b - _ms).sparkle, isNull, reason: 'before $b');
          final born = _frame2(b + _ms);
          expect(born.pose, WorkerPose.hammerDown, reason: 'born at $b');
          expect(born.sparkle, closeTo(_ms / _sparkleSeconds, _eps));
          expect(_frame2(b + 0.12).sparkle, closeTo(0.5, _eps));
          expect(
            _frame2(b + _sparkleSeconds - _ms).sparkle,
            closeTo(1 - _ms / _sparkleSeconds, _eps),
          );
          expect(_frame2(b + _sparkleSeconds + _ms).sparkle, isNull);
        }
        if (loop > 0) continue;
        final sparkles = [
          for (final t in _halfSamples)
            if (t >= s && t < s + _stop) _frame2(t).sparkle,
        ];
        expect(_runs(sparkles.map((v) => v != null)), 3, reason: 'at $s');
        for (var i = 0; i < sparkles.length; i++) {
          final (previous, current) = (
            i > 0 ? sparkles[i - 1] : null,
            sparkles[i],
          );
          if (current == null) continue;
          expect(current, inInclusiveRange(0, 1 - 1e-12));
          if (previous != null) expect(current, greaterThan(previous));
        }
      }
    }
  });

  test('roof worker 2 loops every 14.84 s (4.4)', () {
    for (final t in _halfSamples) {
      for (final later in [t + workerLoopSeconds, t + 3 * workerLoopSeconds]) {
        _expectSameFrame(_frame2(later), _frame2(t), 'roof2($later) vs $t');
      }
    }
  });

  test('roof worker 2 is always in front (4.5, support)', () {
    for (final t in [..._halfSamples, ..._roof2EdgesMs, ..._roof2EdgesExact]) {
      expect(_frame2(t).layer, _front, reason: 'at $t');
    }
  });

  test('roof worker 2 keeps the WorkerFrame invariants', () {
    for (final t in [..._halfSamples, ..._roof2EdgesMs, ..._roof2EdgesExact]) {
      _expectInvariants(_frame2(t), 'at $t');
    }
  });

  test('still frames stand at the table stops (6.1)', () {
    const expected = {
      WorkerId.groundA: Offset(37.44, 22.88),
      WorkerId.groundB: Offset(-45.76, -18.72),
      WorkerId.roof1: Offset(-4.8, -15.2),
      WorkerId.roof2: Offset(-8, 8.8),
    };
    for (final MapEntry(key: id, value: at) in expected.entries) {
      final p = workerStillFrame(id).position;
      expect(p.dx, closeTo(at.dx, _eps), reason: 'dx of $id');
      expect(p.dy, closeTo(at.dy, _eps), reason: 'dy of $id');
    }
  });

  test('still frames are the moving stops, 0.05 s in (6.1)', () {
    for (final (id, starts) in _stillStopStarts) {
      for (final s in starts) {
        final moving = workerFrameAt(id, s + 0.05);
        expect(moving.pose, WorkerPose.hammerDown, reason: '$id at $s');
        _expectSameFrame(workerStillFrame(id), moving, '$id at $s + 0.05');
      }
    }
  });

  test('still frames: arm down, no bob, no sparkle, never change (6.2)', () {
    for (final id in WorkerId.values) {
      final frame = workerStillFrame(id);
      expect(frame.pose, WorkerPose.hammerDown, reason: '$id');
      expect(frame.bob, 0, reason: '$id');
      expect(frame.sparkle, isNull, reason: '$id');
      expect(workerStillFrame(id), frame, reason: '$id');
    }
  });

  test('still frames look at the building (6.2)', () {
    final a = workerStillFrame(WorkerId.groundA);
    expect(a.position.dx, greaterThan(0));
    expect(a.facing, _left);
    final b = workerStillFrame(WorkerId.groundB);
    expect(b.position.dx, lessThan(0));
    expect(b.facing, _right);
    expect(workerStillFrame(WorkerId.roof1).facing, _left);
    expect(workerStillFrame(WorkerId.roof2).facing, _right);
  });

  test('still frames: A in front, B behind, roof workers in front (6.3)', () {
    expect(workerStillFrame(WorkerId.groundA).layer, _front);
    expect(workerStillFrame(WorkerId.groundB).layer, _back);
    expect(workerStillFrame(WorkerId.roof1).layer, _front);
    expect(workerStillFrame(WorkerId.roof2).layer, _front);
  });

  test('ground workers from plotMarked to roofAndGlass (1.1, 1.2)', () {
    for (final stage in _allStates) {
      final expected = stage != null && stage != BuildingStage.inaugurated;
      expect(stageHasGroundWorkers(stage), expected, reason: '$stage');
    }
  });

  test('roof workers only on lowerFloors..roofAndGlass (4.1, 4.2)', () {
    for (final stage in _allStates) {
      expect(
        stageHasRoofWorkers(stage),
        _roofStages.contains(stage),
        reason: '$stage',
      );
    }
  });

  test('roof worker height from the slab and floor sizes (4.1, 5.6)', () {
    expect(roofWorkerHeight(BuildingStage.lowerFloors), 56);
    expect(roofWorkerHeight(BuildingStage.upperFloors), 88);
    expect(roofWorkerHeight(BuildingStage.roofAndGlass), 84);
    expect(
      roofWorkerHeight(BuildingStage.lowerFloors),
      slabThickness + 3 * floorHeight + slabThickness,
    );
    expect(
      roofWorkerHeight(BuildingStage.upperFloors),
      slabThickness + 5 * floorHeight + slabThickness,
    );
    expect(
      roofWorkerHeight(BuildingStage.roofAndGlass),
      slabThickness + 5 * floorHeight,
    );
    for (final stage in _allStates) {
      if (!_roofStages.contains(stage)) {
        expect(roofWorkerHeight(stage), isNull, reason: '$stage');
      }
      expect(
        roofWorkerHeight(stage) != null,
        stageHasRoofWorkers(stage),
        reason: '$stage',
      );
    }
  });

  test('loop constants (support for 1.5, 1.6, 4.3)', () {
    expect(workerLoopSeconds, 14.84);
    expect(groundBOffsetSeconds, workerLoopSeconds / 2);
    expect(roof1CycleSeconds * 2, workerLoopSeconds);
  });

  test('WorkerFrame value equality on its six fields', () {
    final same = _copy();
    expect(same, _base);
    expect(same.hashCode, _base.hashCode);
    final changed = [
      _copy(position: const Offset(1, 3)),
      _copy(facing: WorkerFacing.left),
      _copy(pose: WorkerPose.hammerUp),
      _copy(bob: -0.8),
      _copy(layer: WorkerLayer.front),
      _copy(sparkle: 0.5),
    ];
    for (final other in changed) {
      expect(other, isNot(_base), reason: '$other');
    }
    expect(_base.toString(), contains('WorkerFrame'));
  });

  test('pure Dart', () {
    final source = File('lib/game/building/workers/worker_timeline.dart')
        .readAsStringSync();
    expect(source.contains('package:flame'), isFalse);
    expect(source.contains('package:flutter'), isFalse);
  });
}
