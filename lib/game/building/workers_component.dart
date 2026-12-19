import 'dart:ui';

import 'package:flame/components.dart';

import '../../domain/building_stage.dart';
import '../terrain/scene_colors.dart';
import 'stages/stage_shapes.dart';

/// Whether [stage] shows the workers: from the marked plot until roof and
/// glass; the finished building has none.
bool stageHasWorkers(BuildingStage? stage) =>
    stage != null && stage != BuildingStage.inaugurated;

/// The two poses of a worker: a (arms down) and b (arm up with the hammer).
enum WorkerPose { a, b }

/// Pose a for the first half of every second, pose b for the second half.
WorkerPose workerPoseAt(double seconds) =>
    seconds % 1 < 0.5 ? WorkerPose.a : WorkerPose.b;

/// Feet of the two workers, in front of the footprint on each side of the
/// front corner: `tile(1.75, 1.0)` = (24, 12) and `tile(1.0, 1.75)` =
/// (-24, 12).
const workerFeet = [Offset(24, 12), Offset(-24, 12)];

/// One worker standing on [feet] (bottom center of the pose a figure).
///
/// Pose a is 9 x 12 px. Pose b is the same body 1 px up, with the right arm
/// raised and the hammer over the helmet: 12 x 18 px.
void paintWorker(Canvas canvas, Offset feet, WorkerPose pose) {
  final up = pose == WorkerPose.b;
  final origin = up ? feet.translate(0, -1) : feet;
  void box(double l, double t, double r, double b, Color color) =>
      canvas.drawRect(Rect.fromLTRB(l, t, r, b).shift(origin), fill(color));

  // Helmet: light dome, shadow on its right, brim in the middle tone.
  box(-3.5, -12, 1, -10, SceneColors.workerHelmetLight);
  box(1, -12, 3.5, -10, SceneColors.workerHelmetShadow);
  box(-4.5, -10, 4.5, -9, SceneColors.workerHelmet);
  // Face and eyes.
  box(-2.5, -9, 2.5, -6.5, SceneColors.workerSkinLight);
  box(-1.5, -8, -0.5, -7, SceneColors.workerInk);
  box(0.5, -8, 1.5, -7, SceneColors.workerInk);
  // Vest with the reflective stripe.
  box(-3.5, -6.5, 0, -3, SceneColors.orange);
  box(0, -6.5, 3.5, -3, SceneColors.workerVestShadow);
  box(-3.5, -5, 3.5, -4.2, SceneColors.cream);
  // Pants: hip and two legs.
  box(-3, -3, 3, -2, SceneColors.workerPants);
  box(-3, -2, -0.5, 0, SceneColors.workerPants);
  box(0.5, -2, 3, 0, SceneColors.workerPantsShadow);
  // Left hand, always down.
  box(-4.5, -5.5, -3.5, -3.5, SceneColors.workerSkinLight);
  if (!up) {
    box(3.5, -5.5, 4.5, -3.5, SceneColors.workerSkinShadow);
    return;
  }
  // Right arm up, holding the hammer over the helmet.
  box(3.5, -11, 5, -5.5, SceneColors.workerVestShadow);
  box(3.5, -12.5, 5, -11, SceneColors.workerSkinShadow);
  box(3.8, -16, 4.7, -12.5, SceneColors.workerInk);
  box(1.5, -18, 7.5, -16, SceneColors.workerInk);
}

/// The workers of states 0 to 6, on [workerFeet]. They keep their own
/// time and switch pose every half second; they never walk.
class WorkersComponent extends PositionComponent {
  double _seconds = 0;

  /// With reduce motion they stay still in pose a. Their time keeps
  /// running, so turning it off resumes the loop where that time is.
  bool reduceMotion = false;

  WorkerPose get pose => reduceMotion ? WorkerPose.a : workerPoseAt(_seconds);

  @override
  void update(double dt) => _seconds += dt;

  @override
  void render(Canvas canvas) {
    final pose = this.pose;
    for (final feet in workerFeet) {
      paintWorker(canvas, feet, pose);
    }
  }
}
