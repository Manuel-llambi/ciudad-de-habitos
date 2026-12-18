import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../scatter/scatter.dart';
import 'stages/paint_stage.dart';

/// The habit building on its plot, anchored at the center of the 2x2
/// diamond and sorted in depth with the decor. Its drawing is recorded
/// once into a [Picture] on load and replayed every frame.
class BuildingComponent extends PositionComponent {
  BuildingComponent({required this.plot, required this.stage})
    : super(
        position: _worldPosition(plot),
        priority: depthPriority(_center(plot)),
      );

  final Plot plot;
  final BuildingStage stage;

  Picture? _picture;

  @visibleForTesting
  Picture? get picture => _picture;

  @override
  Future<void> onLoad() async {
    final recorder = PictureRecorder();
    paintStage(Canvas(recorder), BuildingStage.plotMarked);
    _picture = recorder.endRecording();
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

  /// Center of the plot diamond, in tiles.
  static Point<double> _center(Plot plot) {
    const half = MapConfig.plotSize / 2;
    return Point(plot.x + half, plot.y + half);
  }

  static Vector2 _worldPosition(Plot plot) {
    final p = tileToWorld(_center(plot));
    return Vector2(p.x, p.y);
  }
}
