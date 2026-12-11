import 'dart:math';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
// TapDetector is only exported from input.dart, not from events.dart.
// ignore: deprecated_member_use
import 'package:flame/input.dart' show TapDetector;
import 'package:flame_riverpod/flame_riverpod.dart';

import '../domain/plot.dart';
import 'camera/camera_view_provider.dart';
import 'habit/habit_providers.dart';
import 'iso/camera_math.dart';
import 'iso/iso_projection.dart';
import 'map_config.dart';
import 'plot/ghost_plot_component.dart';
import 'plot/habit_site_component.dart';
import 'plot/plot_placement.dart';
import 'plot/plot_selection.dart';
import 'scatter/plot_clearing.dart';
import 'scatter/scatter.dart';
import 'terrain/decor_component.dart';
import 'terrain/decor_pictures.dart';
import 'terrain/ground_layer.dart';
import 'terrain/scene_colors.dart';

/// The city scene: terrain in the world and a camera over it.
///
/// Translates gestures into calls to the pure camera math, and publishes
/// every camera view in [cameraViewProvider] for the interface.
class CityGame extends FlameGame
    with
        ScaleDetector,
        ScrollDetector,
        // ignore: deprecated_member_use
        TapDetector,
        RiverpodGameMixin {
  final DecorPictures _decorPictures = DecorPictures();
  late double _startZoom;
  late Point<double> _anchorWorld;

  @override
  Color backgroundColor() => SceneColors.mapBackground;

  @override
  Future<void> onLoad() async {
    // RiverpodGameMixin.onLoad binds `ref` to this game.
    await super.onLoad();
    // With a saved habit, its plot starts clear and centered, so no trees
    // are seen before being removed.
    final habit = ref.read(habitStoreProvider);
    final decor = scatterDecor(MapConfig.terrainSeed);

    world.add(GroundLayer());
    for (final element
        in habit == null ? decor : decorOutsidePlot(decor, habit.plot)) {
      world.add(DecorComponent(element, _decorPictures));
    }
    world.add(GhostPlotComponent());
    world.add(HabitSiteComponent());

    if (habit == null) {
      final center = tileToWorld(
        const Point(MapConfig.size / 2, MapConfig.size / 2),
      );
      _apply(CameraView(center: center, zoom: MapConfig.initialZoom));
    } else {
      _apply(centeredOnPlot(habit.plot, MapConfig.initialZoom));
    }
  }

  /// Removes the decor whose crown overlaps [plot], so the building site
  /// is clear. The ground does not change.
  void clearPlot(Plot plot) {
    final touching = world.children
        .whereType<DecorComponent>()
        .where((c) => touchesPlot(c.decor, plot))
        .toList();
    for (final component in touching) {
      component.removeFromParent();
    }
  }

  /// Centers the camera on [plot], keeping the current zoom.
  void centerOnPlot(Plot plot) {
    _apply(centeredOnPlot(plot, camera.viewfinder.zoom));
  }

  @override
  void onRemove() {
    _decorPictures.dispose();
    super.onRemove();
  }

  @override
  void onScaleStart(ScaleStartInfo info) {
    _startZoom = camera.viewfinder.zoom;
    _anchorWorld = screenToWorld(
      _toPoint(info.eventPosition.widget),
      _currentView,
      _screenCenter,
    );
  }

  @override
  void onScaleUpdate(ScaleUpdateInfo info) {
    _apply(
      anchoredView(
        anchorWorld: _anchorWorld,
        focalScreen: _toPoint(info.eventPosition.widget),
        screenCenter: _screenCenter,
        zoom: _startZoom * info.raw.scale,
      ),
    );
  }

  /// Selects the plot under the finger; `select` applies the state rules.
  @override
  void onTapUp(TapUpInfo info) {
    final world = screenToWorld(
      _toPoint(info.eventPosition.widget),
      _currentView,
      _screenCenter,
    );
    ref.read(plotSelectionProvider.notifier).select(plotAt(worldToTile(world)));
  }

  @override
  void onScroll(PointerScrollInfo info) {
    final focal = _toPoint(info.eventPosition.widget);
    final view = _currentView;
    _apply(
      anchoredView(
        anchorWorld: screenToWorld(focal, view, _screenCenter),
        focalScreen: focal,
        screenCenter: _screenCenter,
        zoom: zoomAfterScroll(view.zoom, info.scrollDelta.global.y),
      ),
    );
  }

  CameraView get _currentView => CameraView(
    center: _toPoint(camera.viewfinder.position),
    zoom: camera.viewfinder.zoom,
  );

  // Read on every event so rotation or resizing is picked up.
  Point<double> get _screenCenter => _toPoint(camera.viewport.size / 2);

  void _apply(CameraView view) {
    camera.viewfinder
      ..position = Vector2(view.center.x, view.center.y)
      ..zoom = view.zoom;
    // Publishes [view] itself: the viewfinder keeps it as 32-bit floats.
    ref.read(cameraViewProvider.notifier).set(view);
  }

  static Point<double> _toPoint(Vector2 v) => Point(v.x, v.y);
}
