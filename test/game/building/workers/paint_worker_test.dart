import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ciudad_de_habitos/game/building/workers/paint_worker.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../stages/spy_canvas.dart';

/// A frame of [pose] facing right, without bob or sparkle.
WorkerFrame workerFrame(WorkerPose pose, {Offset position = Offset.zero}) =>
    WorkerFrame(
      position: position,
      facing: WorkerFacing.right,
      pose: pose,
      bob: 0,
      layer: WorkerLayer.front,
      sparkle: null,
    );

/// Recorded calls of [frame] painted on [feet].
SpyCanvas spyWorker(WorkerFrame frame, {Offset feet = Offset.zero}) {
  final spy = SpyCanvas();
  paintWorker(spy, feet, frame);
  return spy;
}

/// A worker rasterized with its feet at the image point [_feet] and an
/// outer `scale(10)`, so one base unit is `10 * workerScale` = 13.5 px.
class WorkerPixels {
  WorkerPixels._(this._bytes);

  static const _size = 240;
  static const _feet = Offset(120, 200);
  static const _pxPerUnit = 10 * workerScale;

  final ByteData _bytes;

  /// Rasterizes [frame]; the image and picture are released right away.
  static Future<WorkerPixels> of(WorkerFrame frame) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(_feet.dx, _feet.dy)
      ..scale(10);
    paintWorker(canvas, Offset.zero, frame);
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
    final i = (py * _size + px) * 4;
    final [r, g, b, a] = [for (var k = 0; k < 4; k++) _bytes.getUint8(i + k)];
    return a << 24 | r << 16 | g << 8 | b;
  }

  /// Alpha of the pixel at ([x]; [y]) base units from the feet.
  int alphaAt(double x, double y) => at(x, y) >> 24 & 0xFF;
}

const _bodyColors = [
  SceneColors.workerShadow,
  SceneColors.workerPants,
  SceneColors.workerPantsShadow,
  SceneColors.workerSkinLight,
  SceneColors.workerSkinShadow,
  SceneColors.orange,
  SceneColors.workerVestShadow,
  SceneColors.cream,
  SceneColors.workerStripeShadow,
  SceneColors.workerHelmetLight,
  SceneColors.workerHelmet,
  SceneColors.workerHelmetShadow,
];

const _armDown = [WorkerPose.walk, WorkerPose.hammerDown];

void main() {
  group('paintWorker with the arm down', () {
    for (final pose in _armDown) {
      test('7.1 $pose fills only with the worker colors', () {
        final shapes = spyWorker(workerFrame(pose)).shapes.toList();
        final allowed = _bodyColors.map(argb).toSet();
        for (final s in shapes) {
          expect(s.paint!.style, PaintingStyle.fill, reason: '${s.method}');
          expect(allowed, contains(s.color), reason: '${s.method}');
        }
        final used = shapes.map((s) => s.color).toSet();
        for (final c in _bodyColors) {
          expect(used, contains(argb(c)), reason: '$c');
        }
        expect(used, isNot(contains(argb(SceneColors.workerInk))));
      });

      test('7.1 $pose draws the floor shadow first', () {
        const feet = Offset(10, 20);
        final first = spyWorker(workerFrame(pose), feet: feet).shapes.first;
        expect(first.method, #drawOval);
        expect(first.color, argb(SceneColors.workerShadow));
        final b = first.bounds!;
        expect(b.center.dx, closeTo(feet.dx + 1.4 * workerScale, 0.01));
        expect(b.center.dy, closeTo(feet.dy + 0.2 * workerScale, 0.01));
        expect(b.width, closeTo(2 * 4.4 * workerScale, 0.01));
        expect(b.height, closeTo(2 * 1.5 * workerScale, 0.01));
      });

      for (final feet in const [Offset.zero, Offset(10, 20)]) {
        test('7.2 $pose measures 9.4 x 11.95 base units on $feet', () {
          final body = spyWorker(
            workerFrame(pose),
            feet: feet,
          ).shapes.skip(1).map((s) => s.bounds!);
          final box = body.reduce((a, b) => a.expandToInclude(b));
          expect(box.width, closeTo(9.4 * workerScale, 0.05));
          expect(box.height, closeTo(11.95 * workerScale, 0.05));
          expect(box.center.dx, closeTo(feet.dx, 0.01));
          expect(box.bottom, closeTo(feet.dy, 0.01));
        });
      }

      test('1.9 / 6.2 $pose shows no hammer', () {
        final hammer = [
          SceneColors.workerHammerHandle,
          SceneColors.workerHammerHead,
          SceneColors.workerHammerHeadShadow,
        ].map(argb).toSet();
        // The hammer tones are not body tones: the check cannot pass by
        // chance.
        expect(hammer.intersection(_bodyColors.map(argb).toSet()), isEmpty);
        final used = spyWorker(workerFrame(pose)).shapes.map((s) => s.color);
        expect(used.where(hammer.contains), isEmpty);
      });

      test('$pose ignores frame.position', () {
        expectSameCalls(
          spyWorker(workerFrame(pose, position: const Offset(37, -18))).calls,
          spyWorker(workerFrame(pose)).calls,
        );
      });
    }

    test('1.9 / 6.2 walk and hammerDown draw the same figure', () {
      final walk = spyWorker(workerFrame(WorkerPose.walk)).calls;
      expect(walk, isNotEmpty);
      expectSameCalls(
        spyWorker(workerFrame(WorkerPose.hammerDown)).calls,
        walk,
      );
    });

    for (final pose in _armDown) {
      test('7.1 $pose puts each part in its place and tone', () async {
        final pixels = await WorkerPixels.of(workerFrame(pose));
        final expected = <(double, double), Color>{
          (-1.4, -1.8): SceneColors.workerPants,
          (1.4, -1.8): SceneColors.workerPantsShadow,
          (-3.8, -4.0): SceneColors.workerSkinLight,
          (3.8, -4.0): SceneColors.workerSkinShadow,
          (-1.5, -6.2): SceneColors.orange,
          (-1.5, -3.8): SceneColors.orange,
          (1.5, -6.2): SceneColors.workerVestShadow,
          (-1.5, -5.1): SceneColors.cream,
          (1.5, -5.1): SceneColors.workerStripeShadow,
          (-1.2, -7.4): SceneColors.workerSkinLight,
          (1.2, -7.4): SceneColors.workerSkinShadow,
          (-0.8, -8.0): SceneColors.workerPantsShadow,
          (0.9, -8.0): SceneColors.workerPantsShadow,
          (-1.8, -10.0): SceneColors.workerHelmetLight,
          (0.0, -11.0): SceneColors.workerHelmet,
          (1.8, -10.0): SceneColors.workerHelmetShadow,
          (-2.0, -9.15): SceneColors.workerHelmetLight,
          (2.0, -9.15): SceneColors.workerHelmetShadow,
          // The right leg covers the floor shadow.
          (1.4, -0.5): SceneColors.workerPantsShadow,
        };
        for (final MapEntry(key: (x, y), value: color) in expected.entries) {
          expect(pixels.at(x, y), argb(color), reason: '($x; $y)');
        }
      });

      test('7.1 $pose leaves the floor shadow and the outside', () async {
        final pixels = await WorkerPixels.of(workerFrame(pose));
        expect(pixels.alphaAt(4.5, 0.8), closeTo(0x21, 2));
        expect(pixels.alphaAt(0, -13.0), 0, reason: 'above the helmet');
        expect(pixels.alphaAt(6.0, -8.0), 0, reason: 'right of the arm');
      });
    }
  });

  group('worker tokens', () {
    test('7.1 worker tokens are aliases with the design system values', () {
      expect(SceneColors.workerHammerHandle, SceneColors.soilDark);
      expect(SceneColors.workerHammerHead, SceneColors.steel);
      expect(SceneColors.workerHammerHeadShadow, SceneColors.steelShadow);
      expect(SceneColors.workerStripeShadow, SceneColors.fenceShadow);
      expect(SceneColors.workerShadow, SceneColors.contactShadow);
      expect(SceneColors.workerSparkle, SceneColors.yellow);

      expect(SceneColors.workerHammerHandle, const Color(0xFFC9A06C));
      expect(SceneColors.workerHammerHead, const Color(0xFF9AA7B1));
      expect(SceneColors.workerHammerHeadShadow, const Color(0xFF7F8E9A));
      expect(SceneColors.workerStripeShadow, const Color(0xFFEBD9BE));
      expect(SceneColors.workerShadow, const Color(0x212B2520));
      expect(SceneColors.workerSparkle, const Color(0xFFFFC83D));
    });

    test('7.1 worker tokens do not repeat their literal', () {
      final lines = File('lib/game/terrain/scene_colors.dart')
          .readAsLinesSync();
      for (final literal in [
        '0xFFC9A06C',
        '0xFF9AA7B1',
        '0xFF7F8E9A',
        '0xFFEBD9BE',
        '0x212B2520',
        '0xFFFFC83D',
      ]) {
        expect(
          lines.where((l) => l.contains(literal)),
          hasLength(1),
          reason: literal,
        );
      }
    });
  });
}
