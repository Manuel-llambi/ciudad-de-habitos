import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_layer_component.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

/// A crew whose values the test sets by hand.
class FakeCrew implements WorkerCrew {
  @override
  double workerSeconds = 0;

  @override
  BuildingStage? stage = BuildingStage.plotMarked;

  @override
  bool reduceMotion = false;

  @override
  double bounceY = 1;
}

const _a = WorkerId.groundA;
const _b = WorkerId.groundB;
const _roofIds = [WorkerId.roof1, WorkerId.roof2];
const _back = WorkerLayer.back;
const _front = WorkerLayer.front;

/// Loop samples k / 100, k = 0..1483 (never accumulated sums).
final _samples = [for (var k = 0; k <= 1483; k++) k / 100];

/// Stages 0..6: the ones with workers.
final _withWorkers = BuildingStage.values
    .where((s) => s != BuildingStage.inaugurated)
    .toList();

final _groundOnly = [
  BuildingStage.plotMarked,
  BuildingStage.excavation,
  BuildingStage.foundations,
  BuildingStage.structure,
];

final _withRoof = [
  BuildingStage.lowerFloors,
  BuildingStage.upperFloors,
  BuildingStage.roofAndGlass,
];

void main() {
  late FakeCrew crew;
  late WorkerLayerComponent back;
  late WorkerLayerComponent front;

  setUp(() {
    crew = FakeCrew();
    back = WorkerLayerComponent(layer: _back, crew: crew);
    front = WorkerLayerComponent(layer: _front, crew: crew);
  });

  /// The frame [id] should have with the crew as it is now: the same
  /// function with the same double, so `==` is exact.
  WorkerFrame expected(WorkerId id) => crew.reduceMotion
      ? workerStillFrame(id)
      : workerFrameAt(id, crew.workerSeconds);

  List<WorkerId> visible() => [
    if (stageHasGroundWorkers(crew.stage)) ...[_a, _b],
    if (stageHasRoofWorkers(crew.stage)) ..._roofIds,
  ];

  int count(List<WorkerFrame> frames, WorkerFrame frame) =>
      frames.where((f) => f == frame).length;

  /// The layers that have [id] now (one entry per frame that matches).
  List<WorkerLayer> layersOf(WorkerId id) {
    final frame = expected(id);
    return [
      for (var i = 0; i < count(back.frames, frame); i++) _back,
      for (var i = 0; i < count(front.frames, frame); i++) _front,
    ];
  }

  /// Feet y of [frame], drawn where T17 draws it.
  double feetY(WorkerFrame frame) {
    final roof = _roofIds.any((id) => expected(id) == frame);
    return roof
        ? frame.position.dy - roofWorkerHeight(crew.stage)! * crew.bounceY
        : frame.position.dy;
  }

  // Layer edges computed as the code does (T2-T3), never design.md's
  // rounded values.
  const top = Offset(0, -41.6);
  const right = Offset(83.2, 0);
  const bottom = Offset(0, 41.6);
  const left = Offset(-83.2, 0);
  final p1 = Offset.lerp(top, right, 0.5)!;
  final p2 = Offset.lerp(right, bottom, 0.55)!;
  double walk(Offset from, Offset to) => (to - from).distance / 36;
  final aRight = walk(top, p1) + 1.5 + walk(p1, right);
  final aLeft =
      aRight + walk(right, p2) + 1.5 + walk(p2, bottom) + walk(bottom, left);
  double wrap(double s) => s % workerLoopSeconds;
  final bRight = wrap(aRight - groundBOffsetSeconds);
  final bLeft = wrap(aLeft - groundBOffsetSeconds);

  bool aInFront(double s) => s >= aRight && s < aLeft;
  bool bInFront(double s) => s >= bRight || s < bLeft;

  test('the layer edges are the planned ones', () {
    expect(aRight, closeTo(4.08390, 1e-4));
    expect(aLeft, closeTo(10.75170, 1e-4));
    expect(bRight, closeTo(11.50390, 1e-4));
    expect(bLeft, closeTo(3.33170, 1e-4));
  });

  test('1.1 / 4.2: states 0 to 3 have only A and B, once each', () {
    for (final stage in _groundOnly) {
      crew.stage = stage;
      for (final s in _samples) {
        crew.workerSeconds = s;
        final all = [...back.frames, ...front.frames];
        final why = '$stage at $s';
        expect(all, hasLength(2), reason: why);
        expect(count(all, expected(_a)), 1, reason: why);
        expect(count(all, expected(_b)), 1, reason: why);
        for (final id in _roofIds) {
          expect(count(all, expected(id)), 0, reason: why);
        }
      }
    }
  });

  test('4.1: states 4 to 6 have A, B, 1 and 2, once each', () {
    for (final stage in _withRoof) {
      crew.stage = stage;
      for (final s in _samples) {
        crew.workerSeconds = s;
        final all = [...back.frames, ...front.frames];
        final why = '$stage at $s';
        expect(all, hasLength(4), reason: why);
        for (final id in WorkerId.values) {
          expect(count(all, expected(id)), 1, reason: '$id, $why');
        }
      }
    }
  });

  test('1.2 / 4.2: inaugurated and no stage draw no worker', () {
    for (final stage in [BuildingStage.inaugurated, null]) {
      crew.stage = stage;
      for (final reduceMotion in [false, true]) {
        crew.reduceMotion = reduceMotion;
        for (final s in _samples) {
          crew.workerSeconds = s;
          final why = '$stage, reduceMotion $reduceMotion, at $s';
          expect(back.frames, isEmpty, reason: why);
          expect(front.frames, isEmpty, reason: why);
        }
      }
    }
  });

  test('3.1 / 3.2 / 4.5: each layer has only its frames; A and B switch '
      'at the corners; 1 and 2 always in front', () {
    for (final stage in _withWorkers) {
      crew.stage = stage;
      for (final s in _samples) {
        crew.workerSeconds = s;
        final why = '$stage at $s';
        for (final frame in back.frames) {
          expect(frame.layer, _back, reason: why);
        }
        for (final frame in front.frames) {
          expect(frame.layer, _front, reason: why);
        }
        expect(layersOf(_a), [aInFront(s) ? _front : _back], reason: why);
        expect(layersOf(_b), [bInFront(s) ? _front : _back], reason: why);
        if (stageHasRoofWorkers(stage)) {
          for (final id in _roofIds) {
            expect(layersOf(id), [_front], reason: '$id, $why');
          }
        }
      }
    }
  });

  group('3.3: each worker is in exactly one layer', () {
    for (final stage in [BuildingStage.plotMarked, BuildingStage.upperFloors]) {
      test('$stage, over the loop', () {
        crew.stage = stage;
        for (final s in _samples) {
          crew.workerSeconds = s;
          for (final id in visible()) {
            expect(layersOf(id), hasLength(1), reason: '$id at $s');
          }
        }
      });

      test('$stage, at the corner edges and the loop seam', () {
        crew.stage = stage;
        // (seconds, expected layer of A, expected layer of B)
        final cases = [
          (aRight - 0.001, _back, _back),
          (aRight + 0.001, _front, _back),
          (aLeft - 0.001, _front, _back),
          (aLeft + 0.001, _back, _back),
          (bRight - 0.001, _back, _back),
          (bRight + 0.001, _back, _front),
          (bLeft - 0.001, _back, _front),
          (bLeft + 0.001, _back, _back),
          (workerLoopSeconds - 0.001, _back, _front),
          (0.001, _back, _front),
        ];
        for (final (s, aLayer, bLayer) in cases) {
          crew.workerSeconds = s;
          expect(layersOf(_a), [aLayer], reason: 'A at $s');
          expect(layersOf(_b), [bLayer], reason: 'B at $s');
          for (final id in visible()) {
            expect(layersOf(id), hasLength(1), reason: '$id at $s');
          }
        }
      });
    }
  });

  test('6.1-6.3: reduce motion shows the still frames', () {
    crew.reduceMotion = true;
    for (final stage in _withWorkers) {
      crew.stage = stage;
      crew.workerSeconds = 0;
      final backAt0 = back.frames;
      final frontAt0 = front.frames;
      for (final s in [0.0, 5.9, 11.95]) {
        crew.workerSeconds = s;
        final why = '$stage at $s';
        expect(back.frames, backAt0, reason: why);
        expect(front.frames, frontAt0, reason: why);
        final all = [...back.frames, ...front.frames];
        expect(all, hasLength(visible().length), reason: why);
        for (final id in visible()) {
          expect(count(all, workerStillFrame(id)), 1, reason: '$id, $why');
        }
        expect(layersOf(_a), [_front], reason: why);
        expect(layersOf(_b), [_back], reason: why);
        if (stageHasRoofWorkers(stage)) {
          for (final id in _roofIds) {
            expect(layersOf(id), [_front], reason: '$id, $why');
          }
        }
      }
    }
  });

  test('6.1-6.3: toggling reduce motion shows on the next call', () {
    crew
      ..stage = BuildingStage.upperFloors
      ..workerSeconds = 5.9;
    final moving = {
      for (final id in WorkerId.values) id: workerFrameAt(id, 5.9),
    };
    final still = {for (final id in WorkerId.values) id: workerStillFrame(id)};
    bool layersHave(Map<WorkerId, WorkerFrame> want) {
      final all = [...back.frames, ...front.frames];
      return all.length == 4 &&
          WorkerId.values.every((id) => count(all, want[id]!) == 1);
    }

    expect(layersHave(moving), isTrue);
    crew.reduceMotion = true;
    expect(layersHave(still), isTrue);
    crew.reduceMotion = false;
    expect(layersHave(moving), isTrue);
  });

  test('live: stage and seconds changes show on the next call', () {
    crew
      ..stage = BuildingStage.structure
      ..workerSeconds = 5.9;
    expect(front.frames, [expected(_a)]);
    crew.stage = BuildingStage.lowerFloors;
    expect(front.frames, [
      expected(WorkerId.roof1),
      expected(WorkerId.roof2),
      expected(_a),
    ]);
    crew.stage = BuildingStage.structure;
    expect(front.frames, [expected(_a)]);

    crew.stage = BuildingStage.roofAndGlass;
    expect(front.frames, hasLength(3));
    crew.stage = BuildingStage.inaugurated;
    expect(front.frames, isEmpty);
    expect(back.frames, isEmpty);

    crew
      ..stage = BuildingStage.plotMarked
      ..workerSeconds = 0;
    expect(back.frames, [workerFrameAt(_a, 0)]);
    crew.workerSeconds = 1;
    expect(back.frames, [workerFrameAt(_a, 1)]);
  });

  test('order: A and B share a layer only behind, at the planned times', () {
    for (final s in _samples) {
      crew.workerSeconds = s;
      final shared = layersOf(_a).single == layersOf(_b).single;
      final inWindow = (s >= bLeft && s < aRight) || (s >= aLeft && s < bRight);
      expect(shared, inWindow, reason: 'at $s');
      if (shared) expect(layersOf(_a).single, _back, reason: 'at $s');
    }
  });

  test('order: two ground workers behind follow their feet y', () {
    // (seconds, expected order of the back layer)
    final cases = [
      (3.4, [_a, _b]),
      (4.0, [_b, _a]),
      (10.82, [_b, _a]),
      (11.42, [_a, _b]),
    ];
    for (final (s, order) in cases) {
      crew.workerSeconds = s;
      final frames = [for (final id in order) expected(id)];
      // Guard: the first one is really further back (smaller y).
      expect(frames[0].position.dy, lessThan(frames[1].position.dy));
      expect(back.frames, frames, reason: 'at $s');
    }
  });

  test('order: roof workers on lower floors go before A', () {
    crew
      ..stage = BuildingStage.lowerFloors
      ..workerSeconds = 5.9;
    for (final bounceY in [1.0, 1.05]) {
      crew.bounceY = bounceY;
      expect(front.frames, [
        expected(WorkerId.roof1),
        expected(WorkerId.roof2),
        expected(_a),
      ], reason: 'bounceY $bounceY');
    }
  });

  test('order: feet y never goes down within a layer', () {
    for (final bounceY in [1.0, 1.05]) {
      crew.bounceY = bounceY;
      for (final stage in _withWorkers) {
        crew.stage = stage;
        for (final s in _samples) {
          crew.workerSeconds = s;
          for (final layer in [back, front]) {
            final ys = [for (final f in layer.frames) feetY(f)];
            for (var i = 1; i < ys.length; i++) {
              expect(
                ys[i],
                greaterThanOrEqualTo(ys[i - 1]),
                reason: '${layer.layer}, $stage at $s, bounceY $bounceY',
              );
            }
          }
        }
      }
    }
  });
}
