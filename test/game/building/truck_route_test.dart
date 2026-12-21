import 'dart:io';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/truck_route.dart';
import 'package:flutter_test/flutter_test.dart';

const _eps = 1e-9;
const _mapSize = 16.0;
const _frontLane = 2.3;
const _backLane = -0.3;

/// Every plot that fits entirely in the 16x16 map.
final _allPlots = [
  for (var x = 0; x <= 14; x++)
    for (var y = 0; y <= 14; y++) Plot(x, y),
];

/// Edges whose lane is a constant `u` (the truck advances along `v`).
bool _alongV(MapEdge edge) =>
    edge == MapEdge.northEast || edge == MapEdge.southWest;

/// Lane coordinate of a point: `u` for north-east / south-west, else `v`.
double _laneOf(MapEdge edge, Offset uv) => _alongV(edge) ? uv.dx : uv.dy;

/// Coordinate along the advance: `v` for north-east / south-west, else `u`.
double _alongOf(MapEdge edge, Offset uv) => _alongV(edge) ? uv.dy : uv.dx;

/// Footprint of the truck centered at [uv]: 1 tile along the advance and
/// 0.5 tile wide.
Rect _footprint(MapEdge edge, Offset uv) => _alongV(edge)
    ? Rect.fromCenter(center: uv, width: 0.5, height: 1)
    : Rect.fromCenter(center: uv, width: 1, height: 0.5);

/// Footprints of the whole path, every 0.05 of progress.
List<Rect> _path(TruckRoute route) => [
      for (var i = 0; i <= 20; i++)
        _footprint(
          route.edge,
          Offset.lerp(route.spawnUV, route.parkedUV, i / 20)!,
        ),
    ];

int _distance(Plot plot, MapEdge edge) => switch (edge) {
      MapEdge.northEast => plot.y,
      MapEdge.northWest => plot.x,
      MapEdge.southEast => 14 - plot.x,
      MapEdge.southWest => 14 - plot.y,
    };

/// Whether the front-lane footprint of [edge] stays inside the map.
bool _frontLaneFits(Plot plot, MapEdge edge) {
  final base = _alongV(edge) ? plot.x : plot.y;
  final lane = base + _frontLane;
  return lane - 0.25 >= 0 && lane + 0.25 <= _mapSize;
}

/// Parked coordinate along the advance, from the design table.
double _parkedAlong(MapEdge edge) => switch (edge) {
      MapEdge.northEast => 0.55,
      MapEdge.northWest => 0.55,
      MapEdge.southEast => 1.45,
      MapEdge.southWest => 1.45,
    };

void _expectOffset(Offset actual, Offset expected) {
  expect(actual.dx, closeTo(expected.dx, _eps), reason: '$actual');
  expect(actual.dy, closeTo(expected.dy, _eps), reason: '$actual');
}

void main() {
  group('edge choice (2.6)', () {
    test('picks the nearest edge, with ties in the fixed order', () {
      const expected = [
        (Plot(7, 7), MapEdge.northEast),
        (Plot(5, 3), MapEdge.northEast),
        (Plot(0, 0), MapEdge.northEast),
        (Plot(14, 0), MapEdge.northEast),
        (Plot(0, 5), MapEdge.northWest),
        (Plot(3, 10), MapEdge.northWest),
        (Plot(0, 14), MapEdge.northWest),
        (Plot(14, 5), MapEdge.southEast),
        (Plot(12, 3), MapEdge.southEast),
        (Plot(14, 14), MapEdge.southEast),
        (Plot(5, 14), MapEdge.southWest),
        (Plot(9, 12), MapEdge.southWest),
      ];
      for (final (plot, edge) in expected) {
        expect(truckRouteFor(plot).edge, edge, reason: '$plot');
      }
    });

    test('for every valid plot, the nearest edge and the first of the tied',
        () {
      for (final plot in _allPlots) {
        final edge = truckRouteFor(plot).edge;
        final best = MapEdge.values
            .map((e) => _distance(plot, e))
            .reduce((a, b) => a < b ? a : b);
        expect(_distance(plot, edge), best, reason: '$plot');
        final firstTied =
            MapEdge.values.firstWhere((e) => _distance(plot, e) == best);
        expect(edge, firstTied, reason: '$plot');
      }
    });
  });

  group('lane, spawn and parking (2.7, 2.8)', () {
    test('hand-written values', () {
      var r = truckRouteFor(const Plot(7, 7));
      _expectOffset(r.spawnUV, const Offset(2.3, -6.5));
      _expectOffset(r.parkedUV, const Offset(2.3, 0.55));
      expect(r.length, closeTo(7.05, _eps));

      r = truckRouteFor(const Plot(5, 3));
      _expectOffset(r.spawnUV, const Offset(2.3, -2.5));
      expect(r.length, closeTo(3.05, _eps));

      r = truckRouteFor(const Plot(12, 3));
      _expectOffset(r.spawnUV, const Offset(3.5, 2.3));
      _expectOffset(r.parkedUV, const Offset(1.45, 2.3));
      expect(r.length, closeTo(2.05, _eps));

      r = truckRouteFor(const Plot(3, 10));
      _expectOffset(r.spawnUV, const Offset(-2.5, 2.3));
      _expectOffset(r.parkedUV, const Offset(0.55, 2.3));

      r = truckRouteFor(const Plot(9, 12));
      _expectOffset(r.spawnUV, const Offset(2.3, 3.5));
      _expectOffset(r.parkedUV, const Offset(2.3, 1.45));

      r = truckRouteFor(const Plot(14, 0));
      _expectOffset(r.spawnUV, const Offset(-0.3, 0.5));
      _expectOffset(r.parkedUV, const Offset(-0.3, 0.55));
      expect(r.length, closeTo(0.05, _eps));

      r = truckRouteFor(const Plot(0, 14));
      _expectOffset(r.parkedUV, const Offset(0.55, -0.3));

      r = truckRouteFor(const Plot(14, 14));
      _expectOffset(r.spawnUV, const Offset(1.5, -0.3));
      _expectOffset(r.parkedUV, const Offset(1.45, -0.3));
    });

    test('a straight lane that never steps on the plot', () {
      for (final plot in _allPlots) {
        final route = truckRouteFor(plot);
        final edge = route.edge;
        final lane = _laneOf(edge, route.parkedUV);
        expect(_laneOf(edge, route.spawnUV), lane, reason: '$plot');
        expect(lane == _frontLane || lane == _backLane, isTrue,
            reason: '$plot lane $lane');
        expect(_alongOf(edge, route.parkedUV),
            closeTo(_parkedAlong(edge), _eps),
            reason: '$plot');
        for (final f in _path(route)) {
          final overlaps = f.left < 2 - _eps &&
              f.right > _eps &&
              f.top < 2 - _eps &&
              f.bottom > _eps;
          expect(overlaps, isFalse, reason: '$plot footprint $f');
        }
        final parked = _footprint(edge, route.parkedUV);
        final gap = lane == _frontLane
            ? (_alongV(edge) ? parked.left : parked.top) - 2
            : 0 - (_alongV(edge) ? parked.right : parked.bottom);
        expect(gap, closeTo(0.05, _eps), reason: '$plot');
      }
    });

    test('back lane only when the front lane leaves the map', () {
      for (final plot in _allPlots) {
        final route = truckRouteFor(plot);
        final lane = _laneOf(route.edge, route.parkedUV);
        final fits = _frontLaneFits(plot, route.edge);
        expect(lane, fits ? _frontLane : _backLane, reason: '$plot');
        if (plot.x <= 13 && plot.y <= 13) {
          expect(lane, _frontLane, reason: '$plot');
        }
      }
      for (final plot in const [Plot(14, 0), Plot(0, 14), Plot(14, 14)]) {
        final route = truckRouteFor(plot);
        expect(_laneOf(route.edge, route.parkedUV), _backLane,
            reason: '$plot');
      }
    });

    test('exactly seven parking places are reachable', () {
      final places = {
        for (final plot in _allPlots)
          () {
            final route = truckRouteFor(plot);
            return (route.edge, _laneOf(route.edge, route.parkedUV));
          }(),
      };
      expect(places, {
        (MapEdge.northEast, _frontLane),
        (MapEdge.northEast, _backLane),
        (MapEdge.northWest, _frontLane),
        (MapEdge.northWest, _backLane),
        (MapEdge.southEast, _frontLane),
        (MapEdge.southEast, _backLane),
        (MapEdge.southWest, _frontLane),
      });
    });

    test('inside the map along the whole path, spawning against the edge',
        () {
      for (final plot in _allPlots) {
        final route = truckRouteFor(plot);
        for (final f in _path(route)) {
          for (final corner in [f.topLeft, f.topRight, f.bottomLeft,
              f.bottomRight]) {
            final x = plot.x + corner.dx;
            final y = plot.y + corner.dy;
            expect(x, inInclusiveRange(-_eps, _mapSize + _eps),
                reason: '$plot $f');
            expect(y, inInclusiveRange(-_eps, _mapSize + _eps),
                reason: '$plot $f');
          }
        }
        final spawn = _footprint(route.edge, route.spawnUV);
        final touching = switch (route.edge) {
          MapEdge.northEast => plot.y + spawn.top,
          MapEdge.northWest => plot.x + spawn.left,
          MapEdge.southEast => plot.x + spawn.right - _mapSize,
          MapEdge.southWest => plot.y + spawn.bottom - _mapSize,
        };
        expect(touching, closeTo(0, _eps), reason: '$plot');
      }
    });
  });

  test('view and mirror by edge (2.9, support)', () {
    const plots = [
      Plot(7, 7), Plot(5, 3), Plot(0, 0), Plot(14, 0), Plot(0, 5), //
      Plot(3, 10), Plot(0, 14), Plot(14, 5), Plot(12, 3), Plot(14, 14),
      Plot(5, 14), Plot(9, 12),
    ];
    for (final plot in plots) {
      final route = truckRouteFor(plot);
      final (view, mirrored) = switch (route.edge) {
        MapEdge.northEast => (TruckView.front, false),
        MapEdge.northWest => (TruckView.front, true),
        MapEdge.southEast => (TruckView.back, true),
        MapEdge.southWest => (TruckView.back, false),
      };
      expect(route.view, view, reason: '$plot');
      expect(route.mirrored, mirrored, reason: '$plot');
    }
  });

  test('length and travel time (2.1, support: V)', () {
    expect(truckSpeed, 3);
    for (final plot in _allPlots) {
      final route = truckRouteFor(plot);
      expect(route.length,
          closeTo((route.spawnUV - route.parkedUV).distance, 1e-12),
          reason: '$plot');
      expect(route.travelTime, closeTo(route.length / 3, 1e-12),
          reason: '$plot');
    }
    expect(truckRouteFor(const Plot(7, 7)).travelTime, closeTo(2.35, _eps));
    for (final plot in const [Plot(0, 5), Plot(14, 5), Plot(5, 14), Plot(0, 0)]) {
      expect(truckRouteFor(plot).length, closeTo(0.05, _eps), reason: '$plot');
    }
  });

  test('value equality and pure Dart', () {
    expect(truckRouteFor(const Plot(4, 9)), truckRouteFor(const Plot(4, 9)));
    expect(truckRouteFor(const Plot(4, 9)).hashCode,
        truckRouteFor(const Plot(4, 9)).hashCode);
    expect(truckRouteFor(const Plot(4, 9)),
        isNot(truckRouteFor(const Plot(9, 4))));
    final source =
        File('lib/game/building/truck_route.dart').readAsStringSync();
    expect(source.contains('package:flame'), isFalse);
    expect(source.contains('package:flutter'), isFalse);
  });
}
