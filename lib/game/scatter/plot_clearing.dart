import 'dart:math';

import '../../domain/plot.dart';
import 'decor.dart';

/// Side of a plot, in tiles.
const double _plotSide = 2;

/// Whether the element's circle (base point and radius) overlaps the 2x2
/// plot square, so it must be cleared before building.
bool touchesPlot(Decor decor, Plot plot) {
  final p = decor.tile;
  final closest = Point(
    p.x.clamp(plot.x * 1.0, plot.x + _plotSide),
    p.y.clamp(plot.y * 1.0, plot.y + _plotSide),
  );
  return p.distanceTo(closest) < decor.kind.radius;
}

/// The elements that do not touch [plot], in the same order.
List<Decor> decorOutsidePlot(List<Decor> decor, Plot plot) =>
    decor.where((d) => !touchesPlot(d, plot)).toList();
