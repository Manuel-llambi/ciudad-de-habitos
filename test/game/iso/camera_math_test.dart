import 'dart:math';

import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:flutter_test/flutter_test.dart';

import 'point_matchers.dart';

void main() {
  group('clampToMap', () {
    test('leaves a point inside the map unchanged', () {
      expect(clampToMap(const Point(0, 256)), isPointCloseTo(0, 256));
      expect(clampToMap(const Point(100, 200)), isPointCloseTo(100, 200));
    });

    test('leaves the four diamond corners unchanged (inclusive edge)', () {
      expect(clampToMap(const Point(0, 0)), isPointCloseTo(0, 0));
      expect(clampToMap(const Point(512, 256)), isPointCloseTo(512, 256));
      expect(clampToMap(const Point(-512, 256)), isPointCloseTo(-512, 256));
      expect(clampToMap(const Point(0, 512)), isPointCloseTo(0, 512));
    });

    test('brings points outside the map back to its edge', () {
      expect(clampToMap(const Point(1000, 256)), isPointCloseTo(512, 256));
      expect(clampToMap(const Point(0, -100)), isPointCloseTo(0, 0));
    });

    test('limits every side of the map', () {
      expect(clampToMap(const Point(-1000, 256)), isPointCloseTo(-512, 256));
      expect(clampToMap(const Point(0, 900)), isPointCloseTo(0, 512));
    });
  });
}
