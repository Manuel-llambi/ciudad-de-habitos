import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';

import 'dart:math' as math;

import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/crane_component.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_layer_component.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart' as stages;

/// Records every call; keeps the pictures passed to `drawPicture`.
class SpyCanvas implements Canvas {
  final List<Invocation> calls = [];
  final List<Picture> pictures = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    if (invocation.memberName == #drawPicture) {
      pictures.add(invocation.positionalArguments.first as Picture);
    }
    return null;
  }
}

/// Mounts [building] in an empty [FlameGame] and waits until it is added.
Future<BuildingComponent> mountBuilding(
  WidgetTester tester,
  BuildingComponent building,
) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  game.add(building);
  await tester.runAsync(game.ready);
  return building;
}

/// The frames of both worker layers of [b], back layer first.
List<WorkerFrame> framesOf(BuildingComponent b) => [
  ...b.backWorkers.frames,
  ...b.frontWorkers.frames,
];

/// The layers of [b] hold exactly [ids], each once: their frames at the
/// building clock read now, or their still frames when [still].
void expectCrew(
  BuildingComponent b,
  List<WorkerId> ids, {
  bool still = false,
  String? reason,
}) {
  final frames = framesOf(b);
  final seconds = b.workerSeconds;
  expect(frames, hasLength(ids.length), reason: reason);
  for (final id in ids) {
    final expected = still ? workerStillFrame(id) : workerFrameAt(id, seconds);
    expect(
      frames.where((f) => f == expected),
      hasLength(1),
      reason: '$id ${reason ?? ''}',
    );
  }
}

const _ground = [WorkerId.groundA, WorkerId.groundB];
const _all = [
  WorkerId.groundA,
  WorkerId.groundB,
  WorkerId.roof1,
  WorkerId.roof2,
];

void main() {
  BuildingComponent building() => BuildingComponent(
    plot: const Plot(6, 7),
    stage: BuildingStage.plotMarked,
  );

  test('stands on the center of the plot diamond', () {
    final b = building();
    expect(b.position, Vector2(-32, 240));
    expect(b.plot, const Plot(6, 7));
    expect(b.stage, BuildingStage.plotMarked);
  });

  group('depth', () {
    late DecorPictures pictures;

    setUp(() => pictures = DecorPictures());
    tearDown(() => pictures.dispose());

    DecorComponent tree(double x, double y) =>
        DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures);

    test('sorts by the plot center, between decor behind and in front', () {
      final b = building();
      expect(b.priority, 15000);
      expect(tree(8, 8).priority, greaterThan(b.priority));
      expect(tree(6, 7).priority, lessThan(b.priority));
    });
  });

  test('1.1 holds its stage in the stage picture, also before mounting', () {
    final b = BuildingComponent(
      plot: const Plot(6, 7),
      stage: BuildingStage.structure,
    );
    expect(b.stage, BuildingStage.structure);
    expect(b.stagePicture.stage, BuildingStage.structure);
    b.showStage(BuildingStage.lowerFloors);
    expect(b.stage, BuildingStage.lowerFloors);
    expect(b.stagePicture.stage, BuildingStage.lowerFloors);
  });

  test('1.3 / 1.5 same position and depth for any stage', () {
    for (final initial in [null, BuildingStage.inaugurated]) {
      final b = BuildingComponent(plot: const Plot(6, 7), stage: initial);
      expect(b.position, Vector2(-32, 240));
      expect(b.priority, 15000);
      expect(b.stage, initial);
      for (final stage in BuildingStage.values) {
        b.showStage(stage);
        expect(b.position, Vector2(-32, 240));
        expect(b.priority, 15000);
      }
    }
  });

  testWidgets('1.1 mounted, the stage picture at (0, 0) between the workers', (
    tester,
  ) async {
    // inaugurated has no crane: the stage picture sits between the two
    // worker layers, which are always there.
    final b = await mountBuilding(
      tester,
      BuildingComponent(
        plot: const Plot(6, 7),
        stage: BuildingStage.inaugurated,
      ),
    );

    expect(b.children.toList(), [
      b.backWorkers,
      b.stagePicture,
      b.frontWorkers,
    ]);
    expect(b.stagePicture.position, Vector2.zero());

    final canvas = SpyCanvas();
    for (final stage in BuildingStage.values) {
      b.showStage(stage);
      expect(() => b.stagePicture.render(canvas), returnsNormally);
    }
    expect(canvas.pictures, hasLength(BuildingStage.values.length));
  });

  group('bounce', () {
    void near(Vector2 actual, double x, double y) {
      expect(actual.x, closeTo(x, 0.001), reason: '$actual');
      expect(actual.y, closeTo(y, 0.001), reason: '$actual');
    }

    testWidgets('2.1 scales the stage picture from the plot center', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.setBounce(1.012, 1.05);
      final picture = b.stagePicture;
      expect(picture.scale, Vector2(1.012, 1.05));
      near(picture.absolutePositionOf(Vector2(0, 0)), -32, 240);
      near(picture.absolutePositionOf(Vector2(0, -100)), -32, 135);
      near(picture.absolutePositionOf(Vector2(50, -100)), 18.6, 135);
    });

    testWidgets('2.1 only the picture bounces, not the container', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.setBounce(1.012, 1.05);
      expect(b.scale, Vector2(1, 1));
      expect(b.position, Vector2(-32, 240));
      expect(b.priority, 15000);
    });

    testWidgets('2.1 the bounce survives a stage change', (tester) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      final picture = b.stagePicture;
      b
        ..setBounce(1.012, 1.05)
        ..showStage(BuildingStage.lowerFloors);
      expect(identical(b.stagePicture, picture), isTrue);
      expect(b.stagePicture.scale, Vector2(1.012, 1.05));
    });

    testWidgets('2.5 (support) back to its normal size', (tester) async {
      final b = await mountBuilding(tester, building());
      b
        ..setBounce(1.012, 1.05)
        ..setBounce(1, 1);
      expect(b.stagePicture.scale == Vector2(1, 1), isTrue);
      near(b.stagePicture.absolutePositionOf(Vector2(0, -100)), -32, 140);
    });
  });

  group('crane', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    List<CraneComponent> cranesOf(BuildingComponent b) =>
        b.children.whereType<CraneComponent>().toList();

    testWidgets('6.3 only structure, lower and upper floors have a crane', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      for (final stage in [null, ...BuildingStage.values]) {
        b.showStage(stage);
        await settle(tester, b);
        final expected = stageHasCrane(stage) ? 1 : 0;
        expect(cranesOf(b), hasLength(expected), reason: '$stage');
        expect(b.crane == null, expected == 0, reason: '$stage');
      }
    });

    testWidgets('6.3 a crane from the start, or none', (tester) async {
      final withCrane = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.lowerFloors,
        ),
      );
      expect(cranesOf(withCrane), hasLength(1));
      expect(withCrane.crane, isNotNull);

      final without = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.roofAndGlass,
        ),
      );
      expect(cranesOf(without), isEmpty);
      expect(without.crane, isNull);
    });

    testWidgets('6.3 the same crane from structure to upper floors', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      final crane = b.crane!;
      b.setBoomAngle(12);
      for (final stage in [
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        expect(identical(b.crane, crane), isTrue, reason: '$stage');
        expect(b.crane!.jib.angle, closeTo(12 * math.pi / 180, 1e-9));
      }
      b.showStage(BuildingStage.roofAndGlass);
      await settle(tester, b);
      expect(b.crane, isNull);
      b.showStage(BuildingStage.upperFloors);
      await settle(tester, b);
      expect(identical(b.crane, crane), isFalse);
      expect(b.crane!.jib.angle, 0);
    });

    testWidgets('6.4 (support) setBoomAngle turns the jib, or does nothing', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      for (final stage in [
        null,
        BuildingStage.plotMarked,
        BuildingStage.roofAndGlass,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        final before = b.children.length;
        expect(() => b.setBoomAngle(12), returnsNormally);
        await settle(tester, b);
        expect(b.children.length, before);
      }
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      b.setBoomAngle(12);
      expect(b.crane!.jib.angle, closeTo(12 * math.pi / 180, 1e-9));
    });

    testWidgets('the crane is drawn before the stage and does not bounce', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      final order = b.children.toList();
      expect(order.indexOf(b.crane!), lessThan(order.indexOf(b.stagePicture)));
      final before = b.crane!.absolutePositionOf(Vector2(0, -100));
      b.setBounce(1.012, 1.05);
      expect(b.crane!.scale, Vector2(1, 1));
      expect(b.crane!.absolutePositionOf(Vector2(0, -100)), before);
    });
  });

  group('workers', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    List<WorkerLayerComponent> layersOf(BuildingComponent b) =>
        b.children.whereType<WorkerLayerComponent>().toList();

    /// Who the layers hold in [stage].
    List<WorkerId> crewOf(BuildingStage? stage) => switch (stage) {
      null || BuildingStage.inaugurated => const [],
      BuildingStage.plotMarked ||
      BuildingStage.excavation ||
      BuildingStage.foundations ||
      BuildingStage.structure => _ground,
      BuildingStage.lowerFloors ||
      BuildingStage.upperFloors ||
      BuildingStage.roofAndGlass => _all,
    };

    testWidgets('6.1 / 6.2 workers from plot marked to roof and glass', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      final back = b.backWorkers;
      final front = b.frontWorkers;
      for (final stage in [
        null,
        ...BuildingStage.values,
        BuildingStage.roofAndGlass,
        BuildingStage.inaugurated,
        BuildingStage.roofAndGlass,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        expect(layersOf(b), hasLength(2), reason: '$stage');
        expect(identical(b.backWorkers, back), isTrue, reason: '$stage');
        expect(identical(b.frontWorkers, front), isTrue, reason: '$stage');
        expect(b.children, containsAll([back, front]), reason: '$stage');
        expectCrew(b, crewOf(stage), reason: '$stage');
      }
    });

    testWidgets('6.1 / 6.2 workers from the start, or none', (tester) async {
      final withWorkers = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.excavation,
        ),
      );
      expect(layersOf(withWorkers), [
        withWorkers.backWorkers,
        withWorkers.frontWorkers,
      ]);
      expectCrew(withWorkers, _ground);

      for (final stage in [BuildingStage.inaugurated, null]) {
        final without = await mountBuilding(
          tester,
          BuildingComponent(plot: const Plot(6, 7), stage: stage),
        );
        expect(layersOf(without), [
          without.backWorkers,
          without.frontWorkers,
        ], reason: '$stage');
        expect(without.backWorkers.frames, isEmpty, reason: '$stage');
        expect(without.frontWorkers.frames, isEmpty, reason: '$stage');
      }
    });

    testWidgets('6.1 the same loop goes on between stages', (tester) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      final back = b.backWorkers;
      final front = b.frontWorkers;
      for (final stage in [
        BuildingStage.lowerFloors,
        BuildingStage.inaugurated,
        BuildingStage.roofAndGlass,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        expect(layersOf(b), [back, front], reason: '$stage');
      }
      expectCrew(b, _all);
    });

    testWidgets('3.1 / 3.2 the layers go behind and in front, no bounce', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      final children = b.children.toList();
      expect(children, [
        b.backWorkers,
        b.crane,
        b.stagePicture,
        b.frontWorkers,
      ]);
      expect([for (final c in children) c.priority], [-2, -1, 0, 1]);

      b.setBounce(1.012, 1.05);
      expect(b.backWorkers.scale, Vector2(1, 1));
      expect(b.frontWorkers.scale, Vector2(1, 1));

      for (final stage in [
        BuildingStage.plotMarked,
        BuildingStage.inaugurated,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        expect(b.children.toList(), [
          b.backWorkers,
          b.stagePicture,
          b.frontWorkers,
        ], reason: '$stage');
      }
    });

    test('the clock starts at 0', () {
      expect(building().workerSeconds, 0);
      expect(BuildingComponent(plot: const Plot(6, 7)).workerSeconds, 0);
    });

    testWidgets('the clock moves the workers on', (tester) async {
      final b = await mountBuilding(tester, building());
      final before = b.workerSeconds;
      b.update(0.5);
      expect(
        b.workerSeconds,
        closeTo((before + 0.5) % workerLoopSeconds, 1e-9),
      );
      expectCrew(b, _ground);
    });
  });

  group('reduce motion', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    testWidgets('8.2 reaches the current workers and the new ones', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      b.reduceMotion = true;
      void expectStill() {
        expect(b.backWorkers.frames, [workerStillFrame(WorkerId.groundB)]);
        expect(b.frontWorkers.frames, [workerStillFrame(WorkerId.groundA)]);
      }

      expectStill();
      b.update(0.5);
      expectStill();

      b.showStage(BuildingStage.inaugurated);
      await settle(tester, b);
      b.showStage(BuildingStage.roofAndGlass);
      await settle(tester, b);
      expectCrew(b, _all, still: true);
    });

    testWidgets('8.2 an empty plot passes it to its first workers', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(plot: const Plot(6, 7)),
      );
      b.reduceMotion = true;
      b.showStage(BuildingStage.plotMarked);
      await settle(tester, b);
      expectCrew(b, _ground, still: true);
    });

    testWidgets('8.2 turned off, new workers are born without it', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(plot: const Plot(6, 7)),
      );
      b.reduceMotion = true;
      b.reduceMotion = false;
      b.showStage(BuildingStage.plotMarked);
      await settle(tester, b);
      expectCrew(b, _ground);
    });
  });

  // Unmounted: no game runs update, so the clock holds absolute values.
  group('worker clock', () {
    BuildingComponent unmounted([BuildingStage? stage]) =>
        BuildingComponent(plot: const Plot(6, 7), stage: stage);

    test('1.7 no stage, the clock stays at 0', () {
      final b = unmounted();
      expect(b.workerSeconds, 0);
      b.update(5);
      expect(b.workerSeconds, 0);
    });

    test('1.7 back to no stage, the clock stays at 0', () {
      final b = unmounted(BuildingStage.plotMarked);
      b.showStage(null);
      b.update(5);
      expect(b.workerSeconds, 0);
    });

    test('1.7 the first workers start the loop at 0', () {
      final b = unmounted();
      b.showStage(BuildingStage.plotMarked);
      expect(b.backWorkers.frames, [workerFrameAt(WorkerId.groundA, 0)]);
      expect(b.frontWorkers.frames, [workerFrameAt(WorkerId.groundB, 0)]);
      final a = workerFrameAt(WorkerId.groundA, 0).position;
      expect(a.dx, closeTo(0, 1e-6));
      expect(a.dy, closeTo(-41.6, 1e-6));

      b.update(0.5);
      expect(b.workerSeconds, 0.5);
      expect(b.backWorkers.frames, [workerFrameAt(WorkerId.groundA, 0.5)]);
      expect(b.frontWorkers.frames, [workerFrameAt(WorkerId.groundB, 0.5)]);
    });

    test('5.2 a stage change does not reset the clock', () {
      final b = unmounted(BuildingStage.plotMarked);
      b.update(5.9);
      final s = b.workerSeconds;
      expect(s, 5.9);
      final a = workerFrameAt(WorkerId.groundA, s);
      expect(a.layer, WorkerLayer.front);
      expect(a.pose, isNot(WorkerPose.walk));

      const up = [
        BuildingStage.excavation,
        BuildingStage.foundations,
        BuildingStage.structure,
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
      ];
      for (final stage in [
        ...up,
        ...up.reversed.skip(1),
        BuildingStage.plotMarked,
      ]) {
        b.showStage(stage);
        expect(b.workerSeconds, s, reason: '$stage');
        expect(
          framesOf(b).where((f) => f == a),
          hasLength(1),
          reason: '$stage',
        );
      }
    });

    test('5.5 / 1.2 inaugurated stops the clock, a correction resumes it', () {
      final b = unmounted(BuildingStage.roofAndGlass);
      b.update(3);
      final s = b.workerSeconds;

      b.showStage(BuildingStage.inaugurated);
      b.update(5);
      expect(b.workerSeconds, s);

      b.showStage(BuildingStage.roofAndGlass);
      final frames = framesOf(b);
      expect(frames, hasLength(_all.length));
      for (final id in _all) {
        expect(
          frames.where((f) => f == workerFrameAt(id, s)),
          hasLength(1),
          reason: '$id',
        );
      }
      b.update(0.5);
      expect(b.workerSeconds, (s + 0.5) % workerLoopSeconds);
    });

    test('a large dt wraps the clock into the loop', () {
      for (final dt in [0.0, 3.0]) {
        final b = unmounted(BuildingStage.plotMarked);
        b.update(dt);
        final s = b.workerSeconds;
        b.update(100);
        expect(
          b.workerSeconds,
          closeTo((s + 100) % workerLoopSeconds, 1e-9),
          reason: 's = $s',
        );
        expect(b.workerSeconds, greaterThanOrEqualTo(0));
        expect(b.workerSeconds, lessThan(workerLoopSeconds));
      }
    });

    test('6.4 the clock runs on with reduce motion', () {
      final b = unmounted(BuildingStage.structure);
      b.update(3);
      final s = b.workerSeconds;
      b.reduceMotion = true;
      b.update(0.5);
      expect(b.workerSeconds, (s + 0.5) % workerLoopSeconds);
      expectCrew(b, _ground, still: true);

      b.reduceMotion = false;
      expect(b.workerSeconds, (s + 0.5) % workerLoopSeconds);
      expectCrew(b, _ground);
      expect(
        framesOf(b).where((f) => f == workerFrameAt(WorkerId.groundA, s)),
        isEmpty,
      );
    });
  });

  // Unmounted, as in `worker clock`: the clock holds absolute values, and
  // the first render after a change is the next call to the layers.
  group('roof workers', () {
    BuildingComponent unmounted(BuildingStage stage) =>
        BuildingComponent(plot: const Plot(6, 7), stage: stage);

    const roofIds = [WorkerId.roof1, WorkerId.roof2];

    /// Frames of the layers of [b] equal to the one of [id] at [seconds].
    Iterable<WorkerFrame> framesOfWorker(
      BuildingComponent b,
      WorkerId id,
      double seconds,
    ) => framesOf(b).where((f) => f == workerFrameAt(id, seconds));

    /// The worker whose frame at [seconds] is [frame].
    WorkerId idOf(WorkerFrame frame, double seconds) =>
        _all.singleWhere((id) => workerFrameAt(id, seconds) == frame);

    /// The `translate` of each worker [layer] draws, in drawing order.
    List<Offset> translatesOf(WorkerLayerComponent layer) {
      final spy = stages.SpyCanvas();
      layer.render(spy);
      return [
        for (final call in spy.calls.where((c) => c.method == #translate))
          Offset(call.args[0]! as double, call.args[1]! as double),
      ];
    }

    /// The i-th `translate` of the front layer is its i-th frame raised to
    /// the roof height of the current stage times the bounce (roof workers)
    /// or left on the ground (ground workers), plus its bob.
    void expectHeights(BuildingComponent b, {String? reason}) {
      final seconds = b.workerSeconds;
      final frames = b.frontWorkers.frames;
      final translates = translatesOf(b.frontWorkers);
      expect(translates, hasLength(frames.length), reason: reason);
      for (var i = 0; i < frames.length; i++) {
        final frame = frames[i];
        final id = idOf(frame, seconds);
        final lift = roofIds.contains(id)
            ? roofWorkerHeight(b.stage)! * b.bounceY
            : 0.0;
        final why = '$id ${reason ?? ''}';
        expect(translates[i].dx, closeTo(frame.position.dx, 1e-9), reason: why);
        expect(
          translates[i].dy,
          closeTo(frame.position.dy - lift + frame.bob, 1e-9),
          reason: why,
        );
      }
    }

    test('5.3 the roof workers join on the ground workers clock', () {
      final b = unmounted(BuildingStage.structure);
      b.update(2);
      expect(b.workerSeconds, 2);
      for (final id in roofIds) {
        expect(workerFrameAt(id, 2), isNot(workerFrameAt(id, 0)));
      }
      expectCrew(b, _ground);
      for (final id in roofIds) {
        expect(framesOfWorker(b, id, 2), isEmpty, reason: '$id');
      }

      b.showStage(BuildingStage.lowerFloors);
      expect(b.workerSeconds, 2);
      expectCrew(b, _all);
      for (final id in roofIds) {
        expect(
          b.frontWorkers.frames.where((f) => f == workerFrameAt(id, 2)),
          hasLength(1),
          reason: '$id',
        );
      }
      expectHeights(b);
    });

    test('5.4 the roof workers leave in the next render', () {
      final b = unmounted(BuildingStage.lowerFloors);
      b.update(2);
      final s = b.workerSeconds;
      expectCrew(b, _all);

      b.showStage(BuildingStage.structure);
      expectCrew(b, _ground);
      for (final id in roofIds) {
        expect(framesOfWorker(b, id, s), isEmpty, reason: '$id');
      }
      expect(
        translatesOf(b.frontWorkers),
        hasLength(b.frontWorkers.frames.length),
      );
      expectHeights(b);
    });

    test('5.5 inaugurated draws no workers in the next render', () {
      final b = unmounted(BuildingStage.roofAndGlass);
      b.update(2);
      expectCrew(b, _all);

      b.showStage(BuildingStage.inaugurated);
      for (final layer in [b.backWorkers, b.frontWorkers]) {
        expect(layer.frames, isEmpty, reason: '${layer.layer}');
        final spy = stages.SpyCanvas();
        layer.render(spy);
        expect(spy.calls, isEmpty, reason: '${layer.layer}');
      }
    });

    test('5.6 the roof workers stand on the current stage height', () {
      final b = unmounted(BuildingStage.lowerFloors);
      b.update(2);
      expect(b.bounceY, 1);
      for (final stage in [
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
        BuildingStage.upperFloors,
        BuildingStage.lowerFloors,
      ]) {
        b.showStage(stage);
        expectHeights(b, reason: '$stage');
        for (final id in roofIds) {
          expect(
            b.frontWorkers.frames.where((f) => f == workerFrameAt(id, 2)),
            hasLength(1),
            reason: '$id $stage',
          );
        }
      }
    });

    test('5.1 (support) a new building does not bounce', () {
      expect(BuildingComponent(plot: const Plot(6, 7)).bounceY, 1);
      expect(building().bounceY, 1);
    });

    test('5.1 (support) the roof workers follow the bounce, not the ground '
        'ones', () {
      for (final stage in [
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
      ]) {
        final b = unmounted(stage);
        b.update(2);
        final back = b.backWorkers.frames;
        final front = b.frontWorkers.frames;
        final backAtRest = translatesOf(b.backWorkers);
        final frontAtRest = translatesOf(b.frontWorkers);
        expectHeights(b, reason: '$stage at rest');

        b.setBounce(1.012, 1.05);
        expect(b.bounceY, 1.05, reason: '$stage');
        expect(b.stagePicture.scale, Vector2(1.012, 1.05), reason: '$stage');
        expect(b.backWorkers.scale, Vector2(1, 1), reason: '$stage');
        expect(b.frontWorkers.scale, Vector2(1, 1), reason: '$stage');
        expect(b.backWorkers.frames, back, reason: '$stage');
        expect(b.frontWorkers.frames, front, reason: '$stage');
        expectHeights(b, reason: '$stage bouncing');
        // Ground workers keep the args they had at rest, in both layers.
        expect(translatesOf(b.backWorkers), backAtRest, reason: '$stage');
        final frontBouncing = translatesOf(b.frontWorkers);
        for (var i = 0; i < front.length; i++) {
          final id = idOf(front[i], 2);
          if (roofIds.contains(id)) {
            expect(
              frontBouncing[i].dy,
              closeTo(
                frontAtRest[i].dy - roofWorkerHeight(stage)! * 0.05,
                1e-9,
              ),
              reason: '$id $stage',
            );
          } else {
            expect(frontBouncing[i], frontAtRest[i], reason: '$id $stage');
          }
        }

        b.setBounce(1, 1);
        expect(b.bounceY, 1, reason: '$stage');
        expect(translatesOf(b.backWorkers), backAtRest, reason: '$stage');
        expect(translatesOf(b.frontWorkers), frontAtRest, reason: '$stage');
        expect(b.backWorkers.frames, back, reason: '$stage');
        expect(b.frontWorkers.frames, front, reason: '$stage');
      }
    });
  });
}
