import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// One drawing call recorded by [SpyCanvas].
class Shape {
  Shape(
    this.method,
    this.paint,
    this.bounds, [
    this.outline,
    this.args = const [],
  ]);

  final Symbol method;
  final Paint? paint;
  final Rect? bounds;

  /// The drawn shape as a path (a rect, oval or path call), for outline
  /// checks; null for calls without a shape.
  final Path? outline;

  /// The positional arguments of the call, such as the offsets of
  /// `translate`, the factors of `scale` or the [Picture] of `drawPicture`.
  final List<Object?> args;

  int get color => paint!.color.toARGB32();
}

/// A canvas that records every call: method name, paint and shape bounds.
///
/// Shared by the stage painter tests. Extends the spy in
/// `decor_painters_test.dart` with the method name and
/// the bounds of the shape (the [Rect], [RRect.outerRect],
/// [Path.getBounds], the square around a circle, or the box around a line
/// grown by half its stroke width).
class SpyCanvas implements Canvas {
  final calls = <Shape>[];

  /// Calls that carry a paint (the drawing calls).
  Iterable<Shape> get shapes => calls.where((c) => c.paint != null);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    Rect? bounds;
    Path? outline;
    for (final arg in invocation.positionalArguments) {
      if (arg is Rect) {
        bounds = arg;
        outline = invocation.memberName == #drawOval
            ? (Path()..addOval(arg))
            : (Path()..addRect(arg));
      }
      if (arg is RRect) {
        bounds = arg.outerRect;
        outline = Path()..addRRect(arg);
      }
      if (arg is Path) {
        bounds = arg.getBounds();
        outline = arg;
      }
    }
    if (invocation.memberName == #drawCircle) {
      final [center as Offset, radius as double, ...] =
          invocation.positionalArguments;
      bounds = Rect.fromCircle(center: center, radius: radius);
      outline = Path()..addOval(bounds);
    }
    final paint = invocation.positionalArguments.whereType<Paint>().firstOrNull;
    if (invocation.memberName == #drawLine) {
      // The box between the two ends grown by half the stroke width on each
      // side: exact for round caps, which reach that far in every direction.
      final [p1 as Offset, p2 as Offset, ...] = invocation.positionalArguments;
      bounds = Rect.fromPoints(p1, p2).inflate(paint!.strokeWidth / 2);
      outline = Path()..addRect(bounds);
    }
    calls.add(
      Shape(
        invocation.memberName,
        paint,
        bounds,
        outline,
        List.unmodifiable(invocation.positionalArguments),
      ),
    );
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

/// Points every [step] px along the outline of [shape].
Iterable<Offset> outlinePoints(Shape shape, {double step = 1}) sync* {
  for (final metric in shape.outline!.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += step) {
      yield metric.getTangentForOffset(d)!.position;
    }
    yield metric.getTangentForOffset(metric.length)!.position;
  }
}

/// Whether the whole outline of [shape] lies inside the plot diamond. The
/// diamond is convex, so this is the same as every polygon vertex inside.
bool outlineInsideDiamond(Shape shape) =>
    outlinePoints(shape).every(insideDiamond);

/// Real height of a recorded drawing above the plot diamond center:
/// `-minTop` rounded up, over every drawing call.
double realTopHeight(SpyCanvas canvas) {
  final minTop = canvas.shapes
      .map((s) => s.bounds!.top)
      .reduce((a, b) => a < b ? a : b);
  return (-minTop).ceilToDouble();
}

/// Same method, color and bounds, call by call.
void expectSameCalls(List<Shape> actual, List<Shape> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; i++) {
    expect(actual[i].method, expected[i].method, reason: 'call $i');
    expect(actual[i].paint?.color, expected[i].paint?.color, reason: '$i');
    expect(actual[i].bounds, expected[i].bounds, reason: 'call $i');
  }
}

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
