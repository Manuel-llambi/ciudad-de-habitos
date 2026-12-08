/// Map and camera constants for the city scene. Pure Dart.
abstract final class MapConfig {
  /// Tiles per side of the square map.
  static const int size = 16;

  /// Isometric tile footprint in world pixels.
  static const double tileWidth = 64;
  static const double tileHeight = 32;

  /// Camera zoom limits.
  static const double minZoom = 0.5;
  static const double maxZoom = 2.5;
  static const double initialZoom = 1;

  /// Exponential zoom change per pixel of mouse-wheel scroll.
  static const double scrollZoomSensitivity = 0.0015;

  /// Fixed seed of the terrain: the city looks the same on every launch.
  static const int terrainSeed = 2026;

  /// Decor elements to place, and how many tries before giving up.
  static const int decorCount = 45;
  static const int decorMaxAttempts = 2000;

  /// Small grass strokes drawn on the ground.
  static const int tuftCount = 60;

  /// Side of a habit plot, in tiles.
  static const int plotSize = 2;

  /// Height in world pixels of the terrain edge under the map.
  static const double edgeThickness = 9;
}
