import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import 'iso/terrain_tiles.dart';

// Placeholder until scene palette tokens exist.
const _lightGrass = Color(0xFF7CB342);
// Placeholder until scene palette tokens exist.
const _darkGrass = Color(0xFF689F38);

/// Draws the whole map ground as a two-shade checkerboard.
///
/// Builds one path per shade once, so each frame costs two draw calls.
class TerrainPlaceholder extends Component {
  final Path _lightPath = Path();
  final Path _darkPath = Path();

  final Paint _lightPaint = Paint()..color = _lightGrass;
  final Paint _darkPaint = Paint()..color = _darkGrass;

  @visibleForTesting
  Path get lightPath => _lightPath;

  @visibleForTesting
  Path get darkPath => _darkPath;

  @override
  Future<void> onLoad() async {
    for (final tile in terrainTiles()) {
      final points = [for (final c in tile.corners) Offset(c.x, c.y)];
      (tile.isDark ? _darkPath : _lightPath).addPolygon(points, true);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas
      ..drawPath(_lightPath, _lightPaint)
      ..drawPath(_darkPath, _darkPaint);
  }
}
