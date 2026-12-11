import 'dart:math';

import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/camera/camera_view_provider.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:ciudad_de_habitos/ui/building_badge_layer.dart';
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

Habit savedHabit() => Habit.create(
  name: 'Leer 20 minutos',
  reminder: ReminderTime(21, 0),
  plot: const Plot(12, 3),
  seed: 1,
);

void main() {
  testWidgets('2.1: no habit shows no badge', (tester) async {
    final container = ProviderContainer.test();
    await pumpLayer(tester, container);

    expect(find.byType(BuildingBadge), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2.2: a saved habit shows one badge with its name, unchecked', (
    tester,
  ) async {
    final h = savedHabit();
    final container = ProviderContainer.test(
      overrides: [initialHabitProvider.overrideWithValue(h)],
    );
    await pumpLayer(tester, container);

    expect(find.byType(BuildingBadge), findsOneWidget);
    final badge = tester.widget<BuildingBadge>(find.byType(BuildingBadge));
    expect(badge.name, 'Leer 20 minutos');
    expect(badge.checked, isFalse);
    expect(find.text('Leer 20 minutos'), findsOneWidget);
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

  testWidgets(
    '2.4: the checkbox is inert and the saved habit does not change',
    (tester) async {
      final h = savedHabit();
      final container = ProviderContainer.test(
        overrides: [initialHabitProvider.overrideWithValue(h)],
      );
      await pumpLayer(tester, container);

      final badge = find.byType(BuildingBadge);
      expect(tester.widget<BuildingBadge>(badge).onToggle, isNull);

      await tester.tap(
        find.byKey(BuildingBadge.tapZoneKey),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(habitStoreProvider), same(h));
      expect(tester.widget<BuildingBadge>(badge).checked, isFalse);
    },
  );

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
