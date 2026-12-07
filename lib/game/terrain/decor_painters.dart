import 'dart:ui';

import '../scatter/decor.dart';
import 'scene_colors.dart';

/// Paints one decor element with its base at (0, 0), growing upwards
/// (negative y). Soft shapes in three tones, no outlines, light from the
/// top left and a contact shadow cast to the right.
void paintDecor(Canvas canvas, DecorKind kind) {
  switch (kind) {
    case DecorKind.roundTree:
      _paintRoundTree(canvas, 1);
    case DecorKind.bigTree:
      _paintBigTree(canvas);
    case DecorKind.pine:
      _paintPine(canvas);
    case DecorKind.cherry:
      _paintCherry(canvas);
    case DecorKind.bush:
      _paintBush(canvas);
    case DecorKind.flowers:
      _paintFlowers(canvas);
    case DecorKind.rock:
      _paintRock(canvas);
  }
}

Paint _fill(Color color) => Paint()..color = color;

void _shadow(Canvas canvas, double width, double height) {
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(width * 0.15, 0),
      width: width,
      height: height,
    ),
    _fill(SceneColors.contactShadow),
  );
}

void _trunk(Canvas canvas, double height, double width) {
  canvas
    ..drawRect(
      Rect.fromLTWH(-width / 2, -height, width, height),
      _fill(SceneColors.trunk),
    )
    ..drawRect(
      Rect.fromLTWH(0, -height, width / 2, height),
      _fill(SceneColors.trunkShadow),
    );
}

/// Three overlapping circles: shadow (bottom right), base, light (top left).
void _crown(
  Canvas canvas,
  Offset center,
  double radius, {
  required Color light,
  required Color base,
  required Color shadow,
}) {
  canvas
    ..drawCircle(
      center + Offset(radius * 0.2, radius * 0.18),
      radius,
      _fill(shadow),
    )
    ..drawCircle(center, radius * 0.9, _fill(base))
    ..drawCircle(
      center + Offset(-radius * 0.3, -radius * 0.3),
      radius * 0.45,
      _fill(light),
    );
}

void _paintRoundTree(Canvas canvas, double scale) {
  _shadow(canvas, 22 * scale, 8 * scale);
  _trunk(canvas, 13 * scale, 3 * scale);
  _crown(
    canvas,
    Offset(0, -17 * scale),
    10.5 * scale,
    light: SceneColors.treeLight,
    base: SceneColors.tree,
    shadow: SceneColors.treeShadow,
  );
}

void _paintBigTree(Canvas canvas) {
  const s = 1.4;
  _shadow(canvas, 30, 11);
  _trunk(canvas, 18, 4);
  for (final (center, radius) in const [
    (Offset(-6, -19), 8.0),
    (Offset(6, -20), 8.5),
    (Offset(0, -26), 10.5 * s * 0.75),
  ]) {
    _crown(
      canvas,
      center,
      radius,
      light: SceneColors.treeLight,
      base: SceneColors.tree,
      shadow: SceneColors.treeShadow,
    );
  }
}

void _paintPine(Canvas canvas) {
  _shadow(canvas, 18, 7);
  _trunk(canvas, 5, 3);
  // Three stacked tiers, each split into a lit and a shaded half.
  for (final (base, top, halfWidth) in const [
    (-4.0, -18.0, 9.0),
    (-12.0, -26.0, 7.5),
    (-19.0, -33.0, 5.5),
  ]) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, top)
          ..lineTo(-halfWidth, base)
          ..quadraticBezierTo(-halfWidth * 0.5, base + 2, 0, base + 1.5)
          ..close(),
        _fill(base == -4.0 ? SceneColors.pine : SceneColors.pineLight),
      )
      ..drawPath(
        Path()
          ..moveTo(0, top)
          ..lineTo(halfWidth, base)
          ..quadraticBezierTo(halfWidth * 0.5, base + 2, 0, base + 1.5)
          ..close(),
        _fill(SceneColors.pineShadow),
      );
  }
}

void _paintCherry(Canvas canvas) {
  _shadow(canvas, 22, 8);
  _trunk(canvas, 13, 3);
  const center = Offset(0, -17);
  _crown(
    canvas,
    center,
    10.5,
    light: SceneColors.cherryLight,
    base: SceneColors.cherry,
    shadow: SceneColors.cherryShadow,
  );
  // A few blossoms.
  for (final dot in const [
    Offset(-4, -3),
    Offset(3, -5),
    Offset(5, 2),
    Offset(-2, 4),
  ]) {
    canvas.drawCircle(center + dot, 1.1, _fill(SceneColors.cream));
  }
}

void _paintBush(Canvas canvas) {
  _shadow(canvas, 18, 6);
  for (final (center, radius) in const [
    (Offset(-5, -5), 5.0),
    (Offset(5, -5), 5.0),
    (Offset(0, -8), 6.0),
  ]) {
    _crown(
      canvas,
      center,
      radius,
      light: SceneColors.treeLight,
      base: SceneColors.tree,
      shadow: SceneColors.treeShadow,
    );
  }
}

void _paintFlowers(Canvas canvas) {
  _shadow(canvas, 14, 5);
  const blooms = [
    (Offset(-5, -6), SceneColors.orange),
    (Offset(-1, -8), SceneColors.yellow),
    (Offset(3, -6), SceneColors.coral),
    (Offset(6, -8), SceneColors.cream),
  ];
  for (final (head, color) in blooms) {
    canvas
      ..drawRect(
        Rect.fromLTWH(head.dx - 0.5, head.dy, 1, -head.dy),
        _fill(SceneColors.tree),
      )
      ..drawCircle(head, 2, _fill(color));
  }
}

void _paintRock(Canvas canvas) {
  _shadow(canvas, 16, 5);
  canvas
    ..drawOval(
      Rect.fromCenter(center: const Offset(0, -3), width: 14, height: 8),
      _fill(SceneColors.rock),
    )
    ..drawOval(
      Rect.fromCenter(center: const Offset(-1, -5), width: 10, height: 5),
      _fill(SceneColors.rockLight),
    )
    ..drawOval(
      Rect.fromCenter(center: const Offset(-3, -6), width: 3, height: 1.5),
      _fill(SceneColors.rockHighlight),
    )
    ..drawOval(
      Rect.fromCenter(center: const Offset(8, -1.5), width: 6, height: 4),
      _fill(SceneColors.rock),
    );
}
