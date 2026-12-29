import 'package:ciudad_de_habitos/data/habit_json_codec.dart';
import 'package:ciudad_de_habitos/data/shared_prefs_habit_repository.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The saved JSON example from design.md (Modelos de datos).
const exampleJson =
    '{"v":1,"name":"Leer 20 minutos","purpose":"Para dormir mejor",'
    '"reminder":{"hour":21,"minute":0},"plot":{"x":6,"y":7},'
    '"seed":1234567,"completedDates":["2026-12-09","2026-12-10"]}';

const d9 = CalendarDate(2026, 12, 9);

Habit restoreWith({String name = 'Leer 20 minutos', int days = 3}) =>
    Habit.restore(
      name: name,
      purpose: 'Para dormir mejor',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1234567,
      completedDates: {for (var i = 0; i < days; i++) d9.addDays(i)},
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
}

Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Prefs whose writes and deletes fail: [setString] and [remove] return
/// false or throw.
class _FailingPrefs implements SharedPreferences {
  _FailingPrefs({required this.throws});

  final bool throws;

  @override
  Future<bool> setString(String key, String value) async {
    if (throws) throw Exception('disk full');
    return false;
  }

  @override
  Future<bool> remove(String key) async {
    if (throws) throw Exception('disk error');
    return false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('load', () {
    test('8.3 nothing saved loads null', () async {
      final repo = SharedPrefsHabitRepository(await prefsWith({}));

      expect(repo.load(), isNull);
    });

    test('reads the habit saved under the "habit" key', () async {
      final repo = SharedPrefsHabitRepository(
        await prefsWith({'habit': exampleJson}),
      );

      final habit = repo.load();
      expect(habit, isNotNull);
      expect(habit!.name, 'Leer 20 minutos');
      expect(habit.completedDates, {d9, d9.addDays(1)});
    });

    test('8.4 damaged data loads null and is kept', () async {
      final prefs = await prefsWith({'habit': 'basura'});

      expect(SharedPrefsHabitRepository(prefs).load(), isNull);
      expect(prefs.getString('habit'), 'basura');
    });

    test('8.4 a value of another type loads null without throwing', () async {
      final prefs = await prefsWith({'habit': 42});

      expect(SharedPrefsHabitRepository(prefs).load(), isNull);
      expect(prefs.get('habit'), 42);
    });
  });

  group('save', () {
    test(
      '6.4 writes the encoded habit and a new repository loads it',
      () async {
        final prefs = await prefsWith({});
        final habit = restoreWith();

        await SharedPrefsHabitRepository(prefs).save(habit);

        expect(prefs.getString('habit'), HabitJsonCodec.encode(habit));
        expectSameHabit(SharedPrefsHabitRepository(prefs).load(), habit);
      },
    );

    test('6.4 a second save replaces the first', () async {
      final prefs = await prefsWith({});
      final repo = SharedPrefsHabitRepository(prefs);
      final second = restoreWith(name: 'Correr', days: 1);

      await repo.save(restoreWith());
      await repo.save(second);

      expectSameHabit(repo.load(), second);
    });

    test('7.1 throws HabitStorageException when setString returns false', () {
      final repo = SharedPrefsHabitRepository(_FailingPrefs(throws: false));

      expect(repo.save(restoreWith()), throwsA(isA<HabitStorageException>()));
    });

    test('7.1 throws HabitStorageException when setString throws', () {
      final repo = SharedPrefsHabitRepository(_FailingPrefs(throws: true));

      expect(repo.save(restoreWith()), throwsA(isA<HabitStorageException>()));
    });
  });

  group('clear', () {
    test(
      '3.2 deletes the saved habit and a new repository loads null',
      () async {
        final prefs = await prefsWith({});
        final repo = SharedPrefsHabitRepository(prefs);
        await repo.save(restoreWith());

        await repo.clear();

        expect(prefs.containsKey('habit'), isFalse);
        expect(SharedPrefsHabitRepository(prefs).load(), isNull);
      },
    );

    test('3.5 clearing with nothing saved does not throw', () async {
      final prefs = await prefsWith({});
      final repo = SharedPrefsHabitRepository(prefs);

      await expectLater(repo.clear(), completes);

      expect(repo.load(), isNull);
    });

    test('leaves other keys untouched', () async {
      final prefs = await prefsWith({
        'habit': exampleJson,
        'other': 'kept',
      });

      await SharedPrefsHabitRepository(prefs).clear();

      expect(prefs.getString('other'), 'kept');
    });

    test('3.6 throws HabitStorageException when remove returns false', () {
      final repo = SharedPrefsHabitRepository(_FailingPrefs(throws: false));

      expect(repo.clear(), throwsA(isA<HabitStorageException>()));
    });

    test('3.6 throws HabitStorageException when remove throws', () {
      final repo = SharedPrefsHabitRepository(_FailingPrefs(throws: true));

      expect(repo.clear(), throwsA(isA<HabitStorageException>()));
    });
  });
}
