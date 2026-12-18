import 'dart:ui';

import '../../terrain/scene_colors.dart';
import 'stage_shapes.dart';

/// Column grid in `tile` coordinates: three rows per axis, set back
/// 0.08 tile from the footprint edges.
const _columnAt = [0.28, 0.815, 1.35];

/// Side of a column and depth of a beam, in tiles (about 4.5 px wide).
const _steelSide = 0.07;

/// Floor height: the frame has 2 levels of 16 px.
const floorHeight = 16.0;
const _levels = 2;
const _beamHeight = 2.5;

/// Draws building state 3 ("Estructura"), origin at the center of the plot
/// diamond: soil lot, the foundation slab, a steel frame of columns and
/// beams two floors high, and the fence. The crane is a separate component.
void paintStructure(Canvas canvas) {
  paintPlotPlatform(canvas);
  paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
  paintFenceBack(canvas);
  paintFoundationSlab(canvas);
  paintSteelFrame(canvas, levels: _levels);
  paintFenceFront(canvas);
}

/// One steel box of the frame, in plot coordinates and px above the slab.
typedef _Box = ({
  double u0,
  double u1,
  double v0,
  double v1,
  double z0,
  double z1,
});

/// Columns [levels] floors high with beams at every floor, standing on the
/// slab. Drawn back to front (painter's order by `u + v`, then by height).
void paintSteelFrame(Canvas canvas, {required int levels}) {
  const s = _steelSide;
  final top = levels * floorHeight;
  final boxes = <_Box>[
    for (final u in _columnAt)
      for (final v in _columnAt)
        (u0: u, u1: u + s, v0: v, v1: v + s, z0: 0, z1: top),
  ];
  for (var level = 1; level <= levels; level++) {
    final z1 = level * floorHeight;
    final z0 = z1 - _beamHeight;
    for (final row in _columnAt) {
      for (var i = 0; i + 1 < _columnAt.length; i++) {
        final from = _columnAt[i] + s, to = _columnAt[i + 1];
        // Along u, at v = row; then along v, at u = row. Each beam runs
        // between two columns so no box crosses another.
        boxes
          ..add((u0: from, u1: to, v0: row, v1: row + s, z0: z0, z1: z1))
          ..add((u0: row, u1: row + s, v0: from, v1: to, z0: z0, z1: z1));
      }
    }
  }
  double depth(_Box b) => b.u0 + b.u1 + b.v0 + b.v1;
  boxes.sort((a, b) {
    final byDepth = depth(a).compareTo(depth(b));
    return byDepth != 0 ? byDepth : a.z0.compareTo(b.z0);
  });
  for (final b in boxes) {
    isoBox(
      canvas,
      b.u0,
      b.u1,
      b.v0,
      b.v1,
      slabThickness + b.z0,
      slabThickness + b.z1,
      light: SceneColors.steelLight,
      top: SceneColors.steel,
      shadow: SceneColors.steelShadow,
    );
  }
}
