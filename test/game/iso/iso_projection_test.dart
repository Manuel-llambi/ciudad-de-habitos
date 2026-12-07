import 'dart:math';

import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:flutter_test/flutter_test.dart';

/// Matches a [Point<double>] within [tolerance] on each axis.
Matcher isPointCloseTo(double x, double y, [double tolerance = 1e-9]) =>
    isA<Point<double>>()
        .having((p) => p.x, 'x', closeTo(x, tolerance))
        .having((p) => p.y, 'y', closeTo(y, tolerance));

void main() {
  group('tileToWorld', () {
    test('projects the map corners and center to known world points', () {
      expect(tileToWorld(const Point(0, 0)), isPointCloseTo(0, 0));
      expect(tileToWorld(const Point(16, 0)), isPointCloseTo(512, 256));
      expect(tileToWorld(const Point(0, 16)), isPointCloseTo(-512, 256));
      expect(tileToWorld(const Point(16, 16)), isPointCloseTo(0, 512));
      expect(tileToWorld(const Point(8, 8)), isPointCloseTo(0, 256));
    });
  });

  group('worldToTile', () {
    test('converts known world points back to tiles', () {
      expect(worldToTile(const Point(512, 256)), isPointCloseTo(16, 0));
      expect(worldToTile(const Point(-512, 256)), isPointCloseTo(0, 16));
    });

    test('round-trips any tile point through the world', () {
      const tiles = [
        Point(0.0, 0.0),
        Point(8.0, 8.0),
        Point(16.0, 0.0),
        Point(3.25, 11.5),
        Point(-2.0, 5.0),
        Point(17.75, -0.5),
      ];
      for (final tile in tiles) {
        expect(
          worldToTile(tileToWorld(tile)),
          isPointCloseTo(tile.x, tile.y),
          reason: 'round trip of $tile',
        );
      }
    });
  });
}
