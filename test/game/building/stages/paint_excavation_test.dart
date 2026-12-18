import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_excavation.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

/// Same method, color and bounds, call by call.
void expectSameCalls(List<Shape> actual, List<Shape> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; i++) {
    expect(actual[i].method, expected[i].method, reason: 'call $i');
    expect(actual[i].paint?.color, expected[i].paint?.color, reason: '$i');
    expect(actual[i].bounds, expected[i].bounds, reason: 'call $i');
  }
}

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;

  setUp(() {
    canvas = SpyCanvas();
    paintExcavation(canvas);
    shapes = canvas.shapes.toList();
  });

  Iterable<Shape> withColor(Color c) => shapes.where((s) => s.color == argb(c));
  int firstIndexOf(Color c) => shapes.indexWhere((s) => s.color == argb(c));
  int lastIndexOf(Color c) => shapes.lastIndexWhere((s) => s.color == argb(c));

  test('new scene tokens match the design system', () {
    expect(SceneColors.soil, const Color(0xFFE6CDA4));
    expect(SceneColors.soilStripe, const Color(0xFFDEC297));
    expect(SceneColors.soilDark, const Color(0xFFC9A06C));
    expect(SceneColors.pit, const Color(0xFFA57C54));
    expect(SceneColors.pitWallLight, const Color(0xFFB98F5F));
    expect(SceneColors.pitWallShadow, const Color(0xFF9E7647));
    expect(SceneColors.fenceShadow, const Color(0xFFEBD9BE));
    expect(SceneColors.fenceCapShadow, const Color(0xFFD9701A));
  });

  test('1.1 paintStage(excavation) draws exactly paintExcavation', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.excavation);
    expectSameCalls(viaStage.calls, canvas.calls);
  });

  test('1.1 soil lot with stripes, no grass, stakes or sign', () {
    final lots = withColor(SceneColors.soil).where((s) {
      final b = s.bounds!;
      return (b.left + 64).abs() < 0.01 &&
          (b.top + 32).abs() < 0.01 &&
          (b.right - 64).abs() < 0.01 &&
          (b.bottom - 32).abs() < 0.01;
    });
    expect(lots, isNotEmpty);
    expect(withColor(SceneColors.soilStripe), isNotEmpty);
    expect(withColor(SceneColors.lotGrass), isEmpty);
    expect(withColor(SceneColors.lotGrassStripe), isEmpty);
    expect(withColor(SceneColors.trunk), isEmpty);
  });

  test('1.1 pit and mounds inside the plot, after the lot', () {
    final lotIndex = lastIndexOf(SceneColors.soilStripe);
    for (final c in [
      SceneColors.pit,
      SceneColors.pitWallLight,
      SceneColors.pitWallShadow,
      SceneColors.soilDark,
    ]) {
      expect(withColor(c), isNotEmpty, reason: '$c');
      expect(firstIndexOf(c), greaterThan(lotIndex), reason: '$c');
      for (final s in withColor(c)) {
        expect(outlineInsideDiamond(s), isTrue, reason: '$c ${s.bounds}');
      }
    }
  });

  test('1.1 the fence is drawn after the pit, with its own calls', () {
    final fence = SpyCanvas();
    paintFence(fence);
    final fenceCalls = fence.calls;
    final start = canvas.calls.length - fenceCalls.length;
    expectSameCalls(canvas.calls.sublist(start), fenceCalls);
    final pitEnd = canvas.calls.lastIndexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.pit),
    );
    expect(start, greaterThan(pitEnd));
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
    expect(stageTopHeight(BuildingStage.excavation), realTopHeight(canvas));
    expect(stageTopHeight(BuildingStage.excavation), lessThanOrEqualTo(136));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintExcavation(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
