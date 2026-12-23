import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_habit_repository.dart';

void main() {
  const today = CalendarDate(2020, 12, 15);

  /// A habit with [completed] days. By default all of them are before
  /// [today], so no case depends on "completed today". With [includeToday],
  /// one of them is [today] and the other completed - 1 are before it.
  Habit habitWith({
    int completed = 0,
    String purpose = 'Para dormir mejor',
    bool includeToday = false,
  }) => Habit.restore(
    name: 'Leer 20 minutos',
    purpose: purpose,
    reminder: ReminderTime(8, 0),
    plot: const Plot(4, 7),
    seed: 42,
    completedDates: includeToday
        ? {for (var i = 0; i < completed; i++) today.addDays(-i)}
        : {for (var i = 1; i <= completed; i++) today.addDays(-i)},
  );

  group('HabitDetail.of', () {
    test('4.1 name is the habit name', () {
      expect(HabitDetail.of(habitWith(), today).name, 'Leer 20 minutos');
    });

    test('4.2 a 90 character purpose comes whole, without cutting', () {
      const longPurpose =
          'Para dormir mejor y despertarme con energía, leo un libro antes '
          'de apagar la luz de noche.';
      expect(longPurpose.length, 90);

      final detail = HabitDetail.of(habitWith(purpose: longPurpose), today);

      expect(detail.purpose, longPurpose);
    });

    test('4.2 a purpose with surrounding spaces comes trimmed', () {
      final detail = HabitDetail.of(
        habitWith(purpose: '  Para dormir mejor  '),
        today,
      );

      expect(detail.purpose, 'Para dormir mejor');
    });

    test('4.3 an empty purpose stays empty', () {
      expect(HabitDetail.of(habitWith(purpose: ''), today).purpose, '');
    });

    test('4.4 / 4.11 completed days and stage for 0 to 7 days', () {
      const expected = [
        BuildingStage.plotMarked,
        BuildingStage.excavation,
        BuildingStage.foundations,
        BuildingStage.structure,
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
        BuildingStage.inaugurated,
      ];
      for (var n = 0; n <= 7; n++) {
        final detail = HabitDetail.of(habitWith(completed: n), today);
        expect(detail.completedDays, n, reason: 'completedDays for $n days');
        expect(detail.stage, expected[n], reason: 'stage for $n days');
      }
    });

    test('4.5 / 4.11 percent for 0 to 7 days', () {
      const expected = [0, 14, 29, 43, 57, 71, 86, 100];
      for (var n = 0; n <= 7; n++) {
        final detail = HabitDetail.of(habitWith(completed: n), today);
        expect(detail.percent, expected[n], reason: 'percent for $n days');
      }
    });

    test('4.6 / 4.11 progress goes from 0.0 to 1.0 in sevenths', () {
      for (var n = 0; n <= 7; n++) {
        final detail = HabitDetail.of(habitWith(completed: n), today);
        expect(
          detail.progress,
          closeTo(n / 7, 1e-9),
          reason: 'progress for $n days',
        );
      }
      expect(HabitDetail.of(habitWith(), today).progress, 0.0);
      expect(HabitDetail.of(habitWith(completed: 7), today).progress, 1.0);
    });

    test('4.9 reminder is the habit reminder time', () {
      final reminder = HabitDetail.of(habitWith(), today).reminder;

      expect(reminder.hour, 8);
      expect(reminder.minute, 0);
    });
  });

  group('HabitDetail.of today', () {
    test('4.7 completed today: checked, toggle enabled and counted', () {
      final detail = HabitDetail.of(
        habitWith(completed: 3, includeToday: true),
        today,
      );

      expect(detail.completedToday, isTrue);
      expect(detail.checked, isTrue);
      expect(detail.toggleEnabled, isTrue);
      expect(detail.completedDays, 3);
    });

    test('4.8 not completed today: unchecked and toggle enabled', () {
      for (final n in [3, 0]) {
        final detail = HabitDetail.of(habitWith(completed: n), today);

        expect(detail.completedToday, isFalse, reason: 'completedToday, $n');
        expect(detail.checked, isFalse, reason: 'checked, $n');
        expect(detail.toggleEnabled, isTrue, reason: 'toggleEnabled, $n');
      }
    });

    test('5.5 finished before today: checked and toggle disabled', () {
      final detail = HabitDetail.of(habitWith(completed: 7), today);

      expect(detail.completedToday, isFalse);
      expect(detail.checked, isTrue);
      expect(detail.toggleEnabled, isFalse);
    });

    test('seventh day completed today can still be undone', () {
      final detail = HabitDetail.of(
        habitWith(completed: 7, includeToday: true),
        today,
      );

      expect(detail.completedToday, isTrue);
      expect(detail.checked, isTrue);
      expect(detail.toggleEnabled, isTrue);
    });
  });

  group('habitDetailProvider', () {
    // Noon of the fixed [today], far from midnight.
    final noon = DateTime(2020, 12, 15, 12);

    ProviderContainer containerWith(Habit? habit) => ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        if (habit != null) initialHabitProvider.overrideWithValue(habit),
        clockProvider.overrideWithValue(() => noon),
      ],
    );

    test('1.1 is null without a habit', () {
      expect(containerWith(null).read(habitDetailProvider), isNull);
    });

    test('with a habit it matches HabitDetail.of(habit, today)', () {
      final habit = habitWith(completed: 3);
      final expected = HabitDetail.of(habit, today);

      final detail = containerWith(habit).read(habitDetailProvider);

      expect(detail, isNotNull);
      expect(detail!.name, expected.name);
      expect(detail.completedDays, expected.completedDays);
      expect(detail.stage, expected.stage);
      expect(detail.completedToday, expected.completedToday);
      expect(detail.checked, expected.checked);
      expect(detail.toggleEnabled, expected.toggleEnabled);
    });

    test('5.4 is recalculated when today is toggled and untoggled', () async {
      final container = containerWith(habitWith(completed: 3));
      final store = container.read(habitStoreProvider.notifier);

      await store.toggleToday();
      final completed = container.read(habitDetailProvider)!;
      expect(completed.completedToday, isTrue);
      expect(completed.checked, isTrue);
      expect(completed.completedDays, 4);
      expect(completed.stage, BuildingStage.lowerFloors);
      expect(completed.percent, 57);

      await store.toggleToday();
      final undone = container.read(habitDetailProvider)!;
      expect(undone.completedToday, isFalse);
      expect(undone.completedDays, 3);
      expect(undone.stage, BuildingStage.structure);
      expect(undone.percent, 43);
    });

    test('4.10 at midnight today is no longer completed', () {
      // Two seconds before the midnight that ends [today]. Container and
      // first read happen inside fakeAsync so the midnight Timer is fake.
      final start = DateTime(2020, 12, 15, 23, 59, 58);
      fakeAsync((async) {
        final container = ProviderContainer.test(
          overrides: [
            habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
            initialHabitProvider.overrideWithValue(
              habitWith(completed: 3, includeToday: true),
            ),
            clockProvider.overrideWithValue(() => start.add(async.elapsed)),
          ],
        );
        final notified = <HabitDetail?>[];
        container.listen(habitDetailProvider, (_, next) => notified.add(next));
        expect(container.read(habitDetailProvider)!.completedToday, isTrue);

        async.elapse(const Duration(seconds: 3));

        final detail = container.read(habitDetailProvider)!;
        expect(detail.completedToday, isFalse);
        expect(detail.checked, isFalse);
        expect(detail.toggleEnabled, isTrue);
        expect(detail.completedDays, 3);
        expect(notified, hasLength(1));
        expect(notified.single!.completedToday, isFalse);
      });
    });
  });
}
