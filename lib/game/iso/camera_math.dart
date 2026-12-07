import 'dart:math';

import '../map_config.dart';
import 'iso_projection.dart';

/// Keeps a world-space camera center inside the map diamond by clamping
/// its tile coordinates to [0, MapConfig.size] on each axis.
Point<double> clampToMap(Point<double> worldCenter) {
  final tile = worldToTile(worldCenter);
  const max = MapConfig.size * 1.0;
  return tileToWorld(Point(tile.x.clamp(0, max), tile.y.clamp(0, max)));
}
