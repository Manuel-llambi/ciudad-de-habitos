import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../domain/plot.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';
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

  // Drawing comes in T7.
  @override
  void render(Canvas canvas) {}
}
