import 'dart:ui';

import '../../../domain/building_stage.dart';
import 'paint_plot_marked.dart';

/// Draws [stage] without crane or workers, origin at the center of the plot
/// diamond.
void paintStage(Canvas canvas, BuildingStage stage) {
  switch (stage) {
    case BuildingStage.plotMarked:
      paintPlotMarked(canvas);
    default:
      throw UnimplementedError('$stage');
  }
}

/// Pixels the drawing of [stage] reaches above the plot diamond center
/// (at most 136). The dust cloud covers up to this height.
double stageTopHeight(BuildingStage stage) => switch (stage) {
  BuildingStage.plotMarked => 34,
  _ => throw UnimplementedError('$stage'),
};
