import 'dart:ui';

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
/// Shared by the stage painter tests. Extends the spy in
/// `decor_painters_test.dart` with the method name and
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

/// Real height of a recorded drawing above the plot diamond center:
/// `-minTop` rounded up, over every drawing call.
double realTopHeight(SpyCanvas canvas) {
  final minTop = canvas.shapes
      .map((s) => s.bounds!.top)
      .reduce((a, b) => a < b ? a : b);
  return (-minTop).ceilToDouble();
}
