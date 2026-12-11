import 'dart:ui';

import 'package:ciudad_de_habitos/game/building/building_painters.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

/// One drawing call recorded by [SpyCanvas].
class Shape {
  Shape(this.method, this.paint, this.bounds);

  final Symbol method;
  final Paint? paint;
  final Rect? bounds;

  int get color => paint!.color.toARGB32();
}

/// A canvas that records every call: method name, paint and shape bounds.
///
/// Extends the spy in `decor_painters_test.dart` with the method name and
/// the bounds of the shape (the [Rect], [RRect.outerRect] or
/// [Path.getBounds]).
class SpyCanvas implements Canvas {
  final calls = <Shape>[];

  /// Calls that carry a paint (the drawing calls).
  Iterable<Shape> get shapes => calls.where((c) => c.paint != null);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    Rect? bounds;
    for (final arg in invocation.positionalArguments) {
      if (arg is Rect) bounds = arg;
      if (arg is RRect) bounds = arg.outerRect;
      if (arg is Path) bounds = arg.getBounds();
    }
    final paint = invocation.positionalArguments.whereType<Paint>().firstOrNull;
    calls.add(Shape(invocation.memberName, paint, bounds));
    return null;
  }
}

int argb(Color c) => c.toARGB32();

bool rectContains(Rect outer, Rect inner, double tolerance) =>
    inner.left >= outer.left - tolerance &&
    inner.right <= outer.right + tolerance &&
    inner.top >= outer.top - tolerance &&
    inner.bottom <= outer.bottom + tolerance;

bool insideDiamond(Offset p) => p.dx.abs() / 64 + p.dy.abs() / 32 < 1;

void main() {
  late SpyCanvas canvas;
  late List<Shape> shapes;

  setUp(() {
    canvas = SpyCanvas();
    paintPlotMarked(canvas);
    shapes = canvas.shapes.toList();
  });

  Iterable<Shape> withColor(Color c) => shapes.where((s) => s.color == argb(c));

  /// The trunk shape of a stake whose base is [p], or null.
  Shape? stakeAt(Offset p) {
    for (final s in withColor(SceneColors.trunk)) {
      final b = s.bounds!;
      if (b.left - 1 <= p.dx &&
          p.dx <= b.right + 1 &&
          (b.bottom - p.dy).abs() <= 1 &&
          b.height >= 8) {
        return s;
      }
    }
    return null;
  }

  List<Rect> stakeBoxes() =>
      plotMarkedStakes.map((p) => stakeAt(p)!.bounds!).toList();

  bool isPennant(Shape s) {
    if (s.color != argb(SceneColors.orange)) return false;
    return stakeBoxes().any(
      (stake) =>
          s.bounds!.overlaps(stake.inflate(1)) &&
          s.bounds!.top <= stake.top + 1,
    );
  }

  List<Shape> signLegs() {
    final stakes = plotMarkedStakes.map(stakeAt).toSet();
    return withColor(SceneColors.trunk).where((s) {
      if (stakes.contains(s)) return false;
      final base = s.bounds!.bottomCenter;
      return insideDiamond(base) && base.dy > 0;
    }).toList();
  }

  Shape? signBoard() {
    // Ribbon segments may also cross the legs: the board is the largest.
    final legs = signLegs();
    Shape? board;
    for (final s in withColor(SceneColors.orange)) {
      final b = s.bounds!;
      if (b.width > b.height &&
          legs.any((l) => l.bounds!.overlaps(b)) &&
          (board == null ||
              b.width * b.height >
                  board.bounds!.width * board.bounds!.height)) {
        board = s;
      }
    }
    return board;
  }

  test('scene tokens match the design system', () {
    expect(SceneColors.lotGrass, const Color(0xFFC5E3A6));
    expect(SceneColors.lotGrassStripe, const Color(0xFFBBDC9B));
    expect(SceneColors.plotSideLight, const Color(0xFFF6E3C3));
    expect(SceneColors.plotSideShadow, const Color(0xFFE3C9A0));
  });

  test('uses only plot tokens, fills only, and only measurable shapes', () {
    final allowed = {
      SceneColors.lotGrass,
      SceneColors.lotGrassStripe,
      SceneColors.plotSideLight,
      SceneColors.plotSideShadow,
      SceneColors.trunk,
      SceneColors.trunkShadow,
      SceneColors.orange,
      SceneColors.cream,
      SceneColors.contactShadow,
    }.map(argb).toSet();
    final required = allowed.difference({argb(SceneColors.contactShadow)});

    expect(shapes, isNotEmpty);
    for (final s in shapes) {
      expect(allowed, contains(s.color), reason: '${s.paint!.color}');
      expect(s.paint!.style, PaintingStyle.fill);
    }
    expect(shapes.map((s) => s.color).toSet(), containsAll(required));

    const drawMethods = {#drawRect, #drawRRect, #drawOval, #drawPath};
    const otherMethods = {#save, #restore, #translate};
    for (final call in canvas.calls) {
      expect(
        drawMethods.union(otherMethods),
        contains(call.method),
        reason: '${call.method}',
      );
      if (call.paint != null) expect(drawMethods, contains(call.method));
    }
  });

  test('draws the lot with stripes and a two-sided platform', () {
    const lot = Rect.fromLTRB(-64, -32, 64, 32);
    final lots = withColor(SceneColors.lotGrass).where(
      (s) =>
          (s.bounds!.left - lot.left).abs() < 0.01 &&
          (s.bounds!.top - lot.top).abs() < 0.01 &&
          (s.bounds!.right - lot.right).abs() < 0.01 &&
          (s.bounds!.bottom - lot.bottom).abs() < 0.01,
    );
    expect(lots, isNotEmpty);

    final stripes = withColor(SceneColors.lotGrassStripe).toList();
    expect(stripes.length, greaterThanOrEqualTo(2));
    for (final s in stripes) {
      expect(rectContains(lot, s.bounds!, 0.01), isTrue, reason: '$s');
    }

    final light = withColor(SceneColors.plotSideLight).single.bounds!;
    expect(light.left, closeTo(-64, 0.01));
    expect(light.right, closeTo(0, 0.01));
    expect(light.bottom, closeTo(34, 0.01));

    final shadow = withColor(SceneColors.plotSideShadow).single.bounds!;
    expect(shadow.left, closeTo(0, 0.01));
    expect(shadow.right, closeTo(64, 0.01));
    expect(shadow.bottom, closeTo(34, 0.01));
  });

  test('places one stake near each corner, each with a pennant on top', () {
    expect(plotMarkedStakes, hasLength(4));
    for (final p in plotMarkedStakes) {
      expect(insideDiamond(p), isTrue, reason: '$p');
    }
    Offset by(double Function(Offset) key, {required bool max}) =>
        plotMarkedStakes.reduce((a, b) => (key(a) > key(b)) == max ? a : b);
    final corners = {
      by((p) => p.dx, max: false),
      by((p) => p.dx, max: true),
      by((p) => p.dy, max: false),
      by((p) => p.dy, max: true),
    };
    expect(corners, hasLength(4));

    for (final p in plotMarkedStakes) {
      final stake = stakeAt(p);
      expect(stake, isNotNull, reason: 'stake at $p');
      final box = stake!.bounds!;
      final pennants = withColor(SceneColors.orange).where(
        (s) =>
            s.bounds!.overlaps(box.inflate(1)) && s.bounds!.top <= box.top + 1,
      );
      expect(pennants, isNotEmpty, reason: 'pennant at $p');
    }
  });

  test('draws a construction sign in the front half of the lot', () {
    expect(signLegs().length, greaterThanOrEqualTo(2));
    expect(signBoard(), isNotNull);
  });

  test('runs an orange and cream ribbon along the four sides', () {
    final board = signBoard()!;
    final rest = shapes.where((s) {
      if (identical(s, board)) return false;
      if (s.color == argb(SceneColors.cream) &&
          rectContains(board.bounds!, s.bounds!, 0.5)) {
        return false;
      }
      return true;
    }).toList();

    final left = plotMarkedStakes.reduce((a, b) => a.dx < b.dx ? a : b);
    final right = plotMarkedStakes.reduce((a, b) => a.dx > b.dx ? a : b);
    final back = plotMarkedStakes.reduce((a, b) => a.dy < b.dy ? a : b);
    final front = plotMarkedStakes.reduce((a, b) => a.dy > b.dy ? a : b);
    final sides = {
      'left-back': (left, back),
      'back-right': (back, right),
      'right-front': (right, front),
      'front-left': (front, left),
    };

    for (final MapEntry(key: name, value: (a, b)) in sides.entries) {
      final topA = stakeAt(a)!.bounds!.top;
      final topB = stakeAt(b)!.bounds!.top;
      final box = Rect.fromLTRB(
        a.dx < b.dx ? a.dx : b.dx,
        topA < topB ? topA : topB,
        a.dx > b.dx ? a.dx : b.dx,
        a.dy > b.dy ? a.dy : b.dy,
      );
      final inside = rest.where((s) => rectContains(box, s.bounds!, 0.5));
      expect(
        inside.where((s) => s.color == argb(SceneColors.cream)),
        isNotEmpty,
        reason: '$name: cream',
      );
      expect(
        inside.where(
          (s) => s.color == argb(SceneColors.orange) && !isPennant(s),
        ),
        isNotEmpty,
        reason: '$name: orange',
      );
    }
  });

  test('stays inside the framing box', () {
    for (final s in shapes) {
      final b = s.bounds!;
      expect(b.left, greaterThanOrEqualTo(-64), reason: '$b');
      expect(b.right, lessThanOrEqualTo(64), reason: '$b');
      expect(b.top, greaterThanOrEqualTo(-128), reason: '$b');
      expect(b.bottom, lessThanOrEqualTo(34), reason: '$b');
    }
  });

  test('paints on a real canvas without throwing', () {
    final recorder = PictureRecorder();
    paintPlotMarked(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
