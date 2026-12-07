import 'dart:math';

import '../map_config.dart';
import 'decor.dart';
import 'seeded_random.dart';

/// Places up to [count] decor elements on the map from [seed].
///
/// Each element keeps a margin equal to its radius from the map edge and
/// never gets closer to another than the sum of both radii. Gives up after
/// [maxAttempts] tries, returning whatever fitted.
List<Decor> scatterDecor(
  int seed, {
  int count = MapConfig.decorCount,
  int maxAttempts = MapConfig.decorMaxAttempts,
}) {
  final rng = SeededRandom(seed);
  final placed = <Decor>[];
  const size = MapConfig.size * 1.0;

  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    if (placed.length == count) break;
    final kind = pickKind(rng.nextDouble());
    final r = kind.radius;
    final tile = Point(
      r + rng.nextDouble() * (size - 2 * r),
      r + rng.nextDouble() * (size - 2 * r),
    );
    final fits = placed.every(
      (other) => tile.distanceTo(other.tile) >= r + other.kind.radius,
    );
    if (fits) placed.add(Decor(kind, tile));
  }
  return sortByDepth(placed);
}

/// Grass tuft positions (tile coordinates) inside the map. They may overlap.
///
/// Uses its own sequence (seed + 1) so tufts never mirror the decor.
List<Point<double>> scatterTufts(int seed, {int count = MapConfig.tuftCount}) {
  final rng = SeededRandom(seed + 1);
  const span = MapConfig.size - 0.2;
  return [
    for (var i = 0; i < count; i++)
      Point(0.1 + rng.nextDouble() * span, 0.1 + rng.nextDouble() * span),
  ];
}

/// World-space centers of the background clouds, all outside the map.
const List<Point<double>> cloudCenters = [
  Point(-420, 40),
  Point(380, 20),
  Point(-520, 520),
  Point(520, 480),
];

/// Sorts decor back to front: x + y ascending, ties by y.
List<Decor> sortByDepth(List<Decor> decor) => [...decor]
  ..sort((a, b) {
    final byDepth = (a.tile.x + a.tile.y).compareTo(b.tile.x + b.tile.y);
    return byDepth != 0 ? byDepth : a.tile.y.compareTo(b.tile.y);
  });

/// Draw priority of an element at [tile]: farther back draws first.
int depthPriority(Point<double> tile) => ((tile.x + tile.y) * 1000).floor();
