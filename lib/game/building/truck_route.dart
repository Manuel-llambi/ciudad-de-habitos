import 'dart:ui' show Offset;

import '../../domain/plot.dart';
import '../map_config.dart';

/// Truck speed along its route, in tiles per second.
const truckSpeed = 3.0;

/// Map edge the truck comes in from. The order is the tie order (2.6).
enum MapEdge { northEast, northWest, southEast, southWest }

/// Which drawing of the truck to use; [TruckRoute.mirrored] flips it
/// horizontally.
enum TruckView { front, back }

/// Straight path of the truck from a map edge to its parking spot next to a
/// plot. Points are `(u, v)` relative to the plot corner: on the map,
/// `x = plot.x + u` and `y = plot.y + v`.
class TruckRoute {
  const TruckRoute({
    required this.edge,
    required this.spawnUV,
    required this.parkedUV,
    required this.view,
    required this.mirrored,
  });

  final MapEdge edge;

  /// Footprint center when the truck appears and disappears.
  final Offset spawnUV;

  /// Footprint center when the truck is parked.
  final Offset parkedUV;

  final TruckView view;
  final bool mirrored;

  /// Tiles from [spawnUV] to [parkedUV].
  double get length => (spawnUV - parkedUV).distance;

  /// Seconds to drive [length] at [truckSpeed]: V in the timeline.
  double get travelTime => length / truckSpeed;

  @override
  bool operator ==(Object other) =>
      other is TruckRoute &&
      other.edge == edge &&
      other.spawnUV == spawnUV &&
      other.parkedUV == parkedUV &&
      other.view == view &&
      other.mirrored == mirrored;

  @override
  int get hashCode => Object.hash(edge, spawnUV, parkedUV, view, mirrored);

  @override
  String toString() => 'TruckRoute($edge, spawn: $spawnUV, '
      'parked: $parkedUV, $view, mirrored: $mirrored)';
}

/// Lane beside the plot's far side (`u` or `v` = 2.3), preferred.
const _frontLane = 2.3;

/// Lane beside the plot's near side (`u` or `v` = -0.3), when the front one
/// leaves the map.
const _backLane = -0.3;

/// Half of the truck footprint's width (0.5 tile) and length (1 tile).
const _halfWidth = 0.25;
const _halfLength = 0.5;

/// Route of the truck for [plot]: it enters from the nearest map edge,
/// drives straight along a lane next to the plot and parks beside it.
TruckRoute truckRouteFor(Plot plot) {
  const size = MapConfig.size;
  const lastOrigin = size - MapConfig.plotSize;

  int distance(MapEdge edge) => switch (edge) {
        MapEdge.northEast => plot.y,
        MapEdge.northWest => plot.x,
        MapEdge.southEast => lastOrigin - plot.x,
        MapEdge.southWest => lastOrigin - plot.y,
      };

  // MapEdge.values is in tie order: keep the first of the nearest.
  var edge = MapEdge.values.first;
  for (final candidate in MapEdge.values) {
    if (distance(candidate) < distance(edge)) edge = candidate;
  }

  // The lane is a constant `u` for north-east / south-west and a constant
  // `v` for north-west / south-east.
  final laneOrigin = switch (edge) {
    MapEdge.northEast || MapEdge.southWest => plot.x,
    MapEdge.northWest || MapEdge.southEast => plot.y,
  };
  final frontOnMap = laneOrigin + _frontLane;
  final lane = frontOnMap - _halfWidth >= 0 && frontOnMap + _halfWidth <= size
      ? _frontLane
      : _backLane;

  return switch (edge) {
    MapEdge.northEast => TruckRoute(
        edge: edge,
        spawnUV: Offset(lane, _halfLength - plot.y),
        parkedUV: Offset(lane, 0.55),
        view: TruckView.front,
        mirrored: false,
      ),
    MapEdge.northWest => TruckRoute(
        edge: edge,
        spawnUV: Offset(_halfLength - plot.x, lane),
        parkedUV: Offset(0.55, lane),
        view: TruckView.front,
        mirrored: true,
      ),
    MapEdge.southEast => TruckRoute(
        edge: edge,
        spawnUV: Offset(size - _halfLength - plot.x, lane),
        parkedUV: Offset(1.45, lane),
        view: TruckView.back,
        mirrored: true,
      ),
    MapEdge.southWest => TruckRoute(
        edge: edge,
        spawnUV: Offset(lane, size - _halfLength - plot.y),
        parkedUV: Offset(lane, 1.45),
        view: TruckView.back,
        mirrored: false,
      ),
  };
}
