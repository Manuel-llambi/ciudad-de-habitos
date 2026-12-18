import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_roof_and_glass.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

/// Index in [calls] where [part] starts as a contiguous run, or -1.
int indexOfRun(List<Shape> calls, List<Shape> part, [int from = 0]) {
  bool same(Shape a, Shape b) =>
      a.method == b.method &&
      a.paint?.color == b.paint?.color &&
      a.bounds == b.bounds;
  for (var i = from; i + part.length <= calls.length; i++) {
    var ok = true;
    for (var j = 0; j < part.length && ok; j++) {
      ok = same(calls[i + j], part[j]);
    }
    if (ok) return i;
  }
  return -1;
}

List<Shape> callsOf(void Function(Canvas) paint) {
  final spy = SpyCanvas();
  paint(spy);
  return spy.calls;
}

void main() {
  late List<Shape> calls;
  late List<Shape> shapes;
  late double s;
  late int glassEnd;
  late int scaffoldStart;

  setUp(() {
    calls = callsOf(paintRoofAndGlass);
    shapes = calls.where((c) => c.paint != null).toList();
    s =
        16 -
        shapes
            .firstWhere((x) => x.color == argb(SceneColors.concrete))
            .bounds!
            .bottom;
    final glass = callsOf((c) => paintGlassWindows(c, 5));
    glassEnd = indexOfRun(calls, glass) + glass.length;
    scaffoldStart = indexOfRun(calls, callsOf((c) => paintScaffold(c, 5)));
  });

  Iterable<Shape> withColor(Color c) => shapes.where((x) => x.color == argb(c));

  /// The hastial: first call after the windows.
  Shape gable() => calls[glassEnd];

  /// Roof calls: between the windows and the scaffold, except the gable.
  List<Shape> roof() => calls.sublist(glassEnd + 1, scaffoldStart);

  Rect union(Iterable<Shape> list) =>
      list.map((x) => x.bounds!).reduce((a, b) => a.expandToInclude(b));

  test('new scene tokens match the design system', () {
    expect(SceneColors.glassLight, const Color(0xFF8EC5D6));
    expect(SceneColors.glassShadow, const Color(0xFF7BB0C2));
    expect(SceneColors.glassFrameShadow, const Color(0xFFF6E6CF));
    expect(SceneColors.glassReflection, const Color(0xFFC9E7EF));
    expect(SceneColors.roofShadow, const Color(0xFFD9701A));
    expect(SceneColors.roofEdge, const Color(0xFFC8630F));
    expect(SceneColors.roofTileRow, const Color(0x73E9741A));
    expect(SceneColors.roofRidge, const Color(0xFFE2691A));
  });

  test('1.1 paintStage(roofAndGlass) draws exactly paintRoofAndGlass', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.roofAndGlass);
    expectSameCalls(viaStage.calls, calls);
  });

  test('1.1 palette', () {
    final allowed = {
      SceneColors.plotSideLight,
      SceneColors.plotSideShadow,
      SceneColors.soil,
      SceneColors.soilStripe,
      SceneColors.soilDark,
      SceneColors.concreteLight,
      SceneColors.concrete,
      SceneColors.concreteShadow,
      SceneColors.wallLight,
      SceneColors.wallShadow,
      SceneColors.wallLineLight,
      SceneColors.wallLineShadow,
      SceneColors.plinthLight,
      SceneColors.plinthShadow,
      SceneColors.cream,
      SceneColors.glassFrameShadow,
      SceneColors.glassLight,
      SceneColors.glassShadow,
      SceneColors.glassReflection,
      SceneColors.orange,
      SceneColors.roofTileRow,
      SceneColors.scaffoldPlankShadow,
      SceneColors.scaffoldPole,
      SceneColors.fenceShadow,
      SceneColors.fenceCapShadow,
    }.map(argb).toSet();
    const forbidden = [
      Color(0xFF5A4638),
      Color(0xFF4A382C),
      Color(0xFFFFD45E),
      Color(0xFFFFC83D),
      Color(0xFFE0A820),
      Color(0xFF8A7F73),
      Color(0xFF554C43),
    ];
    for (final x in shapes) {
      expect(allowed, contains(x.color), reason: '${x.paint!.color}');
      expect(forbidden.map(argb), isNot(contains(x.color)));
      expect(x.paint!.style, PaintingStyle.fill);
    }
  });

  test('1.1 lot, the foundation slab only, then five floors of wall', () {
    expect(
      withColor(SceneColors.soil)
          .where((x) => x.bounds == const Rect.fromLTRB(-64, -32, 64, 32)),
      isNotEmpty,
    );
    final concreteArgb = [
      SceneColors.concreteLight,
      SceneColors.concrete,
      SceneColors.concreteShadow,
    ].map(argb).toSet();
    bool isConcrete(Shape x) => concreteArgb.contains(x.color);
    final foundations = SpyCanvas();
    paintFoundations(foundations);
    expectSameCalls(
      shapes.where(isConcrete).toList(),
      foundations.shapes.where(isConcrete).toList(),
    );
    final slabEnd = calls.lastIndexWhere(
      (c) => c.paint != null && isConcrete(c),
    );
    final walls = callsOf((c) => paintWalls(c, 5));
    final wallsStart = indexOfRun(calls, walls);
    expect(wallsStart, greaterThan(slabEnd));
    final glass = callsOf((c) => paintGlassWindows(c, 5));
    expect(indexOfRun(calls, glass), wallsStart + walls.length);
  });

  test('1.1 the gable on the right face', () {
    expect(gable().color, argb(SceneColors.wallShadow));
    final b = gable().bounds!;
    expect(b.left, closeTo(0, 0.01));
    expect(b.right, closeTo(41.6, 0.01));
    expect(b.top, closeTo(-99.4 - s, 0.01));
    expect(b.bottom, closeTo(-64 - s, 0.01));
  });

  test('1.1 the front roof slope up to the ridge, without eaves', () {
    final b = union(roof());
    expect(b.left, closeTo(-41.6, 0.01));
    expect(b.right, closeTo(20.8, 0.01));
    expect(b.top, closeTo(-120.2 - s, 0.01));
    expect(b.bottom, closeTo(-64 - s, 0.01));
  });

  test('1.1 rafters reach the ridge, before any tile', () {
    final r = roof();
    final firstTile = r.indexWhere(
      (x) =>
          x.color == argb(SceneColors.orange) ||
          x.color == argb(SceneColors.roofTileRow),
    );
    final wood = [
      for (var i = 0; i < r.length; i++)
        if (r[i].color == argb(SceneColors.soil) ||
            r[i].color == argb(SceneColors.soilDark))
          i,
    ];
    expect(
      wood.where((i) => r[i].color == argb(SceneColors.soilDark)),
      isNotEmpty,
    );
    expect(
      wood.where((i) => r[i].color == argb(SceneColors.soil)).length,
      greaterThanOrEqualTo(3),
    );
    expect(wood.last, lessThan(firstTile));
    expect(union([for (final i in wood) r[i]]).top, closeTo(-120.2 - s, 0.01));
  });

  test('1.1 tiles cover the lower half only, no ridge', () {
    final tiles = roof().where(
      (x) =>
          x.color == argb(SceneColors.orange) ||
          x.color == argb(SceneColors.roofTileRow),
    );
    expect(tiles.where((x) => x.color == argb(SceneColors.orange)), isNotEmpty);
    expect(
      tiles.where((x) => x.color == argb(SceneColors.roofTileRow)),
      isNotEmpty,
    );
    final b = union(tiles);
    expect(b.left, closeTo(-41.6, 0.01));
    expect(b.bottom, closeTo(-64 - s, 0.01));
    for (final x in tiles) {
      expect(x.bounds!.top, greaterThanOrEqualTo(-102.5 - s - 0.01));
    }
    expect(withColor(SceneColors.roofRidge), isEmpty);
  });

  test('1.1 scaffold after the roof, front fence last', () {
    final front = callsOf(paintFenceFront);
    final scaffold = callsOf((c) => paintScaffold(c, 5));
    expect(scaffoldStart, greaterThan(glassEnd));
    expect(scaffoldStart + scaffold.length, calls.length - front.length);
    expectSameCalls(calls.sublist(calls.length - front.length), front);
    final back = callsOf(paintFenceBack);
    final lotEnd = calls.lastIndexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.soilStripe),
    );
    expectSameCalls(calls.sublist(lotEnd + 1, lotEnd + 1 + back.length), back);
  });

  test('1.3 same platform as the marked plot', () {
    final marked = SpyCanvas();
    paintPlotMarked(marked);
    for (final c in [SceneColors.plotSideLight, SceneColors.plotSideShadow]) {
      expect(
        withColor(c).map((x) => x.bounds).toList(),
        marked.shapes
            .where((x) => x.color == argb(c))
            .map((x) => x.bounds)
            .toList(),
      );
    }
  });

  test('1.3 inside the framing box, the ridge is the highest point', () {
    for (final x in shapes) {
      final b = x.bounds!;
      expect(b.left, greaterThanOrEqualTo(-64), reason: '$b');
      expect(b.right, lessThanOrEqualTo(64), reason: '$b');
      expect(b.top, greaterThanOrEqualTo(-136), reason: '$b');
      expect(b.bottom, lessThanOrEqualTo(34), reason: '$b');
    }
    expect(union(shapes).top, closeTo(-120.2 - s, 0.01));
    final spy = SpyCanvas()..calls.addAll(calls);
    final height = stageTopHeight(BuildingStage.roofAndGlass);
    expect(height, realTopHeight(spy));
    expect(height, lessThanOrEqualTo(136));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
    expect(stageTopHeight(BuildingStage.excavation), 35);
    expect(stageTopHeight(BuildingStage.foundations), 35);
    expect(stageTopHeight(BuildingStage.structure), 60);
    expect(stageTopHeight(BuildingStage.lowerFloors), 92);
    expect(stageTopHeight(BuildingStage.upperFloors), 124);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintRoofAndGlass(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
