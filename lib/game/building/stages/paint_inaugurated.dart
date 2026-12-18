import 'dart:math' as math;
import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'paint_roof_and_glass.dart';
import 'stage_shapes.dart';

const _floors = 5;
const _wallTop = slabThickness + _floors * floorHeight;
const _ridgeZ = _wallTop + roofHeight;

/// The ground floor window replaced by the door: floor 0, middle slot.
const _doorWindow = (0, 1);

/// Door on the left face, as [t] along the face and px above the ground.
const _doorT0 = 0.44;
const _doorT1 = 0.62;
const _doorHeight = 12.0;
const _doorFrame = 0.03;

/// Draws building state 7 ("Inaugurado"), origin at the center of the plot
/// diamond: the finished five floor building with door, awning, full roof,
/// chimney and flag, on a grass lot with flower beds, hedges and street
/// lamps. No fence, scaffold, crane or workers; the confetti is a separate
/// component.
void paintInaugurated(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.lotGrass, SceneColors.lotGrassStripe);
  paintFoundationSlab(canvas);
  paintWalls(canvas, _floors);
  paintGlassWindows(canvas, _floors, omitLeft: const {_doorWindow});
  _paintDoor(canvas);
  _paintAwning(canvas);
  paintGable(canvas);
  _paintFullRoof(canvas);
  _paintChimney(canvas);
  _paintFlag(canvas);
  _paintFlowerBeds(canvas);
  _paintHedges(canvas);
  _paintLamps(canvas);
}

/// A band of the left wall face between [t0]..[t1] and [z0]..[z1].
Path _wallBand(double t0, double t1, double z0, double z1) => polygon([
  leftWallPoint(t0, z0),
  leftWallPoint(t1, z0),
  leftWallPoint(t1, z1),
  leftWallPoint(t0, z1),
]);

void _paintDoor(Canvas canvas) {
  const z0 = slabThickness;
  canvas
    ..drawPath(
      _wallBand(_doorT0 - _doorFrame, _doorT1 + _doorFrame, z0, z0 + 13),
      fill(SceneColors.cream),
    )
    ..drawPath(
      _wallBand(_doorT0, _doorT1, z0, z0 + _doorHeight),
      fill(SceneColors.door),
    )
    ..drawPath(
      _wallBand(_doorT0 + 0.03, _doorT1 - 0.03, z0 + 7, z0 + 10.5),
      fill(SceneColors.glassLight),
    )
    ..drawPath(
      _wallBand(_doorT1 - 0.055, _doorT1 - 0.03, z0 + 4, z0 + 5.5),
      fill(SceneColors.yellow),
    );
}

/// Awning over the door: a sloped canopy out of the wall with 4 stripes
/// and a shaded edge.
void _paintAwning(Canvas canvas) {
  const z = slabThickness + 15;
  const t0 = _doorT0 - 0.04, t1 = _doorT1 + 0.04;
  // Out of the wall towards the viewer (+v) and down.
  final out = tile(0, 0.12) - tile(0, 0) + const Offset(0, 4);
  const edge = Offset(0, 1.2);
  final step = (t1 - t0) / 4;
  for (var i = 0; i < 4; i++) {
    final a = leftWallPoint(t0 + i * step, z);
    final b = leftWallPoint(t0 + (i + 1) * step, z);
    canvas.drawPath(
      polygon([a, b, b + out, a + out]),
      fill(i.isEven ? SceneColors.orange : SceneColors.cream),
    );
  }
  for (var i = 0; i < 4; i++) {
    final a = leftWallPoint(t0 + i * step, z) + out;
    final b = leftWallPoint(t0 + (i + 1) * step, z) + out;
    canvas.drawPath(
      polygon([a, b, b + edge, a + edge]),
      fill(
        i.isEven
            ? SceneColors.awningOrangeShadow
            : SceneColors.awningCreamShadow,
      ),
    );
  }
}

/// The part of the front slope between [f0]..[f1], across [u0]..[u1].
Path _slope(double u0, double u1, double f0, double f1) => polygon([
  roofPoint(u0, f0),
  roofPoint(u1, f0),
  roofPoint(u1, f1),
  roofPoint(u0, f1),
]);

const _tileRows = [0.15, 0.3, 0.45, 0.6, 0.75];
const _tileRowThickness = 0.03;

/// The front slope fully tiled, with rows, the ridge along its top and the
/// edges: eave edge in [SceneColors.roofEdge], gable edge in
/// [SceneColors.roofShadow].
void _paintFullRoof(Canvas canvas) {
  const lo = footprintMin, hi = footprintMax;
  canvas.drawPath(_slope(lo, hi, 0, 1), fill(SceneColors.orange));
  final row = fill(SceneColors.roofTileRow);
  for (final f in _tileRows) {
    canvas.drawPath(_slope(lo, hi, f, f + _tileRowThickness), row);
  }
  final back = roofPoint(lo, 1), front = roofPoint(hi, 1);
  const ridge = Offset(0, 1.5);
  canvas
    ..drawPath(
      polygon([back, front, front + ridge, back + ridge]),
      fill(SceneColors.roofRidge),
    )
    ..drawPath(_slope(lo, hi, 0, 0.05), fill(SceneColors.roofEdge))
    ..drawPath(_slope(hi - 0.03, hi, 0, 1), fill(SceneColors.roofShadow));
}

/// Chimney centered on the ridge towards the back, its cap 8 px above it.
const _chimneyU = 0.52;
const _chimneySide = 0.14;

void _paintChimney(Canvas canvas) {
  const h = _chimneySide / 2;
  const u0 = _chimneyU - h, u1 = _chimneyU + h;
  const v0 = ridgeV - h, v1 = ridgeV + h;
  // Its base meets the front slope at v1, so nothing shows under it.
  const base =
      _wallTop + roofHeight * (footprintMax - v1) / (footprintMax - ridgeV);
  const top = _ridgeZ + 8;
  isoBox(
    canvas,
    u0,
    u1,
    v0,
    v1,
    base,
    top,
    light: SceneColors.chimneyLight,
    top: SceneColors.chimneyCap,
    shadow: SceneColors.chimneyShadow,
  );
  // Cream rim: a smaller cap 1.2 px above.
  const inset = 0.025;
  final lift = Offset(0, -(top + 1.2));
  canvas.drawPath(
    polygon([
      tile(u0 + inset, v0 + inset) + lift,
      tile(u1 - inset, v0 + inset) + lift,
      tile(u1 - inset, v1 - inset) + lift,
      tile(u0 + inset, v1 - inset) + lift,
    ]),
    fill(SceneColors.cream),
  );
}

/// Flag on the middle of the ridge: the pole top is 21 px above it.
const _flagHeight = 21.0;
const _poleWidth = 1.2;

void _paintFlag(Canvas canvas) {
  final foot = tile(0.85, ridgeV) + const Offset(0, -_ridgeZ);
  final top = foot.dy - _flagHeight;
  canvas.drawRect(
    Rect.fromLTRB(
      foot.dx - _poleWidth / 2,
      top,
      foot.dx + _poleWidth / 2,
      foot.dy,
    ),
    fill(SceneColors.flagPole),
  );
  final left = foot.dx + _poleWidth / 2;
  canvas.drawPath(
    polygon([
      Offset(left, top + 0.5),
      Offset(left + 11, top + 0.5),
      Offset(left + 9, top + 4),
      Offset(left + 11, top + 7.5),
      Offset(left, top + 7.5),
    ]),
    fill(SceneColors.orange),
  );
  canvas.drawPath(
    _star(Offset(left + 4.5, top + 4), 2.2),
    fill(SceneColors.cream),
  );
}

/// A five point star of outer [radius] centered on [center].
Path _star(Offset center, double radius) => polygon([
  for (var i = 0; i < 10; i++)
    center +
        Offset.fromDirection(
          -math.pi / 2 + i * math.pi / 5,
          i.isEven ? radius : radius * 0.45,
        ),
]);

/// Flower beds on the front-left strip, one on each side of the door.
const _beds = [(0.45, 0.7), (1.08, 1.33)];
const _bedV0 = 1.62, _bedV1 = 1.82;
const _bedHeight = 2.5;
const _flowerColors = [
  SceneColors.orange,
  SceneColors.yellow,
  SceneColors.coral,
  SceneColors.cream,
];

void _paintFlowerBeds(Canvas canvas) {
  for (final (u0, u1) in _beds) {
    isoBox(
      canvas,
      u0,
      u1,
      _bedV0,
      _bedV1,
      0,
      _bedHeight,
      light: SceneColors.soilDark,
      top: SceneColors.soilDark,
      shadow: SceneColors.soilDark,
    );
    const v = (_bedV0 + _bedV1) / 2;
    for (var i = 0; i < _flowerColors.length; i++) {
      final u = u0 + (u1 - u0) * (i + 0.5) / _flowerColors.length;
      canvas.drawOval(
        Rect.fromCircle(
          center: tile(u, v) - const Offset(0, _bedHeight + 0.8),
          radius: 1.1,
        ),
        fill(_flowerColors[i]),
      );
    }
  }
}

/// Hedges on the front-right strip: bushes of three overlapping circles.
const _hedgeU = 1.72;
const _hedgeV = [0.5, 0.85, 1.2];

void _paintHedges(Canvas canvas) {
  for (final v in _hedgeV) {
    final ground = tile(_hedgeU, v);
    canvas
      ..drawOval(
        Rect.fromCircle(center: ground - const Offset(0, 4.2), radius: 4.2),
        fill(SceneColors.treeShadow),
      )
      ..drawOval(
        Rect.fromCircle(center: ground - const Offset(0.8, 5), radius: 3.6),
        fill(SceneColors.tree),
      )
      ..drawOval(
        Rect.fromCircle(center: ground - const Offset(1.8, 6.5), radius: 2),
        fill(SceneColors.treeLight),
      );
  }
}

/// Street lamps at the left and right corners of the front margin.
const _lamps = [(0.3, 1.82), (1.82, 0.3)];
const _lampHeight = 24.0;

void _paintLamps(Canvas canvas) {
  for (final (u, v) in _lamps) {
    final ground = tile(u, v);
    final globe = ground - const Offset(0, _lampHeight);
    canvas
      ..drawRect(
        Rect.fromLTRB(ground.dx - 0.6, globe.dy, ground.dx + 0.6, ground.dy),
        fill(SceneColors.lampPost),
      )
      ..drawOval(
        Rect.fromCircle(center: globe, radius: 5),
        fill(SceneColors.lampHalo),
      )
      ..drawOval(
        Rect.fromCircle(center: globe, radius: 2),
        fill(SceneColors.yellow),
      );
  }
}
