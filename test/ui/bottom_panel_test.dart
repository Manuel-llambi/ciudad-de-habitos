import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/bottom_panel.dart';
import 'package:ciudad_de_habitos/ui/habit_form_sheet.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

const _welcome = 'Elegí una parcela para construir tu hábito';

/// Mounts [BottomPanel] bound to [container] where `CityApp` puts it:
/// aligned at the bottom with no Scaffold or Material above it.
Future<void> pumpPanel(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        home: const Align(
          alignment: Alignment.bottomCenter,
          child: BottomPanel(),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('8.3: no habit and no plot shows the welcome card', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    await pumpPanel(tester, container);

    expect(find.byType(PlotCard), findsOneWidget);
    expect(find.text(_welcome), findsOneWidget);
    expect(find.byType(HabitFormSheet), findsNothing);
  });

  testWidgets('1.2: a plot being chosen shows the plot card, not the form', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
    await pumpPanel(tester, container);

    expect(find.text('Parcela lista'), findsOneWidget);
    expect(find.text('Construir acá'), findsOneWidget);
    expect(find.byType(HabitFormSheet), findsNothing);
  });

  testWidgets('1.1: confirming the plot swaps the card for the form', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
    await pumpPanel(tester, container);

    container.read(plotSelectionProvider.notifier).confirm();
    await tester.pump();

    expect(find.byType(HabitFormSheet), findsOneWidget);
    expect(find.text('Nuevo hábito'), findsOneWidget);
    expect(find.text('Volver'), findsOneWidget);
    expect(find.text('Empezar obra'), findsOneWidget);
    expect(find.text(_welcome), findsNothing);
    expect(find.text('Parcela lista'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('8.2 / 6.8: with a saved habit nothing shows', (tester) async {
    final habit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
    );
    final container = ProviderContainer.test(
      overrides: [initialHabitProvider.overrideWithValue(habit)],
    );
    await pumpPanel(tester, container);

    expect(find.byType(PlotCard), findsNothing);
    expect(find.byType(HabitFormSheet), findsNothing);
    expect(find.text(_welcome), findsNothing);
  });

  testWidgets('6.5 / 6.8: creating the habit removes the form', (tester) async {
    final fake = FakeHabitRepository();
    final container = ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(fake),
        habitSeedProvider.overrideWithValue(() => 42),
      ],
    );
    container.read(plotSelectionProvider.notifier)
      ..select(const Plot(4, 7))
      ..confirm();
    await pumpPanel(tester, container);
    expect(find.byType(HabitFormSheet), findsOneWidget);

    await container
        .read(habitStoreProvider.notifier)
        .create(
          name: 'Leer',
          purpose: '',
          reminder: ReminderTime(21, 0),
          plot: const Plot(4, 7),
        );
    await tester.pump();

    expect(find.byType(HabitFormSheet), findsNothing);
    expect(find.byType(PlotCard), findsNothing);
    expect(find.text(_welcome), findsNothing);
  });
}
