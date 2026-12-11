import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../iso/camera_math.dart';
import '../iso/iso_projection.dart';
import '../map_config.dart';

/// Current camera view (center and zoom), published for the interface so
/// it can follow the scene without knowing Flame.
class CameraViewNotifier extends Notifier<CameraView> {
  /// Starts at the map center with [MapConfig.initialZoom], the same view
  /// the scene starts with when there is no habit.
  @override
  CameraView build() => CameraView(
    center: tileToWorld(const Point(MapConfig.size / 2, MapConfig.size / 2)),
    zoom: MapConfig.initialZoom,
  );

  /// Replaces the view. [CameraView] has no `==`, so every call notifies.
  void set(CameraView view) => state = view;
}

final cameraViewProvider = NotifierProvider<CameraViewNotifier, CameraView>(
  CameraViewNotifier.new,
);
