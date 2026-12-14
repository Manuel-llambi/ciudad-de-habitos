import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('timeUntilNextMidnight', () {
    test('counts down to the next local midnight in mid-December', () {
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15, 23)),
        const Duration(hours: 1),
      );
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15)),
        const Duration(hours: 24),
      );
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15, 23, 59, 59)),
        const Duration(seconds: 1),
      );
    });

    test('rolls over the end of the month and the year', () {
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 31, 23)),
        const Duration(hours: 1),
      );
    });

    test('lands exactly on the next local midnight for every day of 2026',
        () {
      for (var day = DateTime(2026, 1, 1, 12);
          day.year == 2026;
          day = DateTime(day.year, day.month, day.day + 1, 12)) {
        expect(
          day.add(timeUntilNextMidnight(day)),
          DateTime(day.year, day.month, day.day + 1),
          reason: 'from $day',
        );
      }
    });
  });

  group('todayProvider', () {
    // A fixed past instant that can never match the real date, two seconds
    // before midnight, in December (far from usual daylight saving changes).
    final start = DateTime(2020, 12, 15, 23, 59, 58);
    final dec15 = CalendarDate.fromLocal(DateTime(2020, 12, 15));
    final dec16 = CalendarDate.fromLocal(DateTime(2020, 12, 16));
    final dec17 = CalendarDate.fromLocal(DateTime(2020, 12, 17));

    // Riverpod 3's scheduler uses Timer(Duration.zero, ...); the midnight
    // Timer never lasts zero, so only longer timers count as our own.
    Iterable<FakeTimer> ownTimers(FakeAsync async) =>
        async.pendingTimers.where((t) => t.duration > Duration.zero);

    // Container and first read happen inside the fakeAsync callback so the
    // Timer is fake. The clock follows fake time minus an adjustable lag.
    ({ProviderContainer container, List<CalendarDate> notified})
        startProvider(FakeAsync async, Duration Function() lag) {
      final container = ProviderContainer.test(
        overrides: [
          clockProvider
              .overrideWithValue(() => start.add(async.elapsed - lag())),
        ],
      );
      final notified = <CalendarDate>[];
      container.listen(todayProvider, (_, next) => notified.add(next));
      return (container: container, notified: notified);
    }

    test('starts with the date read from the clock', () {
      fakeAsync((async) {
        final (:container, :notified) =
            startProvider(async, () => Duration.zero);

        expect(container.read(todayProvider), dec15);
        expect(notified, isEmpty);
      });
    });

    test('keeps the date one second before midnight', () {
      fakeAsync((async) {
        final (:container, :notified) =
            startProvider(async, () => Duration.zero);

        async.elapse(const Duration(seconds: 1));

        expect(container.read(todayProvider), dec15);
        expect(notified, isEmpty);
      });
    });

    test('changes the date at midnight and again at the next one', () {
      fakeAsync((async) {
        final (:container, :notified) =
            startProvider(async, () => Duration.zero);

        async.elapse(const Duration(seconds: 2));
        expect(container.read(todayProvider), dec16);
        expect(notified, [dec16]);

        async.elapse(const Duration(hours: 24));
        expect(container.read(todayProvider), dec17);
        expect(notified, [dec16, dec17]);
      });
    });

    test('an early Timer keeps the date and schedules the next one', () {
      fakeAsync((async) {
        var lag = Duration.zero;
        final (:container, :notified) = startProvider(async, () => lag);
        expect(container.read(todayProvider), dec15);

        // The Timer is already scheduled for 2 s; the clock now lags 1 s,
        // so when it fires the clock still says 23:59:59.
        lag = const Duration(seconds: 1);
        async.elapse(const Duration(seconds: 2));
        expect(container.read(todayProvider), dec15);
        expect(notified, isEmpty);
        expect(ownTimers(async), hasLength(1));

        async.elapse(const Duration(seconds: 1));
        expect(container.read(todayProvider), dec16);
        expect(notified, [dec16]);
      });
    });

    test('leaves no own Timer pending after dispose', () {
      fakeAsync((async) {
        final (:container, notified: _) =
            startProvider(async, () => Duration.zero);
        expect(ownTimers(async), hasLength(1));

        container.dispose();

        expect(ownTimers(async), isEmpty);
      });
    });

    test('leaves no own Timer pending after dispose once rescheduled', () {
      fakeAsync((async) {
        final (:container, :notified) =
            startProvider(async, () => Duration.zero);
        async.elapse(const Duration(seconds: 2));
        expect(notified, [dec16]);
        expect(ownTimers(async), hasLength(1));

        container.dispose();

        expect(ownTimers(async), isEmpty);
      });
    });
  });

  group('refresh', () {
    // Same arrangement as todayProvider, but at 10:00 so the midnight Timer
    // is 14 h away. A negative lag moves the clock ahead without running the
    // Timer, like an app asleep in the background.
    final start = DateTime(2020, 12, 15, 10);
    final dec15 = CalendarDate.fromLocal(DateTime(2020, 12, 15));
    final dec16 = CalendarDate.fromLocal(DateTime(2020, 12, 16));
    final dec17 = CalendarDate.fromLocal(DateTime(2020, 12, 17));

    Iterable<FakeTimer> ownTimers(FakeAsync async) =>
        async.pendingTimers.where((t) => t.duration > Duration.zero);

    ({ProviderContainer container, List<CalendarDate> notified})
        startProvider(FakeAsync async, Duration Function() lag) {
      final container = ProviderContainer.test(
        overrides: [
          clockProvider
              .overrideWithValue(() => start.add(async.elapsed - lag())),
        ],
      );
      final notified = <CalendarDate>[];
      container.listen(todayProvider, (_, next) => notified.add(next));
      return (container: container, notified: notified);
    }

    test('publishes the new date read from the clock', () {
      fakeAsync((async) {
        var lag = Duration.zero;
        final (:container, :notified) = startProvider(async, () => lag);

        lag = -const Duration(hours: 15); // clock: 2020-12-16 01:00
        expect(container.read(todayProvider), dec15);

        container.read(todayProvider.notifier).refresh();

        expect(container.read(todayProvider), dec16);
        expect(notified, [dec16]);
      });
    });

    test('cancels the old Timer and schedules one from the clock read', () {
      fakeAsync((async) {
        var lag = Duration.zero;
        final (:container, :notified) = startProvider(async, () => lag);

        lag = -const Duration(hours: 15); // clock: 2020-12-16 01:00
        container.read(todayProvider.notifier).refresh();

        expect(ownTimers(async), hasLength(1));
        expect(ownTimers(async).single.duration, const Duration(hours: 23));

        // The old Timer's instant; the clock says 2020-12-16 15:00.
        async.elapse(const Duration(hours: 14));
        expect(container.read(todayProvider), dec16);
        expect(notified, [dec16]);

        // The clock reaches 2020-12-17 00:00.
        async.elapse(const Duration(hours: 9));
        expect(container.read(todayProvider), dec17);
        expect(notified, [dec16, dec17]);
      });
    });

    test('does nothing when the date is the same', () {
      fakeAsync((async) {
        var lag = Duration.zero;
        final (:container, :notified) = startProvider(async, () => lag);
        final timerBefore = ownTimers(async).single;

        lag = -const Duration(hours: 3); // clock: 2020-12-15 13:00
        container.read(todayProvider.notifier).refresh();

        expect(container.read(todayProvider), dec15);
        expect(notified, isEmpty);
        expect(ownTimers(async).single, same(timerBefore));
      });
    });

    test('leaves no own Timer pending after dispose once refreshed', () {
      fakeAsync((async) {
        var lag = Duration.zero;
        final (:container, :notified) = startProvider(async, () => lag);

        lag = -const Duration(hours: 15);
        container.read(todayProvider.notifier).refresh();
        expect(notified, [dec16]);

        container.dispose();

        expect(ownTimers(async), isEmpty);
      });
    });
  });
}
