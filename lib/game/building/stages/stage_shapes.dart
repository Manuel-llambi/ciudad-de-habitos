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
/// diamond: back sides first, then front sides.
///
/// Faces looking to the lower left take the light tones (cream panel,
/// orange cap); faces looking to the lower right take the shadow tones.
void paintFence(Canvas canvas) {
  const lo = _fenceInset;
  const hi = 2 - _fenceInset;
  // Back-left side (u = lo): its inner face looks to the lower right.
  _paintFenceSide(canvas, (t) => tile(lo, hi - t * (hi - lo)), light: false);
  // Back-right side (v = lo): its inner face looks to the lower left.
  _paintFenceSide(canvas, (t) => tile(lo + t * (hi - lo), lo), light: true);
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
