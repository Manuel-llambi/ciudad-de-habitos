import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

/// Pit opening, in tiles (u and v from [_pitFrom] to [_pitTo]).
const _pitFrom = 0.3;
const _pitTo = 1.65;

/// Pit depth: 8 px down on screen is 0.25 tile along u and v.
const _pitDepth = 8 / 32;

/// Draws building state 1 ("Excavación"), origin at the center of the plot
/// diamond: soil lot with stripes, a pit, two soil mounds and the fence.
void paintExcavation(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  _paintPit(canvas);
  _paintMounds(canvas);
  paintFence(canvas);
}

/// The pit seen from above: its two back walls and the visible floor fill
/// the opening exactly, so nothing spills out of it.
void _paintPit(Canvas canvas) {
  const a = _pitFrom, b = _pitTo, d = _pitFrom + _pitDepth;
  canvas
    // Back-left wall (u = a) looks to the lower right: shadow.
    ..drawPath(
      polygon([tile(a, a), tile(a, b), tile(d, b), tile(d, d)]),
      fill(SceneColors.pitWallShadow),
    )
    // Back-right wall (v = a) looks to the lower left: light.
    ..drawPath(
      polygon([tile(a, a), tile(b, a), tile(b, d), tile(d, d)]),
      fill(SceneColors.pitWallLight),
    )
    // Floor: the opening moved down by the depth, cut by the opening.
    ..drawPath(
      polygon([tile(d, d), tile(b, d), tile(b, b), tile(d, b)]),
      fill(SceneColors.pit),
    );
}

/// Two dug-out soil mounds on the back rim of the pit, where the front
/// fence does not hide them.
void _paintMounds(Canvas canvas) {
  final mound = fill(SceneColors.soilDark);
  for (final (u, v) in const [(1.25, 0.24), (0.24, 0.9)]) {
    canvas.drawOval(
      Rect.fromCenter(center: tile(u, v), width: 8, height: 4),
      mound,
    );
  }
}
