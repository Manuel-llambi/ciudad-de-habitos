import 'dart:io';
import 'dart:math' as math;
import 'dart:math' show Point;
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/truck_component.dart';
import 'package:ciudad_de_habitos/game/building/truck_route.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

/// Bounds of the bed drawn by [paint] rotated [degrees] (Flame's clockwise
/// angle) around its origin and moved to its [hinge].
List<Rect> bedBounds(
  void Function(Canvas) paint,
  Offset hinge,
  double degrees,
) {
  final bed = SpyCanvas();
  paint(bed);
  final a = degrees * math.pi / 180;
  Offset turn(Offset p) =>
      Offset(
        p.dx * math.cos(a) - p.dy * math.sin(a),
        p.dx * math.sin(a) + p.dy * math.cos(a),
      ) +
      hinge;
  return [
    for (final s in bed.shapes)
      Rect.fromPoints(
        turn(s.bounds!.topLeft),
        turn(s.bounds!.bottomRight),
      ).expandToInclude(
        Rect.fromPoints(turn(s.bounds!.topRight), turn(s.bounds!.bottomLeft)),
      ),
  ];
}

void main() {
  group('component', componentTests);

  group('painters', () {
    test('palette: truck material only, fill only', () {
      final body = SpyCanvas();
      paintTruckBody(body);
      final bed = SpyCanvas();
      paintTruckBed(bed);

      final bodyAllowed = {
        SceneColors.truckCab,
        SceneColors.truckCabShadow,
        SceneColors.truckGlass,
        SceneColors.truckGlassShadow,
        SceneColors.truckWheel,
        SceneColors.truckWheelShadow,
        SceneColors.truckRim,
        SceneColors.contactShadow,
      }.map(argb).toSet();
      final bedAllowed = {
        SceneColors.truckBedLight,
        SceneColors.truckBed,
        SceneColors.truckBedShadow,
      }.map(argb).toSet();
      for (final s in body.shapes) {
        expect(bodyAllowed, contains(s.color));
        expect(s.paint!.style, PaintingStyle.fill);
      }
      for (final s in bed.shapes) {
        expect(bedAllowed, contains(s.color));
        expect(s.paint!.style, PaintingStyle.fill);
      }

      final bodyColors = body.shapes.map((s) => s.color).toSet();
      bool any(Set<int> colors, List<Color> options) =>
          options.map(argb).any(colors.contains);
      expect(any(bodyColors, [SceneColors.truckCab]), isTrue);
      expect(any(bodyColors, [SceneColors.truckCabShadow]), isTrue);
      expect(
        any(bodyColors, [SceneColors.truckGlass, SceneColors.truckGlassShadow]),
        isTrue,
      );
      expect(
        any(bodyColors, [SceneColors.truckWheel, SceneColors.truckWheelShadow]),
        isTrue,
      );
      expect(any(bodyColors, [SceneColors.truckRim]), isTrue);
      final bedColors = bed.shapes.map((s) => s.color).toSet();
      expect(any(bedColors, [SceneColors.truckBedLight]), isTrue);
      expect(any(bedColors, [SceneColors.truckBedShadow]), isTrue);
    });

    test('about 48 x 38 px with the bed down', () {
      final body = SpyCanvas();
      paintTruckBody(body);
      final all = [
        ...body.shapes.map((s) => s.bounds!),
        ...bedBounds(paintTruckBed, truckBedHinge, 0),
      ].reduce((a, b) => a.expandToInclude(b));
      expect(all.width, inInclusiveRange(44, 52));
      expect(all.height, inInclusiveRange(34, 42));
    });
  });

  group('back view painters', backViewTests);

  group('tokens', () {
    test('truck tokens are aliases with the design system values', () {
      expect(SceneColors.truckCab, SceneColors.orange);
      expect(SceneColors.truckCabShadow, SceneColors.fenceCapShadow);
      expect(SceneColors.truckGlass, SceneColors.glassLight);
      expect(SceneColors.truckGlassShadow, SceneColors.glassShadow);
      expect(SceneColors.truckBedLight, SceneColors.steelLight);
      expect(SceneColors.truckBed, SceneColors.steel);
      expect(SceneColors.truckBedShadow, SceneColors.steelShadow);
      expect(SceneColors.truckWheel, SceneColors.workerPants);
      expect(SceneColors.truckWheelShadow, SceneColors.workerPantsShadow);
      expect(SceneColors.truckRim, SceneColors.cream);

      expect(SceneColors.truckCab, const Color(0xFFFF8A2B));
      expect(SceneColors.truckCabShadow, const Color(0xFFD9701A));
      expect(SceneColors.truckGlass, const Color(0xFF8EC5D6));
      expect(SceneColors.truckGlassShadow, const Color(0xFF7BB0C2));
      expect(SceneColors.truckBedLight, const Color(0xFFB7C2CA));
      expect(SceneColors.truckBed, const Color(0xFF9AA7B1));
      expect(SceneColors.truckBedShadow, const Color(0xFF7F8E9A));
      expect(SceneColors.truckWheel, const Color(0xFF7A6F63));
      expect(SceneColors.truckWheelShadow, const Color(0xFF5E554B));
      expect(SceneColors.truckRim, const Color(0xFFFFF8EE));
    });

    test('truck tokens do not repeat their literal', () {
      final lines = File('lib/game/terrain/scene_colors.dart')
          .readAsLinesSync();
      for (final literal in [
        '0xFFFF8A2B',
        '0xFFD9701A',
        '0xFF8EC5D6',
        '0xFF7BB0C2',
        '0xFFB7C2CA',
        '0xFF9AA7B1',
        '0xFF7F8E9A',
        '0xFF7A6F63',
        '0xFF5E554B',
      ]) {
        expect(
          lines.where((l) => l.contains(literal)),
          hasLength(1),
          reason: literal,
        );
      }
    });
  });
}

/// One plot per combination of view and mirror (T31's edge table).
const frontPlot = Plot(7, 7); // north-east: front
const frontMirroredPlot = Plot(3, 10); // north-west: front, mirrored
const backMirroredPlot = Plot(12, 3); // south-east: back, mirrored
const backPlot = Plot(9, 12); // south-west: back
const plots = [frontPlot, frontMirroredPlot, backMirroredPlot, backPlot];

Future<TruckComponent> mountTruck(
  WidgetTester tester,
  Plot plot, {
  TruckRoute? route,
}) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  final truck = TruckComponent(plot: plot, route: route ?? truckRouteFor(plot));
  game.add(truck);
  await tester.runAsync(game.ready);
  return truck;
}

/// [route] with the same way and view, without the mirror.
TruckRoute unmirrored(TruckRoute route) => TruckRoute(
  edge: route.edge,
  spawnUV: route.spawnUV,
  parkedUV: route.parkedUV,
  view: route.view,
  mirrored: false,
);

/// World position of the truck of [plot] at [progress]: the plot diamond
/// center plus the projection of the point at [progress] of its route.
Vector2 expectedPosition(Plot plot, double progress) {
  final center = tileToWorld(Point(plot.x + 1.0, plot.y + 1.0));
  final route = truckRouteFor(plot);
  final uv = Offset.lerp(route.spawnUV, route.parkedUV, progress)!;
  return Vector2(
    center.x + (uv.dx - uv.dy) * 32,
    center.y + (uv.dx + uv.dy) * 16 - 32,
  );
}

void expectPosition(Vector2 actual, Vector2 expected, [String? reason]) {
  expect(actual.x, closeTo(expected.x, 1e-9), reason: reason);
  expect(actual.y, closeTo(expected.y, 1e-9), reason: reason);
}

/// Tolerance for points measured through Flame's transforms: its `Vector2`
/// and `Matrix4` are float32, about 3e-5 px apart around x = 300 (a wrong
/// mirror or bed angle moves points by whole px).
const drawnTolerance = 1e-3;

/// The 4 corners of every bounds drawn by [paint], in its own coordinates.
List<Offset> localCorners(void Function(Canvas) paint) => [
  for (final s in spyOf(paint).shapes)
    for (final c in [
      s.bounds!.topLeft,
      s.bounds!.topRight,
      s.bounds!.bottomLeft,
      s.bounds!.bottomRight,
    ])
      c,
];

/// Where [component] draws its own corners in the world: through its
/// transform and its parents' (the mirror and the bed angle included).
List<Offset> drawnCorners(PositionComponent component) => [
  for (final c in localCorners(component.render))
    component.absolutePositionOf(Vector2(c.dx, c.dy)).toOffset(),
];

/// Index of the bed corner farthest from its hinge (the cab end).
int farFromHinge(TruckComponent truck) {
  final corners = localCorners(truck.bed.render);
  var far = (index: 0, distance: -1.0);
  for (var i = 0; i < corners.length; i++) {
    final d = corners[i].distance;
    if (d > far.distance) far = (index: i, distance: d);
  }
  return far.index;
}

void componentTests() {
  test('the four plots cover every view and mirror', () {
    final routes = plots.map(truckRouteFor).toList();
    expect(
      [for (final r in routes) (r.view, r.mirrored)],
      [
        (TruckView.front, false),
        (TruckView.front, true),
        (TruckView.back, true),
        (TruckView.back, false),
      ],
    );
  });

  testWidgets('2.6 / 2.8 appears at the spawn point of its route', (
    tester,
  ) async {
    for (final plot in plots) {
      final truck = await mountTruck(tester, plot);
      expect(truck.route, truckRouteFor(plot));
      expectPosition(truck.position, expectedPosition(plot, 0), '$plot');
    }
  });

  testWidgets('2.7 a straight line, the same way in and out', (tester) async {
    for (final plot in plots) {
      final truck = await mountTruck(tester, plot);
      for (final p in [0.0, 0.25, 0.5, 1.0]) {
        truck.apply(p, 0);
        expectPosition(truck.position, expectedPosition(plot, p), '$plot $p');
      }
      truck
        ..apply(1, 18)
        ..apply(0.4, 0);
      final leaving = truck.position.clone();
      final fresh = await mountTruck(tester, plot);
      fresh.apply(0.4, 0);
      expectPosition(leaving, fresh.position, '$plot');
    }
  });

  testWidgets('2.9 draws the view of its route', (tester) async {
    for (final plot in plots) {
      final truck = await mountTruck(tester, plot);
      final front = truckRouteFor(plot).view == TruckView.front;
      expectSameCalls(
        callsOf(truck.render),
        callsOf(front ? paintTruckBody : paintTruckBackBody),
      );
      expectSameCalls(
        callsOf(truck.bed.render),
        callsOf(front ? paintTruckBed : paintTruckBackBed),
      );
      final hinge = front ? truckBedHinge : truckBackBedHinge;
      expect(truck.bed.position, Vector2(hinge.dx, hinge.dy), reason: '$plot');
    }
  });

  testWidgets('2.9 mirrored routes draw the mirror of the plain truck', (
    tester,
  ) async {
    for (final plot in [frontMirroredPlot, backMirroredPlot]) {
      final mirrored = await mountTruck(tester, plot);
      final plain = await mountTruck(
        tester,
        plot,
        route: unmirrored(truckRouteFor(plot)),
      );
      for (final tilt in [0.0, 18.0]) {
        mirrored.apply(1, tilt);
        plain.apply(1, tilt);
        expect(mirrored.position, plain.position);
        final x = mirrored.position.x;
        for (final (drawn, reference) in [
          (drawnCorners(mirrored), drawnCorners(plain)),
          (drawnCorners(mirrored.bed), drawnCorners(plain.bed)),
        ]) {
          expect(drawn, hasLength(reference.length));
          for (var i = 0; i < drawn.length; i++) {
            final reason = '$plot $tilt deg, point $i';
            expect(
              drawn[i].dx,
              closeTo(2 * x - reference[i].dx, drawnTolerance),
              reason: reason,
            );
            expect(
              drawn[i].dy,
              closeTo(reference[i].dy, drawnTolerance),
              reason: reason,
            );
          }
        }
      }
    }
  });

  testWidgets('2.9 the other routes are not mirrored', (tester) async {
    for (final plot in [frontPlot, backPlot]) {
      final truck = await mountTruck(tester, plot);
      truck.apply(1, 0);
      final local = localCorners(truck.render);
      final drawn = drawnCorners(truck);
      for (var i = 0; i < local.length; i++) {
        final expected = truck.position.toOffset() + local[i];
        expect(
          drawn[i].dx,
          closeTo(expected.dx, drawnTolerance),
          reason: '$plot $i',
        );
        expect(
          drawn[i].dy,
          closeTo(expected.dy, drawnTolerance),
          reason: '$plot $i',
        );
      }
    }
  });

  testWidgets('2.1 the sign of the bed angle in each view', (tester) async {
    const tilt = 18 * math.pi / 180;
    for (final (plot, angle) in [
      (frontPlot, tilt),
      (frontMirroredPlot, tilt),
      (backMirroredPlot, -tilt),
      (backPlot, -tilt),
    ]) {
      final truck = await mountTruck(tester, plot);
      truck.apply(1, 18);
      expect(truck.bed.angle, closeTo(angle, 1e-9), reason: '$plot');
      expect(truck.angle, 0, reason: '$plot');
      truck.apply(1, 0);
      expect(truck.bed.angle, 0, reason: '$plot');
    }
  });

  testWidgets('2.1 the cab end of the bed goes up on screen, hinge still', (
    tester,
  ) async {
    for (final plot in plots) {
      final truck = await mountTruck(tester, plot);
      final far = farFromHinge(truck);
      Offset hinge() => truck.bed.absolutePositionOf(Vector2.zero()).toOffset();

      truck.apply(1, 0);
      final flat = drawnCorners(truck.bed);
      final flatHinge = hinge();
      truck.apply(1, 18);
      final up = drawnCorners(truck.bed);
      expect(up[far].dy, lessThan(flat[far].dy), reason: '$plot');
      expect(hinge().dx, closeTo(flatHinge.dx, 1e-6), reason: '$plot');
      expect(hinge().dy, closeTo(flatHinge.dy, 1e-6), reason: '$plot');

      // The opposite sign lowers it: the sign is not indifferent.
      truck.bed.angle = -truck.bed.angle;
      final down = drawnCorners(truck.bed);
      expect(down[far].dy, greaterThan(flat[far].dy), reason: '$plot');
    }
  });

  testWidgets('2.10 takes the depth of its footprint at each apply', (
    tester,
  ) async {
    int depthAt(Plot plot, double progress) {
      final route = truckRouteFor(plot);
      final uv = Offset.lerp(route.spawnUV, route.parkedUV, progress)!;
      return depthPriority(Point(plot.x + uv.dx, plot.y + uv.dy));
    }

    for (final plot in plots) {
      final truck = await mountTruck(tester, plot);
      expect(truck.priority, depthAt(plot, 0), reason: '$plot new');
      for (final p in [0.0, 0.5, 1.0]) {
        truck.apply(p, 0);
        expect(truck.priority, depthAt(plot, p), reason: '$plot $p');
      }
      // On the way back.
      truck
        ..apply(1, 18)
        ..apply(0.5, 0);
      expect(truck.priority, depthAt(plot, 0.5), reason: '$plot back');
    }

    // Plot(7, 7): its footprint center goes through (9.3, 0.5), (9.3, 4.025)
    // and (9.3, 7.55) of the map.
    final truck = await mountTruck(tester, frontPlot);
    for (final (p, depth) in [(0.0, 9800), (0.5, 13325), (1.0, 16850)]) {
      truck.apply(p, 0);
      expect(truck.priority, depth, reason: '$p');
    }
  });

  testWidgets('2.10 a tree goes from over the truck to under it', (
    tester,
  ) async {
    final pictures = DecorPictures();
    addTearDown(pictures.dispose);
    DecorComponent tree(double x, double y) =>
        DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures);

    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() => game.loaded);
    game.pauseEngine();
    final far = tree(4, 4);
    final middle = tree(6, 5);
    final near = tree(9, 8);
    expect([far, middle, near].map((t) => t.priority), [8000, 11000, 17000]);
    final truck = TruckComponent(
      plot: frontPlot,
      route: truckRouteFor(frontPlot),
    );
    game.world.addAll([near, middle, truck, far]);
    await tester.runAsync(game.ready);

    game.update(0);
    expect(game.world.children.toList(), [far, truck, middle, near]);

    truck.apply(0.5, 0);
    game.update(0);
    expect(game.world.children.toList(), [far, middle, truck, near]);
  });
}

/// The 4 corners of every bounds of the bed drawn by [paint], rotated
/// [radians] (Flame's clockwise angle) around its origin and moved to its
/// [hinge].
List<Offset> bedCorners(
  void Function(Canvas) paint,
  Offset hinge,
  double radians,
) {
  final bed = SpyCanvas();
  paint(bed);
  Offset turn(Offset p) =>
      Offset(
        p.dx * math.cos(radians) - p.dy * math.sin(radians),
        p.dx * math.sin(radians) + p.dy * math.cos(radians),
      ) +
      hinge;
  return [
    for (final s in bed.shapes)
      for (final c in [
        s.bounds!.topLeft,
        s.bounds!.topRight,
        s.bounds!.bottomLeft,
        s.bounds!.bottomRight,
      ])
        turn(c),
  ];
}

/// Union of [rects].
Rect union(Iterable<Rect> rects) =>
    rects.reduce((a, b) => a.expandToInclude(b));

/// Union of the bounds of the calls of [canvas] painted in [colors].
Rect unionIn(SpyCanvas canvas, List<Color> colors) {
  final wanted = colors.map(argb).toSet();
  return union(
    canvas.shapes.where((s) => wanted.contains(s.color)).map((s) => s.bounds!),
  );
}

SpyCanvas spyOf(void Function(Canvas) paint) {
  final spy = SpyCanvas();
  paint(spy);
  return spy;
}

void backViewTests() {
  const cab = [SceneColors.truckCab, SceneColors.truckCabShadow];
  const wheels = [SceneColors.truckWheel, SceneColors.truckWheelShadow];

  test('2.9 the cab is at the back, the bed toward the camera', () {
    final cabCenter = unionIn(spyOf(paintTruckBackBody), cab).center;
    final bedCenter = union(bedBounds(paintTruckBackBed, truckBackBedHinge, 0))
        .center;
    expect(cabCenter.dx, greaterThan(bedCenter.dx));
    expect(cabCenter.dy, lessThan(bedCenter.dy));

    // Control: the front view is the other way round.
    final frontCab = unionIn(spyOf(paintTruckBody), cab).center;
    final frontBed = union(bedBounds(paintTruckBed, truckBedHinge, 0)).center;
    expect(frontCab.dx, lessThan(frontBed.dx));
    expect(frontCab.dy, greaterThan(frontBed.dy));
  });

  test('2.9 the hinge is at the camera end of the bed', () {
    final bedCenter = union(bedBounds(paintTruckBackBed, truckBackBedHinge, 0))
        .center;
    expect(truckBackBedHinge.dx, lessThan(bedCenter.dx));
    expect(truckBackBedHinge.dy, greaterThan(bedCenter.dy));
  });

  test('2.9 same size, wheels on the same ground', () {
    final body = spyOf(paintTruckBackBody);
    final all = union([
      ...body.shapes.map((s) => s.bounds!),
      ...bedBounds(paintTruckBackBed, truckBackBedHinge, 0),
    ]);
    expect(all.width, inInclusiveRange(44, 52));
    expect(all.height, inInclusiveRange(34, 42));

    final backBottom = unionIn(body, wheels).bottom;
    final frontBottom = unionIn(spyOf(paintTruckBody), wheels).bottom;
    expect(backBottom, closeTo(frontBottom, 1));
  });

  test('2.1 a negative angle lifts the cab end of the bed', () {
    const tilt = 18 * math.pi / 180;
    final flat = bedCorners(paintTruckBackBed, truckBackBedHinge, 0);
    var far = (index: 0, distance: -1.0);
    for (var i = 0; i < flat.length; i++) {
      final d = (flat[i] - truckBackBedHinge).distance;
      if (d > far.distance) far = (index: i, distance: d);
    }
    final up = bedCorners(paintTruckBackBed, truckBackBedHinge, -tilt);
    final down = bedCorners(paintTruckBackBed, truckBackBedHinge, tilt);
    expect(up[far.index].dy, lessThan(flat[far.index].dy));
    expect(down[far.index].dy, greaterThan(flat[far.index].dy));
  });

  test('palette: truck material only, fill only, no new colors', () {
    final body = spyOf(paintTruckBackBody);
    final bed = spyOf(paintTruckBackBed);
    final bodyAllowed = {
      SceneColors.truckCab,
      SceneColors.truckCabShadow,
      SceneColors.truckGlass,
      SceneColors.truckGlassShadow,
      SceneColors.truckWheel,
      SceneColors.truckWheelShadow,
      SceneColors.truckRim,
    }.map(argb).toSet();
    final bedAllowed = {
      SceneColors.truckBedLight,
      SceneColors.truckBed,
      SceneColors.truckBedShadow,
    }.map(argb).toSet();
    for (final s in body.shapes) {
      expect(bodyAllowed, contains(s.color));
      expect(s.paint!.style, PaintingStyle.fill);
    }
    for (final s in bed.shapes) {
      expect(bedAllowed, contains(s.color));
      expect(s.paint!.style, PaintingStyle.fill);
    }

    bool any(SpyCanvas canvas, List<Color> options) => options
        .map(argb)
        .any(canvas.shapes.map((s) => s.color).toSet().contains);
    expect(any(body, cab), isTrue);
    expect(any(body, wheels), isTrue);
    expect(any(body, [SceneColors.truckRim]), isTrue);
    expect(any(bed, [SceneColors.truckBedLight]), isTrue);
    expect(any(bed, [SceneColors.truckBedShadow]), isTrue);

    final source = File('lib/game/building/truck_component.dart')
        .readAsStringSync();
    expect(source, isNot(contains('Color(0x')));
  });

  test('records a Picture with the bed at 0 and +-18 degrees', () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    paintTruckBackBody(canvas);
    for (final degrees in [0.0, 18.0, -18.0]) {
      canvas
        ..save()
        ..translate(truckBackBedHinge.dx, truckBackBedHinge.dy)
        ..rotate(degrees * math.pi / 180);
      paintTruckBackBed(canvas);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    expect(picture, isA<Picture>());
    picture.dispose();
  });
}
