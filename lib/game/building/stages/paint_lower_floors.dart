import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

/// Draws building state 4 ("Pisos bajos"), origin at the center of the plot
/// diamond: three floors of wall with open windows, the floor slab on top
/// with the columns of the next floor, scaffold and fence.
void paintLowerFloors(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  paintFloorsInProgress(canvas, 3);
  paintFenceFront(canvas);
}
