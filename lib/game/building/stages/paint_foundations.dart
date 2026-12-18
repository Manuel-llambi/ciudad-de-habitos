import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

/// Slab thickness in px. At most 5.2 so the flag of the finished building
/// still fits in the 136 px framing.
const slabThickness = 4.0;

/// Rebar grid on the slab, in `tile` coordinates.
const _rebarAt = [0.45, 0.85, 1.25];
const _rebarHeight = 6.0;
const _rebarWidth = 1.0;

/// Draws building state 2 ("Cimientos"), origin at the center of the plot
/// diamond: soil lot, a concrete slab on the footprint with rebars, and the
/// fence.
void paintFoundations(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  _paintSlab(canvas);
  _paintRebars(canvas);
  paintFence(canvas);
}

/// A low prism on the footprint: light left face, shadow right face and
/// the top face in the middle tone.
void _paintSlab(Canvas canvas) {
  const lo = footprintMin, hi = footprintMax;
  const up = Offset(0, -slabThickness);
  final back = tile(lo, lo), right = tile(hi, lo);
  final front = tile(hi, hi), left = tile(lo, hi);
  canvas
    ..drawPath(
      polygon([left, front, front + up, left + up]),
      fill(SceneColors.concreteLight),
    )
    ..drawPath(
      polygon([front, right, right + up, front + up]),
      fill(SceneColors.concreteShadow),
    )
    ..drawPath(
      polygon([back + up, right + up, front + up, left + up]),
      fill(SceneColors.concrete),
    );
}

/// Vertical bars out of the top of the slab, back to front.
void _paintRebars(Canvas canvas) {
  final rebar = fill(SceneColors.rebar);
  final feet = [
    for (final u in _rebarAt)
      for (final v in _rebarAt) tile(u, v) - const Offset(0, slabThickness),
  ]..sort((a, b) => a.dy.compareTo(b.dy));
  for (final foot in feet) {
    canvas.drawRect(
      Rect.fromLTRB(
        foot.dx - _rebarWidth / 2,
        foot.dy - _rebarHeight,
        foot.dx + _rebarWidth / 2,
        foot.dy,
      ),
      rebar,
    );
  }
}
