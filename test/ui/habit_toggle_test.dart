import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/ui/habit_toggle.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../game/habit/fake_habit_repository.dart';

void main() {
  group('toggleTodayOrToast', () {
    // Today is 2020-12-15, at noon.
    final now = DateTime(2020, 12, 15, 12);
    final today = CalendarDate(2020, 12, 15);

    late FakeHabitRepository repo;
    late ProviderContainer container;
    late WidgetRef ref;

    Habit habitWith(Set<CalendarDate> dates) => Habit.restore(
      name: 'Leer 20 minutos',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1,
      completedDates: dates,
    );

    /// Days 2020-12-[from] to 2020-12-[to], both included.
    Set<CalendarDate> december(int from, int to) => {
      for (var d = from; d <= to; d++) CalendarDate(2020, 12, d),
    };

    /// Builds the container with [habit] and captures a [WidgetRef] from a
    /// [Consumer] mounted in it.
    Future<void> mountWith(WidgetTester tester, Habit habit) async {
      repo = FakeHabitRepository();
      container = ProviderContainer.test(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          initialHabitProvider.overrideWithValue(habit),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, consumerRef, _) {
              ref = consumerRef;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    Habit? habit() => container.read(habitStoreProvider);
    ToastMessage? toast() => container.read(toastProvider);

    testWidgets('5.1: completes today, saves and shows no toast', (
      tester,
    ) async {
      await mountWith(tester, habitWith(december(13, 14)));

      await toggleTodayOrToast(ref);
      await tester.pump();

      expect(habit()!.isCompletedOn(today), isTrue);
      expect(habit()!.completedCount, 3);
      expect(repo.saved, same(habit()));
      expect(toast(), isNull);
    });

    testWidgets('5.2: undoes today, saves and shows no toast', (tester) async {
      await mountWith(tester, habitWith(december(13, 15)));

      await toggleTodayOrToast(ref);
      await tester.pump();

      expect(habit()!.isCompletedOn(today), isFalse);
      expect(habit()!.completedCount, 2);
      expect(repo.saved, same(habit()));
      expect(toast(), isNull);
    });

    testWidgets('5.6: a failed save rolls back and shows the error toast', (
      tester,
    ) async {
      await mountWith(tester, habitWith(december(13, 14)));
      final before = habit();
      repo.failNext = true;

      await toggleTodayOrToast(ref);
      await tester.pump();

      expect(habit(), same(before));
      expect(toast(), isNotNull);
      expect(toast()!.title, 'No pudimos guardar los cambios.');
      expect(toast()!.description, 'Probá de nuevo en un rato.');
    });

    testWidgets(
      'a finished habit on a new day: nothing changes and no toast',
      (tester) async {
        final h = habitWith(december(8, 14));
        await mountWith(tester, h);

        await toggleTodayOrToast(ref);
        await tester.pump();

        expect(habit(), same(h));
        expect(repo.saveCount, 0);
        expect(toast(), isNull);
      },
    );

    testWidgets('2.8: a failed save shows the shared saveErrorToast', (
      tester,
    ) async {
      await mountWith(tester, habitWith(december(13, 14)));
      repo.failNext = true;

      await toggleTodayOrToast(ref);
      await tester.pump();

      expect(toast(), same(saveErrorToast));
    });
  });
}
