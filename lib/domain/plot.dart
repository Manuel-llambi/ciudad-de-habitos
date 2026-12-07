/// Origin tile of the 2x2 plot where a habit's building stands.
///
/// Only data: whether the plot fits in the map is decided by the plot
/// selection feature.
class Plot {
  const Plot(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is Plot && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Plot($x, $y)';
}
