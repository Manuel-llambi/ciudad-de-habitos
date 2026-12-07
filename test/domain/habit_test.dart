import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Habit.create', () {
    test('1.1 creates a habit with the given data and no completed days', () {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 30),
        plot: const Plot(3, 4),
        seed: 42,
      );

      expect(habit.name, 'Leer');
      expect(habit.purpose, '');
      expect(habit.reminder.hour, 21);
      expect(habit.reminder.minute, 30);
      expect(habit.plot, const Plot(3, 4));
      expect(habit.seed, 42);
      expect(habit.completedDates, isEmpty);
      expect(habit.completedCount, 0);
    });

    test('1.2 trims surrounding spaces from name and purpose', () {
      final habit = Habit.create(
        name: '  Leer  ',
        purpose: '  Para dormir mejor  ',
        reminder: ReminderTime(21, 30),
        plot: const Plot(3, 4),
        seed: 42,
      );

      expect(habit.name, 'Leer');
      expect(habit.purpose, 'Para dormir mejor');
    });

    test('completed dates of a new habit cannot be modified', () {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 30),
        plot: const Plot(3, 4),
        seed: 42,
      );

      expect(
        () => habit.completedDates.add(const CalendarDate(2026, 12, 7)),
        throwsUnsupportedError,
      );
    });
  });
}
