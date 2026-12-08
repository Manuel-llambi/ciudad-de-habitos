import 'dart:math';

import '../../domain/plot.dart';
import '../map_config.dart';

/// Plot centered on the tile corner nearest to [tile]: that corner minus 1
/// on each axis, so the touch falls in the middle of the 2x2 plot.
/// Uses Dart's round(): halves round away from zero.
Plot plotAt(Point<double> tile) => Plot(tile.x.round() - 1, tile.y.round() - 1);

/// True if the whole plot lies inside the map. Decor does not matter.
bool isPlotValid(Plot plot) =>
    plot.x >= 0 &&
    plot.y >= 0 &&
    plot.x + MapConfig.plotSize <= MapConfig.size &&
    plot.y + MapConfig.plotSize <= MapConfig.size;
