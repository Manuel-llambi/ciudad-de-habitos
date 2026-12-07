import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../iso/iso_projection.dart';
import '../iso/terrain_tiles.dart';
import '../map_config.dart';
import '../scatter/scatter.dart';
import 'scene_colors.dart';

/// One flat layer: filled when [strokeWidth] is null, stroked otherwise.
typedef GroundLayerPart = ({Path path, Color color, double? strokeWidth});

/// Everything flat on the map, recorded once into a [Picture]:
/// clouds, the terrain edge, the grass checkerboard and grass tufts.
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
      ..add((path: _clouds(), color: _cloudColor, strokeWidth: null))
      ..add((
        path: _leftEdge(),
        color: SceneColors.mapEdgeLight,
        strokeWidth: null,
      ))
      ..add((
        path: _rightEdge(),
        color: SceneColors.mapEdgeShadow,
        strokeWidth: null,
      ))
      ..addAll(_checkerboard())
      ..add((
        path: _tufts(),
        color: SceneColors.grassTuft,
        strokeWidth: _tuftStroke,
      ));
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
      final paint = Paint()..color = layer.color;
      final stroke = layer.strokeWidth;
      if (stroke != null) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;
      }
      canvas.drawPath(layer.path, paint);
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
      (path: light, color: SceneColors.grassLight, strokeWidth: null),
      (path: dark, color: SceneColors.grassDark, strokeWidth: null),
    ];
  }

  static final _cloudColor = SceneColors.cloud.withValues(alpha: 0.95);
  static const double _tuftStroke = 1.2;

  /// Soft clouds: a wide oval with two puffs on top, around each center.
  static Path _clouds() {
    final path = Path();
    for (final c in cloudCenters) {
      final center = Offset(c.x, c.y);
      path
        ..addOval(Rect.fromCenter(center: center, width: 84, height: 26))
        ..addOval(
          Rect.fromCircle(center: center + const Offset(-14, -10), radius: 15),
        )
        ..addOval(
          Rect.fromCircle(center: center + const Offset(12, -12), radius: 18),
        );
    }
    return path;
  }

  /// Short "v" strokes, one per tuft position.
  static Path _tufts() {
    final path = Path();
    for (final t in scatterTufts(MapConfig.terrainSeed)) {
      final base = _world(t.x, t.y);
      path
        ..moveTo(base.dx - 2, base.dy - 3)
        ..lineTo(base.dx, base.dy)
        ..lineTo(base.dx + 2, base.dy - 3);
    }
    return path;
  }
}
