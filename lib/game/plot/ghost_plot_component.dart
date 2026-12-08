import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
import '../terrain/scene_colors.dart';
import 'plot_selection.dart';

/// Above any depth priority of the map (about 32 000 at most).
const int ghostPriority = 1000000;

/// The plot under consideration, drawn over the terrain. Follows
/// [plotSelectionProvider]; works in world coordinates (position (0, 0)).
class GhostPlotComponent extends PositionComponent
    with HasVisibility, RiverpodComponentMixin {
  GhostPlotComponent() : super(priority: ghostPriority) {
    isVisible = false;
  }

  Plot? _plot;
  bool _isValid = false;

  @visibleForTesting
  Plot? get plot => _plot;

  @visibleForTesting
  bool get isValid => _isValid;

  /// The 2x2 diamond of [plot] in world coordinates; empty with no plot.
  @visibleForTesting
  Path get outline {
    final plot = _plot;
    final path = Path();
    if (plot == null) return path;
    final x = plot.x.toDouble();
    final y = plot.y.toDouble();
    const s = MapConfig.plotSize;
    final corners = [
      tileToWorld(Point(x, y)),
      tileToWorld(Point(x + s, y)),
      tileToWorld(Point(x + s, y + s)),
      tileToWorld(Point(x, y + s)),
    ];
    path.moveTo(corners.first.x, corners.first.y);
    for (final c in corners.skip(1)) {
      path.lineTo(c.x, c.y);
    }
    return path..close();
  }

  @override
  void onMount() {
    // Must be registered before super.onMount(): RiverpodComponentMixin
    // copies the build callbacks to the game only once, inside onMount.
    addToGameWidgetBuild(
      () => ref.listen(plotSelectionProvider, (_, state) => _apply(state)),
    );
    super.onMount();
  }

  void _apply(PlotSelectionState state) {
    switch (state) {
      case NoPlot():
        isVisible = false;
      case ChoosingPlot(:final plot, :final isValid):
        isVisible = true;
        _plot = plot;
        _isValid = isValid;
      case ConfirmedPlot(:final plot):
        isVisible = true;
        _plot = plot;
        _isValid = true;
    }
  }

  /// Fill at 35 %, 2 px border, a 24 px circle at the center of the 2x2
  /// and a cream check (valid) or cross (invalid) on it. Sizes are world
  /// pixels, so they scale with the zoom.
  @override
  void render(Canvas canvas) {
    final plot = _plot;
    if (plot == null) return;
    final color = _isValid ? SceneColors.plotValid : SceneColors.plotInvalid;
    const half = MapConfig.plotSize / 2;
    final c = tileToWorld(Point(plot.x + half, plot.y + half));
    final center = Offset(c.x, c.y);
    final path = outline;

    canvas
      ..drawPath(path, Paint()..color = color.withValues(alpha: 0.35))
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(center, 12, Paint()..color = color);

    final icon = Paint()
      ..color = SceneColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    if (_isValid) {
      // Check: two strokes sharing the bottom vertex.
      final vertex = center + const Offset(-1.5, 3.5);
      canvas
        ..drawLine(center + const Offset(-5, 0), vertex, icon)
        ..drawLine(vertex, center + const Offset(5.5, -4), icon);
    } else {
      // Cross: both diagonals, crossing at the center.
      const d = 4.5;
      canvas
        ..drawLine(
          center + const Offset(-d, -d),
          center + const Offset(d, d),
          icon,
        )
        ..drawLine(
          center + const Offset(-d, d),
          center + const Offset(d, -d),
          icon,
        );
    }
  }
}
