import 'package:characters/characters.dart';

import 'calendar_date.dart';
import 'habit_exceptions.dart';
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

  /// Maximum lengths, in visible characters (grapheme clusters), so they
  /// match how Flutter's TextField counts maxLength.
  static const maxNameLength = 24;
  static const maxPurposeLength = 90;

  /// Creates a new habit with no completed days. Trims [name] and [purpose]
  /// and throws [InvalidHabitException] if either is out of bounds.
  factory Habit.create({
    required String name,
    String purpose = '',
    required ReminderTime reminder,
    required Plot plot,
    required int seed,
  }) {
    final trimmedName = name.trim();
    final nameLength = trimmedName.characters.length;
    if (nameLength == 0 || nameLength > maxNameLength) {
      throw InvalidHabitException(
        HabitField.name,
        'name must have 1 to $maxNameLength characters, got $nameLength',
      );
    }

    final trimmedPurpose = purpose.trim();
    final purposeLength = trimmedPurpose.characters.length;
    if (purposeLength > maxPurposeLength) {
      throw InvalidHabitException(
        HabitField.purpose,
        'purpose must have at most $maxPurposeLength characters, '
        'got $purposeLength',
      );
    }

    return Habit._(
      name: trimmedName,
      purpose: trimmedPurpose,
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
