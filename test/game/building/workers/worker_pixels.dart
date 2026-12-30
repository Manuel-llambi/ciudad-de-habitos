import 'dart:typed_data';
import 'dart:ui';

import 'package:ciudad_de_habitos/game/building/workers/paint_worker.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';

/// Sample points of T11 (arm down), in base units from the feet facing
/// right, including the shadow-covered leg and two transparent ones.
const workerArmDownSamples = [
  (-1.4, -1.8), (1.4, -1.8), (-3.8, -4.0), (3.8, -4.0), //
  (-1.5, -6.2), (-1.5, -3.8), (1.5, -6.2), (-1.5, -5.1), //
  (1.5, -5.1), (-1.2, -7.4), (1.2, -7.4), (-0.8, -8.0), //
  (0.9, -8.0), (-1.8, -10.0), (0.0, -11.0), (1.8, -10.0), //
  (-2.0, -9.15), (2.0, -9.15), (1.4, -0.5), (0.0, -13.0), //
  (6.0, -8.0),
];

/// Sample points of T12 (arm up), in base units from the feet facing right.
const workerArmUpSamples = [
  (4.5, -16.7), (6.3, -16.7), (5.2, -13.8), (4.1, -9.4), //
  (-0.8, -9.1), (0.9, -9.1), (2.8, -7.0), (3.8, -5.0),
];

/// A point covered only by the floor shadow (alpha 0x21, give or take
/// antialiasing), in base units from the feet facing right.
const workerShadowOnlySample = (4.5, 0.8);

/// A worker rasterized with its feet at the image point [_feet] and an
/// outer `scale(10)`, so one base unit is `10 * workerScale` = 13.5 px.
class WorkerPixels {
  WorkerPixels._(this._bytes);

  // Room for the raised hammer: 280 / 13.5 ≈ 20.7 base units above the
  // feet, 160 / 13.5 ≈ 11.9 to each side.
  static const _size = 320;
  static const _feet = Offset(160, 280);
  static const _pxPerUnit = 10 * workerScale;

  final ByteData _bytes;

  /// Rasterizes [frame]; the image and picture are released right away.
  static Future<WorkerPixels> of(WorkerFrame frame) =>
      ofPainter((canvas) => paintWorker(canvas, Offset.zero, frame));

  /// Rasterizes whatever [paint] draws, with the layer point [feet] on the
  /// feet point of the image and the same outer `scale(10)` as [of]; the
  /// image and picture are released right away.
  static Future<WorkerPixels> ofPainter(
    void Function(Canvas canvas) paint, {
    Offset feet = Offset.zero,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(_feet.dx, _feet.dy)
      ..scale(10)
      ..translate(-feet.dx, -feet.dy);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(_size, _size);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    picture.dispose();
    return WorkerPixels._(bytes);
  }

  /// RGBA of the pixel at ([x]; [y]) base units from the feet, as ARGB.
  int at(double x, double y) {
    final px = (_feet.dx + x * _pxPerUnit).floor();
    final py = (_feet.dy + y * _pxPerUnit).floor();
    return _pixel(px, py);
  }

  /// Alpha of the pixel at ([x]; [y]) base units from the feet.
  int alphaAt(double x, double y) => at(x, y) >> 24 & 0xFF;

  /// RGBA of the pixel at [fromFeet] layer px from the feet, as ARGB.
  int atLayer(Offset fromFeet) {
    final px = (_feet.dx + fromFeet.dx * 10).floor();
    final py = (_feet.dy + fromFeet.dy * 10).floor();
    return _pixel(px, py);
  }

  int _pixel(int px, int py) {
    final i = (py * _size + px) * 4;
    final [r, g, b, a] = [for (var k = 0; k < 4; k++) _bytes.getUint8(i + k)];
    return a << 24 | r << 16 | g << 8 | b;
  }
}
