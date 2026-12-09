import 'dart:convert';

import 'package:ciudad_de_habitos/data/habit_json_codec.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:flutter_test/flutter_test.dart';

/// The saved JSON example from design.md (Modelos de datos), verbatim.
const exampleJson = '''
{
  "v": 1,
  "name": "Leer 20 minutos",
  "purpose": "Para dormir mejor",
  "reminder": { "hour": 21, "minute": 0 },
  "plot": { "x": 6, "y": 7 },
  "seed": 1234567,
  "completedDates": ["2026-12-09", "2026-12-10"]
}
''';

const d9 = CalendarDate(2026, 12, 9);
const d10 = CalendarDate(2026, 12, 10);
const d11 = CalendarDate(2026, 12, 11);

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
  completedDates: dates ?? {d9, d10, d11},
);

/// [Habit] has no ==, so habits are compared field by field.
void expectSameHabit(Habit? actual, Habit expected) {
  expect(actual, isNotNull);
  expect(actual!.name, expected.name);
  expect(actual.purpose, expected.purpose);
  expect(actual.reminder, expected.reminder);
  expect(actual.plot, expected.plot);
  expect(actual.seed, expected.seed);
  expect(actual.completedDates, expected.completedDates);
  expect(actual.stage, expected.stage);
}

void main() {
  group('round trip', () {
    test('9.1 decode(encode(h)) keeps every field and the stage', () {
      final habit = restoreWith();

      expectSameHabit(
        HabitJsonCodec.decode(HabitJsonCodec.encode(habit)),
        habit,
      );
    });

    test('9.1 a habit without completed days comes back without them', () {
      final habit = restoreWith(dates: const {});
      final decoded = HabitJsonCodec.decode(HabitJsonCodec.encode(habit));

      expectSameHabit(decoded, habit);
      expect(decoded!.completedDates, isEmpty);
    });

    test('9.1 decodes the saved format from design.md', () {
      expectSameHabit(
        HabitJsonCodec.decode(exampleJson),
        restoreWith(dates: {d9, d10}),
      );
    });

    test('9.2 accents and emojis in the name and an empty purpose', () {
      final habit = restoreWith(name: 'Café ☕ y 📚', purpose: '');
      final decoded = HabitJsonCodec.decode(HabitJsonCodec.encode(habit));

      expectSameHabit(decoded, habit);
      expect(decoded!.name, 'Café ☕ y 📚');
      expect(decoded.purpose, '');
    });
  });

  group('saved format', () {
    test('9.3 saves only the expected keys and no building state', () {
      final map = jsonDecode(
        HabitJsonCodec.encode(restoreWith()),
      ) as Map<String, dynamic>;

      expect(map.keys.toSet(), {
        'v',
        'name',
        'purpose',
        'reminder',
        'plot',
        'seed',
        'completedDates',
      });
      expect(map['v'], HabitJsonCodec.version);
      expect(HabitJsonCodec.version, 1);
      expect((map['reminder'] as Map).keys.toSet(), {'hour', 'minute'});
      expect((map['plot'] as Map).keys.toSet(), {'x', 'y'});
      final dates = map['completedDates'] as List;
      expect(dates, everyElement(matches(RegExp(r'^\d{4}-\d{2}-\d{2}$'))));
    });

    test('completedDates are sorted, whatever the set order', () {
      final habit = restoreWith(dates: {d11, d9, d10});
      final map = jsonDecode(HabitJsonCodec.encode(habit)) as Map;

      expect(map['completedDates'], ['2026-12-09', '2026-12-10', '2026-12-11']);
    });
  });
}
