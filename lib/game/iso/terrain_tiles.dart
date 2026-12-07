import 'dart:math';

import '../map_config.dart';
import 'iso_projection.dart';

/// One ground tile of the map. Decides shade and shape, never draws.
class TerrainTile {
  const TerrainTile(this.x, this.y);

  final int x;
  final int y;

  /// Checkerboard: tiles with odd `x + y` use the dark shade.
  bool get isDark => (x + y).isOdd;

  /// World-space diamond corners in drawing order:
  /// (x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1).
  List<Point<double>> get corners => [
    tileToWorld(Point(x.toDouble(), y.toDouble())),
    tileToWorld(Point(x + 1.0, y.toDouble())),
    tileToWorld(Point(x + 1.0, y + 1.0)),
    tileToWorld(Point(x.toDouble(), y + 1.0)),
  ];
}

/// All tiles of the [MapConfig.size] × [MapConfig.size] map.
List<TerrainTile> terrainTiles() => [
  for (var y = 0; y < MapConfig.size; y++)
    for (var x = 0; x < MapConfig.size; x++) TerrainTile(x, y),
];
