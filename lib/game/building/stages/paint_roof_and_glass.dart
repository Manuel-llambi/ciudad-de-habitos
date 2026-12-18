import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

const _floors = 5;

/// Height of the gable roof above the wall, in px ("Base y altura").
const roofHeight = 25.0;

/// The ridge runs along u at the middle of the footprint in v.
const ridgeV = (footprintMin + footprintMax) / 2;

const _rafters = 8;
const _rafterWidth = 0.05;
const _tileRows = [0.1, 0.2, 0.3, 0.4];
const _tileRowThickness = 0.03;

/// Height of the wall top above the ground, in px.
const _wallTop = slabThickness + _floors * floorHeight;

/// A point on the front roof slope: [u] along the ridge, [f] from the eave
/// (0) to the ridge (1).
Offset roofPoint(double u, double f) =>
    tile(u, footprintMax - (footprintMax - ridgeV) * f) +
    Offset(0, -(_wallTop + roofHeight * f));

/// The part of the front slope between [f0] and [f1], across [u0]..[u1].
Path _slope(double u0, double u1, double f0, double f1) => polygon([
  roofPoint(u0, f0),
  roofPoint(u1, f0),
  roofPoint(u1, f1),
  roofPoint(u0, f1),
]);

/// Draws building state 6 ("Techo y vidrios"), origin at the center of the
/// plot diamond: five floors with glazed windows, a gable roof half built
/// (rafters up to the ridge, tiles up to half its height), scaffold and
/// fence. No floor slab or columns on top: the roof rests on the walls.
void paintRoofAndGlass(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  paintWalls(canvas, _floors);
  paintGlassWindows(canvas, _floors);
  paintGable(canvas);
  _paintRafters(canvas);
  _paintHalfTiles(canvas);
  paintScaffold(canvas, _floors);
  paintFenceFront(canvas);
}

/// The triangular end of the roof on the right face (u = footprintMax).
void paintGable(Canvas canvas) {
  const up = Offset(0, -_wallTop);
  canvas.drawPath(
    polygon([
      tile(footprintMax, footprintMax) + up,
      tile(footprintMax, footprintMin) + up,
      roofPoint(footprintMax, 1),
    ]),
    fill(SceneColors.wallShadow),
  );
}

/// Wooden rafters from the eave to the ridge over a dark background.
void _paintRafters(Canvas canvas) {
  canvas.drawPath(
    _slope(footprintMin, footprintMax, 0, 1),
    fill(SceneColors.soilDark),
  );
  final wood = fill(SceneColors.soil);
  const step = (footprintMax - footprintMin - _rafterWidth) / (_rafters - 1);
  for (var i = 0; i < _rafters; i++) {
    final u = footprintMin + i * step;
    canvas.drawPath(_slope(u, u + _rafterWidth, 0, 1), wood);
  }
}

/// Tiles from the eave up to half the roof height, with rows of tiles.
void _paintHalfTiles(Canvas canvas) {
  canvas.drawPath(
    _slope(footprintMin, footprintMax, 0, 0.5),
    fill(SceneColors.orange),
  );
  final row = fill(SceneColors.roofTileRow);
  for (final f in _tileRows) {
    canvas.drawPath(
      _slope(footprintMin, footprintMax, f, f + _tileRowThickness),
      row,
    );
  }
}
