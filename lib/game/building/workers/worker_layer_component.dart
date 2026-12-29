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

  /// Draws each visible worker on its feet, furthest back first, and its
  /// sparkle right after it. The bob is added by [paintWorker]; the sparkle
  /// adds none (there is only a sparkle with the arm down, where the bob is
  /// 0) and is mirrored with the facing. No canvas transforms.
  @override
  void render(Canvas canvas) {
    for (final (id: _, :frame, :feet) in _workers()) {
      paintWorker(canvas, feet, frame);
      if (frame.sparkle case final progress?) {
        final dx = frame.facing == WorkerFacing.left
            ? -sparkleOffset.dx
            : sparkleOffset.dx;
        paintSparkle(canvas, feet + Offset(dx, sparkleOffset.dy), progress);
      }
    }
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
