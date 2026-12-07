import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/game/terrain_placeholder.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

Future<CityGame> pumpCityGame(WidgetTester tester) async {
  final game = CityGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  await tester.pump();
  await tester.pump();
  return game;
}

void main() {
  testWidgets('starts at the map center with zoom 1', (tester) async {
    final game = await pumpCityGame(tester);

    expect(game.camera.viewfinder.position, Vector2(0, 256));
    expect(game.camera.viewfinder.zoom, 1);
  });

  testWidgets('adds the terrain to the world', (tester) async {
    final game = await pumpCityGame(tester);

    expect(game.world.children.whereType<TerrainPlaceholder>(), hasLength(1));
  });
}
