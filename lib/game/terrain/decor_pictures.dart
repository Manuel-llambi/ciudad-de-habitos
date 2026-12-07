import 'dart:ui';

import '../scatter/decor.dart';
import 'decor_painters.dart';

/// One recorded [Picture] per [DecorKind], so each frame replays the
/// drawing instead of rebuilding every circle and path.
class DecorPictures {
  final Map<DecorKind, Picture> _pictures = {};

  /// The picture of [kind], recorded the first time it is asked for.
  Picture operator [](DecorKind kind) =>
      _pictures.putIfAbsent(kind, () => _record(kind));

  /// Frees every recorded picture.
  void dispose() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }

  static Picture _record(DecorKind kind) {
    final recorder = PictureRecorder();
    paintDecor(Canvas(recorder), kind);
    return recorder.endRecording();
  }
}
