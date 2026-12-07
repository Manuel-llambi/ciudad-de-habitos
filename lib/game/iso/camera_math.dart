import 'dart:math';

import '../map_config.dart';
import 'iso_projection.dart';

/// Immutable camera state: the world point shown at the screen center
/// and the zoom factor.
class CameraView {
  const CameraView({required this.center, required this.zoom});

  final Point<double> center;
  final double zoom;
}

/// World point visible at [screen] with camera [view].
Point<double> screenToWorld(
  Point<double> screen,
  CameraView view,
  Point<double> screenCenter,
) => view.center + (screen - screenCenter) * (1 / view.zoom);

/// Camera that shows [anchorWorld] under [focalScreen] with [zoom].
/// One formula for drag (scale 1), pinch and mouse wheel.
CameraView anchoredView({
  required Point<double> anchorWorld,
  required Point<double> focalScreen,
  required Point<double> screenCenter,
  required double zoom,
}) => CameraView(
  center: anchorWorld - (focalScreen - screenCenter) * (1 / zoom),
  zoom: zoom,
);

/// Keeps a world-space camera center inside the map diamond by clamping
/// its tile coordinates to [0, MapConfig.size] on each axis.
Point<double> clampToMap(Point<double> worldCenter) {
  final tile = worldToTile(worldCenter);
  const max = MapConfig.size * 1.0;
  return tileToWorld(Point(tile.x.clamp(0, max), tile.y.clamp(0, max)));
}
