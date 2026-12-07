import 'dart:ui';

import 'package:ciudad_de_habitos/game/terrain_placeholder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TerrainPlaceholder terrain;

  setUp(() async {
    terrain = TerrainPlaceholder();
    await terrain.onLoad();
  });

  test('paints tiles with the checkerboard shades', () {
    // Center of tile (0, 0): light.
    expect(terrain.lightPath.contains(const Offset(0, 16)), isTrue);
    expect(terrain.darkPath.contains(const Offset(0, 16)), isFalse);
    // Center of tile (1, 0): dark.
    expect(terrain.darkPath.contains(const Offset(32, 32)), isTrue);
    expect(terrain.lightPath.contains(const Offset(32, 32)), isFalse);
  });

  test('covers the whole map and nothing outside it', () {
    bool painted(Offset p) =>
        terrain.lightPath.contains(p) || terrain.darkPath.contains(p);

    expect(painted(const Offset(0, 496)), isTrue); // center of tile (15, 15)
    expect(painted(const Offset(0, -10)), isFalse); // above the diamond
  });

  test('renders on a canvas without throwing', () {
    final recorder = PictureRecorder();
    terrain.render(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
