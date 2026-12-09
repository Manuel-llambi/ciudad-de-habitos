import 'dart:convert';

import '../domain/calendar_date.dart';
import '../domain/habit.dart';
import '../domain/habit_exceptions.dart';
import '../domain/plot.dart';
import '../domain/reminder_time.dart';

/// Versioned JSON format of the saved habit. Only the habit's own data is
/// saved; the building stage is always computed from the completed dates.
abstract final class HabitJsonCodec {
  static const version = 1;

  static String encode(Habit habit) => jsonEncode({
    'v': version,
    'name': habit.name,
    'purpose': habit.purpose,
    'reminder': {'hour': habit.reminder.hour, 'minute': habit.reminder.minute},
    'plot': {'x': habit.plot.x, 'y': habit.plot.y},
    'seed': habit.seed,
    // Sorted so the output is deterministic; "YYYY-MM-DD" sorts by date.
    'completedDates': [for (final date in habit.completedDates) date.toString()]
      ..sort(),
  });

  /// Null for invalid JSON, an unknown version, missing or mistyped
  /// fields, or data the domain rejects. Never throws.
  static Habit? decode(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      return null;
    }
    if (json case {
      'v': version,
      'name': String name,
      'purpose': String purpose,
      'reminder': {'hour': int hour, 'minute': int minute},
      'plot': {'x': int x, 'y': int y},
      'seed': int seed,
      'completedDates': List<Object?> dateTexts,
    }) {
      final dates = <CalendarDate>{};
      for (final text in dateTexts) {
        final date = text is String ? _parseDate(text) : null;
        if (date == null) return null;
        dates.add(date);
      }
      // A repeated date is damaged data, even though the set collapses it.
      if (dates.length != dateTexts.length) return null;
      try {
        return Habit.restore(
          name: name,
          purpose: purpose,
          reminder: ReminderTime(hour, minute),
          plot: Plot(x, y),
          seed: seed,
          completedDates: dates,
        );
      } on InvalidHabitException {
        return null;
      }
    }
    return null;
  }

  static final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses "YYYY-MM-DD", or null if the text is not a real date
  /// (DateTime would silently turn 2026-02-30 into 2026-03-02).
  static CalendarDate? _parseDate(String text) {
    final match = _datePattern.firstMatch(text);
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final normalized = DateTime(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      return null;
    }
    return CalendarDate(year, month, day);
  }
}
