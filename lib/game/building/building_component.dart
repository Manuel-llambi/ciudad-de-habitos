import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../scatter/scatter.dart';
import 'stage_picture_component.dart';

/// The habit building on its plot, anchored at the center of the 2x2
/// diamond and sorted in depth with the decor. It draws nothing itself:
/// its children draw the current stage.
class BuildingComponent extends PositionComponent {
  BuildingComponent({required this.plot, BuildingStage? stage})
    : _stagePicture = StagePictureComponent(stage: stage),
      super(
        position: _worldPosition(plot),
        priority: depthPriority(_center(plot)),
      );

  final Plot plot;
  final StagePictureComponent _stagePicture;

  @visibleForTesting
  StagePictureComponent get stagePicture => _stagePicture;

  /// The stage shown; null is an empty plot (before the start sequence).
  BuildingStage? get stage => _stagePicture.stage;

  /// Shows [stage] from the next frame on.
  void showStage(BuildingStage? stage) => _stagePicture.show(stage);

  /// Scales the stage drawing by [x] wide and [y] high from its base (the
  /// plot diamond center), for the bounce. Only the drawing scales: crane
  /// and workers stay as they are. Whoever sets it puts it back to (1, 1).
  void setBounce(double x, double y) => _stagePicture.scale = Vector2(x, y);

  @override
  Future<void> onLoad() async {
    await add(_stagePicture);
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
