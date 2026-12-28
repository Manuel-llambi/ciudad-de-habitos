// UI texts of the habit detail (drawer and card), built in one place with
// pure functions so they can be tested without pumping widgets.

import '../domain/building_stage.dart';
import '../domain/habit.dart';
import '../domain/reminder_time.dart';

/// Title of the drawer row.
const drawerTitle = 'Ver mis edificios';

/// "1 edificio" for 1, "{n} edificios" otherwise.
String buildingCountLabel(int count) =>
    count == 1 ? '$count edificio' : '$count edificios';

/// Screen reader label of the title row: "Ver mis edificios, 1 edificio".
String drawerTitleSemantics(int count) =>
    '$drawerTitle, ${buildingCountLabel(count)}';

/// Label of the disabled button that will build a new habit.
const buildNewHabitLabel = 'Construir nuevo hábito';

/// Label of the disabled card button that will show the building on the map.
/// Chosen by the user (context/decisions.md, 2026-12-28); it is not in the
/// Content System.
const viewOnMapLabel = 'Ver en el mapa';

/// Building type shown under the habit name in the card.
const buildingTypeLabel = 'Edificio residencial';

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

/// Day progress, under the habit name in the card: "Día 3 de 7 · cumplido
/// hoy" or "· pendiente hoy".
/// The goal comes from [Habit.goalDays].
String dayProgressLabel(int completedDays, {required bool completedToday}) =>
    'Día $completedDays de ${Habit.goalDays} · '
    '${completedToday ? 'cumplido hoy' : 'pendiente hoy'}';

/// Screen reader label of the done checkbox: "Cumplir «Leer» hoy". Shared by
/// the building badge and the habit card. The name goes in as is: trimming is
/// done by Habit, and the ellipsis is only visual.
String checkTodayLabel(String name) => 'Cumplir «$name» hoy';

/// Reminder time in 24 h with two digits: "08:00". Built here instead of
/// with ReminderTime.toString(), which is a debug format.
String reminderLabel(ReminderTime reminder) =>
    '${reminder.hour.toString().padLeft(2, '0')}:'
    '${reminder.minute.toString().padLeft(2, '0')}';
