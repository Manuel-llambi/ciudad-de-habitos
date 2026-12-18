import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_lower_floors.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_upper_floors.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;
  late List<Shape> lower;
  late double s;

  setUp(() {
    canvas = SpyCanvas();
    paintUpperFloors(canvas);
    shapes = canvas.shapes.toList();
    final lowerCanvas = SpyCanvas();
    paintLowerFloors(lowerCanvas);
    lower = lowerCanvas.shapes.toList();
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
  bool isSteel(Shape x) => steelArgb.contains(x.color);

  void expectShifted(Shape actual, Shape base, Offset by) {
    expect(actual.color, base.color);
    final moved = base.bounds!.shift(by);
    expect(actual.bounds!.left, closeTo(moved.left, 0.01));
    expect(actual.bounds!.top, closeTo(moved.top, 0.01));
    expect(actual.bounds!.right, closeTo(moved.right, 0.01));
    expect(actual.bounds!.bottom, closeTo(moved.bottom, 0.01));
  }

  test('1.1 paintStage(upperFloors) draws exactly paintUpperFloors', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.upperFloors);
    expectSameCalls(viaStage.calls, canvas.calls);
  });

  test('1.1 same palette as the lower floors', () {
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
    expectSameCalls(
      shapes.where(isConcrete).take(expected.length).toList(),
      expected,
    );
  });

  test('1.1 five floors of wall on the slab', () {
    final slabEnd = shapes.indexWhere(
      (x) => x.color == argb(SceneColors.concrete),
    );
    final light = withColor(SceneColors.wallLight).single.bounds!;
    final shadow = withColor(SceneColors.wallShadow).single.bounds!;
    expect(firstIndexOf(SceneColors.wallLight), greaterThan(slabEnd));
    expect(light.left, closeTo(-41.6, 0.01));
    expect(light.right, closeTo(0, 0.01));
    expect(shadow.left, closeTo(0, 0.01));
    expect(shadow.right, closeTo(41.6, 0.01));
    for (final b in [light, shadow]) {
      expect(b.bottom, closeTo(16 - s, 0.01));
      expect(b.top, closeTo(-4.8 - s - 80, 0.01));
    }
  });

  test('1.1 plinth as in the lower floors, and floor lines', () {
    for (final c in [SceneColors.plinthLight, SceneColors.plinthShadow]) {
      expect(
        withColor(c).single.bounds,
        lower.singleWhere((x) => x.color == argb(c)).bounds,
      );
    }
    for (final c in [SceneColors.wallLineLight, SceneColors.wallLineShadow]) {
      final bottoms = withColor(c).map((x) => x.bounds!.bottom).toList()
        ..sort();
      expect(bottoms.length, greaterThanOrEqualTo(4), reason: '$c');
      for (var i = 0; i + 1 < bottoms.length; i++) {
        expect(bottoms[i + 1] - bottoms[i], closeTo(16, 0.01));
      }
      for (final b in bottoms) {
        expect(b, inInclusiveRange(16 - s - 80, 16 - s));
      }
    }
  });

  test('1.1 open windows up to the fifth floor', () {
    for (final (c, wall) in [
      (SceneColors.windowOpenLight, SceneColors.wallLight),
      (SceneColors.windowOpenShadow, SceneColors.wallShadow),
    ]) {
      final face = withColor(wall).single.bounds!;
      final windows = withColor(c).map((x) => x.bounds!).toList();
      expect(windows.length, greaterThanOrEqualTo(5), reason: '$c');
      for (final w in windows) {
        expect(rectContains(face, w, 0.01), isTrue, reason: '$w');
      }
      expect(windows.any((w) => w.bottom < 16 - s - 64), isTrue);
    }
  });

  test('1.1 floor slab lifted s + 80, columns as in state 4 lifted 32', () {
    final concrete = shapes.where(isConcrete).toList();
    expect(concrete, hasLength(6));
    final windowsEnd = [
      SceneColors.windowOpenLight,
      SceneColors.windowOpenShadow,
    ].map(lastIndexOf).reduce((a, b) => a > b ? a : b);
    expect(shapes.indexOf(concrete[3]), greaterThan(windowsEnd));
    for (var i = 0; i < 3; i++) {
      expectShifted(concrete[i + 3], concrete[i], Offset(0, -(s + 80)));
    }
    final slabEnd = shapes.indexOf(concrete[5]);
    final steel = shapes.skip(slabEnd + 1).where(isSteel).toList();
    final lowerSlabEnd = lower.lastIndexWhere(isConcrete);
    final lowerSteel = lower.skip(lowerSlabEnd + 1).where(isSteel).toList();
    expect(steel, hasLength(lowerSteel.length));
    for (var i = 0; i < steel.length; i++) {
      expectShifted(steel[i], lowerSteel[i], const Offset(0, -32));
    }
  });

  test('1.1 scaffold, then the front fence last; back fence after the lot', () {
    final scaffold = SpyCanvas();
    paintScaffold(scaffold, 5);
    final back = SpyCanvas();
    paintFenceBack(back);
    final front = SpyCanvas();
    paintFenceFront(front);
    final calls = canvas.calls;
    final frontStart = calls.length - front.calls.length;
    final start = frontStart - scaffold.calls.length;
    expectSameCalls(calls.sublist(start, frontStart), scaffold.calls);
    expectSameCalls(calls.sublist(frontStart), front.calls);
    final lastSteel = calls.lastIndexWhere(
      (c) => c.paint != null && steelArgb.contains(c.color),
    );
    expect(start, greaterThan(lastSteel));
    final lotEnd = calls.lastIndexWhere(
      (c) => c.paint != null && c.color == argb(SceneColors.soilStripe),
    );
    expectSameCalls(
      calls.sublist(lotEnd + 1, lotEnd + 1 + back.calls.length),
      back.calls,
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
    final height = stageTopHeight(BuildingStage.upperFloors);
    expect(height, realTopHeight(canvas));
    expect(height, lessThanOrEqualTo(136));
    expect(height, greaterThan(stageTopHeight(BuildingStage.lowerFloors)));
    expect(stageTopHeight(BuildingStage.plotMarked), 34);
    expect(stageTopHeight(BuildingStage.excavation), 35);
    expect(stageTopHeight(BuildingStage.foundations), 35);
    expect(stageTopHeight(BuildingStage.structure), 60);
    expect(stageTopHeight(BuildingStage.lowerFloors), 92);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintUpperFloors(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
