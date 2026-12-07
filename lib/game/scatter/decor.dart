import 'dart:math';

/// Kinds of terrain decor, with how often they appear and how much room
/// they need (in tiles).
enum DecorKind {
  roundTree(0.22, 0.35),
  bigTree(0.10, 0.50),
  pine(0.22, 0.30),
  cherry(0.05, 0.35),
  bush(0.16, 0.25),
  flowers(0.13, 0.20),
  rock(0.12, 0.25);

  const DecorKind(this.weight, this.radius);

  /// Share of the decor of this kind. Weights add up to 1.
  final double weight;

  /// Radius in tiles: margin to the map edge and minimum spacing.
  final double radius;
}

/// One decor element: its kind and its base point in tile coordinates.
class Decor {
  const Decor(this.kind, this.tile);

  final DecorKind kind;
  final Point<double> tile;

  @override
  bool operator ==(Object other) =>
      other is Decor && other.kind == kind && other.tile == tile;

  @override
  int get hashCode => Object.hash(kind, tile);

  @override
  String toString() => 'Decor($kind, $tile)';
}

/// Kind whose cumulative weight band, in enum order, contains [r].
DecorKind pickKind(double r) {
  assert(r >= 0 && r < 1, 'r must be in [0, 1): $r');
  var cumulative = 0.0;
  for (final kind in DecorKind.values) {
    cumulative += kind.weight;
    if (r < cumulative) return kind;
  }
  return DecorKind.values.last; // rounding: weights add up to ~1
}
