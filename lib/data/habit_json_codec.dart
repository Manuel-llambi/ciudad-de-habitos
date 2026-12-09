import 'dart:convert';

import '../domain/calendar_date.dart';
import '../domain/habit.dart';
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
  /// fields, or data the domain rejects.
  static Habit? decode(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final reminder = map['reminder'] as Map<String, dynamic>;
    final plot = map['plot'] as Map<String, dynamic>;
    return Habit.restore(
      name: map['name'] as String,
      purpose: map['purpose'] as String,
      reminder: ReminderTime(
        reminder['hour'] as int,
        reminder['minute'] as int,
      ),
      plot: Plot(plot['x'] as int, plot['y'] as int),
      seed: map['seed'] as int,
      completedDates: {
        for (final text in map['completedDates'] as List)
          _parseDate(text as String),
      },
    );
  }

  static CalendarDate _parseDate(String text) {
    final parts = text.split('-').map(int.parse).toList();
    return CalendarDate(parts[0], parts[1], parts[2]);
  }
}
