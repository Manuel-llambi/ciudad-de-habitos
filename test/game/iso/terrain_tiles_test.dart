import 'dart:math';

import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/iso/terrain_tiles.dart';
import 'package:flutter_test/flutter_test.dart';

import 'point_matchers.dart';

void main() {
  group('terrainTiles', () {
    test('returns the 256 tiles of the 16x16 map, without repeats', () {
      final tiles = terrainTiles();

      expect(tiles, hasLength(256));
      final keys = tiles.map((t) => (t.x, t.y)).toSet();
      expect(keys, hasLength(256));
      for (final t in tiles) {
        expect(t.x, inInclusiveRange(0, 15));
        expect(t.y, inInclusiveRange(0, 15));
      }
    });

    test('alternates two shades like a checkerboard', () {
      expect(const TerrainTile(0, 0).isDark, isFalse);
      expect(const TerrainTile(1, 0).isDark, isTrue);
      expect(const TerrainTile(0, 1).isDark, isTrue);
      expect(const TerrainTile(1, 1).isDark, isFalse);

      final tiles = terrainTiles();
      expect(tiles.where((t) => t.isDark), hasLength(128));
      expect(tiles.where((t) => !t.isDark), hasLength(128));
    });
  });

  group('TerrainTile.corners', () {
    test('lists the diamond corners in drawing order', () {
      final corners = const TerrainTile(3, 5).corners;

      expect(corners, hasLength(4));
      Matcher at(double x, double y) {
        final p = tileToWorld(Point(x, y));
        return isPointCloseTo(p.x, p.y);
      }

      expect(corners[0], at(3, 5));
      expect(corners[1], at(4, 5));
      expect(corners[2], at(4, 6));
      expect(corners[3], at(3, 6));
    });

    test('the last tile closes the map at its bottom corner', () {
      expect(const TerrainTile(15, 15).corners[2], isPointCloseTo(0, 512));
    });
  });
}
