import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../habit/fake_habit_repository.dart';

void main() {
  const valid = Plot(4, 7);
  const invalid = Plot(15, 5);
  const background = Plot(-4, 19);

  late ProviderContainer container;
  PlotSelection notifier() => container.read(plotSelectionProvider.notifier);
  PlotSelectionState state() => container.read(plotSelectionProvider);

  setUp(() => container = ProviderContainer.test());

  test('starts with no plot', () {
    expect(state(), const NoPlot());
  });

  group('select', () {
    test('shows the plot and moves it on a second touch', () {
      notifier().select(valid);
      expect(state(), const ChoosingPlot(valid));

      notifier().select(const Plot(10, 2));
      expect(state(), const ChoosingPlot(Plot(10, 2)));
    });

    test('accepts invalid plots so they can be shown in red', () {
      notifier().select(background);
      expect(state(), const ChoosingPlot(background));
      expect((state() as ChoosingPlot).isValid, isFalse);

      notifier()
        ..select(valid)
        ..select(invalid);
      expect(state(), const ChoosingPlot(invalid));
    });
  });

  group('cancel', () {
    test('removes a valid or an invalid plot', () {
      notifier()
        ..select(valid)
        ..cancel();
      expect(state(), const NoPlot());

      notifier()
        ..select(invalid)
        ..cancel();
      expect(state(), const NoPlot());
    });

    test('does nothing without a plot', () {
      notifier().cancel();
      expect(state(), const NoPlot());
    });
  });

  group('confirm', () {
    test('confirms a valid plot', () {
      notifier()
        ..select(valid)
        ..confirm();
      expect(state(), const ConfirmedPlot(valid));
    });

    test('ignores an invalid plot', () {
      notifier()
        ..select(invalid)
        ..confirm();
      expect(state(), const ChoosingPlot(invalid));
    });

    test('does nothing without a plot', () {
      notifier().confirm();
      expect(state(), const NoPlot());
    });
  });

  test('once confirmed, nothing changes the selection', () {
    notifier()
      ..select(valid)
      ..confirm()
      ..select(const Plot(10, 2))
      ..select(background)
      ..cancel()
      ..confirm();
    expect(state(), const ConfirmedPlot(valid));
  });

  group('back', () {
    test('reopens the choice with the same plot', () {
      notifier()
        ..select(valid)
        ..confirm()
        ..back();
      expect(state(), const ChoosingPlot(valid));

      notifier().confirm();
      expect(state(), const ConfirmedPlot(valid));
    });

    test('after going back, another plot can be chosen', () {
      notifier()
        ..select(valid)
        ..confirm()
        ..back()
        ..select(const Plot(10, 2));
      expect(state(), const ChoosingPlot(Plot(10, 2)));
    });

    test('does nothing without a plot', () {
      notifier().back();
      expect(state(), const NoPlot());
    });

    test('does nothing while choosing, valid or not', () {
      notifier()
        ..select(valid)
        ..back();
      expect(state(), const ChoosingPlot(valid));

      notifier()
        ..select(invalid)
        ..back();
      expect(state(), const ChoosingPlot(invalid));
    });
  });

  group('with a habit', () {
    Future<void> createHabit(ProviderContainer c) => c
        .read(habitStoreProvider.notifier)
        .create(
          name: 'Leer',
          purpose: '',
          reminder: ReminderTime(21, 0),
          plot: valid,
        );

    test('8.2 / 6.8 a saved habit starts with no plot and ignores select', () {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 0),
        plot: valid,
        seed: 1,
      );
      final c = ProviderContainer.test(
        overrides: [initialHabitProvider.overrideWithValue(habit)],
      );

      expect(c.read(plotSelectionProvider), const NoPlot());
      c.read(plotSelectionProvider.notifier).select(valid);
      expect(c.read(plotSelectionProvider), const NoPlot());
    });

    test('6.5 creating the habit clears the confirmed plot', () async {
      final c = ProviderContainer.test(
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        ],
      );
      c.read(plotSelectionProvider.notifier)
        ..select(valid)
        ..confirm();
      expect(c.read(plotSelectionProvider), const ConfirmedPlot(valid));

      await createHabit(c);

      expect(c.read(plotSelectionProvider), const NoPlot());
      c.read(plotSelectionProvider.notifier).select(const Plot(10, 2));
      expect(c.read(plotSelectionProvider), const NoPlot());
    });

    test('a failed save keeps the confirmed plot', () async {
      final fake = FakeHabitRepository()..failNext = true;
      final c = ProviderContainer.test(
        overrides: [habitRepositoryProvider.overrideWithValue(fake)],
      );
      c.read(plotSelectionProvider.notifier)
        ..select(valid)
        ..confirm();

      await expectLater(
        createHabit(c),
        throwsA(isA<HabitStorageException>()),
      );
      expect(c.read(plotSelectionProvider), const ConfirmedPlot(valid));
    });
  });

  group('states', () {
    test('compare by value', () {
      // Built at runtime: const instances would be identical and prove nothing.
      Plot p(int x, int y) => Plot(x, y);

      expect(ChoosingPlot(p(1, 1)), ChoosingPlot(p(1, 1)));
      expect(ChoosingPlot(p(1, 1)).hashCode, ChoosingPlot(p(1, 1)).hashCode);
      expect(ChoosingPlot(p(1, 1)), isNot(ChoosingPlot(p(1, 2))));
      expect(ChoosingPlot(p(1, 1)), isNot(ConfirmedPlot(p(1, 1))));
      expect(ConfirmedPlot(p(1, 1)), ConfirmedPlot(p(1, 1)));
      expect(ConfirmedPlot(p(1, 1)).hashCode, ConfirmedPlot(p(1, 1)).hashCode);
      expect(const NoPlot(), NoPlot()); // non-const on purpose
    });

    test('validity is derived from the plot', () {
      expect(const ChoosingPlot(invalid).isValid, isFalse);
      expect(const ChoosingPlot(valid).isValid, isTrue);
    });
  });
}
