import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_foundations.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_inaugurated.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_roof_and_glass.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  late List<Shape> calls;
  late List<Shape> shapes;
  late double s;

  setUp(() {
    calls = callsOf(paintInaugurated);
    shapes = calls.where((c) => c.paint != null).toList();
    s =
        16 -
        shapes
            .firstWhere((x) => x.color == argb(SceneColors.concrete))
            .bounds!
            .bottom;
  });

  bool isColor(Shape x, Color c) => x.paint != null && x.color == argb(c);
  Iterable<Shape> withColor(Color c) => shapes.where((x) => isColor(x, c));
  int firstIndexOf(Color c, [int from = 0]) =>
      calls.indexWhere((x) => isColor(x, c), from);
  Rect union(Iterable<Shape> list) =>
      list.map((x) => x.bounds!).reduce((a, b) => a.expandToInclude(b));
  double ridgeY(double x) => -109.8 - s + 0.5 * x;

  /// Calls of the building: the windows end where the door starts.
  int doorIndex() => firstIndexOf(SceneColors.door);
  int gableIndex() => calls.indexWhere(
    (x) =>
        isColor(x, SceneColors.wallShadow) &&
        (x.bounds!.top - (-99.4 - s)).abs() < 0.01,
  );
  int chimneyIndex() => firstIndexOf(SceneColors.chimneyLight);
  int poleIndex() => firstIndexOf(SceneColors.flagPole);

  test('new scene tokens match the design system', () {
    expect(SceneColors.chimneyLight, const Color(0xFFC8693A));
    expect(SceneColors.chimneyShadow, const Color(0xFFA85430));
    expect(SceneColors.chimneyCap, const Color(0xFF8E4527));
    expect(SceneColors.door, const Color(0xFF4A3326));
    expect(SceneColors.awningOrangeShadow, const Color(0xFFD9701A));
    expect(SceneColors.awningCreamShadow, const Color(0xFFEBD9BE));
    expect(SceneColors.flagPole, const Color(0xFF2B2520));
    expect(SceneColors.lampPost, const Color(0xFF2B231D));
    expect(SceneColors.lampHalo, const Color(0x66FFD45E));
  });

  test('1.1 paintStage(inaugurated) draws exactly paintInaugurated', () {
    expectSameCalls(
      callsOf((c) => paintStage(c, BuildingStage.inaugurated)),
      calls,
    );
  });

  test('1.1 palette', () {
    final allowed = {
      SceneColors.plotSideLight,
      SceneColors.plotSideShadow,
      SceneColors.lotGrass,
      SceneColors.lotGrassStripe,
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
      SceneColors.door,
      SceneColors.yellow,
      SceneColors.orange,
      SceneColors.awningOrangeShadow,
      SceneColors.awningCreamShadow,
      SceneColors.roofTileRow,
      SceneColors.roofRidge,
      SceneColors.roofEdge,
      // roofShadow is the same const as awningOrangeShadow (both alias
      // fenceCapShadow), already in the set.
      SceneColors.chimneyLight,
      SceneColors.chimneyShadow,
      SceneColors.chimneyCap,
      SceneColors.flagPole,
      SceneColors.soilDark,
      SceneColors.coral,
      SceneColors.treeLight,
      SceneColors.tree,
      SceneColors.treeShadow,
      SceneColors.lampPost,
      SceneColors.lampHalo,
    }.map(argb).toSet();
    const forbidden = [
      Color(0xFF5A4638),
      Color(0xFF4A382C),
      Color(0xFFFFD45E),
      Color(0xFFE0A820),
      Color(0xFF8A7F73),
      Color(0xFF554C43),
    ];
    for (final x in shapes) {
      expect(allowed, contains(x.color), reason: '${x.paint!.color}');
      expect(forbidden.map(argb), isNot(contains(x.color)));
      expect(x.paint!.style, PaintingStyle.fill);
    }
    for (final c in [
      SceneColors.soil,
      SceneColors.soilStripe,
      SceneColors.scaffoldPole,
    ]) {
      expect(withColor(c), isEmpty, reason: '$c');
    }
  });

  test('1.1 no works: no fence or scaffold', () {
    expect(indexOfRun(calls, callsOf(paintFence)), -1);
    expect(indexOfRun(calls, callsOf(paintFenceBack)), -1);
    expect(indexOfRun(calls, callsOf(paintFenceFront)), -1);
    expect(indexOfRun(calls, callsOf((c) => paintScaffold(c, 5))), -1);
  });

  test('1.1 grass lot, foundation slab, five floors of wall', () {
    expect(
      withColor(SceneColors.lotGrass)
          .where((x) => x.bounds == const Rect.fromLTRB(-64, -32, 64, 32)),
      isNotEmpty,
    );
    expect(withColor(SceneColors.lotGrassStripe), isNotEmpty);
    final concreteArgb = [
      SceneColors.concreteLight,
      SceneColors.concrete,
      SceneColors.concreteShadow,
    ].map(argb).toSet();
    bool isConcrete(Shape x) => concreteArgb.contains(x.color);
    expectSameCalls(
      shapes.where(isConcrete).toList(),
      callsOf(paintFoundations)
          .where((x) => x.paint != null)
          .where(isConcrete)
          .toList(),
    );
    final walls = callsOf((c) => paintWalls(c, 5));
    final wallsStart = indexOfRun(calls, walls);
    expect(
      wallsStart,
      greaterThan(
        calls.lastIndexWhere((x) => x.paint != null && isConcrete(x)),
      ),
    );
    // Glass windows right after the walls, up to the door.
    final glassFrames = calls
        .sublist(wallsStart + walls.length, doorIndex())
        .where((x) => isColor(x, SceneColors.glassFrameShadow));
    expect(glassFrames.length, 15);
  });

  test('1.1 the glass windows keep their output without the new parameter', () {
    final a = callsOf((c) => paintGlassWindows(c, 5));
    final b = callsOf((c) => paintGlassWindows(c, 5, omitLeft: const {}));
    expectSameCalls(a, b);
  });

  test('1.1 door on the ground floor of the left face', () {
    final door = withColor(SceneColors.door).single.bounds!;
    final wall = withColor(SceneColors.wallLight).single.bounds!;
    expect(rectContains(wall, door, 0.01), isTrue);
    expect(door.height, lessThanOrEqualTo(16 + 0.5 * door.width + 0.01));
    expect(door.bottom, closeTo(16 - s + 0.5 * door.right, 0.01));
    expect(
      withColor(SceneColors.cream)
          .any((x) => rectContains(x.bounds!, door, 0.01)),
      isTrue,
    );
    for (final c in [SceneColors.glassLight, SceneColors.yellow]) {
      final after = calls.sublist(doorIndex() + 1, gableIndex());
      expect(
        after.any((x) => isColor(x, c) && rectContains(door, x.bounds!, 0.01)),
        isTrue,
        reason: '$c',
      );
    }
    final windows = callsOf((c) => paintGlassWindows(c, 5, omitLeft: {(0, 1)}));
    final wallsStart = indexOfRun(calls, callsOf((c) => paintWalls(c, 5)));
    final walls = callsOf((c) => paintWalls(c, 5));
    expectSameCalls(
      calls.sublist(
        wallsStart + walls.length,
        wallsStart + walls.length + windows.length,
      ),
      windows,
    );
    for (final w in windows.where((x) => x.paint != null)) {
      expect(w.bounds!.overlaps(door), isFalse, reason: '${w.bounds}');
    }
  });

  test('1.1 awning over the door: 4 stripes and an edge', () {
    final door = withColor(SceneColors.door).single.bounds!;
    final start = calls.indexWhere(
      (x) => isColor(x, SceneColors.orange),
      doorIndex(),
    );
    final stripes = calls.sublist(start, start + 4);
    for (var i = 0; i < 4; i++) {
      expect(
        stripes[i].color,
        argb(i.isEven ? SceneColors.orange : SceneColors.cream),
      );
    }
    final awning = calls
        .sublist(start, gableIndex())
        .where((x) => x.paint != null)
        .toList();
    expect(
      awning.any(
        (x) =>
            isColor(x, SceneColors.awningOrangeShadow) ||
            isColor(x, SceneColors.awningCreamShadow),
      ),
      isTrue,
    );
    final b = union(awning);
    expect(b.left, lessThanOrEqualTo(door.left));
    expect(b.right, greaterThanOrEqualTo(door.right));
    expect(b.top, lessThan(door.top));
  });

  test('1.1 the same gable as the roof and glass stage', () {
    final gable = calls[gableIndex()].bounds!;
    expect(gableIndex(), greaterThan(doorIndex()));
    final previous = callsOf(paintGable).single.bounds!;
    expect(gable, previous);
    expect(gable.left, closeTo(0, 0.01));
    expect(gable.right, closeTo(41.6, 0.01));
    expect(gable.bottom, closeTo(-64 - s, 0.01));
  });

  test('1.1 full roof from the eave to the ridge', () {
    final roof = calls
        .sublist(gableIndex() + 1, chimneyIndex())
        .where((x) => x.paint != null)
        .toList();
    final all = union(roof);
    expect(all.left, closeTo(-41.6, 0.01));
    expect(all.top, closeTo(-120.2 - s, 0.01));
    expect(all.bottom, closeTo(-64 - s, 0.01));
    expect(all.right, lessThanOrEqualTo(41.6));
    final tiles = roof.where((x) => isColor(x, SceneColors.orange));
    final t = union(tiles);
    expect(t.left, closeTo(-41.6, 0.01));
    expect(t.top, closeTo(-120.2 - s, 0.01));
    expect(t.bottom, closeTo(-64 - s, 0.01));
    final firstTile = roof.indexWhere((x) => isColor(x, SceneColors.orange));
    final rows = [
      for (var i = 0; i < roof.length; i++)
        if (isColor(roof[i], SceneColors.roofTileRow)) i,
    ];
    expect(rows.length, greaterThanOrEqualTo(3));
    expect(rows.first, greaterThan(firstTile));
    final ridge = union(roof.where((x) => isColor(x, SceneColors.roofRidge)));
    expect(ridge.left, closeTo(-20.8, 0.01));
    expect(ridge.right, closeTo(20.8, 0.01));
    expect(ridge.top, closeTo(-120.2 - s, 0.01));
    expect(roof.where((x) => isColor(x, SceneColors.roofEdge)), isNotEmpty);
    expect(roof.where((x) => isColor(x, SceneColors.roofShadow)), isNotEmpty);
    expect(
      roof.where(
        (x) => isColor(x, SceneColors.soil) || isColor(x, SceneColors.soilDark),
      ),
      isEmpty,
    );
  });

  test('1.1 chimney on the ridge, cap 8 px above it', () {
    final chimney = calls
        .sublist(chimneyIndex(), poleIndex())
        .where((x) => x.paint != null)
        .toList();
    for (final c in [
      SceneColors.chimneyLight,
      SceneColors.chimneyShadow,
      SceneColors.chimneyCap,
      SceneColors.cream,
    ]) {
      expect(chimney.where((x) => isColor(x, c)), isNotEmpty, reason: '$c');
    }
    final b = union(chimney);
    expect(b.left, greaterThanOrEqualTo(-41.6));
    expect(b.right, lessThanOrEqualTo(41.6));
    final capIndex = chimney.indexWhere(
      (x) => isColor(x, SceneColors.chimneyCap),
    );
    final cap = chimney[capIndex].bounds!;
    final cx = cap.center.dx;
    expect(cx, inInclusiveRange(-20.8, 20.8));
    expect(cap.center.dy, closeTo(ridgeY(cx) - 8, 0.5));
    final rim = chimney.indexWhere(
      (x) => isColor(x, SceneColors.cream),
      capIndex,
    );
    expect(rim, greaterThan(capIndex));
    expect(chimney[rim].bounds!.left, greaterThanOrEqualTo(cap.left - 0.01));
    expect(chimney[rim].bounds!.right, lessThanOrEqualTo(cap.right + 0.01));
  });

  test('1.1 flag on the ridge, 21 px high, cloth to the right', () {
    final pole = calls[poleIndex()].bounds!;
    expect(poleIndex(), greaterThan(chimneyIndex()));
    final cx = pole.center.dx;
    expect(cx, greaterThanOrEqualTo(-0.01));
    expect(pole.bottom, closeTo(ridgeY(cx), 0.5));
    expect(pole.top, closeTo(pole.bottom - 21, 0.5));
    final cloth = calls[poleIndex() + 1];
    expect(cloth.color, argb(SceneColors.orange));
    final star = calls[poleIndex() + 2];
    expect(star.color, argb(SceneColors.cream));
    expect(rectContains(cloth.bounds!, star.bounds!, 0.01), isTrue);
    expect(cloth.bounds!.left, closeTo(pole.right, 0.5));
    expect(cloth.bounds!.top, greaterThanOrEqualTo(pole.top));
  });

  test('1.1 garden on the front margin of the plot', () {
    final garden = calls
        .sublist(poleIndex() + 3)
        .where((x) => x.paint != null)
        .toList();
    final allowed = {
      SceneColors.soilDark,
      SceneColors.orange,
      SceneColors.yellow,
      SceneColors.coral,
      SceneColors.cream,
      SceneColors.treeLight,
      SceneColors.tree,
      SceneColors.treeShadow,
      SceneColors.lampPost,
      SceneColors.lampHalo,
    }.map(argb).toSet();
    for (final x in garden) {
      expect(allowed, contains(x.color), reason: '${x.paint!.color}');
    }
    for (final x in garden.where(
      (x) =>
          isColor(x, SceneColors.soilDark) ||
          isColor(x, SceneColors.treeShadow) ||
          isColor(x, SceneColors.lampPost),
    )) {
      final p = Offset(x.bounds!.center.dx, x.bounds!.bottom);
      final u = ((p.dy + 32) / 16 + p.dx / 32) / 2;
      final v = ((p.dy + 32) / 16 - p.dx / 32) / 2;
      expect(u >= 1.5 || v >= 1.5, isTrue, reason: '$p ($u, $v)');
      expect(u, inInclusiveRange(0, 2), reason: '$p');
      expect(v, inInclusiveRange(0, 2), reason: '$p');
    }
    final beds = garden
        .where((x) => isColor(x, SceneColors.soilDark))
        .map((x) => x.bounds!)
        .toList();
    expect(beds, isNotEmpty);
    final flowerColors = <int>{};
    for (final c in [
      SceneColors.orange,
      SceneColors.yellow,
      SceneColors.coral,
      SceneColors.cream,
    ]) {
      for (final f in garden.where((x) => isColor(x, c))) {
        if (beds.any((b) => rectContains(b, f.bounds!, 0.01))) {
          flowerColors.add(argb(c));
        }
      }
    }
    expect(flowerColors.length, greaterThanOrEqualTo(3));
    for (final c in [
      SceneColors.treeLight,
      SceneColors.tree,
      SceneColors.treeShadow,
    ]) {
      expect(garden.where((x) => isColor(x, c)), isNotEmpty, reason: '$c');
    }
  });

  test('1.1 street lamps: post, halo, then globe', () {
    final halos = [
      for (var i = 0; i < calls.length; i++)
        if (isColor(calls[i], SceneColors.lampHalo)) i,
    ];
    expect(halos.length, greaterThanOrEqualTo(2));
    for (final i in halos) {
      expect(calls[i].paint!.color.toARGB32() >> 24, 0x66);
      final globe = calls[i + 1];
      expect(globe.color, argb(SceneColors.yellow));
      final halo = calls[i].bounds!;
      expect(rectContains(halo, globe.bounds!, 0.01), isTrue);
      expect(globe.bounds!.center.dx, closeTo(halo.center.dx, 0.5));
      expect(globe.bounds!.center.dy, closeTo(halo.center.dy, 0.5));
      final post = calls
          .sublist(0, i)
          .lastIndexWhere(
            (x) =>
                isColor(x, SceneColors.lampPost) &&
                (x.bounds!.center.dx - globe.bounds!.center.dx).abs() <= 0.5,
          );
      expect(post, isNot(-1));
      expect(
        calls[post].bounds!.top,
        lessThanOrEqualTo(globe.bounds!.center.dy),
      );
    }
  });

  test('1.3 same platform as the marked plot', () {
    final marked = callsOf(paintPlotMarked);
    for (final c in [SceneColors.plotSideLight, SceneColors.plotSideShadow]) {
      expect(
        withColor(c).map((x) => x.bounds).toList(),
        marked.where((x) => isColor(x, c)).map((x) => x.bounds).toList(),
      );
    }
  });

  test('1.3 inside the framing box, the flag is the highest point', () {
    for (final x in shapes) {
      final b = x.bounds!;
      expect(b.left, greaterThanOrEqualTo(-64), reason: '$b');
      expect(b.right, lessThanOrEqualTo(64), reason: '$b');
      expect(b.top, greaterThanOrEqualTo(-136), reason: '$b');
      expect(b.bottom, lessThanOrEqualTo(34), reason: '$b');
    }
    final spy = SpyCanvas()..calls.addAll(calls);
    final height = stageTopHeight(BuildingStage.inaugurated);
    expect(height, realTopHeight(spy));
    expect(height, lessThanOrEqualTo(136));
    expect(height, greaterThan(stageTopHeight(BuildingStage.roofAndGlass)));
    expect(stageTopHeight(BuildingStage.roofAndGlass), 125);
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintInaugurated(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
