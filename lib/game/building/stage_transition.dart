import '../../domain/building_stage.dart';

/// Kind of sequence played when the building changes stage.
enum StageTransition { start, advance, inauguration, correction, jump }

/// Classifies the change from [from] to [to].
///
/// Null when nothing changes (same stage, or the habit is gone).
StageTransition? transitionFor(BuildingStage? from, BuildingStage? to) {
  if (to == null || from == to) return null;
  if (from == null) {
    return to == BuildingStage.plotMarked
        ? StageTransition.start
        : StageTransition.jump;
  }
  final step = to.index - from.index;
  if (step == 1) {
    return to == BuildingStage.inaugurated
        ? StageTransition.inauguration
        : StageTransition.advance;
  }
  if (step == -1) return StageTransition.correction;
  return StageTransition.jump;
}
