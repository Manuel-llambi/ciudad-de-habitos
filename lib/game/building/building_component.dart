import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../scatter/scatter.dart';
import 'crane_component.dart';
import 'stage_picture_component.dart';
import 'workers_component.dart';

/// The habit building on its plot, anchored at the center of the 2x2
/// diamond and sorted in depth with the decor. It draws nothing itself:
/// its children draw the current stage.
class BuildingComponent extends PositionComponent {
  BuildingComponent({required this.plot, BuildingStage? stage})
    : _stagePicture = StagePictureComponent(stage: stage),
      _crane = stageHasCrane(stage) ? _newCrane() : null,
      _workers = stageHasWorkers(stage) ? _newWorkers() : null,
      super(
        position: _worldPosition(plot),
        priority: depthPriority(_center(plot)),
      );

  final Plot plot;
  final StagePictureComponent _stagePicture;
  CraneComponent? _crane;
  WorkersComponent? _workers;

  @visibleForTesting
  StagePictureComponent get stagePicture => _stagePicture;

  /// The stage shown; null is an empty plot (before the start sequence).
  BuildingStage? get stage => _stagePicture.stage;

  /// Shows [stage] from the next frame on.
  void showStage(BuildingStage? stage) {
    _stagePicture.show(stage);
    final crane = _crane;
    if (stageHasCrane(stage) && crane == null) {
      final added = _crane = _newCrane();
      if (isLoaded) add(added);
    } else if (!stageHasCrane(stage) && crane != null) {
      _crane = null;
      if (isLoaded) remove(crane);
    }
    final workers = _workers;
    if (stageHasWorkers(stage) && workers == null) {
      final added = _workers = _newWorkers(reduceMotion: _reduceMotion);
      if (isLoaded) add(added);
    } else if (!stageHasWorkers(stage) && workers != null) {
      _workers = null;
      if (isLoaded) remove(workers);
    }
  }

  /// The crane, in the stages that have one.
  @visibleForTesting
  CraneComponent? get crane => _crane;

  /// Turns the crane jib [degrees]; without a crane it does nothing.
  void setBoomAngle(double degrees) => _crane?.setBoomAngle(degrees);

  /// Drawn before the stage picture: the building covers it.
  static CraneComponent _newCrane() => CraneComponent()..priority = -1;

  /// The workers, in the stages that have them.
  @visibleForTesting
  WorkersComponent? get workers => _workers;

  /// Drawn after the stage picture: in front of the works.
  static WorkersComponent _newWorkers({bool reduceMotion = false}) =>
      WorkersComponent()
        ..priority = 1
        ..reduceMotion = reduceMotion;

  bool _reduceMotion = false;

  /// Whether the workers stay still in pose a. It reaches the current
  /// workers and the ones created later.
  bool get reduceMotion => _reduceMotion;
  set reduceMotion(bool value) {
    _reduceMotion = value;
    _workers?.reduceMotion = value;
  }

  /// Scales the stage drawing by [x] wide and [y] high from its base (the
  /// plot diamond center), for the bounce. Only the drawing scales: crane
  /// and workers stay as they are. Whoever sets it puts it back to (1, 1).
  void setBounce(double x, double y) => _stagePicture.scale = Vector2(x, y);

  @override
  Future<void> onLoad() async {
    await add(_stagePicture);
    final crane = _crane;
    if (crane != null) await add(crane);
    final workers = _workers;
    if (workers != null) await add(workers);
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
