import 'package:characters/characters.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:flutter_test/flutter_test.dart';

Habit createWith({String name = 'Leer', String purpose = ''}) => Habit.create(
  name: name,
  purpose: purpose,
  reminder: ReminderTime(21, 30),
  plot: const Plot(3, 4),
  seed: 42,
);

Matcher throwsInvalid(HabitField field) => throwsA(
  isA<InvalidHabitException>().having((e) => e.field, 'field', field),
);

void main() {
  group('Habit.create length validation', () {
    test('1.3 rejects an empty or blank name', () {
      expect(() => createWith(name: ''), throwsInvalid(HabitField.name));
      expect(() => createWith(name: '   '), throwsInvalid(HabitField.name));
    });

    test('1.4 rejects a name of 25 characters', () {
      expect(() => createWith(name: 'a' * 25), throwsInvalid(HabitField.name));
    });

    test('1.4 accepts a name of 24 characters', () {
      final habit = createWith(name: 'a' * 24);

      expect(habit.name.characters.length, 24);
    });

    test('1.4 measures the name after trimming spaces', () {
      final habit = createWith(name: '  ${'a' * 24}  ');

      expect(habit.name, 'a' * 24);
    });

    test('1.4 counts an emoji as one visible character', () {
      // 23 letters + a family emoji: 24 visible characters, but 31 for
      // String.length and 28 for runes.length.
      final name = '${'a' * 23}👨‍👩‍👧';

      expect(createWith(name: name).name, name);
    });

    test('1.5 rejects a purpose of 91 characters', () {
      expect(
        () => createWith(purpose: 'a' * 91),
        throwsInvalid(HabitField.purpose),
      );
    });

    test('1.5 accepts a purpose of 90 characters', () {
      expect(createWith(purpose: 'a' * 90).purpose, 'a' * 90);
    });
  });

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
