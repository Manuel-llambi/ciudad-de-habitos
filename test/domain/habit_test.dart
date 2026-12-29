import 'package:characters/characters.dart';
import 'package:ciudad_de_habitos/domain/building_stage.dart';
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

const dia1 = CalendarDate(2026, 12, 7);

/// A habit completed on each of [dates], built through the public API.
Habit completedOn(List<CalendarDate> dates) =>
    dates.fold(createWith(), (habit, date) => habit.complete(date));

void main() {
  group('Habit.complete', () {
    test('3.1 completing today adds one completed day', () {
      final once = createWith().complete(dia1);
      final twice = once.complete(dia1.addDays(1));

      expect(once.completedCount, 1);
      expect(once.isCompletedOn(dia1), isTrue);
      expect(twice.completedCount, 2);
    });

    test('3.2 completing the same day twice does not add another day', () {
      final habit = completedOn([dia1]);
      final again = habit.complete(dia1);

      expect(again.completedCount, 1);
      expect(again.isCompletedOn(dia1), isTrue);
      expect(again, same(habit));
    });

    test('3.3 completing returns a new habit and keeps the original', () {
      final habit = createWith();
      final completed = habit.complete(dia1);

      expect(habit.completedCount, 0);
      expect(habit.isCompletedOn(dia1), isFalse);
      expect(completed, isNot(same(habit)));
    });

    test('2.4 the stage matches stageFor of the completed days', () {
      for (final n in [0, 1, 3]) {
        final dates = [for (var i = 0; i < n; i++) dia1.addDays(i)];

        expect(completedOn(dates).stage, stageFor(n), reason: 'for $n days');
      }
    });

    test('5.1 a missed day stops the building without going back', () {
      final dia2 = dia1.addDays(1);
      final dia4 = dia1.addDays(3);
      final habit = completedOn([dia1, dia2]); // dia3 is missed

      expect(habit.stage, BuildingStage.foundations);

      final afterDia4 = habit.complete(dia4);

      expect(afterDia4.stage, BuildingStage.structure);
      expect(afterDia4.completedDates, {dia1, dia2, dia4});
    });

    test('completing keeps the habit data and an unmodifiable set', () {
      final habit = createWith(purpose: 'Para dormir mejor');
      final completed = habit.complete(dia1);

      expect(completed.name, habit.name);
      expect(completed.purpose, habit.purpose);
      expect(completed.reminder.hour, habit.reminder.hour);
      expect(completed.reminder.minute, habit.reminder.minute);
      expect(completed.plot, habit.plot);
      expect(completed.seed, habit.seed);
      expect(
        () => completed.completedDates.add(dia1.addDays(1)),
        throwsUnsupportedError,
      );
    });
  });

  group('Habit.uncomplete', () {
    final hoy = dia1.addDays(1);

    test('4.1 undoing today removes only today', () {
      final habit = completedOn([dia1, hoy]);
      final undone = habit.uncomplete(hoy);

      expect(undone.completedCount, 1);
      expect(undone.isCompletedOn(hoy), isFalse);
      expect(undone.isCompletedOn(dia1), isTrue);
    });

    test('4.2 undoing a day not completed today changes nothing', () {
      final habit = completedOn([dia1]);
      final undone = habit.uncomplete(hoy);

      expect(undone, same(habit));
      expect(undone.completedCount, 1);
      expect(undone.isCompletedOn(dia1), isTrue);
    });

    test('undoing a new habit returns it unchanged', () {
      final habit = createWith();

      expect(habit.uncomplete(hoy), same(habit));
      expect(habit.completedCount, 0);
    });

    test('undoing returns a new habit and keeps the original', () {
      final habit = completedOn([dia1, hoy]);
      final undone = habit.uncomplete(hoy);

      expect(habit.completedCount, 2);
      expect(habit.isCompletedOn(hoy), isTrue);
      expect(undone, isNot(same(habit)));
      expect(undone.name, habit.name);
      expect(undone.purpose, habit.purpose);
      expect(undone.reminder.hour, habit.reminder.hour);
      expect(undone.reminder.minute, habit.reminder.minute);
      expect(undone.plot, habit.plot);
      expect(undone.seed, habit.seed);
      expect(
        () => undone.completedDates.add(hoy),
        throwsUnsupportedError,
      );
    });
  });

  group('Habit.shiftedBackOneDay', () {
    Habit restoreOn(Set<CalendarDate> dates) => Habit.restore(
      name: 'Leer 20 minutos',
      purpose: 'Para dormir mejor',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1234567,
      completedDates: dates,
    );

    test('2.1 moves the 13th and 14th to the 12th and 13th', () {
      final shifted = restoreOn({
        const CalendarDate(2026, 12, 13),
        const CalendarDate(2026, 12, 14),
      }).shiftedBackOneDay();

      expect(
        shifted.completedDates,
        equals({
          const CalendarDate(2026, 12, 12),
          const CalendarDate(2026, 12, 13),
        }),
      );
      expect(shifted.isCompletedOn(const CalendarDate(2026, 12, 14)), isFalse);
    });

    test('2.4 crosses month and year ends, with and without leap years', () {
      final cases = {
        const CalendarDate(2028, 3, 1): const CalendarDate(2028, 2, 29),
        const CalendarDate(2027, 3, 1): const CalendarDate(2027, 2, 28),
        const CalendarDate(2027, 1, 1): const CalendarDate(2026, 12, 31),
      };

      cases.forEach((from, to) {
        expect(
          restoreOn({from}).shiftedBackOneDay().completedDates,
          equals({to}),
          reason: 'from $from',
        );
      });
    });

    test('2.2 / 2.5 keeps count and stage for 0 to 7 dates', () {
      final start = const CalendarDate(2026, 12, 6);
      final datasets = <Set<CalendarDate>>[
        for (var n = 0; n <= Habit.goalDays; n++)
          {for (var i = 0; i < n; i++) start.addDays(i)},
        // Skipped days, and the newest is not "today".
        {
          const CalendarDate(2026, 12, 7),
          const CalendarDate(2026, 12, 9),
          const CalendarDate(2026, 12, 12),
        },
      ];

      for (final dates in datasets) {
        final habit = restoreOn(dates);
        final shifted = habit.shiftedBackOneDay();

        expect(
          shifted.completedDates,
          equals({for (final d in dates) d.addDays(-1)}),
          reason: 'for $dates',
        );
        expect(shifted.completedCount, habit.completedCount);
        expect(shifted.stage, habit.stage);
      }
    });

    test('2.6 a completed habit stays completed with seven shifted dates', () {
      final dates = {
        for (var i = 0; i < 7; i++) const CalendarDate(2026, 12, 8).addDays(i),
      };
      final habit = restoreOn(dates);
      final shifted = habit.shiftedBackOneDay();

      expect(
        shifted.completedDates,
        equals({for (final d in dates) d.addDays(-1)}),
      );
      expect(shifted.completedCount, 7);
      expect(shifted.stage, habit.stage);
      expect(shifted.isCompleted, isTrue);
    });

    test('2.3 keeps name, purpose, reminder, plot and seed', () {
      final habit = restoreOn({const CalendarDate(2026, 12, 14)});
      final shifted = habit.shiftedBackOneDay();

      expect(habit.purpose, isNotEmpty);
      expect(shifted.name, habit.name);
      expect(shifted.purpose, habit.purpose);
      expect(shifted.reminder, habit.reminder);
      expect(shifted.plot, habit.plot);
      expect(shifted.seed, habit.seed);
    });

    test('a habit without dates stays without dates', () {
      expect(restoreOn({}).shiftedBackOneDay().completedDates, isEmpty);
    });

    test('keeps the original habit unchanged', () {
      final dates = {
        const CalendarDate(2026, 12, 13),
        const CalendarDate(2026, 12, 14),
      };
      final habit = restoreOn(dates);
      habit.shiftedBackOneDay();

      expect(habit.completedDates, equals(dates));
    });
  });

  group('completed habit', () {
    final dia7 = dia1.addDays(6);
    final sixDays = [for (var i = 0; i < 6; i++) dia1.addDays(i)];

    test('6.1 a seventh completed day completes the habit', () {
      final habit = completedOn(sixDays);

      expect(habit.isCompleted, isFalse);

      final completed = habit.complete(dia7);

      expect(completed.completedCount, Habit.goalDays);
      expect(completed.isCompleted, isTrue);
      expect(completed.stage, BuildingStage.inaugurated);
    });

    test('6.2 the seventh day can be undone on that same day', () {
      final undone = completedOn([...sixDays, dia7]).uncomplete(dia7);

      expect(undone.completedCount, 6);
      expect(undone.isCompleted, isFalse);
      expect(undone.isCompletedOn(dia7), isFalse);
    });

    test('6.3 a completed habit rejects a new day', () {
      final habit = completedOn([...sixDays, dia7]);

      expect(
        () => habit.complete(dia7.addDays(1)),
        throwsA(isA<HabitAlreadyCompletedException>()),
      );
      expect(habit.completedCount, 7);
    });

    test('6.4 completing the seventh day again does not throw', () {
      final habit = completedOn([...sixDays, dia7]);
      final again = habit.complete(dia7);

      expect(again, same(habit));
      expect(again.completedCount, 7);
      expect(again.isCompleted, isTrue);
    });
  });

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

  group('Habit.restore', () {
    final start = CalendarDate(2026, 12, 9);
    Set<CalendarDate> days(int n) => {
      for (var i = 0; i < n; i++) start.addDays(i),
    };

    Habit restoreWith({
      String name = 'Leer 20 minutos',
      String purpose = 'Para dormir mejor',
      Set<CalendarDate>? dates,
    }) => Habit.restore(
      name: name,
      purpose: purpose,
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1234567,
      completedDates: dates ?? days(3),
    );

    test('9.1 rebuilds the habit with its completed days', () {
      final dates = days(3);
      final habit = restoreWith(dates: dates);

      expect(habit.name, 'Leer 20 minutos');
      expect(habit.purpose, 'Para dormir mejor');
      expect(habit.reminder, ReminderTime(21, 0));
      expect(habit.plot, const Plot(6, 7));
      expect(habit.seed, 1234567);
      expect(habit.completedDates, dates);
      expect(habit.completedCount, 3);
      expect(habit.stage, stageFor(3));
    });

    test('9.1 accepts exactly the goal of seven days', () {
      final habit = restoreWith(dates: days(7));

      expect(habit.completedCount, 7);
      expect(habit.isCompleted, isTrue);
    });

    test('9.4 rejects more completed days than the goal', () {
      expect(
        () => restoreWith(dates: days(8)),
        throwsInvalid(HabitField.completedDates),
      );
    });

    test('8.4 applies the same name and purpose validation as create', () {
      expect(() => restoreWith(name: ''), throwsInvalid(HabitField.name));
      expect(() => restoreWith(name: '   '), throwsInvalid(HabitField.name));
      expect(() => restoreWith(name: 'a' * 25), throwsInvalid(HabitField.name));
      expect(
        () => restoreWith(purpose: 'a' * 91),
        throwsInvalid(HabitField.purpose),
      );
    });

    test('8.4 trims name and purpose like create', () {
      final habit = restoreWith(name: '  Leer  ', purpose: '  Para dormir  ');

      expect(habit.name, 'Leer');
      expect(habit.purpose, 'Para dormir');
    });
  });
}
