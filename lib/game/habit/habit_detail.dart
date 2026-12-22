import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/building_stage.dart';
import '../../domain/calendar_date.dart';
import '../../domain/habit.dart';
import '../../domain/reminder_time.dart';
import 'habit_providers.dart';
import 'today_provider.dart';

/// Read-only view of the habit for the detail card, derived from the habit
/// and today. Never stored.
class HabitDetail {
  const HabitDetail._({
    required this.name,
    required this.purpose,
    required this.reminder,
    required this.completedDays,
    required this.stage,
    required this.completedToday,
    required this.checked,
    required this.toggleEnabled,
  });

  /// Same rules as the badge over the building, so both checkboxes agree.
  factory HabitDetail.of(Habit habit, CalendarDate today) {
    final completedDays = habit.completedCount;
    final completedToday = habit.isCompletedOn(today);
    return HabitDetail._(
      name: habit.name,
      purpose: habit.purpose,
      reminder: habit.reminder,
      completedDays: completedDays,
      stage: stageFor(completedDays),
      completedToday: completedToday,
      checked: completedToday || habit.isCompleted,
      toggleEnabled: !habit.isCompleted || completedToday,
    );
  }

  final String name;

  /// Already trimmed by [Habit]; empty when there is none.
  final String purpose;

  final ReminderTime reminder;

  /// From 0 to [Habit.goalDays].
  final int completedDays;

  final BuildingStage stage;

  final bool completedToday;

  /// True when today is completed or the habit is finished.
  final bool checked;

  /// False only when the habit was finished before today: a finished habit
  /// can still undo the day it was finished on.
  final bool toggleEnabled;

  /// completedDays / Habit.goalDays, from 0.0 to 1.0.
  double get progress => completedDays / Habit.goalDays;

  /// [progress] as a whole percentage, rounded half up: 0, 14, 29, 43, 57,
  /// 71, 86, 100.
  int get percent => (completedDays * 100 / Habit.goalDays).round();
}

/// The habit's detail, or null without a habit. Recalculated whenever the
/// habit changes (a toggle) or the date changes (midnight); never cached.
final habitDetailProvider = Provider<HabitDetail?>((ref) {
  final habit = ref.watch(habitStoreProvider);
  if (habit == null) return null;
  return HabitDetail.of(habit, ref.watch(todayProvider));
});
