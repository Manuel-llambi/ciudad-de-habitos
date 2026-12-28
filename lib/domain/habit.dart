import 'package:characters/characters.dart';

import 'building_stage.dart';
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

  /// Completed days needed to finish the habit in the MVP.
  static const goalDays = 7;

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
  }) => Habit.restore(
    name: name,
    purpose: purpose,
    reminder: reminder,
    plot: plot,
    seed: seed,
    completedDates: const {},
  );

  /// Rebuilds a saved habit with its completed days. Applies the same
  /// validation as [Habit.create] and also throws [InvalidHabitException]
  /// if there are more than [goalDays] completed days.
  factory Habit.restore({
    required String name,
    required String purpose,
    required ReminderTime reminder,
    required Plot plot,
    required int seed,
    required Set<CalendarDate> completedDates,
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

    if (completedDates.length > goalDays) {
      throw InvalidHabitException(
        HabitField.completedDates,
        'at most $goalDays completed days, got ${completedDates.length}',
      );
    }

    return Habit._(
      name: trimmedName,
      purpose: trimmedPurpose,
      reminder: reminder,
      plot: plot,
      seed: seed,
      completedDates: completedDates,
    );
  }

  final String name;
  final String purpose;
  final ReminderTime reminder;
  final Plot plot;
  final int seed;
  final Set<CalendarDate> completedDates;

  int get completedCount => completedDates.length;

  /// Building stage, derived from the completed days; never stored.
  BuildingStage get stage => stageFor(completedCount);

  /// Whether the habit reached [goalDays]. Since only today can be undone,
  /// the seventh day can be undone on that same day (MVP-only rule), and
  /// from the next day on the habit stays completed.
  bool get isCompleted => completedCount >= goalDays;

  bool isCompletedOn(CalendarDate date) => completedDates.contains(date);

  /// Marks [today] as completed. Completing the same day twice returns this
  /// same habit, so a day never counts twice. Throws
  /// [HabitAlreadyCompletedException] for a new day on a completed habit.
  Habit complete(CalendarDate today) {
    // The repeated-day check must come first: a double tap on the seventh
    // day must not throw.
    if (isCompletedOn(today)) return this;
    if (isCompleted) throw const HabitAlreadyCompletedException();
    return _withCompletedDates({...completedDates, today});
  }

  /// Undoes [today]'s completion, to fix a mistaken tap. Only today can be
  /// undone, so past days are never removed.
  Habit uncomplete(CalendarDate today) {
    if (!isCompletedOn(today)) return this;
    return _withCompletedDates({...completedDates}..remove(today));
  }

  /// This habit with every completed date moved one calendar day back, as if
  /// a day had passed. Name, purpose, reminder, plot and seed stay the same,
  /// and so do the completed count and the stage. Dev tools only.
  Habit shiftedBackOneDay() => _withCompletedDates({
    for (final date in completedDates) date.addDays(-1),
  });

  Habit _withCompletedDates(Set<CalendarDate> dates) => Habit._(
    name: name,
    purpose: purpose,
    reminder: reminder,
    plot: plot,
    seed: seed,
    completedDates: dates,
  );
}
