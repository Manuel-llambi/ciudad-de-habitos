import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/ui/app_root.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/dev_tools_button.dart';
import 'package:ciudad_de_habitos/ui/habit_toggle.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

/// Logical status bar height simulated at the top of the screen.
const _topPadding = 24.0;
const _screenWidth = 400.0;

/// Mounts [DevToolsButton] as the app home on a 400 x 800 screen with a
/// simulated status bar, with no Scaffold or Material above it (as in the
/// CityApp Stack). [overrides] lets later tasks add providers.
Future<void> pumpDevToolsButton(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(_screenWidth, 800);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: _topPadding);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        home: const DevToolsButton(),
      ),
    ),
  );
}

void main() {
  group('DevToolsButton', () {
    Finder buttonFinder() => find.ancestor(
      of: find.byIcon(LucideIcons.wrench),
      matching: find.byType(IconButton),
    );

    testWidgets('1.1: the wrench sits top right inside the safe area', (
      tester,
    ) async {
      await pumpDevToolsButton(tester);

      expect(find.byIcon(LucideIcons.wrench), findsOne);
      final rect = tester.getRect(buttonFinder());
      expect(rect.right, _screenWidth - DsSpacing.s8);
      expect(rect.top, _topPadding + DsSpacing.s8);
    });

    testWidgets('1.3: the tap target is at least 44 x 44', (tester) async {
      await pumpDevToolsButton(tester);

      final size = tester.getSize(buttonFinder());
      expect(size.width, greaterThanOrEqualTo(DsSize.s44));
      expect(size.height, greaterThanOrEqualTo(DsSize.s44));
    });

    testWidgets('1.5: one button node is read as "Herramientas de prueba"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpDevToolsButton(tester);

      const label = 'Herramientas de prueba';
      SemanticsFinder visible(bool Function(SemanticsData data) test) =>
          find.semantics.byPredicate(
            (n) => !n.isMergedIntoParent && test(n.getSemanticsData()),
          );
      final byLabel = visible(
        (d) =>
            d.flagsCollection.isButton &&
            (d.tooltip == label || d.label == label),
      );
      expect(byLabel, findsOne);
      // The tooltip is read once: no other node repeats it.
      expect(
        visible((d) => d.tooltip.contains(label) || d.label.contains(label)),
        findsOne,
      );
      handle.dispose();
    });

    testWidgets('mounts without a Scaffold or Material and sizes the icon', (
      tester,
    ) async {
      await pumpDevToolsButton(tester);

      expect(tester.takeException(), isNull);
      final icon = tester.widget<Icon>(find.byIcon(LucideIcons.wrench));
      expect(icon.size, DsSize.s20);
    });
  });

  group('menu', () {
    final savedHabit = Habit.create(
      name: 'Leer',
      reminder: ReminderTime(21, 0),
      plot: const Plot(12, 3),
      seed: 1,
    );

    /// Mounts the button with a fake repository and [habit] as the saved
    /// habit (null: no habit yet).
    Future<void> pumpMenu(WidgetTester tester, {Habit? habit}) =>
        pumpDevToolsButton(
          tester,
          overrides: [
            habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
            initialHabitProvider.overrideWithValue(habit),
          ],
        );

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(LucideIcons.wrench));
      await tester.pumpAndSettle();
    }

    PopupMenuItem<DevTool> itemOf(WidgetTester tester, String text) =>
        tester.widget<PopupMenuItem<DevTool>>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(PopupMenuItem<DevTool>),
          ),
        );

    testWidgets('1.6: the wrench opens "Avanzar un día" above "Reiniciar"', (
      tester,
    ) async {
      await pumpMenu(tester, habit: savedHabit);
      expect(find.text('Avanzar un día'), findsNothing);
      expect(find.text('Reiniciar'), findsNothing);

      await openMenu(tester);

      expect(find.text('Avanzar un día'), findsOne);
      expect(find.text('Reiniciar'), findsOne);
      expect(
        tester.getTopLeft(find.text('Avanzar un día')).dy,
        lessThan(tester.getTopLeft(find.text('Reiniciar')).dy),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('1.7: choosing "Avanzar un día" closes the menu', (
      tester,
    ) async {
      await pumpMenu(tester, habit: savedHabit);
      await openMenu(tester);

      await tester.tap(find.text('Avanzar un día'));
      await tester.pumpAndSettle();

      expect(find.text('Avanzar un día'), findsNothing);
      expect(find.text('Reiniciar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('1.7: tapping outside closes the menu', (tester) async {
      await pumpMenu(tester, habit: savedHabit);
      await openMenu(tester);

      await tester.tapAt(const Offset(20, 700));
      await tester.pumpAndSettle();

      expect(find.text('Avanzar un día'), findsNothing);
      expect(find.text('Reiniciar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.9: without a habit "Avanzar un día" is disabled', (
      tester,
    ) async {
      await pumpMenu(tester);
      await openMenu(tester);

      expect(itemOf(tester, 'Avanzar un día').enabled, isFalse);
      expect(itemOf(tester, 'Reiniciar').enabled, isTrue);

      await tester.tap(find.text('Avanzar un día'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Avanzar un día'), findsOne);
      expect(find.text('Reiniciar'), findsOne);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DevToolsButton)),
      );
      expect(container.read(habitStoreProvider), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.9: with a habit "Avanzar un día" is enabled', (
      tester,
    ) async {
      await pumpMenu(tester, habit: savedHabit);
      await openMenu(tester);

      expect(itemOf(tester, 'Avanzar un día').enabled, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('actions', () {
    final dec12 = CalendarDate(2026, 12, 12);
    final dec13 = CalendarDate(2026, 12, 13);
    final dec14 = CalendarDate(2026, 12, 14);

    Habit habitWith(Set<CalendarDate> dates) => Habit.restore(
      name: 'Leer 20 minutos',
      purpose: 'Para dormir mejor',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1234567,
      completedDates: dates,
    );

    /// Mounts the button with [repo], [habit] as the saved habit (null: no
    /// habit yet), today fixed at 2026-12-14 10:00 and [onRestart] as the
    /// app restart.
    Future<void> pumpActions(
      WidgetTester tester, {
      required FakeHabitRepository repo,
      required Habit? habit,
      required void Function() onRestart,
    }) => pumpDevToolsButton(
      tester,
      overrides: [
        habitRepositoryProvider.overrideWithValue(repo),
        initialHabitProvider.overrideWithValue(habit),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 14, 10)),
        appRestartProvider.overrideWithValue(onRestart),
      ],
    );

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(DevToolsButton)));

    /// Opens the menu, taps [text] and lets the menu close.
    Future<void> choose(WidgetTester tester, String text) async {
      await tester.tap(find.byIcon(LucideIcons.wrench));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text), warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    testWidgets('2.1: "Avanzar un día" advances the day and saves it', (
      tester,
    ) async {
      final repo = FakeHabitRepository();
      var restarts = 0;
      await pumpActions(
        tester,
        repo: repo,
        habit: habitWith({dec13, dec14}),
        onRestart: () => restarts++,
      );

      await choose(tester, 'Avanzar un día');

      final container = containerOf(tester);
      final habit = container.read(habitStoreProvider);
      expect(habit!.completedDates, equals({dec12, dec13}));
      expect(repo.saved, same(habit));
      expect(repo.saveCount, 1);
      expect(container.read(toastProvider), isNull);
      expect(restarts, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.8: a failed "Avanzar un día" rolls back and shows '
        'saveErrorToast', (tester) async {
      final repo = FakeHabitRepository()..failNext = true;
      await pumpActions(
        tester,
        repo: repo,
        habit: habitWith({dec13, dec14}),
        onRestart: () {},
      );
      final before = containerOf(tester).read(habitStoreProvider);

      await choose(tester, 'Avanzar un día');

      final container = containerOf(tester);
      final habit = container.read(habitStoreProvider);
      expect(habit, same(before));
      expect(habit!.completedDates, equals({dec13, dec14}));
      expect(repo.saved, isNull);
      expect(repo.saveCount, 1);
      expect(container.read(toastProvider), same(saveErrorToast));
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.9: without a habit "Avanzar un día" saves nothing', (
      tester,
    ) async {
      final repo = FakeHabitRepository();
      await pumpActions(tester, repo: repo, habit: null, onRestart: () {});

      await choose(tester, 'Avanzar un día');

      expect(repo.saveCount, 0);
      expect(containerOf(tester).read(habitStoreProvider), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.1: "Reiniciar" deletes the habit and restarts once, '
        'with no dialog', (tester) async {
      final habit = habitWith({dec13, dec14});
      final repo = FakeHabitRepository()..saved = habit;
      var restarts = 0;
      await pumpActions(
        tester,
        repo: repo,
        habit: habit,
        onRestart: () => restarts++,
      );

      await choose(tester, 'Reiniciar');

      expect(repo.saved, isNull);
      expect(repo.clearCount, 1);
      expect(restarts, 1);
      expect(containerOf(tester).read(toastProvider), isNull);
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Avanzar un día'), findsNothing);
      expect(find.text('Reiniciar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.6: a failed "Reiniciar" keeps the habit and shows '
        'saveErrorToast', (tester) async {
      final habit = habitWith({dec13, dec14});
      final repo = FakeHabitRepository()
        ..saved = habit
        ..failNextClear = true;
      var restarts = 0;
      await pumpActions(
        tester,
        repo: repo,
        habit: habit,
        onRestart: () => restarts++,
      );
      final before = containerOf(tester).read(habitStoreProvider);

      await choose(tester, 'Reiniciar');

      final container = containerOf(tester);
      expect(restarts, 0);
      expect(repo.clearCount, 1);
      expect(repo.saved, same(habit));
      expect(container.read(habitStoreProvider), same(before));
      expect(container.read(toastProvider), same(saveErrorToast));
      expect(tester.takeException(), isNull);
    });
  });
}
