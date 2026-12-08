import 'dart:math';

import '../../domain/plot.dart';
import '../map_config.dart';
import 'decor.dart';

/// Whether the element's circle (base point and radius) overlaps the 2x2
/// plot square, so it must be cleared before building.
bool touchesPlot(Decor decor, Plot plot) {
  final p = decor.tile;
  final closest = Point(
    p.x.clamp(plot.x * 1.0, (plot.x + MapConfig.plotSize).toDouble()),
    p.y.clamp(plot.y * 1.0, (plot.y + MapConfig.plotSize).toDouble()),
  );
  return p.distanceTo(closest) < decor.kind.radius;
}

/// The elements that do not touch [plot], in the same order.
List<Decor> decorOutsidePlot(List<Decor> decor, Plot plot) =>
    decor.where((d) => !touchesPlot(d, plot)).toList();
