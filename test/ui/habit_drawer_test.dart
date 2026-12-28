import 'dart:async';

import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/habit_card.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer.dart';
import 'package:ciudad_de_habitos/ui/habit_drawer_provider.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

/// Mounts [HabitDrawer] bound to [container] at the bottom of a 390×844
/// screen, as `BottomPanel` places it.
Future<void> pumpDrawer(
  WidgetTester tester,
  ProviderContainer container,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        home: const Align(
          alignment: Alignment.bottomCenter,
          child: HabitDrawer(),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// The habit of these tests: "Leer 20 minutos" at 08:00, by default with no
/// purpose and no days done.
Habit drawerHabit({
  String purpose = '',
  Set<CalendarDate> completedDates = const {},
}) => Habit.restore(
  name: 'Leer 20 minutos',
  purpose: purpose,
  reminder: ReminderTime(8, 0),
  plot: const Plot(12, 3),
  seed: 1,
  completedDates: completedDates,
);

/// A container on 2020-12-15 at 10, or on what [clock] says when given, with
/// [habit] saved when given.
ProviderContainer drawerContainer({
  Habit? habit,
  FakeHabitRepository? repo,
  DateTime Function()? clock,
}) => ProviderContainer.test(
  overrides: [
    habitRepositoryProvider.overrideWithValue(repo ?? FakeHabitRepository()),
    clockProvider.overrideWithValue(clock ?? () => DateTime(2020, 12, 15, 10)),
    if (habit != null) initialHabitProvider.overrideWithValue(habit),
  ],
);

Finder inDrawer(Finder finder) =>
    find.descendant(of: find.byType(DsDrawer), matching: finder);

/// The drawer's "Construir nuevo hábito" button. Expanded, the drawer has a
/// second DS button, "Ver en el mapa", inside the card.
Finder buildNewHabitButton() => find.ancestor(
  of: find.text('Construir nuevo hábito'),
  matching: find.byType(DsButton),
);

void main() {
  group('collapsed', () {
    testWidgets('1.2: the grab handle, the title and the count', (
      tester,
    ) async {
      await pumpDrawer(tester, drawerContainer(habit: drawerHabit()));

      expect(find.byType(DsDrawer), findsOneWidget);
      expect(inDrawer(find.byKey(DsDrawer.grabberKey)), findsOneWidget);
      expect(inDrawer(find.text('Ver mis edificios')), findsOneWidget);
      expect(inDrawer(find.text('1 edificio')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('1.2: grab handle on top, title left and count right', (
      tester,
    ) async {
      await pumpDrawer(tester, drawerContainer(habit: drawerHabit()));

      final grabber = tester.getRect(find.byKey(DsDrawer.grabberKey));
      final title = tester.getRect(find.text('Ver mis edificios'));
      final count = tester.getRect(find.text('1 edificio'));

      expect(grabber.bottom, lessThan(title.top));
      expect(grabber.bottom, lessThan(count.top));
      expect(count.center.dy, greaterThanOrEqualTo(title.top));
      expect(count.center.dy, lessThanOrEqualTo(title.bottom));
      expect(count.left, greaterThan(title.right));
      expect(count.right, greaterThan(195));
      expect(title.left, lessThan(195));
    });

    testWidgets('1.2: collapsed shows no card and no button', (tester) async {
      await pumpDrawer(tester, drawerContainer(habit: drawerHabit()));

      expect(find.byType(HabitCard), findsNothing);
      expect(find.byType(DsButton), findsNothing);
      expect(find.text('Construir nuevo hábito'), findsNothing);
    });

    testWidgets('no habit draws nothing', (tester) async {
      await pumpDrawer(tester, drawerContainer());

      expect(find.byType(DsDrawer), findsNothing);
      expect(find.text('Ver mis edificios'), findsNothing);
      expect(find.textContaining('edificio'), findsNothing);
      expect(tester.getSize(find.byType(HabitDrawer)), Size.zero);
      expect(tester.takeException(), isNull);
    });
  });

  group('build new habit button', () {
    const label = 'Construir nuevo hábito';

    Future<ProviderContainer> pumpExpanded(
      WidgetTester tester, {
      FakeHabitRepository? repo,
    }) async {
      final container = drawerContainer(habit: drawerHabit(), repo: repo);
      await pumpDrawer(tester, container);
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('3.1: expanded shows the disabled DS button with plus', (
      tester,
    ) async {
      await pumpExpanded(tester);

      expect(inDrawer(buildNewHabitButton()), findsOneWidget);
      expect(find.text(label), findsOneWidget);
      expect(
        find.descendant(of: buildNewHabitButton(), matching: find.text(label)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: buildNewHabitButton(),
          matching: find.byIcon(LucideIcons.plus),
        ),
        findsOneWidget,
      );
      final button = tester.widget<DsButton>(buildNewHabitButton());
      expect(button.onPressed, isNull);
      expect(button.variant, DsButtonVariant.primary);
      expect(button.size, DsButtonSize.lg);
      final opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
          )
          .map((o) => o.opacity);
      expect(opacities, contains(DsOpacity.o40));
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.1: collapsed shows no button', (tester) async {
      final container = drawerContainer(habit: drawerHabit());
      await pumpDrawer(tester, container);
      expect(find.byType(DsButton), findsNothing);
      expect(find.text(label), findsNothing);

      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
      expect(buildNewHabitButton(), findsOneWidget);

      container.read(habitDrawerProvider.notifier).collapse();
      await tester.pumpAndSettle();
      expect(find.byType(DsButton), findsNothing);
      expect(find.text(label), findsNothing);
      expect(find.text('Ver mis edificios'), findsOneWidget);
      expect(find.text('1 edificio'), findsOneWidget);
    });

    testWidgets('3.1: below the title row, as wide as the content', (
      tester,
    ) async {
      await pumpExpanded(tester);

      final button = tester.getRect(buildNewHabitButton());
      final title = tester.getRect(find.text('Ver mis edificios'));
      final count = tester.getRect(find.text('1 edificio'));
      expect(button.top, greaterThan(title.bottom));
      expect(button.top, greaterThan(count.bottom));
      expect(button.left, title.left);
      expect(button.right, count.right);
      expect(button.height, DsSize.s44);
    });

    testWidgets('3.2: tapping it does nothing', (tester) async {
      final repo = FakeHabitRepository();
      final container = await pumpExpanded(tester, repo: repo);
      final before = container.read(habitStoreProvider);

      await tester.tap(find.text(label), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(habitDrawerProvider), isTrue);
      expect(container.read(toastProvider), isNull);
      expect(container.read(habitStoreProvider), same(before));
      expect(repo.saveCount, 0);
      expect(buildNewHabitButton(), findsOneWidget);
      expect(find.text('Ver mis edificios'), findsOneWidget);
      expect(find.text('1 edificio'), findsOneWidget);
    });

    testWidgets('3.3: announced as a disabled button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpExpanded(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      // Count only the nodes the screen reader sees: the icon adds no
      // reading of its own.
      final byLabel = find.semantics.byPredicate(
        (n) => !n.isMergedIntoParent && n.getSemanticsData().label == label,
      );
      expect(byLabel, findsOne);
      handle.dispose();
    });
  });

  group('card', () {
    // Today is 2020-12-15 until the test moves `now`.
    late DateTime now;
    const purpose90 =
        'Leer antes de dormir para descansar mejor, aprender algo nuevo y '
        'dejar el celular de lado.';
    final card = find.byType(HabitCard);
    DsCard dsCard(WidgetTester tester) => tester.widget<DsCard>(
      find.descendant(of: card, matching: find.byType(DsCard)),
    );
    Finder inCard(Finder finder) => find.descendant(of: card, matching: finder);

    /// Days 2020-12-[from] to 2020-12-[to], both included.
    Set<CalendarDate> december(int from, int to) => {
      for (var d = from; d <= to; d++) CalendarDate(2020, 12, d),
    };

    /// Mounts the drawer with [habit] (by default no purpose and no days
    /// done), collapsed.
    Future<ProviderContainer> pumpCollapsed(
      WidgetTester tester, {
      Habit? habit,
    }) async {
      now = DateTime(2020, 12, 15, 10);
      final container = drawerContainer(
        habit: habit ?? drawerHabit(),
        clock: () => now,
      );
      await pumpDrawer(tester, container);
      return container;
    }

    Future<void> expand(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
    }

    Future<ProviderContainer> pumpExpanded(
      WidgetTester tester, {
      Habit? habit,
    }) async {
      final container = await pumpCollapsed(tester, habit: habit);
      await expand(tester, container);
      return container;
    }

    Future<void> passToNextDay(WidgetTester tester) async {
      now = DateTime(2020, 12, 16);
      await tester.pump(const Duration(hours: 14));
    }

    testWidgets('expanded shows the card of habitDetailProvider', (
      tester,
    ) async {
      final container = await pumpExpanded(tester);

      expect(inDrawer(card), findsOneWidget);
      expect(
        tester.widget<HabitCard>(card).detail,
        same(container.read(habitDetailProvider)),
      );
      expect(inCard(find.text('Leer 20 minutos')), findsOneWidget);
      expect(inCard(find.text('Día 0 de 7 · pendiente hoy')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('collapsed shows no card', (tester) async {
      final container = await pumpCollapsed(tester);
      expect(card, findsNothing);

      await expand(tester, container);
      expect(card, findsOneWidget);

      container.read(habitDrawerProvider.notifier).collapse();
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(find.text('Ver mis edificios'), findsOneWidget);
      expect(find.text('1 edificio'), findsOneWidget);
    });

    testWidgets('3.1: the card is below the button, as wide as it', (
      tester,
    ) async {
      await pumpExpanded(tester);

      final button = tester.getRect(buildNewHabitButton());
      final cardRect = tester.getRect(card);
      expect(cardRect.top, greaterThan(button.bottom));
      expect(cardRect.left, button.left);
      expect(cardRect.right, button.right);
    });

    testWidgets('4.12: the card has "Ver en el mapa"; two buttons in all', (
      tester,
    ) async {
      await pumpExpanded(tester);

      expect(
        find.descendant(
          of: inDrawer(card),
          matching: find.ancestor(
            of: find.text('Ver en el mapa'),
            matching: find.byType(DsButton),
          ),
        ),
        findsOneWidget,
      );
      expect(inDrawer(find.byType(DsButton)), findsNWidgets(2));
      // "Construir nuevo hábito" is outside the card, above it.
      expect(inCard(buildNewHabitButton()), findsNothing);
      expect(
        tester.getRect(buildNewHabitButton()).bottom,
        lessThan(tester.getRect(card).top),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.5: the drawer is as tall as its content', (tester) async {
      expect(purpose90.length, 90);
      Rect drawerRect() => tester.getRect(find.byType(DsDrawer));

      // With the 90 character purpose.
      await pumpExpanded(tester, habit: drawerHabit(purpose: purpose90));
      // The card does not show the purpose (4.2).
      expect(find.text(purpose90), findsNothing);
      final drawerWith = drawerRect();
      final cardWith = tester.getRect(card);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(drawerWith.bottom, screen.height);
      expect(drawerWith.top, greaterThan(0));
      await tester.pumpWidget(const SizedBox());

      // With no purpose: collapsed first, then expanded.
      final container = await pumpCollapsed(tester);
      final collapsedMargin =
          drawerRect().bottom -
          tester.getRect(find.byKey(DsDrawer.headerKey)).bottom;
      expect(
        tester.getRect(find.text('1 edificio')).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(DsDrawer.headerKey)).bottom,
        ),
      );
      await expand(tester, container);
      final drawerWithout = drawerRect();
      final cardWithout = tester.getRect(card);

      // The purpose is not shown, so it does not change the card's height.
      expect(cardWith.height, cardWithout.height);
      expect(
        drawerWith.height - drawerWithout.height,
        cardWith.height - cardWithout.height,
      );
      expect(drawerWithout.bottom - cardWithout.bottom, collapsedMargin);
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.10: the card follows the day change, still expanded', (
      tester,
    ) async {
      final container = await pumpExpanded(
        tester,
        habit: drawerHabit(completedDates: december(13, 15)),
      );
      expect(find.text('Día 3 de 7 · cumplido hoy'), findsOneWidget);
      expect(dsCard(tester).tone, DsCardTone.success);

      await passToNextDay(tester);

      expect(find.text('Día 3 de 7 · pendiente hoy'), findsOneWidget);
      expect(find.text('Día 3 de 7 · cumplido hoy'), findsNothing);
      expect(dsCard(tester).tone, DsCardTone.neutral);
      final detail = tester.widget<HabitCard>(card).detail;
      expect(detail, same(container.read(habitDetailProvider)));
      expect(detail.completedToday, isFalse);
      expect(container.read(habitDrawerProvider), isTrue);
      expect(card, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('card checkbox', () {
    // Today is 2020-12-15 until the test moves `now`.
    late DateTime now;
    late FakeHabitRepository repo;
    late ProviderContainer container;
    late int notified;
    final card = find.byType(HabitCard);
    const today = CalendarDate(2020, 12, 15);

    /// The DS checkbox of the card, found by type, not by its label.
    final checkbox = find.descendant(
      of: card,
      matching: find.byType(DsCheckbox),
    );

    /// The DS box: the control the finger reaches.
    final box = find.descendant(
      of: checkbox,
      matching: find.byKey(DsCheckbox.boxKey),
    );
    bool checked(WidgetTester tester) =>
        tester.widget<DsCheckbox>(checkbox).value;
    VoidCallback? onToggle(WidgetTester tester) =>
        tester.widget<HabitCard>(card).onToggle;
    Habit habit() => container.read(habitStoreProvider)!;

    /// Days 2020-12-[from] to 2020-12-[to], both included.
    Set<CalendarDate> december(int from, int to) => {
      for (var d = from; d <= to; d++) CalendarDate(2020, 12, d),
    };

    /// Mounts the drawer with the habit done on [completedDates], expands
    /// it, and starts counting the notifications of [habitDrawerProvider].
    Future<void> pumpExpanded(
      WidgetTester tester,
      Set<CalendarDate> completedDates,
    ) async {
      now = DateTime(2020, 12, 15, 10);
      repo = FakeHabitRepository();
      container = drawerContainer(
        habit: drawerHabit(completedDates: completedDates),
        repo: repo,
        clock: () => now,
      );
      await pumpDrawer(tester, container);
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
      notified = 0;
      container.listen(habitDrawerProvider, (_, _) => notified++);
    }

    Future<void> tapBox(WidgetTester tester) async {
      await tester.tap(box);
      await tester.pump();
    }

    Future<void> passToNextDay(WidgetTester tester) async {
      now = DateTime(2020, 12, 16);
      await tester.pump(const Duration(hours: 14));
    }

    /// 5.3: the drawer is still expanded and nobody asked it to change.
    void expectStillExpanded(WidgetTester tester) {
      expect(container.read(habitDrawerProvider), isTrue);
      // DsDrawer has no state of its own: expanded, it gets the content.
      expect(tester.widget<DsDrawer>(find.byType(DsDrawer)).child, isNotNull);
      expect(inDrawer(card), findsOneWidget);
      expect(inDrawer(buildNewHabitButton()), findsOneWidget);
      expect(find.text('Ver mis edificios'), findsOneWidget);
      expect(notified, 0);
    }

    testWidgets('5.1: tapping checks today before the save finishes', (
      tester,
    ) async {
      await pumpExpanded(tester, december(13, 14));
      expect(onToggle(tester), isNotNull);
      expect(checked(tester), isFalse);

      final pending = repo.pending = Completer<void>();
      await tapBox(tester);

      expect(habit().completedCount, 3);
      expect(habit().isCompletedOn(today), isTrue);
      expect(checked(tester), isTrue);
      expect(find.text('Día 3 de 7 · cumplido hoy'), findsOneWidget);
      expect(repo.saved, isNull);
      expectStillExpanded(tester);

      pending.complete();
      await tester.pump();

      expect(repo.saved, same(container.read(habitStoreProvider)));
      expect(container.read(toastProvider), isNull);
      expectStillExpanded(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.2: tapping a checked box unchecks today', (tester) async {
      await pumpExpanded(tester, december(14, 15));
      expect(checked(tester), isTrue);

      await tapBox(tester);

      expect(habit().completedDates, {const CalendarDate(2020, 12, 14)});
      expect(checked(tester), isFalse);
      expect(find.text('Día 1 de 7 · pendiente hoy'), findsOneWidget);
      expect(onToggle(tester), isNotNull);
      expect(container.read(toastProvider), isNull);
      expectStillExpanded(tester);
    });

    testWidgets('5.3: two taps in a row keep the drawer expanded', (
      tester,
    ) async {
      await pumpExpanded(tester, december(13, 14));

      await tapBox(tester);
      expect(checked(tester), isTrue);
      expectStillExpanded(tester);

      await tapBox(tester);
      expect(checked(tester), isFalse);
      expect(habit().completedCount, 2);
      expectStillExpanded(tester);
    });

    testWidgets('5.6: a failed save rolls back and shows the toast', (
      tester,
    ) async {
      await pumpExpanded(tester, december(14, 14));
      final before = container.read(habitStoreProvider);
      repo.failNext = true;
      expect(container.read(toastProvider), isNull);

      await tapBox(tester);

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(before));
      expect(checked(tester), isFalse);
      expect(onToggle(tester), isNotNull);
      expect(find.text('Día 1 de 7 · pendiente hoy'), findsOneWidget);
      final toast = container.read(toastProvider);
      expect(toast, isNotNull);
      expect(toast!.title, 'No pudimos guardar los cambios.');
      expect(toast.description, 'Probá de nuevo en un rato.');
      expectStillExpanded(tester);
    });

    testWidgets("today's seventh day can be undone", (tester) async {
      await pumpExpanded(tester, december(9, 14));

      await tapBox(tester);
      expect(habit().completedCount, 7);
      expect(onToggle(tester), isNotNull);

      await tapBox(tester);
      expect(habit().completedCount, 6);
      expectStillExpanded(tester);
    });

    testWidgets('5.5: finished on another day, the card gets no onToggle', (
      tester,
    ) async {
      await pumpExpanded(tester, december(8, 14));
      final h = container.read(habitStoreProvider);
      expect(onToggle(tester), isNull);

      await tester.tap(box, warnIfMissed: false);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(repo.saveCount, 0);
      expect(container.read(toastProvider), isNull);
      expectStillExpanded(tester);
    });

    testWidgets('a tap that crosses midnight does nothing', (tester) async {
      await pumpExpanded(tester, december(9, 15));
      final h = container.read(habitStoreProvider);
      final stored = onToggle(tester)!;

      await passToNextDay(tester);
      expect(onToggle(tester), isNull);

      stored();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(repo.saveCount, 0);
      expect(container.read(toastProvider), isNull);
      expectStillExpanded(tester);
    });
  });

  group('title row', () {
    Finder button() => buildNewHabitButton();

    Future<ProviderContainer> pumpWithHabit(WidgetTester tester) async {
      final container = drawerContainer(habit: drawerHabit());
      await pumpDrawer(tester, container);
      return container;
    }

    testWidgets('2.1: tapping the title expands the drawer', (tester) async {
      final container = await pumpWithHabit(tester);

      await tester.tap(find.text('Ver mis edificios'));
      await tester.pumpAndSettle();

      expect(container.read(habitDrawerProvider), isTrue);
      expect(button(), findsOneWidget);
    });

    testWidgets('2.1: tapping the count or the grab handle expands it', (
      tester,
    ) async {
      final container = await pumpWithHabit(tester);
      await tester.tap(find.text('1 edificio'));
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isTrue);
      expect(button(), findsOneWidget);

      container.read(habitDrawerProvider.notifier).collapse();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DsDrawer.grabberKey));
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isTrue);
      expect(button(), findsOneWidget);
    });

    testWidgets('2.3: tapping the row again collapses it', (tester) async {
      final container = await pumpWithHabit(tester);

      await tester.tap(find.text('Ver mis edificios'));
      await tester.pumpAndSettle();
      expect(find.text('Ver mis edificios'), findsOneWidget);
      await tester.tap(find.text('Ver mis edificios'));
      await tester.pumpAndSettle();

      expect(container.read(habitDrawerProvider), isFalse);
      expect(button(), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the content does not collapse the drawer', (tester) async {
      final container = await pumpWithHabit(tester);
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();

      await tester.tap(
        find.text('Construir nuevo hábito'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(container.read(habitDrawerProvider), isTrue);
      expect(button(), findsOneWidget);
    });

    testWidgets('1.5: a new start shows the drawer collapsed', (tester) async {
      final handle = tester.ensureSemantics();
      final a = drawerContainer(habit: drawerHabit());
      a.read(habitDrawerProvider.notifier).expand();

      await pumpDrawer(tester, drawerContainer(habit: drawerHabit()));

      expect(button(), findsNothing);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Ver mis edificios, 1 edificio'),
        ),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      handle.dispose();
    });
  });

  group('semantics', () {
    const label = 'Ver mis edificios, 1 edificio';

    SemanticsFinder visible(bool Function(SemanticsData data) test) =>
        find.semantics.byPredicate(
          (n) => !n.isMergedIntoParent && test(n.getSemanticsData()),
        );

    Future<ProviderContainer> pumpWithHabit(WidgetTester tester) async {
      final container = drawerContainer(habit: drawerHabit());
      await pumpDrawer(tester, container);
      return container;
    }

    testWidgets('6.1: the row is one expandable button', (tester) async {
      final handle = tester.ensureSemantics();
      final container = await pumpWithHabit(tester);

      for (final expanded in [false, true]) {
        if (expanded) {
          container.read(habitDrawerProvider.notifier).expand();
          await tester.pumpAndSettle();
        }
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(
            label: label,
            isButton: true,
            hasExpandedState: true,
            isExpanded: expanded,
            hasTapAction: true,
          ),
        );
        expect(visible((d) => d.label == label), findsOne);
        expect(visible((d) => d.label == 'Ver mis edificios'), findsNothing);
        expect(visible((d) => d.label == '1 edificio'), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('6.1: the screen reader expands and collapses it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = await pumpWithHabit(tester);

      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isTrue);

      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isFalse);
      handle.dispose();
    });

    testWidgets('6.3: the row is at least 44 by 44, as wide as the drawer', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = await pumpWithHabit(tester);

      for (final expanded in [false, true]) {
        if (expanded) {
          container.read(habitDrawerProvider.notifier).expand();
          await tester.pumpAndSettle();
        }
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        final rect = tester.getRect(find.bySemanticsLabel(label));
        expect(node.rect.height, greaterThanOrEqualTo(DsSize.s44));
        expect(node.rect.width, greaterThanOrEqualTo(DsSize.s44));
        expect(rect.width, tester.getRect(find.byType(DsDrawer)).width);
        expect(
          rect.bottom,
          greaterThanOrEqualTo(
            tester.getRect(find.text('Ver mis edificios')).bottom,
          ),
        );
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      }
      handle.dispose();
    });
  });

  group('drag', () {
    const up = Offset(0, -200);
    const down = Offset(0, 200);
    Finder grabber() => find.byKey(DsDrawer.grabberKey);

    Future<ProviderContainer> pumpWithHabit(WidgetTester tester) async {
      final container = drawerContainer(habit: drawerHabit());
      await pumpDrawer(tester, container);
      return container;
    }

    Future<void> expandByProvider(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
    }

    testWidgets('2.2: dragging the grab handle up expands it', (tester) async {
      final container = await pumpWithHabit(tester);

      await tester.drag(grabber(), up);
      await tester.pumpAndSettle();

      expect(container.read(habitDrawerProvider), isTrue);
      expect(buildNewHabitButton(), findsOneWidget);
      expect(find.text('Ver mis edificios'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.4: dragging down from anywhere collapses it', (
      tester,
    ) async {
      final container = await pumpWithHabit(tester);
      final starts = [
        grabber,
        () => find.text('Ver mis edificios'),
        () => find.text('Construir nuevo hábito'),
      ];
      for (final start in starts) {
        await expandByProvider(tester, container);
        await tester.drag(start(), down, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(container.read(habitDrawerProvider), isFalse);
        expect(find.byType(DsButton), findsNothing);
      }
    });

    testWidgets('2.2 / 2.4: up and down, only with drags', (tester) async {
      final container = await pumpWithHabit(tester);

      await tester.drag(grabber(), up);
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isTrue);

      await tester.drag(grabber(), down);
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isFalse);
    });

    testWidgets('the direction decides, not a toggle', (tester) async {
      final container = await pumpWithHabit(tester);
      var notified = 0;
      container.listen(habitDrawerProvider, (_, _) => notified++);

      await tester.drag(grabber(), down);
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isFalse);

      await expandByProvider(tester, container);
      notified = 0;
      await tester.drag(grabber(), up);
      await tester.pumpAndSettle();
      expect(container.read(habitDrawerProvider), isTrue);
      expect(notified, 0);
    });

    testWidgets('a collapsed drag down does not notify', (tester) async {
      final container = await pumpWithHabit(tester);
      var notified = 0;
      container.listen(habitDrawerProvider, (_, _) => notified++);

      await tester.drag(grabber(), down);
      await tester.pumpAndSettle();

      expect(notified, 0);
    });

    testWidgets('the screen reader hears the dragged state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWithHabit(tester);
      const label = 'Ver mis edificios, 1 edificio';

      await tester.drag(grabber(), up);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );

      await tester.drag(grabber(), down);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      handle.dispose();
    });
  });

  group('motion', () {
    const d = DsDuration.d300;
    Finder title() => find.text('Ver mis edificios');
    Finder grabber() => find.byKey(DsDrawer.grabberKey);
    AnimatedSize animatedSize(WidgetTester tester) => tester.widget(
      find.descendant(
        of: find.byType(HabitDrawer),
        matching: find.byType(AnimatedSize),
      ),
    );
    double titleTop(WidgetTester tester) => tester.getRect(title()).top;

    Future<ProviderContainer> pumpWithHabit(
      WidgetTester tester, {
      bool reduceMotion = false,
    }) async {
      final container = drawerContainer(habit: drawerHabit());
      if (reduceMotion) container.read(reduceMotionProvider.notifier).set(true);
      await pumpDrawer(tester, container);
      return container;
    }

    /// Runs [change], then checks the title is half way from [from] to [to]
    /// with the animation running at d / 2, and at [to] when d ends.
    Future<void> expectSlide(
      WidgetTester tester,
      Future<void> Function() change, {
      required double from,
      required double to,
    }) async {
      await change();
      await tester.pump();
      await tester.pump(d ~/ 2);
      expect(tester.hasRunningAnimations, isTrue);
      final mid = titleTop(tester);
      expect(mid, lessThan(from > to ? from : to));
      expect(mid, greaterThan(from > to ? to : from));
      await tester.pump(d ~/ 2);
      await tester.pump();
      expect(titleTop(tester), to);
      // At exactly d the controller still ticks once more (Flutter ends an
      // animation when elapsed > duration); settling does not move it.
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(titleTop(tester), to);
    }

    /// Runs [change] and checks the title is at [to] after a single frame.
    Future<void> expectJump(
      WidgetTester tester,
      Future<void> Function() change, {
      required double to,
    }) async {
      await change();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(titleTop(tester), to);
    }

    /// The title top expanded, measured once on a separate mount.
    Future<double> expandedTop(WidgetTester tester) async {
      final container = await pumpWithHabit(tester, reduceMotion: true);
      container.read(habitDrawerProvider.notifier).expand();
      await tester.pumpAndSettle();
      final top = titleTop(tester);
      await tester.pumpWidget(const SizedBox());
      return top;
    }

    testWidgets('2.6: the duration is duration.300, easing out to expand', (
      tester,
    ) async {
      await pumpWithHabit(tester);

      expect(HabitDrawer.motionDuration, DsDuration.d300);
      expect(animatedSize(tester).duration, DsDuration.d300);
      expect(animatedSize(tester).alignment, Alignment.topCenter);
      expect(animatedSize(tester).curve, Curves.easeIn);

      await tester.tap(title());
      await tester.pump();
      expect(animatedSize(tester).curve, Curves.easeOut);
      expect(HabitDrawer.expandCurve, Curves.easeOut);
      expect(HabitDrawer.collapseCurve, Curves.easeIn);
    });

    testWidgets('2.6: tapping the row slides it up and down', (tester) async {
      final up = await expandedTop(tester);
      await pumpWithHabit(tester);
      final folded = titleTop(tester);
      expect(up, lessThan(folded));

      await expectSlide(
        tester,
        () => tester.tap(title()),
        from: folded,
        to: up,
      );
      await tester.pumpAndSettle();
      expect(titleTop(tester), up);

      await expectSlide(
        tester,
        () => tester.tap(title()),
        from: up,
        to: folded,
      );
    });

    testWidgets('2.6: a drag and the provider slide it too', (tester) async {
      final up = await expandedTop(tester);
      final container = await pumpWithHabit(tester);
      final folded = titleTop(tester);
      final drawer = container.read(habitDrawerProvider.notifier);

      await expectSlide(
        tester,
        () => tester.drag(grabber(), const Offset(0, -200)),
        from: folded,
        to: up,
      );
      await expectSlide(
        tester,
        () => tester.drag(grabber(), const Offset(0, 200)),
        from: up,
        to: folded,
      );
      await expectSlide(
        tester,
        () async => drawer.expand(),
        from: folded,
        to: up,
      );
      await expectSlide(
        tester,
        () async => drawer.collapse(),
        from: up,
        to: folded,
      );
    });

    testWidgets(
      '2.7: with reduce motion it changes in one frame, no AnimatedSize',
      (tester) async {
        final up = await expandedTop(tester);
        final container = await pumpWithHabit(tester, reduceMotion: true);
        final folded = titleTop(tester);
        final drawer = container.read(habitDrawerProvider.notifier);
        expect(find.byType(AnimatedSize), findsNothing);

        await expectJump(tester, () => tester.tap(title()), to: up);
        await expectJump(tester, () => tester.tap(title()), to: folded);
        await expectJump(
          tester,
          () => tester.drag(grabber(), const Offset(0, -200)),
          to: up,
        );
        await expectJump(
          tester,
          () => tester.drag(grabber(), const Offset(0, 200)),
          to: folded,
        );
        await expectJump(tester, () async => drawer.expand(), to: up);
        await expectJump(tester, () async => drawer.collapse(), to: folded);
      },
    );

    testWidgets('2.7: turning reduce motion on and off while mounted', (
      tester,
    ) async {
      final up = await expandedTop(tester);
      final container = await pumpWithHabit(tester);
      final folded = titleTop(tester);
      final motion = container.read(reduceMotionProvider.notifier);

      motion.set(true);
      await tester.pump();
      expect(find.byType(AnimatedSize), findsNothing);
      await expectJump(tester, () => tester.tap(title()), to: up);

      motion.set(false);
      await tester.pump();
      expect(animatedSize(tester).duration, d);
      await expectSlide(
        tester,
        () => tester.tap(title()),
        from: up,
        to: folded,
      );
    });

    group('folding is unfolding in reverse', () {
      Finder animatedSizeBox() => find.descendant(
        of: find.byType(HabitDrawer),
        matching: find.byType(AnimatedSize),
      );
      double drawerHeight(WidgetTester tester) =>
          tester.getRect(find.byType(DsDrawer)).height;

      /// Mounts the drawer collapsed, measures it, then expands it and lets
      /// it settle. Returns the container and the measures of both states.
      Future<
        ({
          ProviderContainer container,
          double up,
          double folded,
          double foldedHeight,
          double unfoldedHeight,
        })
      >
      pumpUnfolded(WidgetTester tester) async {
        final up = await expandedTop(tester);
        final container = await pumpWithHabit(tester);
        final folded = titleTop(tester);
        final foldedHeight = drawerHeight(tester);
        container.read(habitDrawerProvider.notifier).expand();
        await tester.pumpAndSettle();
        return (
          container: container,
          up: up,
          folded: folded,
          foldedHeight: foldedHeight,
          unfoldedHeight: drawerHeight(tester),
        );
      }

      /// Runs [change] on the settled expanded drawer and stops half way
      /// through the fold.
      Future<void> foldHalfWay(
        WidgetTester tester,
        Future<void> Function() change,
      ) async {
        await change();
        await tester.pump();
        await tester.pump(d ~/ 2);
      }

      /// Half way through the fold: the content is still drawn, the surface
      /// keeps its expanded height and is covered from below.
      void expectHalfFolded(
        WidgetTester tester,
        ProviderContainer container, {
        required double up,
        required double folded,
        required double foldedHeight,
        required double unfoldedHeight,
      }) {
        expect(container.read(habitDrawerProvider), isFalse);
        expect(tester.hasRunningAnimations, isTrue);
        expect(find.byType(HabitCard), findsOneWidget);
        expect(buildNewHabitButton(), findsOneWidget);
        expect(drawerHeight(tester), unfoldedHeight);
        final top = titleTop(tester);
        expect(top, greaterThan(up));
        expect(top, lessThan(folded));

        final box = tester.getRect(animatedSizeBox());
        final surface = tester.getRect(find.byType(DsDrawer));
        expect(surface.top, box.top);
        expect(surface.height, greaterThanOrEqualTo(box.height));
        expect(box.bottom, 844);
        expect(box.height, greaterThan(foldedHeight));
        expect(box.height, lessThan(unfoldedHeight));
        expect(animatedSize(tester).clipBehavior, isNot(Clip.none));
      }

      /// Folds the settled expanded drawer with [change] and checks the
      /// whole fold: half way, the last frame and after settling.
      Future<void> expectFold(
        WidgetTester tester,
        Future<void> Function() change, {
        required ProviderContainer container,
        required double up,
        required double folded,
        required double foldedHeight,
        required double unfoldedHeight,
      }) async {
        await foldHalfWay(tester, change);
        expectHalfFolded(
          tester,
          container,
          up: up,
          folded: folded,
          foldedHeight: foldedHeight,
          unfoldedHeight: unfoldedHeight,
        );

        await tester.pump(d ~/ 2);
        await tester.pump();
        final lastTop = titleTop(tester);
        await tester.pumpAndSettle();
        // Dropping the content at the end does not move the drawer.
        expect(titleTop(tester), lastTop);
        expect(titleTop(tester), folded);
        expect(find.byType(HabitCard), findsNothing);
        expect(find.byType(DsButton), findsNothing);
        expect(drawerHeight(tester), foldedHeight);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      }

      testWidgets('2.6: tapping the row folds with the content in view', (
        tester,
      ) async {
        final s = await pumpUnfolded(tester);

        await expectFold(
          tester,
          () => tester.tap(title()),
          container: s.container,
          up: s.up,
          folded: s.folded,
          foldedHeight: s.foldedHeight,
          unfoldedHeight: s.unfoldedHeight,
        );
      });

      testWidgets('2.6: a drag and the provider fold the same way', (
        tester,
      ) async {
        final s = await pumpUnfolded(tester);
        final drawer = s.container.read(habitDrawerProvider.notifier);

        await expectFold(
          tester,
          () => tester.dragFrom(
            tester.getCenter(grabber()),
            const Offset(0, 200),
          ),
          container: s.container,
          up: s.up,
          folded: s.folded,
          foldedHeight: s.foldedHeight,
          unfoldedHeight: s.unfoldedHeight,
        );

        drawer.expand();
        await tester.pumpAndSettle();
        await expectFold(
          tester,
          () async => drawer.collapse(),
          container: s.container,
          up: s.up,
          folded: s.folded,
          foldedHeight: s.foldedHeight,
          unfoldedHeight: s.unfoldedHeight,
        );
      });

      testWidgets('2.6: expanding half way through the fold goes back up', (
        tester,
      ) async {
        final s = await pumpUnfolded(tester);
        final drawer = s.container.read(habitDrawerProvider.notifier);

        await foldHalfWay(tester, () => tester.tap(title()));
        drawer.expand();
        await tester.pump();
        expect(find.byType(HabitCard), findsOneWidget);
        expect(buildNewHabitButton(), findsOneWidget);

        await tester.pumpAndSettle();
        expect(titleTop(tester), s.up);
        expect(s.container.read(habitDrawerProvider), isTrue);
        expect(drawerHeight(tester), s.unfoldedHeight);

        await expectFold(
          tester,
          () async => drawer.collapse(),
          container: s.container,
          up: s.up,
          folded: s.folded,
          foldedHeight: s.foldedHeight,
          unfoldedHeight: s.unfoldedHeight,
        );
      });

      testWidgets('2.7: with reduce motion the content goes in one frame', (
        tester,
      ) async {
        final container = await pumpWithHabit(tester, reduceMotion: true);
        final folded = titleTop(tester);
        container.read(habitDrawerProvider.notifier).expand();
        await tester.pumpAndSettle();

        await tester.tap(title());
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        expect(titleTop(tester), folded);
        expect(find.byType(HabitCard), findsNothing);
        expect(find.byType(DsButton), findsNothing);
      });

      testWidgets('2.7: turning reduce motion on half way through the fold', (
        tester,
      ) async {
        final s = await pumpUnfolded(tester);

        await foldHalfWay(tester, () => tester.tap(title()));
        s.container.read(reduceMotionProvider.notifier).set(true);
        await tester.pump();
        expect(find.byType(HabitCard), findsNothing);
        expect(find.byType(DsButton), findsNothing);
        expect(titleTop(tester), s.folded);
        expect(tester.takeException(), isNull);
      });
    });
  });
}
