import 'dart:math';

import 'package:flame/game.dart';

import 'iso/iso_projection.dart';
import 'map_config.dart';
import 'terrain_placeholder.dart';

/// The city scene: terrain in the world and a camera over it.
class CityGame extends FlameGame {
  @override
  Future<void> onLoad() async {
    world.add(TerrainPlaceholder());

    final center = tileToWorld(
      const Point(MapConfig.size / 2, MapConfig.size / 2),
    );
    camera.viewfinder
      ..position = Vector2(center.x, center.y)
      ..zoom = MapConfig.initialZoom;
  }
}
