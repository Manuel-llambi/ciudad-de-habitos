import 'dart:async';

import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_habit_repository.dart';

void main() {
  late FakeHabitRepository fake;
  late ProviderContainer container;

  setUp(() {
    fake = FakeHabitRepository();
    container = ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(fake),
        habitSeedProvider.overrideWithValue(() => 42),
      ],
    );
  });

  Future<void> create() => container
      .read(habitStoreProvider.notifier)
      .create(
        name: '  Leer  ',
        purpose: '  Para dormir  ',
        reminder: ReminderTime(7, 30),
        plot: const Plot(4, 7),
      );

  group('initial state', () {
    test('8.1 starts with no habit by default', () {
      expect(container.read(habitStoreProvider), isNull);
    });

    test('8.1 starts with the initial habit without saving it', () {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 0),
        plot: const Plot(6, 7),
        seed: 1,
      );
      final withHabit = ProviderContainer.test(
        overrides: [
          habitRepositoryProvider.overrideWithValue(fake),
          initialHabitProvider.overrideWithValue(habit),
        ],
      );

      expect(withHabit.read(habitStoreProvider), same(habit));
      expect(fake.saveCount, 0);
    });
  });

  group('create', () {
    test('6.3 builds the habit, saves it and publishes it', () async {
      await create();

      final habit = container.read(habitStoreProvider);
      expect(habit, isNotNull);
      expect(habit!.name, 'Leer');
      expect(habit.purpose, 'Para dormir');
      expect(habit.reminder, ReminderTime(7, 30));
      expect(habit.plot, const Plot(4, 7));
      expect(habit.seed, 42);
      expect(habit.completedDates, isEmpty);
      expect(fake.saved, same(habit));
      expect(fake.saveCount, 1);
    });

    test('6.4 publishes only after the save finishes', () async {
      fake.pending = Completer<void>();

      final creating = create();
      await Future<void>.delayed(Duration.zero);
      expect(fake.saveCount, 1);
      expect(container.read(habitStoreProvider), isNull);

      fake.pending!.complete();
      await creating;
      expect(container.read(habitStoreProvider), isNotNull);
    });

    test('7.1 / 7.2 a failed save rethrows and keeps the state', () async {
      fake.failNext = true;

      await expectLater(create(), throwsA(isA<HabitStorageException>()));
      expect(container.read(habitStoreProvider), isNull);
      expect(fake.saved, isNull);
    });

    test('7.3 a retry after a failure creates the habit', () async {
      fake.failNext = true;
      await expectLater(create(), throwsA(isA<HabitStorageException>()));

      await create();

      expect(container.read(habitStoreProvider), isNotNull);
      expect(fake.saveCount, 2);
    });
  });

  test('the default seed is in [0, 2^31)', () {
    final seed = ProviderContainer.test().read(habitSeedProvider);

    for (var i = 0; i < 100; i++) {
      expect(seed(), allOf(greaterThanOrEqualTo(0), lessThan(1 << 31)));
    }
  });
}
