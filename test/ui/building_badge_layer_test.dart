import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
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
    expect(tester.widget<BuildingBadge>(find.byType(BuildingBadge)).name, 'Leer');
  });

  testWidgets('2.4: the checkbox is inert and the saved habit does not change', (
    tester,
  ) async {
    final h = savedHabit();
    final container = ProviderContainer.test(
      overrides: [initialHabitProvider.overrideWithValue(h)],
    );
    await pumpLayer(tester, container);

    final badge = find.byType(BuildingBadge);
    expect(tester.widget<BuildingBadge>(badge).onToggle, isNull);

    await tester.tap(find.byKey(BuildingBadge.tapZoneKey), warnIfMissed: false);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(container.read(habitStoreProvider), same(h));
    expect(tester.widget<BuildingBadge>(badge).checked, isFalse);
  });
}
