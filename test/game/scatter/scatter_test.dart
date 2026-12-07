import 'dart:math';

import 'package:ciudad_de_habitos/game/map_config.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:ciudad_de_habitos/game/scatter/seeded_random.dart';
import 'package:flutter_test/flutter_test.dart';

import '../iso/point_matchers.dart';

/// Checks margin (3.1) and minimum spacing (3.2) of a decor list.
void expectWellSpread(List<Decor> decor, String label) {
  for (final d in decor) {
    final r = d.kind.radius;
    expect(d.tile.x, inInclusiveRange(r, 16 - r), reason: '$label x of $d');
    expect(d.tile.y, inInclusiveRange(r, 16 - r), reason: '$label y of $d');
  }
  for (var i = 0; i < decor.length; i++) {
    for (var j = i + 1; j < decor.length; j++) {
      final a = decor[i];
      final b = decor[j];
      expect(
        a.tile.distanceTo(b.tile),
        greaterThanOrEqualTo(a.kind.radius + b.kind.radius - 1e-9),
        reason: '$label: $a and $b overlap',
      );
    }
  }
}

/// Checks the depth order (3.4): x + y ascending, ties by y.
void expectDepthOrder(List<Decor> decor, String label) {
  for (var i = 0; i + 1 < decor.length; i++) {
    final a = decor[i].tile;
    final b = decor[i + 1].tile;
    final ok = a.x + a.y < b.x + b.y || (a.x + a.y == b.x + b.y && a.y <= b.y);
    expect(ok, isTrue, reason: '$label: ${decor[i]} before ${decor[i + 1]}');
  }
}

void main() {
  group('scatterTufts', () {
    test('places 60 grass tufts inside the map, always the same', () {
      final tufts = scatterTufts(MapConfig.terrainSeed);

      expect(tufts, hasLength(60));
      for (final t in tufts) {
        expect(t.x, inInclusiveRange(0, 16), reason: '$t');
        expect(t.y, inInclusiveRange(0, 16), reason: '$t');
      }
      expect(scatterTufts(MapConfig.terrainSeed), tufts);
    });

    test('uses its own sequence (seed + 1), not the decor one', () {
      final rng = SeededRandom(2027);
      final x = 0.1 + rng.nextDouble() * 15.8;
      final y = 0.1 + rng.nextDouble() * 15.8;

      expect(scatterTufts(2026).first, isPointCloseTo(x, y));
    });
  });

  group('cloudCenters', () {
    test('every cloud floats outside the map diamond', () {
      for (final center in cloudCenters) {
        final tile = worldToTile(center);
        final outside =
            tile.x < 0 || tile.x > 16 || tile.y < 0 || tile.y > 16;
        expect(outside, isTrue, reason: 'cloud at $center is over the map');
      }
    });
  });

  group('depth order', () {
    test('scatterDecor returns the list sorted by depth', () {
      for (var seed = 0; seed < 20; seed++) {
        expectDepthOrder(scatterDecor(seed), 'seed $seed');
      }
      expectDepthOrder(scatterDecor(MapConfig.terrainSeed), 'terrain seed');
    });

    test('sortByDepth breaks ties by y', () {
      const front = Decor(DecorKind.rock, Point(3, 5));
      const back = Decor(DecorKind.pine, Point(5, 3));

      expect(sortByDepth([front, back]), [back, front]);
    });

    test('depthPriority grows with x + y', () {
      expect(depthPriority(const Point(1, 2)), 3000);
      expect(depthPriority(const Point(1.2345, 0)), 1234);
      expect(
        depthPriority(const Point(2.0, 3.0)),
        lessThan(depthPriority(const Point(2.0, 3.002))),
      );

      final priorities = scatterDecor(
        MapConfig.terrainSeed,
      ).map((d) => depthPriority(d.tile)).toList();
      for (var i = 0; i + 1 < priorities.length; i++) {
        expect(priorities[i], lessThanOrEqualTo(priorities[i + 1]));
      }
    });
  });

  group('scatterDecor', () {
    test('the same seed gives the same list', () {
      expect(scatterDecor(2026), equals(scatterDecor(2026)));
    });

    test('different seeds give different lists', () {
      expect(scatterDecor(2026), isNot(equals(scatterDecor(2027))));
    });

    test('the terrain seed places exactly 45 elements', () {
      expect(scatterDecor(MapConfig.terrainSeed), hasLength(45));
    });

    test('the terrain seed shows all seven kinds', () {
      final kinds = scatterDecor(MapConfig.terrainSeed).map((d) => d.kind);
      expect(kinds.toSet(), DecorKind.values.toSet());
    });

    test('keeps a margin to the edge and never overlaps', () {
      for (var seed = 0; seed < 20; seed++) {
        expectWellSpread(scatterDecor(seed), 'seed $seed');
      }
      expectWellSpread(scatterDecor(MapConfig.terrainSeed), 'terrain seed');
    });

    test('stops after the maximum attempts on an impossible request', () {
      final decor = scatterDecor(2026, count: 10000);

      expect(decor.length, lessThan(10000));
      expect(decor, isNotEmpty);
      expectWellSpread(decor, 'impossible request');
    });

    test('never accepts more elements than attempts', () {
      expect(
        scatterDecor(2026, count: 45, maxAttempts: 10).length,
        lessThanOrEqualTo(10),
      );
    });
  });
}
