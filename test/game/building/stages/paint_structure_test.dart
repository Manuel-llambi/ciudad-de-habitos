import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_structure.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;

  setUp(() {
    canvas = SpyCanvas();
    paintStructure(canvas);
    shapes = canvas.shapes.toList();
  });

  Iterable<Shape> withColor(Color c) => shapes.where((s) => s.color == argb(c));
  int firstIndexOf(Color c) => shapes.indexWhere((s) => s.color == argb(c));

  const concreteColors = [
    SceneColors.concreteLight,
    SceneColors.concrete,
    SceneColors.concreteShadow,
  ];
  const steelColors = [
    SceneColors.steelLight,
    SceneColors.steel,
    SceneColors.steelShadow,
  ];

  test('new scene tokens match the design system', () {
    expect(SceneColors.steelLight, const Color(0xFFB7C2CA));
    expect(SceneColors.steel, const Color(0xFF9AA7B1));
    expect(SceneColors.steelShadow, const Color(0xFF7F8E9A));
  });

  test('1.1 paintStage(structure) draws exactly paintStructure', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.structure);
    expectSameCalls(viaStage.calls, canvas.calls);
  });

  test('1.1 palette: no grass, stakes, pit, rebar or crane colors', () {
    final allowed = {
      SceneColors.plotSideLight,
      SceneColors.plotSideShadow,
      SceneColors.soil,
      SceneColors.soilStripe,
      ...concreteColors,
      ...steelColors,
      SceneColors.cream,
      SceneColors.fenceShadow,
      SceneColors.orange,
      SceneColors.fenceCapShadow,
    }.map(argb).toSet();
    const crane = [
      Color(0xFFFFD45E),
      Color(0xFFFFC83D),
      Color(0xFFE0A820),
      Color(0xFF8A7F73),
      Color(0xFF554C43),
    ];
    for (final s in shapes) {
      expect(allowed, contains(s.color), reason: '${s.paint!.color}');
      expect(crane.map(argb), isNot(contains(s.color)));
      expect(s.paint!.style, PaintingStyle.fill);
    }
  });

  test('1.1 soil lot and the same slab as the foundations', () {
    expect(
      withColor(SceneColors.soil)
          .where((s) => s.bounds == const Rect.fromLTRB(-64, -32, 64, 32)),
      isNotEmpty,
    );
    final foundations = SpyCanvas();
    paintFoundations(foundations);
    bool isConcrete(Shape s) => concreteColors.map(argb).contains(s.color);
    expectSameCalls(
      shapes.where(isConcrete).toList(),
      foundations.shapes.where(isConcrete).toList(),
    );
    expect(
      shapes.indexWhere(isConcrete),
      greaterThan(
        shapes.lastIndexWhere((s) => s.color == argb(SceneColors.soilStripe)),
      ),
    );
  });

  test('1.1 steel frame two levels high inside the footprint', () {
    final slabEnd = shapes.lastIndexWhere(
      (s) => concreteColors.map(argb).contains(s.color),
    );
    for (final c in steelColors) {
      expect(withColor(c), isNotEmpty, reason: '$c');
      expect(firstIndexOf(c), greaterThan(slabEnd), reason: '$c');
    }
    final union = [for (final c in steelColors) ...withColor(c)]
        .map((s) => s.bounds!)
        .reduce((a, b) => a.expandToInclude(b));
    expect(union.left, greaterThanOrEqualTo(-41.6 - 0.01));
    expect(union.right, lessThanOrEqualTo(41.6 + 0.01));
    final slabTop = withColor(SceneColors.concrete).single.bounds!.top;
    expect(union.top, lessThanOrEqualTo(slabTop - 28));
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
    }
    final height = stageTopHeight(BuildingStage.structure);
    expect(height, realTopHeight(canvas));
    expect(height, lessThanOrEqualTo(136));
    expect(height, greaterThan(stageTopHeight(BuildingStage.foundations)));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
    expect(stageTopHeight(BuildingStage.excavation), 35);
    expect(stageTopHeight(BuildingStage.foundations), 35);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintStructure(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
