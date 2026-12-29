import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/workers/paint_worker.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_layer_component.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../stages/spy_canvas.dart';
import 'worker_pixels.dart';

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

typedef _Draw = ({Offset feet, WorkerFrame frame});

/// Center of the sparkle of a worker on [feet] facing [facing].
Offset _sparkleCenter(Offset feet, WorkerFacing facing) =>
    feet +
    Offset(
      facing == WorkerFacing.left ? -sparkleOffset.dx : sparkleOffset.dx,
      sparkleOffset.dy,
    );

int _rgb(int argb) => argb & 0xFFFFFF;

/// Whether [call] is a drawPath in the RGB of `workerSparkle` (its alpha
/// changes with the progress). The helmet has the same RGB, so this alone
/// does not make a sparkle (see [_sparklesOf]).
bool _inSparkleRgb(Shape call) =>
    call.method == #drawPath &&
    call.paint != null &&
    _rgb(call.color) == _rgb(argb(SceneColors.workerSparkle));

/// The recorded figure a frame of [pose] is drawn with: walk and
/// hammerDown share the arm-down one.
WorkerPose _pictureKey(WorkerPose pose) =>
    pose == WorkerPose.hammerUp ? WorkerPose.hammerUp : WorkerPose.walk;

/// The `save` … `restore` blocks of [spy], in order, as (start, length).
List<(int, int)> _blocks(SpyCanvas spy) {
  final blocks = <(int, int)>[];
  var open = 0;
  var start = -1;
  for (var i = 0; i < spy.calls.length; i++) {
    final method = spy.calls[i].method;
    if (method == #save && open++ == 0) start = i;
    if (method == #restore && --open == 0) blocks.add((start, i - start + 1));
  }
  return blocks;
}

/// The run of each worker in [workers] within `spy.calls`, as (start,
/// length): its `save` … `restore` block, the one whose `translate` puts
/// the figure on its feet plus its bob (within 1e-5: feet computed in the
/// test can differ from the layer's in the last bit). Each run must be
/// there.
List<(int, int)> _workerRuns(SpyCanvas spy, List<_Draw> workers) {
  final blocks = _blocks(spy);
  return [
    for (final (:feet, :frame) in workers)
      () {
        final run = blocks.where((b) {
          final translate = spy.calls
              .skip(b.$1)
              .take(b.$2)
              .where((c) => c.method == #translate)
              .firstOrNull;
          if (translate == null) return false;
          final [dx as double, dy as double] = translate.args;
          return (dx - feet.dx).abs() <= 1e-5 &&
              (dy - (feet.dy + frame.bob)).abs() <= 1e-5;
        }).firstOrNull;
        expect(run, isNotNull, reason: 'the run of the worker on $feet');
        return run!;
      }(),
  ];
}

/// The sparkles drawn on [spy]: drawPath calls in the RGB of
/// `workerSparkle` outside the `save` … `restore` block of every worker in
/// [workers] (the helmet, of the same RGB, is inside its recorded figure).
List<Shape> _sparklesOf(SpyCanvas spy, List<_Draw> workers) {
  final runs = _workerRuns(spy, workers);
  return [
    for (var i = 0; i < spy.calls.length; i++)
      if (_inSparkleRgb(spy.calls[i]) &&
          !runs.any((r) => i >= r.$1 && i < r.$1 + r.$2))
        spy.calls[i],
  ];
}

/// Renders [layer] on a new [SpyCanvas].
SpyCanvas _render(WorkerLayerComponent layer) {
  final spy = SpyCanvas();
  layer.render(spy);
  return spy;
}

/// Compares the whole of `spy.calls` with the drawing of [expected], call by
/// call. Each worker is `save`; `translate` to its feet plus its bob
/// (within 1e-9); `scale(-1, 1)` only when it faces left; `drawPicture` of
/// the figure of [layer] for its pose; `restore`; and then, if it has one,
/// its sparkle in layer coordinates: same method, same ARGB and bounds side
/// by side within 1e-9 (1e-5 for paths: `Path.getBounds()` is float32, so
/// feet computed in another order of operations can move it by its last
/// bit).
void expectDraws(
  SpyCanvas spy,
  WorkerLayerComponent layer,
  List<({Offset feet, WorkerFrame frame})> expected, {
  String reason = '',
}) {
  final got = spy.calls;
  var i = 0;
  Shape next(Symbol method, String why) {
    expect(i, lessThan(got.length), reason: '$why: missing $method');
    final call = got[i++];
    expect(call.method, method, reason: '$why: call ${i - 1}');
    return call;
  }

  for (final (:feet, :frame) in expected) {
    final why = '$reason: worker on $feet';
    next(#save, why);
    final [dx as double, dy as double] = next(#translate, why).args;
    expect(dx, closeTo(feet.dx, 1e-9), reason: '$why: translate x');
    expect(dy, closeTo(feet.dy + frame.bob, 1e-9), reason: '$why: translate y');
    if (frame.facing == WorkerFacing.left) {
      expect(next(#scale, why).args, [-1.0, 1.0], reason: '$why: scale');
    }
    final picture = next(#drawPicture, why).args.first;
    expect(
      identical(picture, layer.pictures[_pictureKey(frame.pose)]),
      isTrue,
      reason: '$why: the recorded figure of ${frame.pose}',
    );
    next(#restore, why);
    if (frame.sparkle case final progress?) {
      final center = _sparkleCenter(feet, frame.facing);
      for (final w in callsOf((c) => paintSparkle(c, center, progress))) {
        final g = next(w.method, '$why: sparkle');
        expect(
          g.paint?.color.toARGB32(),
          w.paint?.color.toARGB32(),
          reason: '$why: sparkle color',
        );
        expect(g.bounds == null, w.bounds == null, reason: '$why: sparkle');
        if (g.bounds == null) continue;
        final (a, b) = (g.bounds!, w.bounds!);
        final tolerance = w.method == #drawPath ? 1e-5 : 1e-9;
        expect(a.left, closeTo(b.left, tolerance), reason: '$why: sparkle');
        expect(a.top, closeTo(b.top, tolerance), reason: '$why: sparkle');
        expect(a.right, closeTo(b.right, tolerance), reason: '$why: sparkle');
        expect(a.bottom, closeTo(b.bottom, tolerance), reason: '$why: sparkle');
      }
    }
  }
  expect(got, hasLength(i), reason: '$reason: no extra calls');
}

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

  group('render (T17)', () {
    /// Feet of [id] as the test expects them: ground workers on their
    /// position, roof workers raised by the roof height times bounceY.
    Offset feetOf(WorkerId id) {
      final position = expected(id).position;
      if (!_roofIds.contains(id)) return position;
      return position +
          Offset(0, -roofWorkerHeight(crew.stage)! * crew.bounceY);
    }

    List<_Draw> drawsOf(List<WorkerId> ids) => [
      for (final id in ids) (feet: feetOf(id), frame: expected(id)),
    ];

    final p3 = Offset.lerp(left, top, 0.45)!;
    // Stop starts computed as the code does (T2, T7).
    final aP2 = aRight + walk(right, p2);
    final aP3 = aLeft + walk(left, p3);
    final bP3 = aP3 - groundBOffsetSeconds;

    test('the stop starts are the planned ones', () {
      expect(aP3, closeTo(11.91446, 1e-4));
      expect(bP3, closeTo(11.91446 - 7.42, 1e-4));
    });

    test('ground: at t = 0, A behind on the top corner and B in front', () {
      expect(expected(_a).position.dx, closeTo(0, 1e-6));
      expect(expected(_a).position.dy, closeTo(-41.6, 1e-6));
      for (final bounceY in [1.0, 1.05]) {
        crew.bounceY = bounceY;
        final why = 'bounceY $bounceY';
        final backSpy = _render(back);
        final frontSpy = _render(front);
        final backDraws = [
          (feet: workerFrameAt(_a, 0).position, frame: workerFrameAt(_a, 0)),
        ];
        final frontDraws = [
          (feet: workerFrameAt(_b, 0).position, frame: workerFrameAt(_b, 0)),
        ];
        expectDraws(backSpy, back, backDraws, reason: 'back, $why');
        expectDraws(frontSpy, front, frontDraws, reason: 'front, $why');
        expect(_sparklesOf(backSpy, backDraws), isEmpty, reason: why);
        expect(_sparklesOf(frontSpy, frontDraws), isEmpty, reason: why);
      }
    });

    test('1.8 / 1.9 / 2.3 / 7.3: over the loop each layer draws its frames '
        'on their position, with their sparkles', () {
      var walkingLeft = false;
      var bobbing = false;
      var hammerUp = false;
      var sparkleLeft = false;
      var sparkleRight = false;
      for (final s in _samples) {
        crew.workerSeconds = s;
        for (final layer in [back, front]) {
          final frames = layer.frames;
          expectDraws(_render(layer), layer, [
            for (final f in frames) (feet: f.position, frame: f),
          ], reason: '${layer.layer} at $s');
          for (final f in frames) {
            final facesLeft = f.facing == WorkerFacing.left;
            walkingLeft |= f.pose == WorkerPose.walk && facesLeft;
            bobbing |= f.bob <= -1.0;
            hammerUp |= f.pose == WorkerPose.hammerUp;
            sparkleLeft |= f.sparkle != null && facesLeft;
            sparkleRight |= f.sparkle != null && !facesLeft;
          }
        }
      }
      expect(walkingLeft, isTrue, reason: 'walking facing left');
      expect(bobbing, isTrue, reason: 'bob <= -1.0');
      expect(hammerUp, isTrue, reason: 'hammerUp');
      expect(sparkleLeft, isTrue, reason: 'sparkle facing left');
      expect(sparkleRight, isTrue, reason: 'sparkle facing right');
    });

    test('order: two ground workers behind are drawn by their feet y', () {
      for (final (s, order) in [
        (3.4, [_a, _b]),
        (4.0, [_b, _a]),
      ]) {
        crew.workerSeconds = s;
        expectDraws(_render(back), back, drawsOf(order), reason: 'at $s');
      }
    });

    test('1.9: the layer does not add the bob (it is added once)', () {
      for (final facing in WorkerFacing.values) {
        // Guard: A walking with bob <= -1.0, facing [facing], first in its
        // layer, so the first translate is its own.
        final s = _samples.firstWhere((s) {
          crew.workerSeconds = s;
          final a = expected(_a);
          final layer = a.layer == _back ? back : front;
          return a.pose == WorkerPose.walk &&
              a.bob <= -1.0 &&
              a.facing == facing &&
              layer.frames.first == a;
        });
        crew.workerSeconds = s;
        final a = expected(_a);
        final spy = _render(a.layer == _back ? back : front);
        final translate = spy.calls.firstWhere((c) => c.method == #translate);
        final why = '$facing at $s';
        final [dx as double, dy as double] = translate.args;
        expect(dx, closeTo(a.position.dx, 1e-9), reason: why);
        expect(dy, closeTo(a.position.dy + a.bob, 1e-9), reason: why);
      }
    });

    test('2.3: the sparkle goes right after its worker, on the side it '
        'faces', () {
      // (seconds, worker, its layer, facing, sparkle x offset)
      final cases = [
        (aP2 + 0.35, _a, front, WorkerFacing.left, -13.0),
        (bP3 + 0.35, _b, back, WorkerFacing.right, 13.0),
      ];
      for (final (s, id, layer, facing, dx) in cases) {
        crew.workerSeconds = s;
        final frame = expected(id);
        final why = '$id at $s';
        // Guards: hammering down with a sparkle, no bob, facing [facing].
        expect(frame.sparkle, isNotNull, reason: why);
        expect(frame.pose, WorkerPose.hammerDown, reason: why);
        expect(frame.bob, 0, reason: why);
        expect(frame.facing, facing, reason: why);
        expect(frame.layer, layer.layer, reason: why);

        final spy = _render(layer);
        final draws = [
          for (final f in layer.frames) (feet: f.position, frame: f),
        ];
        final sparkles = _sparklesOf(spy, draws);
        expect(sparkles, hasLength(1), reason: why);
        final (start, length) = _workerRuns(spy, [
          (feet: frame.position, frame: frame),
        ]).single;
        expect(spy.calls.indexOf(sparkles.single), start + length, reason: why);
        final center = sparkles.single.bounds!.center;
        expect(center.dx, closeTo(frame.position.dx + dx, 0.01), reason: why);
        expect(center.dy, closeTo(frame.position.dy - 15, 0.01), reason: why);
      }
    });

    test('4.1: roof worker 2 and its sparkle rise with the roof and the '
        'bounce', () {
      crew
        ..stage = BuildingStage.upperFloors
        ..workerSeconds = 1.25;
      // Guard: worker 2 hammering at R with a sparkle.
      expect(expected(WorkerId.roof2).sparkle, isNotNull);
      for (final (bounceY, feetY, sparkleY) in [
        (1.0, -79.2, -94.2),
        (1.05, -83.6, -98.6),
      ]) {
        crew.bounceY = bounceY;
        final why = 'bounceY $bounceY';
        final spy = _render(front);
        final draws = drawsOf([WorkerId.roof1, WorkerId.roof2, _b]);
        expectDraws(spy, front, draws, reason: why);
        final feet = feetOf(WorkerId.roof2);
        expect(feet.dx, closeTo(-8, 1e-6), reason: why);
        expect(feet.dy, closeTo(feetY, 1e-6), reason: why);
        final centers = [
          for (final c in _sparklesOf(spy, draws)) c.bounds!.center,
        ];
        expect(
          centers.where(
            (c) => (c.dx - 5).abs() <= 0.01 && (c.dy - sparkleY).abs() <= 0.01,
          ),
          hasLength(1),
          reason: '$why: sparkle of worker 2 at (5; $sparkleY)',
        );
      }
    });

    test('4.1: the three stages with roof workers draw them on the roof', () {
      expect(roofWorkerHeight(BuildingStage.lowerFloors), 56);
      expect(roofWorkerHeight(BuildingStage.upperFloors), 88);
      expect(roofWorkerHeight(BuildingStage.roofAndGlass), 84);
      crew.workerSeconds = 5.9;
      // Guard: A at P2 with a sparkle.
      expect(expected(_a).sparkle, isNotNull);
      for (final stage in _withRoof) {
        crew.stage = stage;
        for (final bounceY in [1.0, 1.05]) {
          crew.bounceY = bounceY;
          expectDraws(
            _render(front),
            front,
            drawsOf([WorkerId.roof1, WorkerId.roof2, _a]),
            reason: '$stage, bounceY $bounceY',
          );
        }
      }
    });

    test('nothing to draw: inaugurated and no stage make no call', () {
      for (final stage in [BuildingStage.inaugurated, null]) {
        crew.stage = stage;
        for (final reduceMotion in [false, true]) {
          crew.reduceMotion = reduceMotion;
          final why = '$stage, reduceMotion $reduceMotion';
          expect(_render(back).calls, isEmpty, reason: why);
          expect(_render(front).calls, isEmpty, reason: why);
        }
      }
    });
  });

  group('recorded figures (T18)', () {
    const keys = {WorkerPose.walk, WorkerPose.hammerUp};

    tearDown(() {
      back.onRemove();
      front.onRemove();
    });

    test('8.1: two figures, each recorded once and reused', () {
      crew.stage = BuildingStage.upperFloors;
      final firstSeen = {
        _back: <WorkerPose, Picture>{},
        _front: <WorkerPose, Picture>{},
      };
      for (final s in _samples) {
        crew.workerSeconds = s;
        for (final layer in [back, front]) {
          final frames = layer.frames;
          final spy = _render(layer);
          final pictures = layer.pictures;
          final why = '${layer.layer} at $s';
          expect(keys, containsAll(pictures.keys), reason: why);
          for (final MapEntry(:key, value: picture) in pictures.entries) {
            final first = firstSeen[layer.layer]!.putIfAbsent(
              key,
              () => picture,
            );
            expect(identical(picture, first), isTrue, reason: '$key, $why');
          }
          final draws = spy.calls.where((c) => c.method == #drawPicture);
          expect(draws, hasLength(frames.length), reason: why);
          for (final draw in draws) {
            expect(
              pictures.values.any((p) => identical(p, draw.args.first)),
              isTrue,
              reason: why,
            );
          }
          for (final shape in spy.shapes) {
            expect(_inSparkleRgb(shape), isTrue, reason: why);
          }
        }
      }
      expect(front.pictures.keys.toSet(), keys);
      expect(back.pictures, isNotEmpty);
    });

    test('8.1: nothing is recorded without workers', () {
      for (final stage in [BuildingStage.inaugurated, null]) {
        crew.stage = stage;
        for (final reduceMotion in [false, true]) {
          crew.reduceMotion = reduceMotion;
          for (final s in [0.0, 5.9, 11.95]) {
            crew.workerSeconds = s;
            _render(back);
            _render(front);
            final why = '$stage, reduceMotion $reduceMotion, at $s';
            expect(back.pictures, isEmpty, reason: why);
            expect(front.pictures, isEmpty, reason: why);
          }
        }
      }
    });

    test('8.1: onRemove releases the figures; a later render records new '
        'ones', () {
      crew.stage = BuildingStage.upperFloors;
      for (final s in _samples) {
        crew.workerSeconds = s;
        _render(front);
        if (front.pictures.length == 2) break;
      }
      final old = front.pictures.values.toList();
      expect(old, hasLength(2));

      front.onRemove();
      for (final picture in old) {
        expect(picture.debugDisposed, isTrue);
      }
      expect(front.pictures, isEmpty);

      for (final s in [1.25, 5.9]) {
        crew.workerSeconds = s;
        final draws = _render(front).calls
            .where((c) => c.method == #drawPicture)
            .toList();
        expect(draws, isNotEmpty, reason: 'at $s');
        for (final draw in draws) {
          final picture = draw.args.first! as Picture;
          expect(picture.debugDisposed, isFalse, reason: 'at $s');
          expect(old.any((p) => identical(p, picture)), isFalse);
        }
      }
    });

    // (description, guard on A's frame)
    final cases = <(String, bool Function(WorkerFrame))>[
      (
        'walking facing left with bob <= -1.0',
        (a) =>
            a.pose == WorkerPose.walk &&
            a.facing == WorkerFacing.left &&
            a.bob <= -1.0,
      ),
      (
        'walking facing right with bob <= -1.0',
        (a) =>
            a.pose == WorkerPose.walk &&
            a.facing == WorkerFacing.right &&
            a.bob <= -1.0,
      ),
      (
        'hammerUp facing left',
        (a) => a.pose == WorkerPose.hammerUp && a.facing == WorkerFacing.left,
      ),
      (
        'hammerDown with a sparkle facing left',
        (a) =>
            a.pose == WorkerPose.hammerDown &&
            a.sparkle != null &&
            a.facing == WorkerFacing.left,
      ),
    ];
    for (final (name, guard) in cases) {
      test('1.9 / 7.3: A $name looks the same as paintWorker', () async {
        // Guard: A's frame is the wanted one and A is alone in its layer.
        final s = _samples.firstWhere((s) {
          crew.workerSeconds = s;
          final a = expected(_a);
          final layer = a.layer == _back ? back : front;
          return guard(a) && layer.frames.length == 1;
        });
        crew.workerSeconds = s;
        final a = expected(_a);
        final layer = a.layer == _back ? back : front;
        final feet = a.position;
        final got = await WorkerPixels.ofPainter(layer.render, feet: feet);
        final want = await WorkerPixels.ofPainter((canvas) {
          paintWorker(canvas, feet, a);
          if (a.sparkle case final progress?) {
            paintSparkle(canvas, _sparkleCenter(feet, a.facing), progress);
          }
        }, feet: feet);

        final sign = a.facing == WorkerFacing.left ? -1.0 : 1.0;
        Offset point(double x, double y) =>
            Offset(sign * x * workerScale, y * workerScale + a.bob);
        final samples = [
          ...workerArmDownSamples,
          if (a.pose == WorkerPose.hammerUp) ...workerArmUpSamples,
        ];
        var opaque = 0;
        for (final (x, y) in samples) {
          final p = point(x, y);
          expect(got.atLayer(p), want.atLayer(p), reason: '($x; $y) at $s');
          if (want.atLayer(p) >> 24 == 0xFF) opaque++;
        }
        expect(opaque, greaterThan(samples.length ~/ 2), reason: 'opaque');
        final (sx, sy) = workerShadowOnlySample;
        final shadow = point(sx, sy);
        expect(got.atLayer(shadow) >> 24, closeTo(0x21, 2), reason: 'shadow');
        expect(want.atLayer(shadow) >> 24, closeTo(0x21, 2), reason: 'shadow');
        if (a.sparkle != null) {
          final center = _sparkleCenter(Offset.zero, a.facing);
          expect(want.atLayer(center) >> 24, greaterThan(0), reason: 'sparkle');
          expect(got.atLayer(center), want.atLayer(center), reason: 'sparkle');
        }
      });
    }
  });
}
