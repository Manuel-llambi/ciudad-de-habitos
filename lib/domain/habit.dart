import 'calendar_date.dart';
import 'plot.dart';
import 'reminder_time.dart';

/// A habit and the dates it was completed on. Immutable: every change
/// returns a new [Habit].
class Habit {
  Habit._({
    required this.name,
    required this.purpose,
    required this.reminder,
    required this.plot,
    required this.seed,
    required Set<CalendarDate> completedDates,
  }) : completedDates = Set.unmodifiable(completedDates);

  /// Creates a new habit with no completed days. Trims [name] and [purpose].
  factory Habit.create({
    required String name,
    String purpose = '',
    required ReminderTime reminder,
    required Plot plot,
    required int seed,
  }) {
    return Habit._(
      name: name.trim(),
      purpose: purpose.trim(),
      reminder: reminder,
      plot: plot,
      seed: seed,
      completedDates: const {},
    );
  }

  final String name;
  final String purpose;
  final ReminderTime reminder;
  final Plot plot;
  final int seed;
  final Set<CalendarDate> completedDates;

  int get completedCount => completedDates.length;
}
