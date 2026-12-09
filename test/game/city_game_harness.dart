import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Mounts the game on a 400 x 800 logical screen (center (200, 400)),
/// with optional provider [overrides].
Future<CityGame> pumpCityGame(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final game = CityGame();
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: RiverpodAwareGameWidget(
        key: GlobalKey<RiverpodAwareGameWidgetState<CityGame>>(),
        game: game,
      ),
    ),
  );
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

/// The provider container shared by the game and the widget tree.
ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(RiverpodAwareGameWidget<CityGame>)),
);
