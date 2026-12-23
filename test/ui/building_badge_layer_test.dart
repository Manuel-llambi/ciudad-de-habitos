import 'dart:async';
import 'dart:math';

import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/camera/camera_view_provider.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:ciudad_de_habitos/ui/building_badge_layer.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

/// Mounts [BuildingBadgeLayer] bound to [container], with the app theme and
/// without the game.
Future<void> pumpLayer(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        home: const BuildingBadgeLayer(),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('2.1: no habit shows no badge', (tester) async {
    final container = ProviderContainer.test();
    await pumpLayer(tester, container);

    expect(find.byType(BuildingBadge), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2.2: creating the habit shows its badge', (tester) async {
    final container = ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        habitSeedProvider.overrideWithValue(() => 42),
      ],
    );
    await pumpLayer(tester, container);
    expect(find.byType(BuildingBadge), findsNothing);

    await container
        .read(habitStoreProvider.notifier)
        .create(
          name: 'Leer',
          purpose: '',
          reminder: ReminderTime(21, 0),
          plot: const Plot(4, 7),
        );
    await tester.pump();

    expect(find.byType(BuildingBadge), findsOneWidget);
    expect(
      tester.widget<BuildingBadge>(find.byType(BuildingBadge)).name,
      'Leer',
    );
  });

  // Shared by the `checkbox` and `save error` groups.
  // Today is 2020-12-15 until the test moves `now`.
  late DateTime now;
  late FakeHabitRepository repo;
  late ProviderContainer container;

  final badgeFinder = find.byType(BuildingBadge);
  // The whole DS chip is the tap target.
  final tapZone = find.byKey(DsCheckboxChip.pillKey);

  BuildingBadge badge(WidgetTester tester) =>
      tester.widget<BuildingBadge>(badgeFinder);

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

  Future<void> pumpWith(WidgetTester tester, Habit habit) async {
    now = DateTime(2020, 12, 15, 10);
    repo = FakeHabitRepository();
    container = ProviderContainer.test(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repo),
        initialHabitProvider.overrideWithValue(habit),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await pumpLayer(tester, container);
  }

  Future<void> passToNextDay(WidgetTester tester) async {
    now = DateTime(2020, 12, 16);
    await tester.pump(const Duration(hours: 14));
  }

  group('checkbox', () {
    testWidgets('1.1: tapping shows it checked before the save finishes', (
      tester,
    ) async {
      await pumpWith(tester, habitWith({}));

      expect(badgeFinder, findsOneWidget);
      expect(badge(tester).name, 'Leer 20 minutos');
      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);

      final pending = Completer<void>();
      repo.pending = pending;
      await tester.tap(tapZone);
      await tester.pump();

      expect(badge(tester).checked, isTrue);
      expect(
        container
            .read(habitStoreProvider)!
            .isCompletedOn(const CalendarDate(2020, 12, 15)),
        isTrue,
      );
      expect(repo.saved, isNull);

      pending.complete();
      await tester.pump();

      expect(repo.saved, same(container.read(habitStoreProvider)));
    });

    testWidgets('1.2: tapping a checked box unchecks it', (tester) async {
      await pumpWith(tester, habitWith(december(14, 15)));

      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNotNull);

      await tester.tap(tapZone);
      await tester.pump();

      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);
      expect(container.read(habitStoreProvider)!.completedDates, {
        const CalendarDate(2020, 12, 14),
      });
    });

    testWidgets('1.4: a habit completed today mounts checked and enabled', (
      tester,
    ) async {
      await pumpWith(tester, habitWith(december(15, 15)));

      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNotNull);
    });

    testWidgets('2.1 / 2.2: the seventh day today can be undone', (
      tester,
    ) async {
      await pumpWith(tester, habitWith(december(9, 14)));

      await tester.tap(tapZone);
      await tester.pump();

      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNotNull);
      expect(container.read(habitStoreProvider)!.completedCount, 7);

      await tester.tap(tapZone);
      await tester.pump();

      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);
      expect(container.read(habitStoreProvider)!.completedCount, 6);
    });

    testWidgets('2.3: a habit completed another day is checked and disabled', (
      tester,
    ) async {
      await pumpWith(tester, habitWith(december(8, 14)));

      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNull);
    });

    testWidgets('2.4: tapping a disabled box changes nothing', (tester) async {
      final h = habitWith(december(8, 14));
      await pumpWith(tester, h);

      await tester.tap(tapZone, warnIfMissed: false);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(repo.saveCount, 0);
      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNull);
    });

    testWidgets('2.4: a tap that crosses midnight is ignored', (tester) async {
      final h = habitWith(december(9, 15));
      await pumpWith(tester, h);
      final onToggle = badge(tester).onToggle!;

      await passToNextDay(tester);
      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNull);

      onToggle();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(repo.saveCount, 0);
    });

    testWidgets(
      '3.1 / 3.6: at midnight the box empties and checks the new day',
      (tester) async {
        await pumpWith(tester, habitWith(december(15, 15)));
        expect(badge(tester).checked, isTrue);

        await passToNextDay(tester);

        expect(badge(tester).checked, isFalse);
        expect(badge(tester).onToggle, isNotNull);

        await tester.tap(tapZone);
        await tester.pump();

        expect(badge(tester).checked, isTrue);
        expect(
          container.read(habitStoreProvider)!.completedDates,
          december(15, 16),
        );
      },
    );
  });

  group('save error', () {
    void expectSaveErrorToast() {
      final toast = container.read(toastProvider);
      expect(toast, isNotNull);
      expect(toast!.title, 'No pudimos guardar los cambios.');
      expect(toast.description, 'Probá de nuevo en un rato.');
    }

    testWidgets('4.2: a failed save rolls back and shows the error toast', (
      tester,
    ) async {
      await pumpWith(tester, habitWith(december(14, 14)));
      final before = container.read(habitStoreProvider);
      repo.failNext = true;
      expect(container.read(toastProvider), isNull);

      await tester.tap(tapZone);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);
      expect(container.read(habitStoreProvider), same(before));
      expectSaveErrorToast();
    });

    testWidgets('4.4: a late failure keeps the newer tap and shows the toast', (
      tester,
    ) async {
      await pumpWith(tester, habitWith(december(14, 14)));
      final before = container.read(habitStoreProvider);
      final first = repo.pending = Completer<void>();
      await tester.tap(tapZone);
      await tester.pump();
      expect(badge(tester).checked, isTrue);

      // A new Completer: save copies `pending` on entry, so sharing one would
      // make the second save fail too.
      final second = repo.pending = Completer<void>();
      await tester.tap(tapZone);
      await tester.pump();
      final afterSecond = container.read(habitStoreProvider);

      first.completeError(const HabitStorageException('late'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(afterSecond));
      expect(container.read(habitStoreProvider), isNot(same(before)));
      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);
      expectSaveErrorToast();

      second.complete();
      await tester.pump();

      expect(repo.saved, same(afterSecond));
      expect(repo.saveCount, 2);
    });

    testWidgets('2.4: a tap that crosses midnight shows no toast', (
      tester,
    ) async {
      final h = habitWith(december(9, 15));
      await pumpWith(tester, h);
      final onToggle = badge(tester).onToggle!;

      await passToNextDay(tester);
      onToggle();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(toastProvider), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(repo.saveCount, 0);
    });
  });

  group('detail source', () {
    // The published detail contradicts, on purpose, what the stored habit
    // would give, so the test shows which one the badge reads.
    Habit otherHabit(Set<CalendarDate> dates) => Habit.restore(
      name: 'Otro hábito',
      purpose: '',
      reminder: ReminderTime(21, 0),
      plot: const Plot(6, 7),
      seed: 1,
      completedDates: dates,
    );

    Future<void> pumpWithDetail(
      WidgetTester tester, {
      required Habit stored,
      required Habit detailOf,
    }) async {
      now = DateTime(2020, 12, 15, 10);
      repo = FakeHabitRepository();
      container = ProviderContainer.test(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          initialHabitProvider.overrideWithValue(stored),
          clockProvider.overrideWithValue(() => now),
          habitDetailProvider.overrideWithValue(
            HabitDetail.of(detailOf, const CalendarDate(2020, 12, 15)),
          ),
        ],
      );
      await pumpLayer(tester, container);
    }

    testWidgets('5.4: a finished detail shows checked and disabled', (
      tester,
    ) async {
      await pumpWithDetail(
        tester,
        stored: habitWith({}),
        detailOf: otherHabit(december(1, 7)),
      );

      expect(badge(tester).checked, isTrue);
      expect(badge(tester).onToggle, isNull);
      expect(badge(tester).name, 'Leer 20 minutos');
    });

    testWidgets('5.4: an empty detail shows unchecked and enabled', (
      tester,
    ) async {
      await pumpWithDetail(
        tester,
        stored: habitWith(december(1, 7)),
        detailOf: otherHabit({}),
      );

      expect(badge(tester).checked, isFalse);
      expect(badge(tester).onToggle, isNotNull);
      expect(badge(tester).name, 'Leer 20 minutos');
    });
  });

  group('position below the plot', () {
    // Habit on Plot(6, 7): south corner tile (8, 9), (-32, 272) in world.
    // Screen 400x800 at devicePixelRatio 1, so the screen center is (200, 400).
    // The badge's top center sits 8 screen px below that corner at any zoom.
    late ProviderContainer container;

    Future<void> pumpOnPlot(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      container = ProviderContainer.test(
        overrides: [
          initialHabitProvider.overrideWithValue(
            Habit.create(
              name: 'Leer 20 minutos',
              reminder: ReminderTime(21, 0),
              plot: const Plot(6, 7),
              seed: 1,
            ),
          ),
        ],
      );
      await pumpLayer(tester, container);
    }

    Future<void> setView(
      WidgetTester tester,
      Point<double> center,
      double zoom,
    ) async {
      container
          .read(cameraViewProvider.notifier)
          .set(CameraView(center: center, zoom: zoom));
      await tester.pump();
    }

    Offset topCenter(WidgetTester tester) {
      final badge = find.byType(BuildingBadge);
      return (tester.getTopLeft(badge) + tester.getTopRight(badge)) / 2;
    }

    void expectTopCenterAt(WidgetTester tester, double x, double y) {
      final p = topCenter(tester);
      expect(p.dx, closeTo(x, 0.5));
      expect(p.dy, closeTo(y, 0.5));
    }

    testWidgets('3.2: at the initial view the badge sits 8 px below the plot', (
      tester,
    ) async {
      await pumpOnPlot(tester);

      // South corner on screen: (-32 - 0, 272 - 256) + (200, 400) = (168, 416).
      expectTopCenterAt(tester, 168, 424);
    });

    testWidgets('3.3: the badge follows the camera view', (tester) async {
      await pumpOnPlot(tester);

      // At zoom 2 the corner moves to (136, 432); the 8 px gap does not scale.
      await setView(tester, const Point(0, 256), 2);
      expectTopCenterAt(tester, 136, 440);

      await setView(tester, const Point(-32, 272), 1);
      expectTopCenterAt(tester, 200, 408);
    });

    testWidgets('3.4: the badge keeps its size at any zoom', (tester) async {
      await pumpOnPlot(tester);

      final badge = find.byType(BuildingBadge);
      final sizes = <Size>[];
      // getSize reads the layout size, which ignores paint transforms such as
      // Transform.scale; the on-screen corners do go through them.
      final screenSizes = <Size>[];
      for (final zoom in [0.5, 1.0, 2.5]) {
        await setView(tester, const Point(0, 256), zoom);
        sizes.add(tester.getSize(badge));
        final corners = tester.getBottomRight(badge) - tester.getTopLeft(badge);
        screenSizes.add(Size(corners.dx, corners.dy));
      }

      expect(sizes[1], sizes[0]);
      expect(sizes[2], sizes[0]);
      expect(screenSizes[0], sizes[0]);
      expect(screenSizes[1], sizes[0]);
      expect(screenSizes[2], sizes[0]);
    });

    testWidgets('3.5: an anchor off screen is not corrected', (tester) async {
      await pumpOnPlot(tester);

      await setView(tester, const Point(1000, 1000), 1);

      expect(tester.takeException(), isNull);
      expect(find.byType(BuildingBadge), findsOneWidget);
      expectTopCenterAt(tester, -832, -320);
    });
  });
}
