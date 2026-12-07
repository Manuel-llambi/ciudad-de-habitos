import 'dart:ui';

import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:ciudad_de_habitos/game/terrain/ground_layer.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GroundLayer ground;

  setUp(() async {
    ground = GroundLayer();
    await ground.onLoad();
  });

  /// Colors of the layers that contain [point].
  List<Color> colorsAt(Offset point) => [
    for (final layer in ground.layers)
      if (layer.path.contains(point)) layer.color,
  ];

  test('paints the checkerboard with the grass tokens', () {
    expect(colorsAt(const Offset(0, 16)), [SceneColors.grassLight]);
    expect(colorsAt(const Offset(32, 32)), [SceneColors.grassDark]);
  });

  test('draws a 9 px edge under the two lower sides of the map', () {
    expect(colorsAt(const Offset(-256, 388)), [SceneColors.mapEdgeLight]);
    expect(colorsAt(const Offset(256, 388)), [SceneColors.mapEdgeShadow]);
    expect(colorsAt(const Offset(-256, 395)), isEmpty);
    expect(colorsAt(const Offset(256, 395)), isEmpty);
  });

  test('leaves the outside of the map unpainted', () {
    expect(colorsAt(const Offset(0, -10)), isEmpty);
  });

  test('draws clouds, edge, grass and tufts in that order', () {
    final colors = ground.layers.map((l) => l.color).toList();

    expect(colors, hasLength(6));
    expect(colors.first.withValues(alpha: 1), SceneColors.cloud);
    expect(colors.sublist(1, 3), [
      SceneColors.mapEdgeLight,
      SceneColors.mapEdgeShadow,
    ]);
    expect(colors.sublist(3, 5).toSet(), {
      SceneColors.grassLight,
      SceneColors.grassDark,
    });
    expect(colors.last, SceneColors.grassTuft);
  });

  test('floats a cloud over every cloud center', () {
    final clouds = ground.layers.first;

    expect(clouds.color.a, closeTo(0.95, 0.01));
    for (final c in cloudCenters) {
      expect(clouds.path.contains(Offset(c.x, c.y)), isTrue, reason: '$c');
    }
  });

  test('keeps the grass tufts inside the map', () {
    final bounds = ground.layers.last.path.getBounds();

    expect(bounds.left, greaterThanOrEqualTo(-512));
    expect(bounds.right, lessThanOrEqualTo(512));
    expect(bounds.top, greaterThanOrEqualTo(0));
    expect(bounds.bottom, lessThanOrEqualTo(512));
  });

  test('sits below every other element', () {
    expect(GroundLayer().priority, -1);
  });

  test('uses the design system values', () {
    expect(SceneColors.mapEdgeLight, const Color(0xFFE3C9A3));
    expect(SceneColors.mapEdgeShadow, const Color(0xFFCDAE86));
    expect(SceneColors.grassLight, const Color(0xFFB7DA9A));
    expect(SceneColors.grassDark, const Color(0xFFAED493));
  });

  test('renders on a canvas without throwing', () {
    final recorder = PictureRecorder();
    ground.render(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
