import '../../domain/building_stage.dart';
import '../../domain/calendar_date.dart';
import '../../domain/habit.dart';
import '../../domain/reminder_time.dart';

/// Read-only view of the habit for the detail card, derived from the habit
/// and today. Never stored.
class HabitDetail {
  const HabitDetail._({
    required this.name,
    required this.purpose,
    required this.reminder,
    required this.completedDays,
    required this.stage,
  });

  // [today] is not read yet: the "completed today" fields need it.
  factory HabitDetail.of(Habit habit, CalendarDate today) {
    final completedDays = habit.completedCount;
    return HabitDetail._(
      name: habit.name,
      purpose: habit.purpose,
      reminder: habit.reminder,
      completedDays: completedDays,
      stage: stageFor(completedDays),
    );
  }

  final String name;

  /// Already trimmed by [Habit]; empty when there is none.
  final String purpose;

  final ReminderTime reminder;

  /// From 0 to [Habit.goalDays].
  final int completedDays;

  final BuildingStage stage;

  /// completedDays / Habit.goalDays, from 0.0 to 1.0.
  double get progress => completedDays / Habit.goalDays;

  /// [progress] as a whole percentage, rounded half up: 0, 14, 29, 43, 57,
  /// 71, 86, 100.
  int get percent => (completedDays * 100 / Habit.goalDays).round();
}
