/// Map and camera constants for the city scene. Pure Dart.
abstract final class MapConfig {
  /// Tiles per side of the square map.
  static const int size = 16;

  /// Isometric tile footprint in world pixels.
  static const double tileWidth = 64;
  static const double tileHeight = 32;
}
