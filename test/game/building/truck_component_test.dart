import 'dart:io';
import 'dart:math' as math;
import 'dart:math' show Point;
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/truck_component.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

/// The 4 `(u, v)` corners of the 0.5 x 1 tile truck footprint at
/// [progress].
List<Offset> footprintAt(double progress) {
  final c = truckUVAt(progress);
  return [
    for (final du in [-0.25, 0.25])
      for (final dv in [-0.5, 0.5]) Offset(c.dx + du, c.dy + dv),
  ];
}

/// Projected x of a plot `(u, v)` point, relative to the diamond center.
double projectedX(Offset uv) => (uv.dx - uv.dy) * 32;

/// Whether the footprint overlaps the plot diamond (u and v in [0, 2]).
bool stepsOnPlot(List<Offset> corners) {
  final us = corners.map((c) => c.dx);
  final vs = corners.map((c) => c.dy);
  final uMin = us.reduce((a, b) => a < b ? a : b);
  final uMax = us.reduce((a, b) => a > b ? a : b);
  final vMin = vs.reduce((a, b) => a < b ? a : b);
  final vMax = vs.reduce((a, b) => a > b ? a : b);
  return uMin < 2 && uMax > 0 && vMin < 2 && vMax > 0;
}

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

  group('path', () {
    test('2.6 starts off the plot, right of its right corner', () {
      for (final c in footprintAt(0)) {
        expect(c.dx > 2 || c.dy < 0, isTrue, reason: '$c');
        expect(projectedX(c), greaterThan(64), reason: '$c');
      }
      expect(truckUVAt(0), truckStartUV);
    });

    test('2.6 parks beside the right side of the plot', () {
      final corners = footprintAt(1);
      for (final c in corners) {
        expect(c.dx, greaterThanOrEqualTo(2), reason: '$c');
        expect(c.dy, inInclusiveRange(0, 2), reason: '$c');
      }
      final uMin = corners.map((c) => c.dx).reduce((a, b) => a < b ? a : b);
      expect(uMin, lessThanOrEqualTo(2.25));
      expect(truckUVAt(1), truckParkedUV);
    });

    test('2.6 a straight line over the grass, inside the map', () {
      const plot = Plot(7, 7);
      double? lastV;
      for (var i = 0; i <= 20; i++) {
        final p = i * 0.05;
        final uv = truckUVAt(p);
        expect(uv.dx, truckUVAt(0).dx, reason: '$p');
        if (lastV != null) expect(uv.dy, greaterThan(lastV), reason: '$p');
        lastV = uv.dy;
        final corners = footprintAt(p);
        expect(stepsOnPlot(corners), isFalse, reason: '$p');
        for (final c in corners) {
          expect(plot.x + c.dx, inInclusiveRange(0, 16), reason: '$p $c');
          expect(plot.y + c.dy, inInclusiveRange(0, 16), reason: '$p $c');
        }
      }
    });
  });
}

Future<TruckComponent> mountTruck(WidgetTester tester) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  final truck = TruckComponent(plot: const Plot(7, 7));
  game.add(truck);
  await tester.runAsync(game.ready);
  return truck;
}

/// World position of the truck at [progress] with `Plot(7, 7)`: the plot
/// diamond center plus the projection of [truckUVAt].
Vector2 expectedPosition(double progress) {
  final center = tileToWorld(const Point(8.0, 8.0));
  final uv = truckUVAt(progress);
  return Vector2(
    center.x + (uv.dx - uv.dy) * 32,
    center.y + (uv.dx + uv.dy) * 16 - 32,
  );
}

void expectPosition(Vector2 actual, Vector2 expected) {
  expect(actual.x, closeTo(expected.x, 1e-9));
  expect(actual.y, closeTo(expected.y, 1e-9));
}

void componentTests() {
  testWidgets('2.6 follows the path and leaves the way it came', (
    tester,
  ) async {
    final truck = await mountTruck(tester);
    expectPosition(truck.position, expectedPosition(0));
    for (final p in [0.0, 0.5, 1.0]) {
      truck.apply(p, 0);
      expectPosition(truck.position, expectedPosition(p));
    }
    truck
      ..apply(1, 18)
      ..apply(0.4, 0);
    final leaving = truck.position.clone();
    final fresh = await mountTruck(tester);
    fresh.apply(0.4, 0);
    expectPosition(leaving, fresh.position);
  });

  testWidgets('2.1 the bed tilts 18 degrees around its hinge, not the cab', (
    tester,
  ) async {
    final truck = await mountTruck(tester);
    expect(truck.bed.position, Vector2(truckBedHinge.dx, truckBedHinge.dy));
    truck.apply(1, 0);
    final hinge = truck.bed.absolutePositionOf(Vector2.zero());
    truck.apply(1, 18);
    expect(truck.bed.angle.abs(), closeTo(18 * math.pi / 180, 1e-9));
    expect(truck.angle, 0);
    final after = truck.bed.absolutePositionOf(Vector2.zero());
    expect(after.x, closeTo(hinge.x, 1e-9));
    expect(after.y, closeTo(hinge.y, 1e-9));
    truck.apply(1, 0);
    expect(truck.bed.angle, 0);
  });

  testWidgets('2.1 the far end of the bed (the cab side) goes up', (
    tester,
  ) async {
    final truck = await mountTruck(tester);
    truck.apply(1, 18);
    final flat = bedCorners(paintTruckBed, truckBedHinge, 0);
    final tilted = bedCorners(paintTruckBed, truckBedHinge, truck.bed.angle);
    var far = (index: 0, distance: -1.0);
    for (var i = 0; i < flat.length; i++) {
      final d = (flat[i] - truckBedHinge).distance;
      if (d > far.distance) far = (index: i, distance: d);
    }
    expect(tilted[far.index].dy, lessThan(flat[far.index].dy));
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
