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

  group('damaged data', () {
    /// The design.md example with one change: [edit] mutates a fresh copy
    /// of its map, so the only defect is the one under test.
    String damaged(void Function(Map<String, dynamic> map) edit) {
      final map = jsonDecode(exampleJson) as Map<String, dynamic>;
      edit(map);
      return jsonEncode(map);
    }

    List<String> eightDates() => [
      for (var i = 0; i < 8; i++) d9.addDays(i).toString(),
    ];

    test('control: the unchanged example decodes', () {
      expect(HabitJsonCodec.decode(damaged((_) {})), isNotNull);
    });

    test('8.4 invalid JSON or not an object', () {
      expect(HabitJsonCodec.decode('no es json'), isNull);
      expect(HabitJsonCodec.decode(''), isNull);
      expect(HabitJsonCodec.decode('[]'), isNull);
      expect(HabitJsonCodec.decode('null'), isNull);
    });

    test('8.4 unknown or missing version', () {
      expect(HabitJsonCodec.decode(damaged((m) => m['v'] = 2)), isNull);
      expect(HabitJsonCodec.decode(damaged((m) => m.remove('v'))), isNull);
    });

    test('8.4 missing or mistyped fields', () {
      final cases = <String, void Function(Map<String, dynamic>)>{
        'no name': (m) => m.remove('name'),
        'numeric name': (m) => m['name'] = 42,
        'no purpose': (m) => m.remove('purpose'),
        'no plot': (m) => m.remove('plot'),
        'seed as text': (m) => m['seed'] = '1234567',
        'reminder without minute': (m) =>
            (m['reminder'] as Map).remove('minute'),
        'completedDates as text': (m) => m['completedDates'] = '2026-12-09',
        'a number in completedDates': (m) =>
            m['completedDates'] = ['2026-12-09', 20261210],
      };
      for (final MapEntry(key: name, value: edit) in cases.entries) {
        expect(HabitJsonCodec.decode(damaged(edit)), isNull, reason: name);
      }
    });

    test('8.4 data the domain rejects', () {
      final cases = <String, void Function(Map<String, dynamic>)>{
        'hour 25': (m) => (m['reminder'] as Map)['hour'] = 25,
        'name of 25': (m) => m['name'] = 'a' * 25,
        'blank name': (m) => m['name'] = '   ',
        'purpose of 91': (m) => m['purpose'] = 'a' * 91,
      };
      for (final MapEntry(key: name, value: edit) in cases.entries) {
        expect(HabitJsonCodec.decode(damaged(edit)), isNull, reason: name);
      }
    });

    test('8.4 invalid dates', () {
      for (final date in ['2026-02-30', '2026-12-9', 'ayer']) {
        expect(
          HabitJsonCodec.decode(damaged((m) => m['completedDates'] = [date])),
          isNull,
          reason: date,
        );
      }
    });

    test('9.4 more than seven dates or repeated dates', () {
      expect(
        HabitJsonCodec.decode(
          damaged((m) => m['completedDates'] = eightDates()),
        ),
        isNull,
      );
      expect(
        HabitJsonCodec.decode(
          damaged((m) => m['completedDates'] = ['2026-12-09', '2026-12-09']),
        ),
        isNull,
      );
    });
  });
}
