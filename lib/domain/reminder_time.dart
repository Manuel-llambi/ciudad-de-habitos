import 'habit_exceptions.dart';

/// Time of day for the habit reminder, validated to a real clock time.
class ReminderTime {
  ReminderTime(this.hour, this.minute) {
    if (hour < 0 || hour > 23) {
      throw InvalidHabitException(
        HabitField.reminder,
        'hour must be between 0 and 23, got $hour',
      );
    }
    if (minute < 0 || minute > 59) {
      throw InvalidHabitException(
        HabitField.reminder,
        'minute must be between 0 and 59, got $minute',
      );
    }
  }

  final int hour;
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is ReminderTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  /// Debug format "HH:mm"; the UI formats the time on its own.
  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
