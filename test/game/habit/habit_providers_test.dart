import 'dart:async';

import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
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

  group('toggleToday', () {
    const today = CalendarDate(2020, 12, 15);
    late DateTime now;

    setUp(() => now = DateTime(2020, 12, 15, 10));

    Habit habitWith(Set<CalendarDate> dates) => Habit.restore(
      name: 'Leer',
      purpose: 'Para dormir',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1,
      completedDates: dates,
    );

    ProviderContainer containerWith(Habit? habit) => ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(fake),
        initialHabitProvider.overrideWithValue(habit),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    Future<void> toggle(ProviderContainer c) =>
        c.read(habitStoreProvider.notifier).toggleToday();

    Set<CalendarDate> sixDaysBefore() => {
      for (var i = 1; i <= 6; i++) today.addDays(-i),
    };

    test('1.1 / 1.3 ticks today, publishing before the save', () async {
      final c = containerWith(habitWith({}));
      fake.pending = Completer<void>();

      final toggling = toggle(c);
      expect(c.read(habitStoreProvider)!.isCompletedOn(today), isTrue);
      expect(fake.saved, isNull);

      fake.pending!.complete();
      await toggling;
      expect(fake.saved, same(c.read(habitStoreProvider)));
      expect(fake.saveCount, 1);
    });

    test('1.2 / 1.3 unticks today, keeping earlier days', () async {
      final c = containerWith(habitWith({today.addDays(-1), today}));

      await toggle(c);

      final habit = c.read(habitStoreProvider)!;
      expect(habit.completedDates, {today.addDays(-1)});
      expect(fake.saved, same(habit));
    });

    test('2.1 / 2.2 day 6 to 7 and back to 6 the same day', () async {
      final c = containerWith(habitWith(sixDaysBefore()));

      await toggle(c);
      var habit = c.read(habitStoreProvider)!;
      expect(habit.completedCount, 7);
      expect(habit.isCompletedOn(today), isTrue);
      expect(habit.isCompleted, isTrue);

      await toggle(c);
      habit = c.read(habitStoreProvider)!;
      expect(habit.completedCount, 6);
      expect(habit.isCompletedOn(today), isFalse);
      expect(habit.isCompleted, isFalse);
      expect(habit.completedDates, sixDaysBefore());
    });

    test('3.6 uses todayProvider, read on each call', () async {
      final c = containerWith(habitWith({today.addDays(-1)}));
      expect(c.read(todayProvider), today);

      now = DateTime(2020, 12, 16, 1);
      await toggle(c);
      expect(c.read(habitStoreProvider)!.completedDates, {
        today.addDays(-1),
        today,
      });

      c.read(todayProvider.notifier).refresh();
      await toggle(c);
      expect(c.read(habitStoreProvider)!.completedDates, {
        today.addDays(-1),
        today,
        today.addDays(1),
      });
    });

    test('does nothing without a habit', () async {
      final c = containerWith(null);

      await toggle(c);

      expect(fake.saveCount, 0);
      expect(c.read(habitStoreProvider), isNull);
    });

    test('4.1 a failed tick rethrows and restores the state', () async {
      final c = containerWith(habitWith({today.addDays(-1)}));
      final before = c.read(habitStoreProvider);
      fake.failNext = true;

      await expectLater(toggle(c), throwsA(isA<HabitStorageException>()));

      final habit = c.read(habitStoreProvider);
      expect(habit, same(before));
      expect(habit!.isCompletedOn(today), isFalse);
      expect(fake.saved, isNull);
      expect(fake.saveCount, 1);
    });

    test('4.1 a failed untick rethrows and restores the state', () async {
      final c = containerWith(habitWith({today.addDays(-1), today}));
      final before = c.read(habitStoreProvider);
      fake.failNext = true;

      await expectLater(toggle(c), throwsA(isA<HabitStorageException>()));

      final habit = c.read(habitStoreProvider);
      expect(habit, same(before));
      expect(habit!.isCompletedOn(today), isTrue);
    });

    test('4.4 a late failure does not undo a newer tap', () async {
      final c = containerWith(habitWith({today.addDays(-1)}));
      final before = c.read(habitStoreProvider);

      final first = fake.pending = Completer<void>();
      final firstTap = toggle(c);
      expect(c.read(habitStoreProvider)!.isCompletedOn(today), isTrue);
      expect(fake.saveCount, 1);

      final second = fake.pending = Completer<void>();
      final secondTap = toggle(c);
      final afterSecond = c.read(habitStoreProvider);
      expect(afterSecond!.isCompletedOn(today), isFalse);
      expect(afterSecond, isNot(same(before)));

      final firstFails = expectLater(
        firstTap,
        throwsA(isA<HabitStorageException>()),
      );
      first.completeError(const HabitStorageException('late'));
      await firstFails;

      final habit = c.read(habitStoreProvider);
      expect(habit, same(afterSecond));
      expect(habit, isNot(same(before)));
      expect(habit!.isCompletedOn(today), isFalse);

      second.complete();
      await secondTap;
      expect(fake.saved, same(afterSecond));
      expect(fake.saveCount, 2);
    });

    test('2.4 a habit completed on another day throws and changes '
        'nothing', () async {
      final c = containerWith(
        habitWith({for (var i = 1; i <= 7; i++) today.addDays(-i)}),
      );
      final before = c.read(habitStoreProvider);

      await expectLater(
        toggle(c),
        throwsA(isA<HabitAlreadyCompletedException>()),
      );

      expect(c.read(habitStoreProvider), same(before));
      expect(fake.saveCount, 0);
    });
  });

  test('the default seed is in [0, 2^31)', () {
    final seed = ProviderContainer.test().read(habitSeedProvider);

    for (var i = 0; i < 100; i++) {
      expect(seed(), allOf(greaterThanOrEqualTo(0), lessThan(1 << 31)));
    }
  });
}
