import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../domain/building_stage.dart';
import 'stages/paint_stage.dart';

/// Draws one building stage on a canvas, origin at the plot diamond center.
typedef StagePainter = void Function(Canvas canvas, BuildingStage stage);

/// The drawing of the current building stage. Each stage is recorded into
/// a [Picture] the first time it is rendered and replayed afterwards; every
/// picture is released when the component is removed.
class StagePictureComponent extends PositionComponent {
  StagePictureComponent({this._stage, this._painter = paintStage});

  final StagePainter _painter;
  final Map<BuildingStage, Picture> _pictures = {};
  BuildingStage? _stage;

  /// The stage shown; null draws nothing (an empty plot).
  BuildingStage? get stage => _stage;

  @visibleForTesting
  Map<BuildingStage, Picture> get pictures => Map.unmodifiable(_pictures);

  /// Shows [stage] from the next render on.
  void show(BuildingStage? stage) => _stage = stage;

  @override
  void render(Canvas canvas) {
    final stage = _stage;
    if (stage == null) return;
    final picture = _pictures.putIfAbsent(stage, () => _record(stage));
    canvas.drawPicture(picture);
  }

  Picture _record(BuildingStage stage) {
    final recorder = PictureRecorder();
    _painter(Canvas(recorder), stage);
    return recorder.endRecording();
  }

  @override
  void onRemove() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
    super.onRemove();
  }
}
