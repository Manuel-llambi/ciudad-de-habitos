import 'dart:ui';

import '../../../domain/building_stage.dart';
import '../stages/stage_shapes.dart';

/// The four workers.
enum WorkerId { groundA, groundB, roof1, roof2 }

/// walk: arm down, bobbing while it moves. hammerUp / hammerDown: the two
/// halves of a strike. walk and hammerDown share the drawing (reference
/// pose "a", no hammer drawn); hammerUp is reference pose "b", the only
/// pose that shows the hammer (7.1).
enum WorkerPose { walk, hammerUp, hammerDown }

enum WorkerFacing { left, right }

/// back: drawn before the stage picture. front: after it.
enum WorkerLayer { back, front }

/// What one worker looks like at one instant.
class WorkerFrame {
  const WorkerFrame({
    required this.position,
    required this.facing,
    required this.pose,
    required this.bob,
    required this.layer,
    required this.sparkle,
  });

  /// Feet, px. Ground: from the plot diamond center. Roof: from the roof
  /// origin (see [roofWorkerHeight]).
  final Offset position;

  final WorkerFacing facing;
  final WorkerPose pose;

  /// px, 0 or negative (up), down to -1.6.
  final double bob;

  final WorkerLayer layer;

  /// Null: no sparkle. 0..1: progress of the sparkle.
  final double? sparkle;

  @override
  bool operator ==(Object other) =>
      other is WorkerFrame &&
      other.position == position &&
      other.facing == facing &&
      other.pose == pose &&
      other.bob == bob &&
      other.layer == layer &&
      other.sparkle == sparkle;

  @override
  int get hashCode => Object.hash(position, facing, pose, bob, layer, sparkle);

  @override
  String toString() =>
      'WorkerFrame(at: $position, facing: $facing, pose: $pose, '
      'bob: $bob, layer: $layer, sparkle: $sparkle)';
}

/// Loop of the ground workers (1.5); also the period of roof worker 2.
const workerLoopSeconds = 14.84;

/// B is A delayed by half a loop (1.6).
const groundBOffsetSeconds = 7.42;

/// Cycle of roof worker 1, played twice per loop (4.3).
const roof1CycleSeconds = 7.42;

/// Whether [stage] shows ground workers A and B (1.1, 1.2): stages 0..6.
bool stageHasGroundWorkers(BuildingStage? stage) =>
    stage != null && stage != BuildingStage.inaugurated;

/// Whether [stage] shows roof workers 1 and 2 (4.1, 4.2): stages 4..6.
bool stageHasRoofWorkers(BuildingStage? stage) =>
    roofWorkerHeight(stage) != null;

/// Height in px of the surface the roof workers stand on, above the plot
/// diamond center (4.1, 5.6); null without roof workers.
double? roofWorkerHeight(BuildingStage? stage) => switch (stage) {
  // The slab on top of three floors.
  BuildingStage.lowerFloors => slabThickness + 3 * floorHeight + slabThickness,
  // The slab on top of five floors.
  BuildingStage.upperFloors => slabThickness + 5 * floorHeight + slabThickness,
  // Top of the five-floor wall, on the half-built roof (no slab).
  BuildingStage.roofAndGlass => slabThickness + 5 * floorHeight,
  _ => null,
};
