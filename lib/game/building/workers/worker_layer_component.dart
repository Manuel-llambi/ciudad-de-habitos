import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/building_stage.dart';
import 'paint_worker.dart';
import 'worker_timeline.dart';

/// What the worker layers read from the building every frame.
abstract interface class WorkerCrew {
  /// Seconds into the worker loop, 0..[workerLoopSeconds].
  double get workerSeconds;

  BuildingStage? get stage;

  bool get reduceMotion;

  /// Vertical scale of the building bounce; 1 when not bouncing.
  double get bounceY;
}

/// One visible worker of a layer: who it is, its frame and where its feet
/// are drawn, in layer coordinates.
typedef _Worker = ({WorkerId id, WorkerFrame frame, Offset feet});

/// The workers drawn on one side of the stage picture ([layer]): behind it
/// or in front of it. It reads [crew] on every call, so a change of stage,
/// time or reduce motion shows on the next frame.
class WorkerLayerComponent extends PositionComponent {
  WorkerLayerComponent({required this.layer, required this.crew});

  final WorkerLayer layer;
  final WorkerCrew crew;

  /// The frames drawn by this layer now, in drawing order.
  @visibleForTesting
  List<WorkerFrame> get frames => [for (final w in _workers()) w.frame];

  /// The recorded figures, at most two: [WorkerPose.walk] (arm down, also
  /// used by [WorkerPose.hammerDown]) and [WorkerPose.hammerUp].
  final Map<WorkerPose, Picture> _pictures = {};

  @visibleForTesting
  Map<WorkerPose, Picture> get pictures => Map.unmodifiable(_pictures);

  /// Draws each visible worker on its feet, furthest back first, and its
  /// sparkle right after it. Each worker replays the recorded figure of its
  /// pose moved to its feet plus its bob, and mirrored when it faces left.
  /// The sparkle is drawn outside that transform, in layer coordinates: it
  /// adds no bob (there is only a sparkle with the arm down, where the bob
  /// is 0) and its x is mirrored with the facing.
  @override
  void render(Canvas canvas) {
    for (final (id: _, :frame, :feet) in _workers()) {
      canvas
        ..save()
        ..translate(feet.dx, feet.dy + frame.bob);
      if (frame.facing == WorkerFacing.left) canvas.scale(-1, 1);
      canvas
        ..drawPicture(_pictureOf(frame))
        ..restore();
      if (frame.sparkle case final progress?) {
        final dx = frame.facing == WorkerFacing.left
            ? -sparkleOffset.dx
            : sparkleOffset.dx;
        paintSparkle(canvas, feet + Offset(dx, sparkleOffset.dy), progress);
      }
    }
  }

  /// The figure of [frame]'s pose, recorded the first time it is needed:
  /// on the origin, facing right and without bob.
  Picture _pictureOf(WorkerFrame frame) {
    final pose = frame.pose == WorkerPose.hammerUp
        ? WorkerPose.hammerUp
        : WorkerPose.walk;
    return _pictures.putIfAbsent(pose, () {
      final recorder = PictureRecorder();
      paintWorker(
        Canvas(recorder),
        Offset.zero,
        WorkerFrame(
          position: Offset.zero,
          facing: WorkerFacing.right,
          pose: pose,
          bob: 0,
          layer: frame.layer,
          sparkle: null,
        ),
      );
      return recorder.endRecording();
    });
  }

  @override
  void onRemove() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
    super.onRemove();
  }

  /// The visible workers of this layer now, furthest back (smallest feet
  /// y) first, so two workers that cross cover each other correctly.
  List<_Worker> _workers() {
    final stage = crew.stage;
    final ids = [
      if (stageHasGroundWorkers(stage)) ...[WorkerId.groundA, WorkerId.groundB],
      if (stageHasRoofWorkers(stage)) ...[WorkerId.roof1, WorkerId.roof2],
    ];
    final workers = <_Worker>[
      for (final id in ids)
        if (_frameOf(id) case final frame when frame.layer == layer)
          (id: id, frame: frame, feet: _feetOf(id, frame, stage)),
    ];
    // Ties (two workers crossing at the same y) keep the WorkerId order, so
    // the order never flickers.
    workers.sort((p, q) {
      final byY = p.feet.dy.compareTo(q.feet.dy);
      return byY != 0 ? byY : p.id.index.compareTo(q.id.index);
    });
    return workers;
  }

  WorkerFrame _frameOf(WorkerId id) => crew.reduceMotion
      ? workerStillFrame(id)
      : workerFrameAt(id, crew.workerSeconds);

  /// Feet of [frame] in layer coordinates: ground workers on their
  /// position; roof workers raised to the surface they stand on, which
  /// moves with the building bounce.
  Offset _feetOf(WorkerId id, WorkerFrame frame, BuildingStage? stage) =>
      switch (id) {
        WorkerId.groundA || WorkerId.groundB => frame.position,
        WorkerId.roof1 || WorkerId.roof2 =>
          frame.position + Offset(0, -roofWorkerHeight(stage)! * crew.bounceY),
      };
}
