import 'dart:io';
import 'dart:ui';

import 'package:ciudad_de_habitos/game/building/workers_component.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

/// The calls of one [paintWorker].
List<Shape> workerCalls(Offset feet, WorkerPose pose) =>
    callsOf((c) => paintWorker(c, feet, pose))
        .where((s) => s.paint != null)
        .toList();

/// Union of the bounds of [shapes].
Rect union(Iterable<Shape> shapes) =>
    shapes.map((s) => s.bounds!).reduce((a, b) => a.expandToInclude(b));

Iterable<Shape> inColors(List<Shape> shapes, List<Color> colors) {
  final set = colors.map(argb).toSet();
  return shapes.where((s) => set.contains(s.color));
}

const helmet = [
  SceneColors.workerHelmetLight,
  SceneColors.workerHelmet,
  SceneColors.workerHelmetShadow,
];
const pants = [SceneColors.workerPants, SceneColors.workerPantsShadow];

void main() {
  const feet = Offset(10, 20);

  test('6.1 pose a: a 9 x 12 figure standing on its feet', () {
    final calls = workerCalls(feet, WorkerPose.a);
    final figure = union(calls);
    expect(figure.width, closeTo(9, 0.01));
    expect(figure.height, closeTo(12, 0.01));
    expect(figure.bottom, closeTo(20, 0.01));
    expect(figure.center.dx, closeTo(10, 0.01));
    for (final colors in [
      helmet,
      [SceneColors.orange, SceneColors.workerVestShadow],
      [SceneColors.cream],
      [SceneColors.workerSkinLight, SceneColors.workerSkinShadow],
      pants,
      [SceneColors.workerInk],
    ]) {
      expect(inColors(calls, colors), isNotEmpty, reason: '$colors');
    }
  });

  test('6.1 pose b: 12 x 18, the same body 1 px up, hammer on top', () {
    final a = workerCalls(feet, WorkerPose.a);
    final b = workerCalls(feet, WorkerPose.b);
    final figure = union(b);
    expect(figure.width, closeTo(12, 0.01));
    expect(figure.height, closeTo(18, 0.01));
    expect(figure.bottom, closeTo(19, 0.01));
    for (final colors in [helmet, pants]) {
      final inA = inColors(a, colors).toList();
      final inB = inColors(b, colors).toList();
      expect(inB, hasLength(inA.length), reason: '$colors');
      for (var i = 0; i < inA.length; i++) {
        expect(inB[i].color, inA[i].color);
        final moved = inA[i].bounds!.shift(const Offset(0, -1));
        expect(inB[i].bounds!.left, closeTo(moved.left, 0.01));
        expect(inB[i].bounds!.top, closeTo(moved.top, 0.01));
        expect(inB[i].bounds!.right, closeTo(moved.right, 0.01));
        expect(inB[i].bounds!.bottom, closeTo(moved.bottom, 0.01));
      }
    }
    final helmetTop = union(inColors(b, helmet)).top;
    expect(
      inColors(b, [
        SceneColors.workerInk,
      ]).any((s) => s.bounds!.top < helmetTop),
      isTrue,
    );
  });

  test('palette: worker material only, fill only', () {
    final allowed = {
      ...helmet,
      SceneColors.orange,
      SceneColors.workerVestShadow,
      SceneColors.cream,
      SceneColors.workerSkinLight,
      SceneColors.workerSkinShadow,
      ...pants,
      SceneColors.workerInk,
    }.map(argb).toSet();
    for (final pose in WorkerPose.values) {
      for (final s in workerCalls(feet, pose)) {
        expect(allowed, contains(s.color), reason: '$pose');
        expect(s.paint!.style, PaintingStyle.fill);
      }
    }
  });

  test('6.5 the jump is only vertical: the pants keep their x center', () {
    for (final f in [feet, ...workerFeet]) {
      final a = union(inColors(workerCalls(f, WorkerPose.a), pants));
      final b = union(inColors(workerCalls(f, WorkerPose.b), pants));
      expect(b.center.dx, closeTo(a.center.dx, 0.01));
      expect(b.center.dy, closeTo(a.center.dy - 1, 0.01));
    }
  });

  test('6.1 two feet in front of the footprint, apart in pose b', () {
    expect(workerFeet, hasLength(2));
    for (final f in workerFeet) {
      final u = ((f.dy + 32) / 16 + f.dx / 32) / 2;
      final v = ((f.dy + 32) / 16 - f.dx / 32) / 2;
      expect(u, inInclusiveRange(0, 2), reason: '$f');
      expect(v, inInclusiveRange(0, 2), reason: '$f');
      expect(u >= 1.5 || v >= 1.5, isTrue, reason: '$f');
    }
    final first = union(workerCalls(workerFeet[0], WorkerPose.b));
    final second = union(workerCalls(workerFeet[1], WorkerPose.b));
    expect(first.overlaps(second), isFalse);
  });

  Future<(FlameGame, WorkersComponent)> mountWorkers(
    WidgetTester tester,
  ) async {
    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() => game.loaded);
    final workers = WorkersComponent();
    game.add(workers);
    await tester.runAsync(game.ready);
    return (game, workers);
  }

  /// Height of the figure drawn around each foot by [workers].
  List<double> figureHeights(WorkersComponent workers) {
    final spy = SpyCanvas();
    workers.render(spy);
    return [
      for (final f in workerFeet)
        union(spy.shapes.where((s) => (s.bounds!.center.dx - f.dx).abs() < 10))
            .height,
    ];
  }

  testWidgets('6.1 the component alternates the pose every half second', (
    tester,
  ) async {
    final (game, workers) = await mountWorkers(tester);
    expect(workers.pose, WorkerPose.a);
    game.update(0.5);
    expect(workers.pose, WorkerPose.b);
    for (final h in figureHeights(workers)) {
      expect(h, closeTo(18, 0.01));
    }
    game.update(0.5);
    expect(workers.pose, WorkerPose.a);
    for (final h in figureHeights(workers)) {
      expect(h, closeTo(12, 0.01));
    }
  });

  testWidgets('6.5 nobody walks: position and feet stay after 10 s', (
    tester,
  ) async {
    final (game, workers) = await mountWorkers(tester);
    final feetBefore = [...workerFeet];
    for (var i = 0; i < 100; i++) {
      game.update(0.1);
    }
    expect(workers.position, Vector2.zero());
    expect(workerFeet, feetBefore);
  });

  group('reduce motion', () {
    testWidgets('8.2 the workers stay still in pose a', (tester) async {
      final (game, workers) = await mountWorkers(tester);
      workers.reduceMotion = true;
      // Accumulated 0.5, 1.5 and 10.5 s: pose b without reduce motion.
      for (final dt in [0.5, 1.0, 9.0]) {
        game.update(dt);
        expect(workers.pose, WorkerPose.a);
        for (final h in figureHeights(workers)) {
          expect(h, closeTo(12, 0.01));
        }
      }
    });

    testWidgets('8.2 without reduce motion they still alternate', (
      tester,
    ) async {
      final (game, workers) = await mountWorkers(tester);
      workers.reduceMotion = false;
      game.update(0.5);
      expect(workers.pose, WorkerPose.b);
    });

    testWidgets('8.2 turning it off resumes the loop where its time is', (
      tester,
    ) async {
      final (game, workers) = await mountWorkers(tester);
      workers.reduceMotion = true;
      game.update(0.5);
      expect(workers.pose, WorkerPose.a);
      workers.reduceMotion = false;
      expect(workers.pose, WorkerPose.b);
      workers.reduceMotion = true;
      expect(workers.pose, WorkerPose.a);
    });
  });

  test('1.3 both poses fit the framing', () {
    for (final f in workerFeet) {
      for (final pose in WorkerPose.values) {
        final b = union(workerCalls(f, pose));
        expect(b.left, greaterThanOrEqualTo(-64), reason: '$f $pose');
        expect(b.right, lessThanOrEqualTo(64), reason: '$f $pose');
        expect(b.top, greaterThanOrEqualTo(-136), reason: '$f $pose');
        expect(b.bottom, lessThanOrEqualTo(34), reason: '$f $pose');
      }
    }
  });

  test('worker tokens match the design system', () {
    expect(SceneColors.workerHelmetLight, const Color(0xFFFFD45E));
    expect(SceneColors.workerHelmet, const Color(0xFFFFC83D));
    expect(SceneColors.workerHelmetShadow, const Color(0xFFE0A820));
    expect(SceneColors.workerVestShadow, const Color(0xFFD9701A));
    expect(SceneColors.workerSkinLight, const Color(0xFFF0B98D));
    expect(SceneColors.workerSkinShadow, const Color(0xFFD99A6C));
    expect(SceneColors.workerPants, const Color(0xFF7A6F63));
    expect(SceneColors.workerPantsShadow, const Color(0xFF5E554B));
    expect(SceneColors.workerInk, const Color(0xFF2B231D));

    expect(SceneColors.workerHelmetLight, SceneColors.craneLight);
    expect(SceneColors.workerHelmet, SceneColors.crane);
    expect(SceneColors.workerHelmetShadow, SceneColors.craneShadow);
    expect(SceneColors.workerVestShadow, SceneColors.fenceCapShadow);
    expect(SceneColors.workerPants, SceneColors.scaffoldPole);
    expect(SceneColors.workerInk, SceneColors.lampPost);
  });

  test('aliased worker tokens do not repeat their literal', () {
    final lines = File('lib/game/terrain/scene_colors.dart').readAsLinesSync();
    for (final literal in [
      '0xFFFFD45E',
      '0xFFFFC83D',
      '0xFFE0A820',
      '0xFFD9701A',
      '0xFF7A6F63',
      '0xFF2B231D',
    ]) {
      expect(
        lines.where((l) => l.contains(literal)),
        hasLength(1),
        reason: literal,
      );
    }
  });

  test('6.1 workerPoseAt alternates a and b every half second', () {
    for (final s in [0.0, 0.49, 1.0, 1.49, 10.0]) {
      expect(workerPoseAt(s), WorkerPose.a, reason: '$s');
    }
    for (final s in [0.5, 0.99, 1.5, 10.5]) {
      expect(workerPoseAt(s), WorkerPose.b, reason: '$s');
    }
  });
}
