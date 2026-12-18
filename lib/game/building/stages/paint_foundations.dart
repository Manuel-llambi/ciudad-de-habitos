import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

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
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  _paintRebars(canvas);
  paintFenceFront(canvas);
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
