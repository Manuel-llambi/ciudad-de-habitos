import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:flutter_test/flutter_test.dart';

final throwsInvalidReminder = throwsA(
  isA<InvalidHabitException>().having(
    (e) => e.field,
    'field',
    HabitField.reminder,
  ),
);

void main() {
  group('ReminderTime', () {
    test('1.6 rejects an hour or minute out of range', () {
      expect(() => ReminderTime(24, 0), throwsInvalidReminder);
      expect(() => ReminderTime(-1, 0), throwsInvalidReminder);
      expect(() => ReminderTime(10, 60), throwsInvalidReminder);
    });

    test('1.6 accepts the first and last minute of the day', () {
      final first = ReminderTime(0, 0);
      final last = ReminderTime(23, 59);

      expect(first.hour, 0);
      expect(first.minute, 0);
      expect(last.hour, 23);
      expect(last.minute, 59);
    });

    test('rejects a negative minute', () {
      expect(() => ReminderTime(10, -1), throwsInvalidReminder);
    });
  });
}
