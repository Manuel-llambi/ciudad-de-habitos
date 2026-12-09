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

  group('equality and toString', () {
    // Built at runtime (not const) so equal instances are distinct objects.
    ReminderTime t(int hour, int minute) => ReminderTime(hour, minute);

    test('9.1 equal hour and minute are equal and share a hashCode', () {
      expect(t(21, 0), t(21, 0));
      expect(t(21, 0).hashCode, t(21, 0).hashCode);
      expect({t(21, 0), t(21, 0)}, hasLength(1));
    });

    test('9.1 a different hour or minute is not equal', () {
      expect(t(21, 0), isNot(t(21, 1)));
      expect(t(21, 0), isNot(t(20, 0)));
    });

    test('toString pads hour and minute to two digits', () {
      expect(t(7, 5).toString(), '07:05');
      expect(t(21, 0).toString(), '21:00');
    });
  });
}
