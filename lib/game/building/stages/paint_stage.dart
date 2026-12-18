import 'dart:ui';

import '../../../domain/building_stage.dart';
import 'paint_excavation.dart';
import 'paint_foundations.dart';
import 'paint_inaugurated.dart';
import 'paint_lower_floors.dart';
import 'paint_plot_marked.dart';
import 'paint_roof_and_glass.dart';
import 'paint_structure.dart';
import 'paint_upper_floors.dart';

/// Draws [stage] without crane or workers, origin at the center of the plot
/// diamond.
void paintStage(Canvas canvas, BuildingStage stage) {
  switch (stage) {
    case BuildingStage.plotMarked:
      paintPlotMarked(canvas);
    case BuildingStage.excavation:
      paintExcavation(canvas);
    case BuildingStage.foundations:
      paintFoundations(canvas);
    case BuildingStage.structure:
      paintStructure(canvas);
    case BuildingStage.lowerFloors:
      paintLowerFloors(canvas);
    case BuildingStage.upperFloors:
      paintUpperFloors(canvas);
    case BuildingStage.roofAndGlass:
      paintRoofAndGlass(canvas);
    case BuildingStage.inaugurated:
      paintInaugurated(canvas);
  }
}

/// Pixels the drawing of [stage] reaches above the plot diamond center
/// (at most 136). The dust cloud covers up to this height.
double stageTopHeight(BuildingStage stage) => switch (stage) {
  BuildingStage.plotMarked => 34,
  BuildingStage.excavation => 35,
  BuildingStage.foundations => 35,
  BuildingStage.structure => 60,
  BuildingStage.lowerFloors => 92,
  BuildingStage.upperFloors => 124,
  BuildingStage.roofAndGlass => 125,
  BuildingStage.inaugurated => 135,
};
