import 'package:ciudad_de_habitos/data/habit_json_codec.dart';
import 'package:ciudad_de_habitos/data/shared_prefs_habit_repository.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/main.dart' as app;
import 'package:ciudad_de_habitos/ui/habit_form_sheet.dart';
import 'package:flame/game.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/city_game_harness.dart';

const _welcome = 'Elegí una parcela para construir tu hábito';
const _plot = Plot(12, 3);

/// Matches a [Vector2] within a small tolerance on each axis.
Matcher isVectorCloseTo(double x, double y) => isA<Vector2>()
    .having((v) => v.x, 'x', closeTo(x, 1e-6))
    .having((v) => v.y, 'y', closeTo(y, 1e-6));

/// Runs the real [app.main] with [saved] as the device storage, on a
/// 400 x 800 logical screen, and waits for the game to load.
Future<CityGame> pumpMain(
  WidgetTester tester,
  Map<String, Object> saved,
) async {
  SharedPreferences.setMockInitialValues(saved);
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await app.main();
  await tester.pump();
  final game = tester
      .widget<RiverpodAwareGameWidget<CityGame>>(
        find.byType(RiverpodAwareGameWidget<CityGame>),
      )
      .game!;
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

Iterable<DecorComponent> _decorOf(CityGame game) =>
    game.world.children.whereType<DecorComponent>();

void main() {
  // No font downloads: Nunito fails to load quietly and a fallback is used.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('8.1 / 8.2: a saved habit opens clear and centered', (
    tester,
  ) async {
    final saved = HabitJsonCodec.encode(
      Habit.create(
        name: 'Leer',
        reminder: ReminderTime(21, 0),
        plot: _plot,
        seed: 1,
      ),
    );
    final game = await pumpMain(tester, {
      SharedPrefsHabitRepository.key: saved,
    });

    expect(find.text(_welcome), findsNothing);
    expect(find.text('Parcela lista'), findsNothing);
    expect(find.byType(HabitFormSheet), findsNothing);
    final habit = containerOf(tester).read(habitStoreProvider);
    expect(habit, isNotNull);
    expect(habit!.name, 'Leer');
    expect(habit.plot, _plot);
    expect(_decorOf(game).where((c) => touchesPlot(c.decor, _plot)), isEmpty);
    expect(game.camera.viewfinder.position, isVectorCloseTo(288, 272));
    expect(tester.takeException(), isNull);
  });

  testWidgets('6.4: a created habit is written to the device storage', (
    tester,
  ) async {
    await pumpMain(tester, {});

    await containerOf(tester)
        .read(habitStoreProvider.notifier)
        .create(
          name: 'Leer',
          purpose: '',
          reminder: ReminderTime(21, 0),
          plot: _plot,
        );
    await tester.pump();

    final prefs = await SharedPreferences.getInstance();
    final stored = HabitJsonCodec.decode(
      prefs.getString(SharedPrefsHabitRepository.key)!,
    );
    expect(stored?.name, 'Leer');
    expect(stored?.plot, _plot);
  });

  testWidgets('8.3: with nothing saved it opens as the first time', (
    tester,
  ) async {
    final game = await pumpMain(tester, {});

    expect(find.text(_welcome), findsOneWidget);
    expect(_decorOf(game), hasLength(45));
    expect(game.camera.viewfinder.position, isVectorCloseTo(0, 256));
    expect(containerOf(tester).read(habitStoreProvider), isNull);
    expect(tester.takeException(), isNull);
  });
}
