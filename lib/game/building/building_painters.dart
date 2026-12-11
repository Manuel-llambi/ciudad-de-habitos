import 'dart:ui';

import '../terrain/scene_colors.dart';

/// Bases of the four plot stakes (left, back, right, front), relative to
/// the plot diamond center.
const plotMarkedStakes = [
  Offset(-48, 0),
  Offset(0, -24),
  Offset(48, 0),
  Offset(0, 24),
];

const _stakeHeight = 10.0;

/// Height of the ribbon above each stake base. It stays below the pennants.
const _ribbonHeight = 4.5;
const _ribbonThickness = 1.5;
const _ribbonSegments = 8;

Paint _fill(Color color) => Paint()..color = color;

/// Path through [points], closed.
Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

/// Plot-local tile coordinates (u, v in 0..2) to pixels, origin at the
/// diamond center.
Offset _tile(double u, double v) => Offset((u - v) * 32, (u + v - 2) * 16);

/// Draws building state 0 ("Parcela marcada"), origin at the center of the
/// 2x2 plot diamond: grass lot with stripes on a 2 px platform, four stakes
/// with pennants, an orange and cream ribbon and a construction sign.
///
/// Fill only, as every scene element.
void paintPlotMarked(Canvas canvas) {
  _paintPlatform(canvas);
  _paintLot(canvas);
  _paintRibbon(canvas);
  for (final base in plotMarkedStakes) {
    _paintStake(canvas, base);
  }
  _paintSign(canvas);
}

void _paintPlatform(Canvas canvas) {
  canvas
    ..drawPath(
      _polygon(const [
        Offset(-64, 0),
        Offset(0, 32),
        Offset(0, 34),
        Offset(-64, 2),
      ]),
      _fill(SceneColors.plotSideLight),
    )
    ..drawPath(
      _polygon(const [
        Offset(0, 32),
        Offset(64, 0),
        Offset(64, 2),
        Offset(0, 34),
      ]),
      _fill(SceneColors.plotSideShadow),
    );
}

void _paintLot(Canvas canvas) {
  canvas.drawPath(
    _polygon(const [
      Offset(-64, 0),
      Offset(0, -32),
      Offset(64, 0),
      Offset(0, 32),
    ]),
    _fill(SceneColors.lotGrass),
  );
  // Alternating 0.25-tile stripes along u.
  final stripe = _fill(SceneColors.lotGrassStripe);
  for (var u = 0.25; u < 2; u += 0.5) {
    canvas.drawPath(
      _polygon([
        _tile(u, 0),
        _tile(u + 0.25, 0),
        _tile(u + 0.25, 2),
        _tile(u, 2),
      ]),
      stripe,
    );
  }
}

void _paintRibbon(Canvas canvas) {
  final orange = _fill(SceneColors.orange);
  final cream = _fill(SceneColors.cream);
  // The ribbon wraps around the outer side of the left and right stakes.
  Offset anchor(Offset base) =>
      Offset(base.dx + base.dx.sign, base.dy - _ribbonHeight);
  const half = Offset(0, _ribbonThickness / 2);
  for (var i = 0; i < plotMarkedStakes.length; i++) {
    final from = anchor(plotMarkedStakes[i]);
    final to = anchor(plotMarkedStakes[(i + 1) % plotMarkedStakes.length]);
    for (var s = 0; s < _ribbonSegments; s++) {
      final a = Offset.lerp(from, to, s / _ribbonSegments)!;
      final b = Offset.lerp(from, to, (s + 1) / _ribbonSegments)!;
      canvas.drawPath(
        _polygon([a - half, b - half, b + half, a + half]),
        s.isEven ? orange : cream,
      );
    }
  }
}

void _paintStake(Canvas canvas, Offset base) {
  final top = base.dy - _stakeHeight;
  canvas
    ..drawRect(
      Rect.fromLTRB(base.dx - 1, top, base.dx, base.dy),
      _fill(SceneColors.trunk),
    )
    ..drawRect(
      Rect.fromLTRB(base.dx, top, base.dx + 1, base.dy),
      _fill(SceneColors.trunkShadow),
    )
    // Pennant on the upper half, pointing right.
    ..drawPath(
      _polygon([
        Offset(base.dx, top),
        Offset(base.dx + 7, top + 2),
        Offset(base.dx, top + 4),
      ]),
      _fill(SceneColors.orange),
    );
}

/// Sign parallel to the front-left side, in the front half of the lot.
void _paintSign(Canvas canvas) {
  final trunk = _fill(SceneColors.trunk);
  canvas
    ..drawRect(const Rect.fromLTRB(-27, -2, -25.5, 9), trunk)
    ..drawRect(const Rect.fromLTRB(-13, 5, -11.5, 16), trunk);

  // Board: parallelogram along the side slope (dx 18, dy 9), 7 px tall.
  const boardLeft = -28.0;
  const boardBottom = -1.0;
  const boardHeight = 7.0;
  Offset along(double t, double up) =>
      Offset(boardLeft + 18 * t, boardBottom + 9 * t - up);
  canvas.drawPath(
    _polygon([
      along(0, 0),
      along(1, 0),
      along(1, boardHeight),
      along(0, boardHeight),
    ]),
    _fill(SceneColors.orange),
  );
  // Two cream stripes across the board.
  final cream = _fill(SceneColors.cream);
  for (final up in const [2.0, 4.5]) {
    canvas.drawPath(
      _polygon([
        along(0.1, up),
        along(0.9, up),
        along(0.9, up + 1),
        along(0.1, up + 1),
      ]),
      cream,
    );
  }
}
