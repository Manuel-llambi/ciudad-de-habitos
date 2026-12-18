import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

const _floors = 3;

/// Height of the next floor columns above the floor slab, in px.
const nextFloorColumnHeight = 12.0;

/// Draws building state 4 ("Pisos bajos"), origin at the center of the plot
/// diamond: three floors of wall with open windows, the floor slab on top
/// with the columns of the next floor, scaffold and fence.
void paintLowerFloors(Canvas canvas) =>
    paintFloorsUnderConstruction(canvas, _floors);

/// A building of [floors] floors under construction (states 4 and 5).
void paintFloorsUnderConstruction(Canvas canvas, int floors) {
  final wallTop = slabThickness + floors * floorHeight;
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  paintWalls(canvas, floors);
  paintOpenWindows(canvas, floors);
  paintFoundationSlab(canvas, lift: wallTop);
  paintSteelColumns(
    canvas,
    base: wallTop + slabThickness,
    height: nextFloorColumnHeight,
  );
  paintScaffold(canvas, floors);
  paintFenceFront(canvas);
}
