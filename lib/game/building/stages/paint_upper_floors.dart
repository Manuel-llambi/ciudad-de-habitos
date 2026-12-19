import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

/// Draws building state 5 ("Pisos altos"), origin at the center of the plot
/// diamond: five floors of wall with open windows, the floor slab on top
/// with the columns of the next floor, scaffold and fence.
void paintUpperFloors(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  paintFloorsInProgress(canvas, 5);
  paintFenceFront(canvas);
}
