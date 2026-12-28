import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/ui/dev_tools_actions.dart';
import 'package:ciudad_de_habitos/ui/habit_toggle.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../game/habit/fake_habit_repository.dart';

// Today is 2026-12-14, at 10:00.
final _now = DateTime(2026, 12, 14, 10);
final _dec12 = CalendarDate(2026, 12, 12);
final _dec13 = CalendarDate(2026, 12, 13);
final _dec14 = CalendarDate(2026, 12, 14);

Habit _habitWith(Set<CalendarDate> dates) => Habit.restore(
  name: 'Leer 20 minutos',
  purpose: 'Para dormir mejor',
  reminder: ReminderTime(21, 0),
  plot: const Plot(6, 7),
  seed: 1234567,
  completedDates: dates,
);

/// What [_mount] builds: the container, the fake repository behind it and a
/// [WidgetRef] captured from a [Consumer] mounted in it.
typedef _Mounted = ({
  ProviderContainer container,
  FakeHabitRepository repo,
  WidgetRef ref,
});

/// Builds a container with [habit] (today fixed at [_now]) plus [extra]
/// overrides, mounts a [Consumer] in it and returns its [WidgetRef].
Future<_Mounted> _mount(
  WidgetTester tester,
  Habit? habit, {
  List<Override> extra = const [],
}) async {
  final repo = FakeHabitRepository();
  final container = ProviderContainer.test(
    overrides: [
      habitRepositoryProvider.overrideWithValue(repo),
      initialHabitProvider.overrideWithValue(habit),
      clockProvider.overrideWithValue(() => _now),
      ...extra,
    ],
  );
  late WidgetRef ref;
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
  return (container: container, repo: repo, ref: ref);
}

void main() {
  group('advanceDayOrToast', () {
    testWidgets('advances the day, saves it and shows no toast', (
      tester,
    ) async {
      final m = await _mount(tester, _habitWith({_dec13, _dec14}));

      await advanceDayOrToast(m.ref);
      await tester.pump();

      final habit = m.container.read(habitStoreProvider);
      expect(habit!.completedDates, equals({_dec12, _dec13}));
      expect(m.repo.saved, same(habit));
      expect(m.container.read(toastProvider), isNull);
    });

    testWidgets('2.8: a failed save rolls back and shows saveErrorToast', (
      tester,
    ) async {
      final m = await _mount(tester, _habitWith({_dec13, _dec14}));
      final before = m.container.read(habitStoreProvider);
      m.repo.failNext = true;

      await expectLater(advanceDayOrToast(m.ref), completes);
      await tester.pump();

      final habit = m.container.read(habitStoreProvider);
      expect(habit, same(before));
      expect(habit!.completedDates, equals({_dec13, _dec14}));
      expect(m.container.read(toastProvider), same(saveErrorToast));
    });

    test('2.8: saveErrorToast is the "Error al guardar" message', () {
      expect(saveErrorToast.title, 'No pudimos guardar los cambios.');
      expect(saveErrorToast.description, 'Probá de nuevo en un rato.');
    });
  });
}
