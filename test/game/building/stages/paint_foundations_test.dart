import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;

  setUp(() {
    canvas = SpyCanvas();
    paintFoundations(canvas);
    shapes = canvas.shapes.toList();
  });

  Iterable<Shape> withColor(Color c) => shapes.where((s) => s.color == argb(c));
  int firstIndexOf(Color c) => shapes.indexWhere((s) => s.color == argb(c));
  int lastIndexOf(Color c) => shapes.lastIndexWhere((s) => s.color == argb(c));

  test('new scene tokens match the design system', () {
    expect(SceneColors.concreteLight, const Color(0xFFE9DFD0));
    expect(SceneColors.concrete, const Color(0xFFD3C9BA));
    expect(SceneColors.concreteShadow, const Color(0xFFB9AF9F));
    expect(SceneColors.rebar, const Color(0xFFB65A2A));
  });

  test('1.1 paintStage(foundations) draws exactly paintFoundations', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.foundations);
    expectSameCalls(viaStage.calls, canvas.calls);
  });

  test('1.1 soil lot, no grass, stakes or pit', () {
    expect(
      withColor(SceneColors.soil)
          .where((s) => s.bounds == const Rect.fromLTRB(-64, -32, 64, 32)),
      isNotEmpty,
    );
    expect(withColor(SceneColors.soilStripe), isNotEmpty);
    for (final c in [
      SceneColors.lotGrass,
      SceneColors.lotGrassStripe,
      SceneColors.trunk,
      SceneColors.pit,
      SceneColors.pitWallLight,
      SceneColors.pitWallShadow,
    ]) {
      expect(withColor(c), isEmpty, reason: '$c');
    }
  });

  test('1.1 the slab covers the footprint and rests on the ground', () {
    final lotIndex = lastIndexOf(SceneColors.soilStripe);
    final slab = [
      SceneColors.concreteLight,
      SceneColors.concrete,
      SceneColors.concreteShadow,
    ];
    for (final c in slab) {
      expect(withColor(c), isNotEmpty, reason: '$c');
      expect(firstIndexOf(c), greaterThan(lotIndex), reason: '$c');
    }
    final union = [for (final c in slab) ...withColor(c)]
        .map((s) => s.bounds!)
        .reduce((a, b) => a.expandToInclude(b));
    expect(union.left, closeTo(-41.6, 0.01));
    expect(union.right, closeTo(41.6, 0.01));
    expect(union.bottom, closeTo(16, 0.01));
    final top = withColor(SceneColors.concrete).single.bounds!;
    expect(top.width, closeTo(83.2, 0.01));
    expect(top.height, closeTo(41.6, 0.01));
  });

  test('1.1 rebars stick out of the top of the slab', () {
    final topIndex = firstIndexOf(SceneColors.concrete);
    final top = withColor(SceneColors.concrete).single.bounds!;
    bool onTop(Offset p) =>
        (p.dx - top.center.dx).abs() / (top.width / 2) +
            (p.dy - top.center.dy).abs() / (top.height / 2) <
        1;
    final rebars = withColor(SceneColors.rebar).toList();
    expect(rebars.length, greaterThanOrEqualTo(4));
    expect(firstIndexOf(SceneColors.rebar), greaterThan(topIndex));
    for (final r in rebars) {
      final b = r.bounds!;
      expect(onTop(Offset(b.center.dx, b.bottom)), isTrue, reason: '$b');
      // Sticks out of the slab: at least 4 px above its own foot.
      expect(b.height, greaterThanOrEqualTo(4), reason: '$b');
    }
  });

  test('1.1 back fence before the slab, front fence last', () {
    final back = SpyCanvas();
    paintFenceBack(back);
    final front = SpyCanvas();
    paintFenceFront(front);
    final calls = canvas.calls;
    final slabStart = calls.indexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.concreteLight),
    );
    final lotEnd = calls.lastIndexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.soilStripe),
    );
    expectSameCalls(
      calls.sublist(lotEnd + 1, lotEnd + 1 + back.calls.length),
      back.calls,
    );
    expect(lotEnd + back.calls.length, lessThan(slabStart));
    final start = calls.length - front.calls.length;
    expectSameCalls(calls.sublist(start), front.calls);
  });

  test('1.3 same platform as the marked plot', () {
    final marked = SpyCanvas();
    paintPlotMarked(marked);
    for (final c in [SceneColors.plotSideLight, SceneColors.plotSideShadow]) {
      expect(
        withColor(c).map((s) => s.bounds).toList(),
        marked.shapes
            .where((s) => s.color == argb(c))
            .map((s) => s.bounds)
            .toList(),
        reason: '$c',
      );
    }
  });

  test('1.3 inside the framing box, with its real height', () {
    for (final s in shapes) {
      final b = s.bounds!;
      expect(b.left, greaterThanOrEqualTo(-64), reason: '$b');
      expect(b.right, lessThanOrEqualTo(64), reason: '$b');
      expect(b.top, greaterThanOrEqualTo(-136), reason: '$b');
      expect(b.bottom, lessThanOrEqualTo(34), reason: '$b');
      expect(s.paint!.style, PaintingStyle.fill);
    }
    expect(stageTopHeight(BuildingStage.foundations), realTopHeight(canvas));
    expect(stageTopHeight(BuildingStage.foundations), lessThanOrEqualTo(136));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
    expect(stageTopHeight(BuildingStage.excavation), 35);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintFoundations(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
