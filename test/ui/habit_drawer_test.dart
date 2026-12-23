import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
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

/// The habit of these tests: "Leer 20 minutos" at 08:00, no days done.
Habit drawerHabit() => Habit.restore(
  name: 'Leer 20 minutos',
  purpose: '',
  reminder: ReminderTime(8, 0),
  plot: const Plot(12, 3),
  seed: 1,
  completedDates: const {},
);

/// A container on 2020-12-15 at 10, with [habit] saved when given.
ProviderContainer drawerContainer({Habit? habit, FakeHabitRepository? repo}) =>
    ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(
          repo ?? FakeHabitRepository(),
        ),
        clockProvider.overrideWithValue(() => DateTime(2020, 12, 15, 10)),
        if (habit != null) initialHabitProvider.overrideWithValue(habit),
      ],
    );

Finder inDrawer(Finder finder) =>
    find.descendant(of: find.byType(DsDrawer), matching: finder);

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

      expect(inDrawer(find.byType(DsButton)), findsOneWidget);
      expect(find.text(label), findsOneWidget);
      expect(
        find.descendant(of: find.byType(DsButton), matching: find.text(label)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DsButton),
          matching: find.byIcon(LucideIcons.plus),
        ),
        findsOneWidget,
      );
      final button = tester.widget<DsButton>(find.byType(DsButton));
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
      expect(find.byType(DsButton), findsOneWidget);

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

      final button = tester.getRect(find.byType(DsButton));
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
      expect(find.byType(DsButton), findsOneWidget);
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

  group('title row', () {
    Finder button() => find.byType(DsButton);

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
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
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
      expect(find.byType(DsButton), findsOneWidget);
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
  });
}
