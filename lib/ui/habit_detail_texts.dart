// UI texts of the habit detail (drawer and card), built in one place with
// pure functions so they can be tested without pumping widgets.

import '../domain/building_stage.dart';

/// Title of the drawer row.
const drawerTitle = 'Ver mis edificios';

/// "1 edificio" for 1, "{n} edificios" otherwise.
String buildingCountLabel(int count) =>
    count == 1 ? '$count edificio' : '$count edificios';

/// Screen reader label of the title row: "Ver mis edificios, 1 edificio".
String drawerTitleSemantics(int count) =>
    '$drawerTitle, ${buildingCountLabel(count)}';

/// Name of the stage shown in the card chip (context/spec.md §5.7).
/// Exhaustive switch with no default: a new stage does not compile without
/// its name.
String stageLabel(BuildingStage stage) => switch (stage) {
  BuildingStage.plotMarked => 'Parcela marcada',
  BuildingStage.excavation => 'Excavación',
  BuildingStage.foundations => 'Cimientos',
  BuildingStage.structure => 'Estructura',
  BuildingStage.lowerFloors => 'Pisos bajos',
  BuildingStage.upperFloors => 'Pisos altos',
  BuildingStage.roofAndGlass => 'Techo y vidrios',
  BuildingStage.inaugurated => 'Inaugurado',
};

/// Percent shown in the card, with no space before the sign: "57%".
String percentLabel(int percent) => '$percent%';
