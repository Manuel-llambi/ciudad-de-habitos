import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_lower_floors.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;
  late double s;

  setUp(() {
    canvas = SpyCanvas();
    paintLowerFloors(canvas);
    shapes = canvas.shapes.toList();
    s =
        16 -
        shapes
            .firstWhere((x) => x.color == argb(SceneColors.concrete))
            .bounds!
            .bottom;
  });

  Iterable<Shape> withColor(Color c) => shapes.where((x) => x.color == argb(c));
  int firstIndexOf(Color c) => shapes.indexWhere((x) => x.color == argb(c));
  int lastIndexOf(Color c) => shapes.lastIndexWhere((x) => x.color == argb(c));

  final concreteArgb = [
    SceneColors.concreteLight,
    SceneColors.concrete,
    SceneColors.concreteShadow,
  ].map(argb).toSet();
  final steelArgb = [
    SceneColors.steelLight,
    SceneColors.steel,
    SceneColors.steelShadow,
  ].map(argb).toSet();
  bool isConcrete(Shape x) => concreteArgb.contains(x.color);

  /// Indices of the concrete calls: the slab first, then the floor slab.
  List<int> concreteIndices() => [
    for (var i = 0; i < shapes.length; i++)
      if (isConcrete(shapes[i])) i,
  ];

  test('new scene tokens match the design system', () {
    expect(SceneColors.wallLight, const Color(0xFFFFE3C7));
    expect(SceneColors.wallShadow, const Color(0xFFF0C195));
    expect(SceneColors.wallLineLight, const Color(0xFFF1D0AC));
    expect(SceneColors.wallLineShadow, const Color(0xFFDDAD7E));
    expect(SceneColors.plinthLight, const Color(0xFFE8A66A));
    expect(SceneColors.plinthShadow, const Color(0xFFD18C52));
    expect(SceneColors.windowOpenLight, const Color(0xFF5A4638));
    expect(SceneColors.windowOpenShadow, const Color(0xFF4A382C));
    expect(SceneColors.scaffoldPlankShadow, const Color(0xFFC8630F));
    expect(SceneColors.scaffoldPole, const Color(0xFF7A6F63));
  });

  test('1.1 paintStage(lowerFloors) draws exactly paintLowerFloors', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.lowerFloors);
    expectSameCalls(viaStage.calls, canvas.calls);
  });

  test('1.1 palette', () {
    final allowed = {
      SceneColors.plotSideLight,
      SceneColors.plotSideShadow,
      SceneColors.soil,
      SceneColors.soilStripe,
      SceneColors.concreteLight,
      SceneColors.concrete,
      SceneColors.concreteShadow,
      SceneColors.wallLight,
      SceneColors.wallShadow,
      SceneColors.wallLineLight,
      SceneColors.wallLineShadow,
      SceneColors.plinthLight,
      SceneColors.plinthShadow,
      SceneColors.windowOpenLight,
      SceneColors.windowOpenShadow,
      SceneColors.steelLight,
      SceneColors.steel,
      SceneColors.steelShadow,
      SceneColors.orange,
      SceneColors.scaffoldPlankShadow,
      SceneColors.scaffoldPole,
      SceneColors.cream,
      SceneColors.fenceShadow,
      SceneColors.fenceCapShadow,
    }.map(argb).toSet();
    const forbidden = [
      Color(0xFF8EC5D6),
      Color(0xFF7BB0C2),
      Color(0xFFC9E7EF),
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

  test('1.1 soil lot and the foundation slab first', () {
    expect(
      withColor(SceneColors.soil)
          .where((x) => x.bounds == const Rect.fromLTRB(-64, -32, 64, 32)),
      isNotEmpty,
    );
    final foundations = SpyCanvas();
    paintFoundations(foundations);
    final expected = foundations.shapes.where(isConcrete).toList();
    final indices = concreteIndices();
    expectSameCalls([
      for (final i in indices.take(expected.length)) shapes[i],
    ], expected);
  });

  test('1.1 three floors of wall on the slab, inside the footprint', () {
    final slabEnd = concreteIndices()[2];
    for (final c in [SceneColors.wallLight, SceneColors.wallShadow]) {
      expect(firstIndexOf(c), greaterThan(slabEnd), reason: '$c');
    }
    final light = withColor(SceneColors.wallLight).single.bounds!;
    final shadow = withColor(SceneColors.wallShadow).single.bounds!;
    expect(light.left, closeTo(-41.6, 0.01));
    expect(light.right, closeTo(0, 0.01));
    expect(shadow.left, closeTo(0, 0.01));
    expect(shadow.right, closeTo(41.6, 0.01));
    for (final b in [light, shadow]) {
      expect(b.bottom, closeTo(16 - s, 0.01));
      expect(b.top, closeTo(-4.8 - s - 48, 0.01));
    }
  });

  test('1.1 plinth and floor lines', () {
    final light = withColor(SceneColors.wallLight).single.bounds!;
    final shadow = withColor(SceneColors.wallShadow).single.bounds!;
    for (final (c, face) in [
      (SceneColors.plinthLight, light),
      (SceneColors.plinthShadow, shadow),
    ]) {
      final b = withColor(c).single.bounds!;
      expect(
        firstIndexOf(c),
        greaterThan(firstIndexOf(SceneColors.wallShadow)),
      );
      expect(b.left, closeTo(face.left, 0.01));
      expect(b.right, closeTo(face.right, 0.01));
      expect(b.bottom, closeTo(16 - s, 0.01));
      expect(b.bottom - b.top, closeTo(20.8 + 8 * 64 / 112, 0.01));
    }
    for (final (c, face) in [
      (SceneColors.wallLineLight, light),
      (SceneColors.wallLineShadow, shadow),
    ]) {
      final lines = withColor(c).map((x) => x.bounds!).toList();
      expect(lines.length, greaterThanOrEqualTo(2), reason: '$c');
      final bottoms = lines.map((b) => b.bottom).toList()..sort();
      for (var i = 0; i + 1 < bottoms.length; i++) {
        expect(bottoms[i + 1] - bottoms[i], closeTo(16, 0.01));
      }
      for (final b in lines) {
        expect(b.left, closeTo(face.left, 0.01));
        expect(b.right, closeTo(face.right, 0.01));
        expect(b.bottom, inInclusiveRange(16 - s - 48, 16 - s));
      }
    }
  });

  test('1.1 open windows on both faces, after lines and plinth', () {
    final after = [
      SceneColors.plinthLight,
      SceneColors.plinthShadow,
      SceneColors.wallLineLight,
      SceneColors.wallLineShadow,
    ].map(lastIndexOf).reduce((a, b) => a > b ? a : b);
    for (final (c, wall) in [
      (SceneColors.windowOpenLight, SceneColors.wallLight),
      (SceneColors.windowOpenShadow, SceneColors.wallShadow),
    ]) {
      final face = withColor(wall).single.bounds!;
      final windows = withColor(c).toList();
      expect(windows.length, greaterThanOrEqualTo(3), reason: '$c');
      expect(firstIndexOf(c), greaterThan(after), reason: '$c');
      for (final w in windows) {
        expect(rectContains(face, w.bounds!, 0.01), isTrue, reason: '$w');
      }
    }
  });

  test('1.1 the floor slab is the foundation slab lifted s + 48', () {
    final indices = concreteIndices();
    expect(indices.length, 6);
    final windowsEnd = [
      SceneColors.windowOpenLight,
      SceneColors.windowOpenShadow,
    ].map(lastIndexOf).reduce((a, b) => a > b ? a : b);
    expect(indices[3], greaterThan(windowsEnd));
    for (var i = 0; i < 3; i++) {
      final base = shapes[indices[i]], lifted = shapes[indices[i + 3]];
      expect(lifted.color, base.color);
      final moved = base.bounds!.shift(Offset(0, -(s + 48)));
      expect(lifted.bounds!.left, closeTo(moved.left, 0.01));
      expect(lifted.bounds!.top, closeTo(moved.top, 0.01));
      expect(lifted.bounds!.right, closeTo(moved.right, 0.01));
      expect(lifted.bounds!.bottom, closeTo(moved.bottom, 0.01));
    }
  });

  test('1.1 next floor columns stand on the floor slab', () {
    final indices = concreteIndices();
    // Top face of the floor slab: the second call in the middle tone.
    final top = withColor(SceneColors.concrete).last.bounds!;
    bool onTop(Offset p) =>
        (p.dx - top.center.dx).abs() / (top.width / 2) +
            (p.dy - top.center.dy).abs() / (top.height / 2) <
        1;
    final steel = [
      for (var i = 0; i < shapes.length; i++)
        if (steelArgb.contains(shapes[i].color)) i,
    ];
    expect(steel.length, greaterThanOrEqualTo(4));
    expect(steel.first, greaterThan(indices[5]));
    for (final i in steel) {
      final b = shapes[i].bounds!;
      expect(b.bottom - b.top, lessThanOrEqualTo(20), reason: '$b');
      if (shapes[i].color == argb(SceneColors.steel)) {
        // Top face of a column: above the slab top, in the air.
        expect(b.bottom, lessThan(top.center.dy + top.height / 2));
      } else {
        // Vertical faces: their foot rests on the slab top.
        expect(onTop(Offset(b.center.dx, b.bottom)), isTrue, reason: '$b');
        expect(b.top, lessThan(b.bottom));
      }
    }
  });

  test('1.1 scaffold after the columns and before the front fence', () {
    final scaffold = SpyCanvas();
    paintScaffold(scaffold, 3);
    final front = SpyCanvas();
    paintFenceFront(front);
    final calls = canvas.calls;
    final frontStart = calls.length - front.calls.length;
    final start = frontStart - scaffold.calls.length;
    expectSameCalls(calls.sublist(start, frontStart), scaffold.calls);
    final lastSteel = calls.lastIndexWhere(
      (c) => c.paint != null && steelArgb.contains(c.color),
    );
    expect(start, greaterThan(lastSteel));

    final parts = scaffold.shapes.toList();
    final allowed = {
      SceneColors.orange,
      SceneColors.scaffoldPlankShadow,
      SceneColors.scaffoldPole,
    }.map(argb).toSet();
    for (final x in parts) {
      expect(allowed, contains(x.color));
    }
    expect(
      parts.where((x) => x.color == argb(SceneColors.orange)).length,
      greaterThanOrEqualTo(3),
    );
    expect(parts.any((x) => x.bounds!.center.dx < 0), isTrue);
    expect(parts.any((x) => x.bounds!.center.dx > 0), isTrue);
    final union = parts
        .map((x) => x.bounds!)
        .reduce((a, b) => a.expandToInclude(b));
    expect(union.bottom, greaterThan(16 - s));
    expect(union.bottom, lessThanOrEqualTo(32));
    expect(union.left, greaterThan(-64));
    expect(union.right, lessThan(64));
  });

  test('1.1 back fence after the lot, front fence last', () {
    final back = SpyCanvas();
    paintFenceBack(back);
    final front = SpyCanvas();
    paintFenceFront(front);
    final calls = canvas.calls;
    final lotEnd = calls.lastIndexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.soilStripe),
    );
    expectSameCalls(
      calls.sublist(lotEnd + 1, lotEnd + 1 + back.calls.length),
      back.calls,
    );
    final start = calls.length - front.calls.length;
    expectSameCalls(calls.sublist(start), front.calls);
  });

  test('1.1 the pieces scale with the number of floors', () {
    final walls = SpyCanvas();
    paintWalls(walls, 5);
    final wallFace = walls.shapes
        .firstWhere((x) => x.color == argb(SceneColors.wallLight))
        .bounds!;
    expect(wallFace.top, closeTo(-4.8 - s - 80, 0.01));
    for (final c in [SceneColors.wallLineLight, SceneColors.wallLineShadow]) {
      expect(
        walls.shapes.where((x) => x.color == argb(c)).length,
        greaterThanOrEqualTo(4),
      );
    }
    final windows = SpyCanvas();
    paintOpenWindows(windows, 5);
    for (final c in [
      SceneColors.windowOpenLight,
      SceneColors.windowOpenShadow,
    ]) {
      expect(
        windows.shapes.where((x) => x.color == argb(c)).length,
        greaterThanOrEqualTo(5),
      );
    }
    final scaffold = SpyCanvas();
    paintScaffold(scaffold, 5);
    expect(
      scaffold.shapes.where((x) => x.color == argb(SceneColors.orange)).length,
      greaterThanOrEqualTo(5),
    );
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

  test('1.3 inside the framing box, with its real height', () {
    for (final x in shapes) {
      final b = x.bounds!;
      expect(b.left, greaterThanOrEqualTo(-64), reason: '$b');
      expect(b.right, lessThanOrEqualTo(64), reason: '$b');
      expect(b.top, greaterThanOrEqualTo(-136), reason: '$b');
      expect(b.bottom, lessThanOrEqualTo(34), reason: '$b');
    }
    final height = stageTopHeight(BuildingStage.lowerFloors);
    expect(height, realTopHeight(canvas));
    expect(height, lessThanOrEqualTo(136));
    expect(height, greaterThan(stageTopHeight(BuildingStage.structure)));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
    expect(stageTopHeight(BuildingStage.excavation), 35);
    expect(stageTopHeight(BuildingStage.foundations), 35);
    expect(stageTopHeight(BuildingStage.structure), 60);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintLowerFloors(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
