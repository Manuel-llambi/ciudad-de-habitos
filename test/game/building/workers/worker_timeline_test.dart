import 'dart:io';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every building state, including "no building".
const List<BuildingStage?> _allStates = [...BuildingStage.values, null];

const _roofStages = {
  BuildingStage.lowerFloors,
  BuildingStage.upperFloors,
  BuildingStage.roofAndGlass,
};

const _base = WorkerFrame(
  position: Offset(1, 2),
  facing: WorkerFacing.right,
  pose: WorkerPose.walk,
  bob: 0,
  layer: WorkerLayer.back,
  sparkle: null,
);

WorkerFrame _copy({
  Offset? position,
  WorkerFacing? facing,
  WorkerPose? pose,
  double? bob,
  WorkerLayer? layer,
  double? sparkle,
}) => WorkerFrame(
  position: position ?? _base.position,
  facing: facing ?? _base.facing,
  pose: pose ?? _base.pose,
  bob: bob ?? _base.bob,
  layer: layer ?? _base.layer,
  sparkle: sparkle ?? _base.sparkle,
);

void main() {
  test('ground workers from plotMarked to roofAndGlass (1.1, 1.2)', () {
    for (final stage in _allStates) {
      final expected = stage != null && stage != BuildingStage.inaugurated;
      expect(stageHasGroundWorkers(stage), expected, reason: '$stage');
    }
  });

  test('roof workers only on lowerFloors..roofAndGlass (4.1, 4.2)', () {
    for (final stage in _allStates) {
      expect(
        stageHasRoofWorkers(stage),
        _roofStages.contains(stage),
        reason: '$stage',
      );
    }
  });

  test('roof worker height from the slab and floor sizes (4.1, 5.6)', () {
    expect(roofWorkerHeight(BuildingStage.lowerFloors), 56);
    expect(roofWorkerHeight(BuildingStage.upperFloors), 88);
    expect(roofWorkerHeight(BuildingStage.roofAndGlass), 84);
    expect(
      roofWorkerHeight(BuildingStage.lowerFloors),
      slabThickness + 3 * floorHeight + slabThickness,
    );
    expect(
      roofWorkerHeight(BuildingStage.upperFloors),
      slabThickness + 5 * floorHeight + slabThickness,
    );
    expect(
      roofWorkerHeight(BuildingStage.roofAndGlass),
      slabThickness + 5 * floorHeight,
    );
    for (final stage in _allStates) {
      if (!_roofStages.contains(stage)) {
        expect(roofWorkerHeight(stage), isNull, reason: '$stage');
      }
      expect(
        roofWorkerHeight(stage) != null,
        stageHasRoofWorkers(stage),
        reason: '$stage',
      );
    }
  });

  test('loop constants (support for 1.5, 1.6, 4.3)', () {
    expect(workerLoopSeconds, 14.84);
    expect(groundBOffsetSeconds, workerLoopSeconds / 2);
    expect(roof1CycleSeconds * 2, workerLoopSeconds);
  });

  test('WorkerFrame value equality on its six fields', () {
    final same = _copy();
    expect(same, _base);
    expect(same.hashCode, _base.hashCode);
    final changed = [
      _copy(position: const Offset(1, 3)),
      _copy(facing: WorkerFacing.left),
      _copy(pose: WorkerPose.hammerUp),
      _copy(bob: -0.8),
      _copy(layer: WorkerLayer.front),
      _copy(sparkle: 0.5),
    ];
    for (final other in changed) {
      expect(other, isNot(_base), reason: '$other');
    }
    expect(_base.toString(), contains('WorkerFrame'));
  });

  test('pure Dart', () {
    final source = File('lib/game/building/workers/worker_timeline.dart')
        .readAsStringSync();
    expect(source.contains('package:flame'), isFalse);
    expect(source.contains('package:flutter'), isFalse);
  });
}
