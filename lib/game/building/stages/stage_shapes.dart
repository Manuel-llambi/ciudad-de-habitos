import 'dart:ui';

import '../../terrain/scene_colors.dart';

/// Shape helpers and pieces shared by every building stage painter.

/// A fill paint of [color]. Scene elements are fill only.
Paint fill(Color color) => Paint()..color = color;

/// Path through [points], closed.
Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

/// Plot-local tile coordinates (u, v in 0..2) to pixels, origin at the
/// diamond center.
Offset tile(double u, double v) => Offset((u - v) * 32, (u + v - 2) * 16);

/// Building footprint in `tile` coordinates: 1.3 x 1.3 tiles, 0.2 tile
/// from the back edges and 0.5 from the front ones.
const footprintMin = 0.2;
const footprintMax = 1.5;

/// Slab thickness in px. At most 5.2 so the flag of the finished building
/// still fits in the 136 px framing.
const slabThickness = 4.0;

/// Floor height in px ("Base y altura").
const floorHeight = 16.0;

/// Steel column grid in `tile` coordinates: three rows per axis, set back
/// 0.08 tile from the footprint edges.
const columnAt = [0.28, 0.815, 1.35];

/// Side of a steel column and depth of a beam, in tiles (about 4.5 px).
const steelSide = 0.07;

/// The 2 px platform under the lot: light front-left side, shadow
/// front-right side.
void paintPlotPlatform(Canvas canvas) {
  canvas
    ..drawPath(
      polygon(const [
        Offset(-64, 0),
        Offset(0, 32),
        Offset(0, 34),
        Offset(-64, 2),
      ]),
      fill(SceneColors.plotSideLight),
    )
    ..drawPath(
      polygon(const [
        Offset(0, 32),
        Offset(64, 0),
        Offset(64, 2),
        Offset(0, 34),
      ]),
      fill(SceneColors.plotSideShadow),
    );
}

/// The lot diamond in [base] with alternating 0.25-tile [stripe]s along u.
void paintStripedLot(Canvas canvas, Color base, Color stripe) {
  canvas.drawPath(
    polygon(const [
      Offset(-64, 0),
      Offset(0, -32),
      Offset(64, 0),
      Offset(0, 32),
    ]),
    fill(base),
  );
  final stripePaint = fill(stripe);
  for (var u = 0.25; u < 2; u += 0.5) {
    canvas.drawPath(
      polygon([tile(u, 0), tile(u + 0.25, 0), tile(u + 0.25, 2), tile(u, 2)]),
      stripePaint,
    );
  }
}

/// Inset of the fence from the lot edge, in tiles.
const _fenceInset = 0.12;
const _fencePanels = 5;

/// Gap between two panels, in tiles.
const _fenceGap = 0.04;
const _fencePanelHeight = 5.0;
const _fenceCapHeight = 1.5;

/// The construction fence along the four sides of the lot, just inside the
/// diamond: back sides first, then front sides. For stages with something
/// standing on the lot, draw [paintFenceBack] before it and
/// [paintFenceFront] after it instead.
///
/// Faces looking to the lower left take the light tones (cream panel,
/// orange cap); faces looking to the lower right take the shadow tones.
void paintFence(Canvas canvas) {
  paintFenceBack(canvas);
  paintFenceFront(canvas);
}

const _fenceLo = _fenceInset;
const _fenceHi = 2 - _fenceInset;

/// The two back sides of the fence, behind the building.
void paintFenceBack(Canvas canvas) {
  const lo = _fenceLo, hi = _fenceHi;
  // Back-left side (u = lo): its inner face looks to the lower right.
  _paintFenceSide(canvas, (t) => tile(lo, hi - t * (hi - lo)), light: false);
  // Back-right side (v = lo): its inner face looks to the lower left.
  _paintFenceSide(canvas, (t) => tile(lo + t * (hi - lo), lo), light: true);
}

/// The two front sides of the fence, in front of the building.
void paintFenceFront(Canvas canvas) {
  const lo = _fenceLo, hi = _fenceHi;
  // Front-left side (v = hi).
  _paintFenceSide(canvas, (t) => tile(lo + t * (hi - lo), hi), light: true);
  // Front-right side (u = hi).
  _paintFenceSide(canvas, (t) => tile(hi, hi - t * (hi - lo)), light: false);
}

void _paintFenceSide(
  Canvas canvas,
  Offset Function(double t) along, {
  required bool light,
}) {
  final panel = fill(light ? SceneColors.cream : SceneColors.fenceShadow);
  final cap = fill(light ? SceneColors.orange : SceneColors.fenceCapShadow);
  const up = Offset(0, -_fencePanelHeight);
  const capUp = Offset(0, -_fencePanelHeight - _fenceCapHeight);
  final gap = _fenceGap / (2 - 2 * _fenceInset);
  for (var i = 0; i < _fencePanels; i++) {
    final a = along(i / _fencePanels + (i == 0 ? 0 : gap / 2));
    final b = along(
      (i + 1) / _fencePanels - (i == _fencePanels - 1 ? 0 : gap / 2),
    );
    canvas
      ..drawPath(polygon([a, b, b + up, a + up]), panel)
      ..drawPath(polygon([a + up, b + up, b + capUp, a + capUp]), cap);
  }
}

/// The concrete slab on the footprint, [slabThickness] high: light left
/// face, shadow right face and the top face in the middle tone.
///
/// [lift] moves the whole prism up by that many px: the floor slab on top
/// of the walls is the same slab lifted.
void paintFoundationSlab(Canvas canvas, {double lift = 0}) {
  isoBox(
    canvas,
    footprintMin,
    footprintMax,
    footprintMin,
    footprintMax,
    lift,
    lift + slabThickness,
    light: SceneColors.concreteLight,
    top: SceneColors.concrete,
    shadow: SceneColors.concreteShadow,
  );
}

/// An upright box on the plot, from (u0, v0) to (u1, v1) in `tile`
/// coordinates and from z0 to z1 px above the ground. Draws the three faces
/// seen from the camera: left face (v = v1) in [light], right face
/// (u = u1) in [shadow] and the top in [top].
void isoBox(
  Canvas canvas,
  double u0,
  double u1,
  double v0,
  double v1,
  double z0,
  double z1, {
  required Color light,
  required Color top,
  required Color shadow,
}) {
  final down = Offset(0, -z0), up = Offset(0, -z1);
  final back = tile(u0, v0), right = tile(u1, v0);
  final front = tile(u1, v1), left = tile(u0, v1);
  canvas
    ..drawPath(
      polygon([left + down, front + down, front + up, left + up]),
      fill(light),
    )
    ..drawPath(
      polygon([front + down, right + down, right + up, front + up]),
      fill(shadow),
    )
    ..drawPath(
      polygon([back + up, right + up, front + up, left + up]),
      fill(top),
    );
}

/// Steel column stubs of [height] px standing at [base] px above the
/// ground, on the [columnAt] grid, back to front.
void paintSteelColumns(
  Canvas canvas, {
  required double base,
  required double height,
}) {
  final feet = [
    for (final u in columnAt)
      for (final v in columnAt) (u, v),
  ]..sort((a, b) => (a.$1 + a.$2).compareTo(b.$1 + b.$2));
  for (final (u, v) in feet) {
    isoBox(
      canvas,
      u,
      u + steelSide,
      v,
      v + steelSide,
      base,
      base + height,
      light: SceneColors.steelLight,
      top: SceneColors.steel,
      shadow: SceneColors.steelShadow,
    );
  }
}

// Walls, windows and scaffold of the floors under construction.

/// Height of the plinth: the 8 px of the canvas scaled to the 64 px tile.
const plinthHeight = 8 * 64 / 112;
const _wallLineThickness = 1.0;

/// A point on the front-left wall face: [t] from its left corner (0) to
/// the front corner (1), [z] px above the ground.
Offset _leftFace(double t, double z) =>
    Offset.lerp(
      tile(footprintMin, footprintMax),
      tile(footprintMax, footprintMax),
      t,
    )! +
    Offset(0, -z);

/// A point on the front-right wall face: [t] from the front corner (0) to
/// its right corner (1), [z] px above the ground.
Offset _rightFace(double t, double z) =>
    Offset.lerp(
      tile(footprintMax, footprintMax),
      tile(footprintMax, footprintMin),
      t,
    )! +
    Offset(0, -z);

typedef _Face = Offset Function(double t, double z);

/// A point on the front-left (lit) wall face: [t] from its left corner (0)
/// to the front corner (1), [z] px above the ground.
Offset leftWallPoint(double t, double z) => _leftFace(t, z);

/// The part of [face] between [t0]..[t1] and [z0]..[z1].
Path _band(_Face face, double t0, double t1, double z0, double z1) =>
    polygon([face(t0, z0), face(t1, z0), face(t1, z1), face(t0, z1)]);

/// The two front faces of the building, [floors] x 16 px high on the
/// slab: light left face, shadow right face, the plinth at their base and
/// a floor line between floors. The top is covered by the floor slab.
void paintWalls(Canvas canvas, int floors) {
  const z0 = slabThickness;
  final z1 = z0 + floors * floorHeight;
  canvas
    ..drawPath(_band(_leftFace, 0, 1, z0, z1), fill(SceneColors.wallLight))
    ..drawPath(_band(_rightFace, 0, 1, z0, z1), fill(SceneColors.wallShadow))
    ..drawPath(
      _band(_leftFace, 0, 1, z0, z0 + plinthHeight),
      fill(SceneColors.plinthLight),
    )
    ..drawPath(
      _band(_rightFace, 0, 1, z0, z0 + plinthHeight),
      fill(SceneColors.plinthShadow),
    );
  const half = _wallLineThickness / 2;
  for (var floor = 1; floor < floors; floor++) {
    final z = z0 + floor * floorHeight;
    canvas
      ..drawPath(
        _band(_leftFace, 0, 1, z - half, z + half),
        fill(SceneColors.wallLineLight),
      )
      ..drawPath(
        _band(_rightFace, 0, 1, z - half, z + half),
        fill(SceneColors.wallLineShadow),
      );
  }
}

/// Window slots along each face (start, end of [t]) and their height on
/// the floor, in px above the floor line.
const _windowSlots = [(0.14, 0.34), (0.43, 0.63), (0.72, 0.92)];
const _windowBottom = 4.5;
const _windowTop = 12.5;

/// One window hole: its face (left lit or right shadow) and its extent on
/// that face.
typedef _Hole = ({
  int floor,
  int slot,
  bool left,
  double t0,
  double t1,
  double z0,
  double z1,
});

/// Every window hole of [floors] floors: three per floor on each face, the
/// left one first for each slot. Open and glass windows share this list.
Iterable<_Hole> _windowHoles(int floors) sync* {
  for (var floor = 0; floor < floors; floor++) {
    final base = slabThickness + floor * floorHeight;
    for (var slot = 0; slot < _windowSlots.length; slot++) {
      final (t0, t1) = _windowSlots[slot];
      for (final left in const [true, false]) {
        yield (
          floor: floor,
          slot: slot,
          left: left,
          t0: t0,
          t1: t1,
          z0: base + _windowBottom,
          z1: base + _windowTop,
        );
      }
    }
  }
}

Path _holeBand(_Hole h, {double dt = 0, double dz = 0}) => _band(
  h.left ? _leftFace : _rightFace,
  h.t0 + dt,
  h.t1 - dt,
  h.z0 + dz,
  h.z1 - dz,
);

/// Open window holes (no glass yet) on both front faces.
void paintOpenWindows(Canvas canvas, int floors) {
  final light = fill(SceneColors.windowOpenLight);
  final shadow = fill(SceneColors.windowOpenShadow);
  for (final h in _windowHoles(floors)) {
    canvas.drawPath(_holeBand(h), h.left ? light : shadow);
  }
}

/// Frame margin around the glass: 1 px along the face (1 / 41.6 of the
/// face, which spans 41.6 px across) and 1 px up and down.
const _frameDt = 1 / 41.6;
const _frameDz = 1.0;

/// Glazed windows on the same holes as [paintOpenWindows]: a frame filling
/// the hole, the glass inside and a reflection on the left part of the
/// upper half of the glass.
///
/// [omitLeft] lists (floor, slot) holes of the left face left as plain wall,
/// for the front door; empty, the output is the same as without it.
void paintGlassWindows(
  Canvas canvas,
  int floors, {
  Set<(int, int)> omitLeft = const {},
}) {
  final reflection = fill(SceneColors.glassReflection);
  for (final h in _windowHoles(floors)) {
    if (h.left && omitLeft.contains((h.floor, h.slot))) continue;
    final glassT0 = h.t0 + _frameDt;
    final glassWidth = h.t1 - h.t0 - 2 * _frameDt;
    final glassZ1 = h.z1 - _frameDz;
    final glassZ0 = h.z0 + _frameDz;
    canvas
      ..drawPath(
        _holeBand(h),
        fill(h.left ? SceneColors.cream : SceneColors.glassFrameShadow),
      )
      ..drawPath(
        _holeBand(h, dt: _frameDt, dz: _frameDz),
        fill(h.left ? SceneColors.glassLight : SceneColors.glassShadow),
      )
      ..drawPath(
        _band(
          h.left ? _leftFace : _rightFace,
          glassT0,
          glassT0 + glassWidth * 0.35,
          glassZ0 + (glassZ1 - glassZ0) * 0.45,
          glassZ1,
        ),
        reflection,
      );
  }
}

/// How far the scaffold stands in front of the walls, in tiles.
const _scaffoldGap = 0.12;
const _plankThickness = 1.5;
const _poleWidth = 1.0;
const _braceWidth = 0.8;

/// Pole positions along each face, as [t].
const _poleAt = [0.0, 0.5, 1.0];

/// A point on the scaffold line in front of the left face.
Offset _leftScaffold(double t, double z) =>
    _leftFace(t, z) + tile(_scaffoldGap * t, _scaffoldGap) - tile(0, 0);

/// A point on the scaffold line in front of the right face.
Offset _rightScaffold(double t, double z) =>
    _rightFace(t, z) + tile(_scaffoldGap, _scaffoldGap * (1 - t)) - tile(0, 0);

/// Scaffold in front of both front faces, on the front margin of the
/// footprint: poles and cross braces in [SceneColors.scaffoldPole] and one
/// plank per floor (orange top, [SceneColors.scaffoldPlankShadow] edge).
void paintScaffold(Canvas canvas, int floors) {
  final top = slabThickness + floors * floorHeight + 4;
  final pole = fill(SceneColors.scaffoldPole);
  for (final (face, scaffold) in [
    (_leftFace, _leftScaffold),
    (_rightFace, _rightScaffold),
  ]) {
    for (var i = 0; i + 1 < _poleAt.length; i++) {
      for (var floor = 0; floor < floors; floor++) {
        final z0 = slabThickness + floor * floorHeight;
        _paintBar(
          canvas,
          scaffold(_poleAt[i], z0),
          scaffold(_poleAt[i + 1], z0 + floorHeight),
          _braceWidth,
          pole,
        );
      }
    }
    for (var floor = 1; floor <= floors; floor++) {
      final z = slabThickness + floor * floorHeight;
      // Plank top, from the wall out to the scaffold line, and its edge.
      canvas
        ..drawPath(
          polygon([face(0, z), face(1, z), scaffold(1, z), scaffold(0, z)]),
          fill(SceneColors.orange),
        )
        ..drawPath(
          polygon([
            scaffold(0, z),
            scaffold(1, z),
            scaffold(1, z - _plankThickness),
            scaffold(0, z - _plankThickness),
          ]),
          fill(SceneColors.scaffoldPlankShadow),
        );
    }
    for (final t in _poleAt) {
      final foot = scaffold(t, 0);
      canvas.drawRect(
        Rect.fromLTRB(
          foot.dx - _poleWidth / 2,
          foot.dy - top,
          foot.dx + _poleWidth / 2,
          foot.dy,
        ),
        pole,
      );
    }
  }
}

/// A straight bar of [width] px from [a] to [b].
void _paintBar(Canvas canvas, Offset a, Offset b, double width, Paint paint) {
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance * (width / 2);
  canvas.drawPath(polygon([a - n, b - n, b + n, a + n]), paint);
}

/// Height of the next floor columns above the floor slab, in px.
const nextFloorColumnHeight = 12.0;

/// The floors under construction (states 4 and 5), on the foundation slab:
/// [floors] floors of wall with open windows, the floor slab on top with
/// the columns of the next floor, and the scaffold in front.
void paintFloorsInProgress(Canvas canvas, int floors) {
  final wallTop = slabThickness + floors * floorHeight;
  paintWalls(canvas, floors);
  paintOpenWindows(canvas, floors);
  paintFoundationSlab(canvas, lift: wallTop);
  paintSteelColumns(
    canvas,
    base: wallTop + slabThickness,
    height: nextFloorColumnHeight,
  );
  paintScaffold(canvas, floors);
}
