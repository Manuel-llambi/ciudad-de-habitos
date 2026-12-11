import 'dart:math';

import '../../domain/plot.dart';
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

/// Inverse of [screenToWorld].
Point<double> worldToScreen(
  Point<double> world,
  CameraView view,
  Point<double> screenCenter,
) => screenCenter + (world - view.center) * view.zoom;

/// Limits [zoom] to [MapConfig.minZoom]..[MapConfig.maxZoom].
double clampZoom(double zoom) =>
    zoom.clamp(MapConfig.minZoom, MapConfig.maxZoom);

/// Zoom after a mouse-wheel scroll of [scrollDy] pixels (negative = up =
/// zoom in). Does not limit: [anchoredView] applies [clampZoom].
double zoomAfterScroll(double zoom, double scrollDy) =>
    zoom * exp(-scrollDy * MapConfig.scrollZoomSensitivity);

/// Camera that shows [anchorWorld] under [focalScreen] with [zoom],
/// limited by [clampZoom]. The limited zoom is used for the anchor too.
/// The resulting center is then kept inside the map with [clampToMap]:
/// the map limit wins over the anchor.
/// One formula for drag (scale 1), pinch and mouse wheel.
CameraView anchoredView({
  required Point<double> anchorWorld,
  required Point<double> focalScreen,
  required Point<double> screenCenter,
  required double zoom,
}) {
  final limitedZoom = clampZoom(zoom);
  final center = anchorWorld - (focalScreen - screenCenter) * (1 / limitedZoom);
  return CameraView(center: clampToMap(center), zoom: limitedZoom);
}

/// Keeps a world-space camera center inside the map diamond by clamping
/// its tile coordinates to [0, MapConfig.size] on each axis.
Point<double> clampToMap(Point<double> worldCenter) {
  final tile = worldToTile(worldCenter);
  const max = MapConfig.size * 1.0;
  return tileToWorld(Point(tile.x.clamp(0, max), tile.y.clamp(0, max)));
}

/// Camera centered on the middle of [plot], kept inside the map by
/// [clampToMap], with [zoom] unchanged.
CameraView centeredOnPlot(Plot plot, double zoom) {
  const half = MapConfig.plotSize / 2;
  return CameraView(
    center: clampToMap(tileToWorld(Point(plot.x + half, plot.y + half))),
    zoom: zoom,
  );
}
