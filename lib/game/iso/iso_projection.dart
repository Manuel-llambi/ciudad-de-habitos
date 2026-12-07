import 'dart:math';

import '../map_config.dart';

const double _halfWidth = MapConfig.tileWidth / 2;
const double _halfHeight = MapConfig.tileHeight / 2;

/// Projects a tile-space point (height 0) to world space:
/// ((x − y) × 32, (x + y) × 16).
Point<double> tileToWorld(Point<double> tile) => Point(
  (tile.x - tile.y) * _halfWidth,
  (tile.x + tile.y) * _halfHeight,
);

/// Inverse of [tileToWorld].
Point<double> worldToTile(Point<double> world) {
  final a = world.x / _halfWidth; // x − y
  final b = world.y / _halfHeight; // x + y
  return Point((b + a) / 2, (b - a) / 2);
}
