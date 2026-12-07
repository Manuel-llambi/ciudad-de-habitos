import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../iso/iso_projection.dart';
import '../iso/terrain_tiles.dart';
import '../map_config.dart';
import 'scene_colors.dart';

typedef GroundLayerPart = ({Path path, Color color});

/// Everything flat on the map, recorded once into a [Picture]:
/// the terrain edge and the grass checkerboard.
class GroundLayer extends Component {
  GroundLayer() : super(priority: -1);

  final List<GroundLayerPart> _layers = [];
  Picture? _picture;

  /// Layers in drawing order.
  @visibleForTesting
  List<GroundLayerPart> get layers => _layers;

  @override
  Future<void> onLoad() async {
    _layers
      ..add((path: _leftEdge(), color: SceneColors.mapEdgeLight))
      ..add((path: _rightEdge(), color: SceneColors.mapEdgeShadow))
      ..addAll(_checkerboard());
    _picture = _record();
  }

  @override
  void render(Canvas canvas) {
    final picture = _picture;
    if (picture != null) canvas.drawPicture(picture);
  }

  @override
  void onRemove() {
    _picture?.dispose();
    _picture = null;
    super.onRemove();
  }

  Picture _record() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final layer in _layers) {
      canvas.drawPath(layer.path, Paint()..color = layer.color);
    }
    return recorder.endRecording();
  }

  static Offset _world(double tileX, double tileY) {
    final p = tileToWorld(Point(tileX, tileY));
    return Offset(p.x, p.y);
  }

  /// Lit face under the lower-left side, from tile (0, 16) to (16, 16).
  static Path _leftEdge() => _face(_world(0, 16), _world(16, 16));

  /// Shaded face under the lower-right side, from tile (16, 16) to (16, 0).
  static Path _rightEdge() => _face(_world(16, 16), _world(16, 0));

  static Path _face(Offset a, Offset b) {
    const down = Offset(0, MapConfig.edgeThickness);
    return Path()..addPolygon([a, b, b + down, a + down], true);
  }

  static List<GroundLayerPart> _checkerboard() {
    final light = Path();
    final dark = Path();
    for (final tile in terrainTiles()) {
      final points = [for (final c in tile.corners) Offset(c.x, c.y)];
      (tile.isDark ? dark : light).addPolygon(points, true);
    }
    return [
      (path: light, color: SceneColors.grassLight),
      (path: dark, color: SceneColors.grassDark),
    ];
  }
}
