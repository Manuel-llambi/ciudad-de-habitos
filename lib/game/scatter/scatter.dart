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

/// Sorts decor back to front: x + y ascending, ties by y.
List<Decor> sortByDepth(List<Decor> decor) => [...decor]
  ..sort((a, b) {
    final byDepth = (a.tile.x + a.tile.y).compareTo(b.tile.x + b.tile.y);
    return byDepth != 0 ? byDepth : a.tile.y.compareTo(b.tile.y);
  });

/// Draw priority of an element at [tile]: farther back draws first.
int depthPriority(Point<double> tile) => ((tile.x + tile.y) * 1000).floor();
