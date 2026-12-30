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
import 'workers/worker_layer_component.dart';
import 'workers/worker_timeline.dart';

/// The habit building on its plot, anchored at the center of the 2x2
/// diamond and sorted in depth with the decor. It draws nothing itself:
/// its children draw the current stage, the crane and the workers. It owns
/// the workers' clock and the two worker layers, behind and in front of
/// the stage picture, which read it as their [WorkerCrew].
class BuildingComponent extends PositionComponent implements WorkerCrew {
  BuildingComponent({required this.plot, BuildingStage? stage})
    : _stagePicture = StagePictureComponent(stage: stage),
      _crane = stageHasCrane(stage) ? _newCrane() : null,
      super(
        position: _worldPosition(plot),
        priority: depthPriority(_center(plot)),
      );

  final Plot plot;
  final StagePictureComponent _stagePicture;
  CraneComponent? _crane;

  @visibleForTesting
  StagePictureComponent get stagePicture => _stagePicture;

  /// The stage shown; null is an empty plot (before the start sequence).
  @override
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
  }

  /// The crane, in the stages that have one.
  @visibleForTesting
  CraneComponent? get crane => _crane;

  /// Turns the crane jib [degrees]; without a crane it does nothing.
  void setBoomAngle(double degrees) => _crane?.setBoomAngle(degrees);

  /// Drawn before the stage picture: the building covers it.
  static CraneComponent _newCrane() => CraneComponent()..priority = -1;

  /// The workers behind the stage picture, drawn before the crane. Always
  /// there; it shows nobody in the stages without workers.
  @visibleForTesting
  late final WorkerLayerComponent backWorkers = WorkerLayerComponent(
    layer: WorkerLayer.back,
    crew: this,
  )..priority = -2;

  /// The workers in front of the stage picture. Always there; it shows
  /// nobody in the stages without workers.
  @visibleForTesting
  late final WorkerLayerComponent frontWorkers = WorkerLayerComponent(
    layer: WorkerLayer.front,
    crew: this,
  )..priority = 1;

  double _workerSeconds = 0;

  /// Seconds of the worker loop, 0..[workerLoopSeconds]. Starts at 0 when
  /// the component is created; runs only while the stage shows workers;
  /// never resets on a stage change.
  @override
  double get workerSeconds => _workerSeconds;

  /// Whether the workers stay still on their stop frames. The layers read
  /// it on every frame.
  @override
  bool reduceMotion = false;

  double _bounceY = 1;

  /// Vertical scale of the bounce set by [setBounce]; 1 when not bouncing.
  /// A stage change does not touch it.
  @override
  double get bounceY => _bounceY;

  /// Scales the stage drawing by [x] wide and [y] high from its base (the
  /// plot diamond center), for the bounce. Only the drawing scales: the
  /// roof workers follow the slab with [y] (through [bounceY]); the ground
  /// workers and the crane stay as they are. Whoever sets it puts it back
  /// to (1, 1).
  void setBounce(double x, double y) {
    _stagePicture.scale = Vector2(x, y);
    _bounceY = y;
  }

  @override
  void update(double dt) {
    if (stageHasGroundWorkers(stage)) {
      _workerSeconds = (_workerSeconds + dt) % workerLoopSeconds;
    }
  }

  @override
  Future<void> onLoad() async {
    await add(backWorkers);
    await add(_stagePicture);
    final crane = _crane;
    if (crane != null) await add(crane);
    await add(frontWorkers);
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
