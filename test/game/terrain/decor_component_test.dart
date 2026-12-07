import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DecorPictures pictures;

  setUp(() => pictures = DecorPictures());
  tearDown(() => pictures.dispose());

  DecorComponent component(double x, double y) =>
      DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures);

  test('stands on its world point', () {
    expect(component(3.5, 2.25).position, Vector2(40, 92));
  });

  test('draws later the closer it is to the front', () {
    expect(component(3.5, 2.25).priority, 5750);
    expect(
      component(3.5, 2.25).priority,
      lessThan(component(3.5, 2.5).priority),
    );
  });

  test('renders its kind picture without throwing', () {
    final recorder = PictureRecorder();
    component(3.5, 2.25).render(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
