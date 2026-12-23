import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/bottom_panel.dart';
import 'package:ciudad_de_habitos/ui/habit_card.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer_provider.dart';
import 'package:ciudad_de_habitos/ui/habit_form_sheet.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

const _welcome = 'Elegí una parcela para construir tu hábito';

/// A fixed clock: the drawer reads today through the habit detail.
final _clock = clockProvider.overrideWithValue(
  () => DateTime(2020, 12, 15, 10),
);

/// The drawer shows once, folded: title and count, no card and no button.
void expectCollapsedDrawer() {
  expect(find.byType(HabitDrawer), findsOneWidget);
  Finder inDrawer(Finder f) =>
      find.descendant(of: find.byType(HabitDrawer), matching: f);
  expect(inDrawer(find.text('Ver mis edificios')), findsOneWidget);
  expect(inDrawer(find.text('1 edificio')), findsOneWidget);
  expect(find.byType(HabitCard), findsNothing);
  expect(find.text('Construir nuevo hábito'), findsNothing);
}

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

  testWidgets('1.2 / 1.5: with a saved habit the collapsed drawer shows', (
    tester,
  ) async {
    final habit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
    );
    // Container A leaves the drawer expanded without being mounted.
    final a = ProviderContainer.test(
      overrides: [initialHabitProvider.overrideWithValue(habit), _clock],
    );
    a.read(habitDrawerProvider.notifier).expand();
    expect(a.read(habitDrawerProvider), isTrue);

    // Container B is a fresh start of the app with the same habit.
    final container = ProviderContainer.test(
      overrides: [initialHabitProvider.overrideWithValue(habit), _clock],
    );
    await pumpPanel(tester, container);

    expect(find.byType(PlotCard), findsNothing);
    expect(find.byType(HabitFormSheet), findsNothing);
    expect(find.text(_welcome), findsNothing);
    expect(container.read(habitDrawerProvider), isFalse);
    expectCollapsedDrawer();
    expect(tester.takeException(), isNull);

    // BottomPanel adds no margin below the drawer.
    final screen =
        Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(tester.getRect(find.byType(HabitDrawer)).bottom, screen.bottom);
  });

  testWidgets(
    '1.3: creating the habit swaps the form for the collapsed drawer',
    (tester) async {
      final fake = FakeHabitRepository();
      final container = ProviderContainer.test(
        overrides: [
          habitRepositoryProvider.overrideWithValue(fake),
          habitSeedProvider.overrideWithValue(() => 42),
          _clock,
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
      expect(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == DsColors.light.bgBackdrop,
        ),
        findsNothing,
      );
      expectCollapsedDrawer();
      expect(tester.takeException(), isNull);
    },
  );

  group('habit drawer', () {
    testWidgets('1.1: no habit shows no drawer, the same as before', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      await pumpPanel(tester, container);
      expect(find.byType(HabitDrawer), findsNothing);
      expect(find.text('Ver mis edificios'), findsNothing);
      expect(find.byType(PlotCard), findsOneWidget);

      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await tester.pump();
      expect(find.byType(HabitDrawer), findsNothing);
      expect(find.text('Ver mis edificios'), findsNothing);
      expect(find.byType(PlotCard), findsOneWidget);

      container.read(plotSelectionProvider.notifier).confirm();
      await tester.pump();
      expect(find.byType(HabitDrawer), findsNothing);
      expect(find.text('Ver mis edificios'), findsNothing);
      expect(find.byType(HabitFormSheet), findsOneWidget);
    });
  });

  group('style', () {
    Finder veil() => find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == DsColors.light.bgBackdrop,
    );

    testWidgets('1.1: a veil covers the map behind the form', (tester) async {
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await pumpPanel(tester, container);

      container.read(plotSelectionProvider.notifier).confirm();
      await tester.pump();

      expect(veil(), findsOneWidget);
      final screen =
          Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(tester.getRect(veil()), screen);
      final ignore = find.ancestor(
        of: veil(),
        matching: find.byWidgetPredicate(
          (w) => w is IgnorePointer && w.ignoring,
        ),
      );
      expect(ignore, findsWidgets);

      // The form paints above the veil: later in the same Stack.
      final stack = tester.widget<Stack>(
        find.ancestor(of: veil(), matching: find.byType(Stack)).first,
      );
      final layers = stack.children;
      int layerOf(Finder finder) => layers.indexWhere(
        (layer) => find
            .descendant(of: find.byWidget(layer), matching: finder)
            .evaluate()
            .isNotEmpty,
      );
      expect(layerOf(veil()), lessThan(layerOf(find.byType(HabitFormSheet))));
      expect(tester.getRect(find.byType(HabitFormSheet)).bottom, screen.bottom);
    });

    testWidgets('1.1: no veil without the form', (tester) async {
      final container = ProviderContainer.test();
      await pumpPanel(tester, container);
      expect(veil(), findsNothing);

      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await tester.pump();
      expect(veil(), findsNothing);
    });

    testWidgets('1.1: no veil with a saved habit', (tester) async {
      final habit = Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 0),
        plot: const Plot(12, 3),
        seed: 1,
      );
      final container = ProviderContainer.test(
        overrides: [initialHabitProvider.overrideWithValue(habit), _clock],
      );
      await pumpPanel(tester, container);

      expect(veil(), findsNothing);
    });
  });
}
