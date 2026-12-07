/// Construction stages of a building, in order. The index of each value is
/// the number of completed days needed to reach it.
enum BuildingStage {
  plotMarked,
  excavation,
  foundations,
  structure,
  lowerFloors,
  upperFloors,
  roofAndGlass,
  inaugurated,
}

/// Returns the stage shown for [completedDays].
///
/// Saturates at [BuildingStage.inaugurated]. Throws [ArgumentError] when
/// [completedDays] is negative, since that can only come from a bug.
BuildingStage stageFor(int completedDays) {
  if (completedDays < 0) {
    throw ArgumentError.value(
      completedDays,
      'completedDays',
      'must not be negative',
    );
  }
  final lastIndex = BuildingStage.values.length - 1;
  final index = completedDays > lastIndex ? lastIndex : completedDays;
  return BuildingStage.values[index];
}
