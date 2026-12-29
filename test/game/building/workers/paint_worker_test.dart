import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/workers/paint_worker.dart';
import 'package:ciudad_de_habitos/game/building/workers/worker_timeline.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../stages/spy_canvas.dart';

/// A frame of [pose] without sparkle; by default facing right and without
/// bob.
WorkerFrame workerFrame(
  WorkerPose pose, {
  Offset position = Offset.zero,
  WorkerFacing facing = WorkerFacing.right,
  double bob = 0,
}) => WorkerFrame(
  position: position,
  facing: facing,
  pose: pose,
  bob: bob,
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

  // Room for the raised hammer: 280 / 13.5 ≈ 20.7 base units above the
  // feet, 160 / 13.5 ≈ 11.9 to each side.
  static const _size = 320;
  static const _feet = Offset(160, 280);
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

  group('SpyCanvas', () {
    test('records drawLine bounds grown by half the stroke width', () {
      final spy = SpyCanvas()
        ..drawLine(
          Offset.zero,
          const Offset(10, -20),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      expect(spy.shapes.single.bounds, const Rect.fromLTRB(-1, -21, 11, 1));
      expect(realTopHeight(spy), 21);
    });
  });

  group('paintWorker with the arm up', () {
    const up = 1.1 * workerScale;
    final hammerColors = [
      SceneColors.workerHammerHandle,
      SceneColors.workerHammerHead,
      SceneColors.workerHammerHeadShadow,
    ].map(argb).toSet();

    test('7.1 hammerUp draws the raised arm and the hammer', () {
      for (final feet in const [Offset.zero, Offset(10, 20)]) {
        Offset at(double x, double y) => feet + Offset(x, y) * workerScale;
        final shapes = spyWorker(
          workerFrame(WorkerPose.hammerUp),
          feet: feet,
        ).calls.where((s) => s.paint != null).toList();

        final lines = shapes.where((s) => s.method == #drawLine).toList();
        expect(lines, hasLength(2));
        for (final l in lines) {
          expect(l.paint!.style, PaintingStyle.stroke);
          expect(l.paint!.strokeCap, StrokeCap.round);
        }
        final [arm, handle] = lines;
        expect(arm.color, argb(SceneColors.workerSkinShadow));
        expect(arm.paint!.strokeWidth, closeTo(1.8 * workerScale, 0.01));
        expect(handle.color, argb(SceneColors.workerHammerHandle));
        expect(handle.paint!.strokeWidth, closeTo(1.1 * workerScale, 0.01));
        void expectLine(Shape line, Offset a, Offset b) {
          final half = line.paint!.strokeWidth / 2;
          final expected = Rect.fromPoints(a, b).inflate(half);
          expect(line.bounds!.left, closeTo(expected.left, 0.01));
          expect(line.bounds!.top, closeTo(expected.top, 0.01));
          expect(line.bounds!.right, closeTo(expected.right, 0.01));
          expect(line.bounds!.bottom, closeTo(expected.bottom, 0.01));
        }

        expectLine(arm, at(3.2, -7.1), at(5.0, -11.7));
        expectLine(handle, at(5.0, -11.5), at(5.4, -16.1));

        final headIndex = shapes.indexWhere(
          (s) => s.color == argb(SceneColors.workerHammerHead),
        );
        final shadowIndex = shapes.indexWhere(
          (s) => s.color == argb(SceneColors.workerHammerHeadShadow),
        );
        expect(
          shapes.where((s) => s.color == argb(SceneColors.workerHammerHead)),
          hasLength(1),
        );
        expect(
          shapes.where(
            (s) => s.color == argb(SceneColors.workerHammerHeadShadow),
          ),
          hasLength(1),
        );
        expect(shadowIndex, greaterThan(headIndex));
        void expectBox(Shape s, Offset topLeft, double w, double h) {
          expect(s.method, #drawRRect);
          expect(s.bounds!.left, closeTo(topLeft.dx, 0.01));
          expect(s.bounds!.top, closeTo(topLeft.dy, 0.01));
          expect(s.bounds!.width, closeTo(w * workerScale, 0.01));
          expect(s.bounds!.height, closeTo(h * workerScale, 0.01));
        }

        expectBox(shapes[headIndex], at(3.6, -17.7), 3.6, 2.0);
        expectBox(shapes[shadowIndex], at(5.4, -17.7), 1.8, 2.0);
      }
    });

    test('7.1 hammerUp uses the body colors plus the hammer, no ink', () {
      final used = spyWorker(workerFrame(WorkerPose.hammerUp)).shapes
          .map((s) => s.color)
          .toSet();
      expect(used, {..._bodyColors.map(argb), ...hammerColors});
      expect(used, isNot(contains(argb(SceneColors.workerInk))));
    });

    for (final feet in const [Offset.zero, Offset(10, 20)]) {
      test('7.1 hammerUp reaches 17.7 base units above $feet', () {
        final body = spyWorker(
          workerFrame(WorkerPose.hammerUp),
          feet: feet,
        ).shapes.skip(1).map((s) => s.bounds!);
        final box = body.reduce((a, b) => a.expandToInclude(b));
        expect(box.left, closeTo(feet.dx - 4.7 * workerScale, 0.05));
        expect(box.right, closeTo(feet.dx + 7.2 * workerScale, 0.05));
        expect(box.top, closeTo(feet.dy - 17.7 * workerScale, 0.05));
        expect(box.bottom, closeTo(feet.dy - 1.1 * workerScale, 0.05));
      });
    }

    test('2.2 hammerUp lifts the body by 1.1 base units, not the shadow', () {
      const feet = Offset(10, 20);
      final walk = spyWorker(
        workerFrame(WorkerPose.walk),
        feet: feet,
      ).shapes.toList();
      final upShapes = spyWorker(
        workerFrame(WorkerPose.hammerUp),
        feet: feet,
      ).shapes.toList();

      // Same floor shadow first.
      expect(upShapes.first.method, walk.first.method);
      expect(upShapes.first.color, walk.first.color);
      expect(upShapes.first.bounds, walk.first.bounds);

      // Walk body without the right arm (the shadow-skin rounded rect).
      final walkBody = walk
          .skip(1)
          .where(
            (s) =>
                !(s.method == #drawRRect &&
                    s.color == argb(SceneColors.workerSkinShadow)),
          )
          .toList();
      expect(walkBody, hasLength(walk.length - 2));
      final upBody = upShapes
          .skip(1)
          .where(
            (s) => s.method != #drawLine && !hammerColors.contains(s.color),
          )
          .toList();
      expect(upBody, hasLength(walkBody.length));
      for (var i = 0; i < walkBody.length; i++) {
        final w = walkBody[i];
        final u = upBody[i];
        expect(u.method, w.method, reason: 'call $i');
        expect(u.color, w.color, reason: 'call $i');
        final shifted = w.bounds!.shift(const Offset(0, -up));
        expect(u.bounds!.left, closeTo(shifted.left, 0.01), reason: '$i');
        expect(u.bounds!.top, closeTo(shifted.top, 0.01), reason: '$i');
        expect(u.bounds!.right, closeTo(shifted.right, 0.01), reason: '$i');
        expect(u.bounds!.bottom, closeTo(shifted.bottom, 0.01), reason: '$i');
      }
    });

    test('hammerUp draws the arm and the hammer before the vest', () {
      final shapes = spyWorker(workerFrame(WorkerPose.hammerUp)).shapes
          .toList();
      final vest = shapes.indexWhere(
        (s) => s.color == argb(SceneColors.orange),
      );
      expect(vest, greaterThan(0));
      final before = shapes.take(vest);
      expect(before.where((s) => s.method == #drawLine), hasLength(2));
      expect(
        before.where(
          (s) =>
              s.color == argb(SceneColors.workerHammerHead) ||
              s.color == argb(SceneColors.workerHammerHeadShadow),
        ),
        hasLength(2),
      );
    });

    test('7.1 / 2.2 hammerUp puts the hammer and the body in place', () async {
      final pixels = await WorkerPixels.of(workerFrame(WorkerPose.hammerUp));
      final expected = <(double, double), Color>{
        (4.5, -16.7): SceneColors.workerHammerHead,
        (6.3, -16.7): SceneColors.workerHammerHeadShadow,
        (5.2, -13.8): SceneColors.workerHammerHandle,
        (4.1, -9.4): SceneColors.workerSkinShadow,
        (-0.8, -9.1): SceneColors.workerPantsShadow,
        (0.9, -9.1): SceneColors.workerPantsShadow,
        // The round end of the arm goes under the vest.
        (2.8, -7.0): SceneColors.workerVestShadow,
      };
      for (final MapEntry(key: (x, y), value: color) in expected.entries) {
        expect(pixels.at(x, y), argb(color), reason: '($x; $y)');
      }
      expect(pixels.alphaAt(3.8, -5.0), 0, reason: 'no arm down');
      expect(pixels.alphaAt(4.5, 0.8), closeTo(0x21, 2));
    });
  });

  group('paintWorker mirrored and bobbing', () {
    const feets = [Offset.zero, Offset(10, 20)];
    const transforms = {#scale, #translate, #transform, #rotate, #skew};

    /// Side by side; path bounds come from the engine in float32, so they
    /// are only that precise.
    void expectSides(Shape actual, Rect expected, String reason) {
      final tolerance = actual.method == #drawPath ? 1e-5 : 1e-9;
      final a = actual.bounds!;
      expect(a.left, closeTo(expected.left, tolerance), reason: reason);
      expect(a.top, closeTo(expected.top, tolerance), reason: reason);
      expect(a.right, closeTo(expected.right, tolerance), reason: reason);
      expect(a.bottom, closeTo(expected.bottom, tolerance), reason: reason);
    }

    /// Same method and paint (color, style, width, cap), call by call.
    void expectSamePaints(List<Shape> actual, List<Shape> expected) {
      expect(actual, hasLength(expected.length));
      for (var i = 0; i < expected.length; i++) {
        final a = actual[i];
        final e = expected[i];
        expect(a.method, e.method, reason: 'call $i');
        expect(a.paint == null, e.paint == null, reason: 'call $i');
        if (e.paint == null) continue;
        expect(a.paint!.color, e.paint!.color, reason: 'call $i');
        expect(a.paint!.style, e.paint!.style, reason: 'call $i');
        expect(a.paint!.strokeWidth, e.paint!.strokeWidth, reason: '$i');
        expect(a.paint!.strokeCap, e.paint!.strokeCap, reason: 'call $i');
      }
    }

    List<Shape> callsFor(
      WorkerPose pose, {
      WorkerFacing facing = WorkerFacing.right,
      double bob = 0,
      Offset feet = Offset.zero,
    }) => spyWorker(
      workerFrame(pose, facing: facing, bob: bob),
      feet: feet,
    ).calls;

    for (final pose in WorkerPose.values) {
      for (final feet in feets) {
        test('7.3 $pose facing left mirrors every call on $feet', () {
          final right = callsFor(pose, feet: feet);
          final left = callsFor(pose, facing: WorkerFacing.left, feet: feet);
          expect(right, isNotEmpty);
          expectSamePaints(left, right);
          for (var i = 0; i < right.length; i++) {
            final r = right[i].bounds;
            if (r == null) {
              expect(left[i].bounds, isNull, reason: 'call $i');
              continue;
            }
            final fx = feet.dx;
            expectSides(
              left[i],
              Rect.fromLTRB(2 * fx - r.right, r.top, 2 * fx - r.left, r.bottom),
              'call $i ${right[i].method}',
            );
          }
        });

        for (final bob in const [-1.6, -0.8]) {
          for (final facing in WorkerFacing.values) {
            test('1.9 $pose $facing with bob $bob rises $bob px on $feet', () {
              final still = callsFor(pose, facing: facing, feet: feet);
              final bobbing = callsFor(
                pose,
                facing: facing,
                bob: bob,
                feet: feet,
              );
              expect(still, isNotEmpty);
              expectSamePaints(bobbing, still);
              for (var i = 0; i < still.length; i++) {
                final s = still[i].bounds;
                if (s == null) {
                  expect(bobbing[i].bounds, isNull, reason: 'call $i');
                  continue;
                }
                expectSides(
                  bobbing[i],
                  s.shift(Offset(0, bob)),
                  'call $i ${still[i].method}',
                );
              }
              // The floor shadow rises too.
              final shadow = bobbing.firstWhere((c) => c.paint != null);
              expect(shadow.method, #drawOval);
              expect(shadow.color, argb(SceneColors.workerShadow));
            });
          }
        }
      }

      test('7.3 / canvas $pose uses no transforms and balances save', () {
        for (final facing in WorkerFacing.values) {
          for (final bob in const [0.0, -1.6]) {
            final calls = callsFor(pose, facing: facing, bob: bob);
            final why = '$facing bob $bob';
            expect(
              calls.where((c) => transforms.contains(c.method)),
              isEmpty,
              reason: why,
            );
            var open = 0;
            for (final c in calls) {
              if (c.method == #save) open++;
              if (c.method == #restore) open--;
              expect(open, greaterThanOrEqualTo(0), reason: why);
            }
            expect(open, 0, reason: why);
            expect(calls.where((c) => c.method == #save), isNotEmpty);
          }
        }
      });

      test('1.9 $pose without bob facing right ignores frame.position', () {
        expectSameCalls(
          spyWorker(workerFrame(pose, position: const Offset(-25, 41))).calls,
          spyWorker(workerFrame(pose)).calls,
        );
      });
    }

    test('7.3 walk facing left has its floor shadow on the left', () {
      final shadow = callsFor(
        WorkerPose.walk,
        facing: WorkerFacing.left,
      ).firstWhere((c) => c.paint != null);
      expect(shadow.method, #drawOval);
      expect(shadow.bounds!.center.dx, closeTo(-1.4 * workerScale, 0.01));
      expect(shadow.bounds!.center.dy, closeTo(0.2 * workerScale, 0.01));
    });

    test('7.3 hammerUp facing left spans x from -7.2 to 4.7 base units', () {
      final body = spyWorker(
        workerFrame(WorkerPose.hammerUp, facing: WorkerFacing.left),
      ).shapes.skip(1).map((s) => s.bounds!);
      final box = body.reduce((a, b) => a.expandToInclude(b));
      expect(box.left, closeTo(-7.2 * workerScale, 0.05));
      expect(box.right, closeTo(4.7 * workerScale, 0.05));
    });

    // Sample points of T11 (arm down) and T12 (arm up), including the
    // shadow-only and the transparent ones.
    const armDownSamples = [
      (-1.4, -1.8), (1.4, -1.8), (-3.8, -4.0), (3.8, -4.0), //
      (-1.5, -6.2), (-1.5, -3.8), (1.5, -6.2), (-1.5, -5.1), //
      (1.5, -5.1), (-1.2, -7.4), (1.2, -7.4), (-0.8, -8.0), //
      (0.9, -8.0), (-1.8, -10.0), (0.0, -11.0), (1.8, -10.0), //
      (-2.0, -9.15), (2.0, -9.15), (1.4, -0.5), (0.0, -13.0), //
      (6.0, -8.0),
    ];
    const armUpSamples = [
      (4.5, -16.7), (6.3, -16.7), (5.2, -13.8), (4.1, -9.4), //
      (-0.8, -9.1), (0.9, -9.1), (2.8, -7.0), (3.8, -5.0),
    ];
    const shadowOnly = (4.5, 0.8);

    for (final pose in WorkerPose.values) {
      test(
        '7.3 $pose facing left is the pixel mirror of facing right',
        () async {
          final right = await WorkerPixels.of(workerFrame(pose));
          final left = await WorkerPixels.of(
            workerFrame(pose, facing: WorkerFacing.left),
          );
          final samples = pose == WorkerPose.hammerUp
              ? armUpSamples
              : armDownSamples;
          for (final (x, y) in samples) {
            expect(left.at(-x, y), right.at(x, y), reason: '($x; $y)');
          }
          final (sx, sy) = shadowOnly;
          expect(right.alphaAt(sx, sy), closeTo(0x21, 2));
          expect(left.alphaAt(-sx, sy), closeTo(0x21, 2));
        },
      );
    }

    test('7.3 facing left swaps light and shadow sides', () async {
      final walk = await WorkerPixels.of(
        workerFrame(WorkerPose.walk, facing: WorkerFacing.left),
      );
      expect(walk.at(1.4, -1.8), argb(SceneColors.workerPants));
      expect(walk.at(-1.4, -1.8), argb(SceneColors.workerPantsShadow));
      expect(walk.at(1.8, -10.0), argb(SceneColors.workerHelmetLight));
      final up = await WorkerPixels.of(
        workerFrame(WorkerPose.hammerUp, facing: WorkerFacing.left),
      );
      expect(up.at(-4.5, -16.7), argb(SceneColors.workerHammerHead));
      expect(up.at(-6.3, -16.7), argb(SceneColors.workerHammerHeadShadow));
    });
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

  group('paintSparkle', () {
    const centers = [Offset.zero, Offset(10, 20)];
    const progresses = [0.0, 0.05 / 0.24, 0.1 / 0.24, 0.17 / 0.24, 1.0];
    const peak = 0.1 / 0.24;

    SpyCanvas spySparkle(Offset center, double progress) {
      final spy = SpyCanvas();
      paintSparkle(spy, center, progress);
      return spy;
    }

    test('2.3 draws one filled yellow path faded by sparkleLook', () {
      for (final center in centers) {
        for (final progress in progresses) {
          final reason = 'center $center, progress $progress';
          final calls = spySparkle(center, progress).calls;
          expect(calls, hasLength(1), reason: reason);
          final call = calls.single;
          expect(call.method, #drawPath, reason: reason);
          expect(call.paint!.style, PaintingStyle.fill, reason: reason);
          final color = call.paint!.color;
          expect(
            color.withValues(alpha: 1).toARGB32(),
            SceneColors.workerSparkle.toARGB32(),
            reason: reason,
          );
          expect(
            color.a,
            closeTo(sparkleLook(progress).opacity, 1 / 255),
            reason: reason,
          );
        }
      }
    });

    test(
      '2.3 alpha is 1 at the start and the peak, 0.5 fading, 0 at the end',
      () {
        double alpha(double progress) =>
            spySparkle(Offset.zero, progress).calls.single.paint!.color.a;
        expect(alpha(0), closeTo(1, 1 / 255));
        expect(alpha(peak), closeTo(1, 1 / 255));
        expect(alpha(0.17 / 0.24), closeTo(0.5, 1 / 255));
        expect(alpha(1), closeTo(0, 1 / 255));
      },
    );

    test('2.3 uses no canvas transforms nor save / restore', () {
      const banned = {
        #save,
        #restore,
        #translate,
        #scale,
        #transform,
        #rotate,
        #skew,
      };
      for (final center in centers) {
        for (final progress in progresses) {
          expect(
            spySparkle(center, progress).calls.map((c) => c.method),
            everyElement(isNot(isIn(banned))),
            reason: 'center $center, progress $progress',
          );
        }
      }
    });

    test(
      '2.3 bounds are a square centered on center, scaled by sparkleLook',
      () {
        for (final center in centers) {
          for (final progress in progresses) {
            final reason = 'center $center, progress $progress';
            final bounds = spySparkle(center, progress).calls.single.bounds!;
            final side = 2 * 4.2 * sparkleLook(progress).scale;
            expect(bounds.center.dx, closeTo(center.dx, 0.01), reason: reason);
            expect(bounds.center.dy, closeTo(center.dy, 0.01), reason: reason);
            expect(bounds.width, closeTo(side, 0.01), reason: reason);
            expect(bounds.height, closeTo(side, 0.01), reason: reason);
          }
        }
        double side(double progress) =>
            spySparkle(Offset.zero, progress).calls.single.bounds!.width;
        expect(side(0), closeTo(4.2, 0.01));
        expect(side(peak), closeTo(10.92, 0.01));
        expect(side(1), closeTo(3.36, 0.01));
      },
    );

    test('2.3 has four points: the diagonals curve in', () {
      const s = 1.3;
      for (final center in centers) {
        final outline = spySparkle(center, peak).calls.single.outline!;
        void expectInside(Offset p, bool inside) => expect(
          outline.contains(center + p * s),
          inside,
          reason: 'center $center, point $p',
        );

        expectInside(Offset.zero, true);
        for (final sx in [-1.0, 1.0]) {
          for (final sy in [-1.0, 1.0]) {
            expectInside(Offset(sx, sy), true);
            expectInside(Offset(sx * 1.6, sy * 1.6), false);
          }
        }
        for (final sign in [-1.0, 1.0]) {
          expectInside(Offset(0, sign * 3.5), true);
          expectInside(Offset(sign * 3.5, 0), true);
        }
      }
    });

    test('sparkleOffset is (13; -15) px from the feet', () {
      expect(sparkleOffset, const Offset(13, -15));
    });
  });

  group('framing: every worker fits 136 px tall and ±92 px wide', () {
    // The building framing (design-system.md) and the "Framing" property of
    // design.md, measured on the bounds of every drawing call. paintWorker
    // and paintSparkle use no canvas transforms (T13, T14), so SpyCanvas
    // bounds are the real ones.
    const maxHeight = 136.0;
    const maxHalfWidth = 92.0;
    const transforms = {#scale, #translate, #transform, #rotate, #skew};
    // Top of the roof workers: the highest bounceY of a construction
    // sequence (`_maxBounceY = 0.05` in sequence_timeline.dart).
    const maxBounceY = 1.05;

    // Corner edges of worker A, computed as the code does (T2-T3): walk
    // top -> P1, stop, walk P1 -> right corner; then right -> P2, stop,
    // P2 -> bottom, bottom -> left corner.
    const top = Offset(0, -41.6);
    const right = Offset(83.2, 0);
    const bottom = Offset(0, 41.6);
    const left = Offset(-83.2, 0);
    final p1 = Offset.lerp(top, right, 0.5)!;
    final p2 = Offset.lerp(right, bottom, 0.55)!;
    double walk(Offset from, Offset to) => (to - from).distance / 36;
    final rightCorner = walk(top, p1) + 1.5 + walk(p1, right);
    final leftCorner =
        rightCorner +
        walk(right, p2) +
        1.5 +
        walk(p2, bottom) +
        walk(bottom, left);
    double wrap(double s) => s % workerLoopSeconds;
    final cornerEdges = {
      WorkerId.groundA: [rightCorner, leftCorner],
      WorkerId.groundB: [
        wrap(rightCorner - groundBOffsetSeconds),
        wrap(leftCorner - groundBOffsetSeconds),
      ],
    };

    test('the corner edges are the planned ones', () {
      expect(rightCorner, closeTo(4.08390, 1e-4));
      expect(leftCorner, closeTo(10.75170, 1e-4));
      expect(cornerEdges[WorkerId.groundB]![0], closeTo(11.50390, 1e-4));
      expect(cornerEdges[WorkerId.groundB]![1], closeTo(3.33170, 1e-4));
    });

    List<WorkerId> visible(BuildingStage stage) => [
      if (stageHasGroundWorkers(stage)) ...[WorkerId.groundA, WorkerId.groundB],
      if (stageHasRoofWorkers(stage)) ...[WorkerId.roof1, WorkerId.roof2],
    ];

    // Feet as the layer draws them (T17), written out here on purpose:
    // ground workers on their position, roof workers raised by the roof
    // height at the highest bounce (the bounce does not move them in x).
    Offset feetOf(BuildingStage stage, WorkerId id, WorkerFrame frame) =>
        id == WorkerId.groundA || id == WorkerId.groundB
        ? frame.position
        : frame.position + Offset(0, -roofWorkerHeight(stage)! * maxBounceY);

    void paintFrame(
      Canvas canvas,
      BuildingStage stage,
      WorkerId id,
      WorkerFrame frame,
    ) {
      final feet = feetOf(stage, id, frame);
      paintWorker(canvas, feet, frame);
      final sparkle = frame.sparkle;
      if (sparkle != null) {
        final dx = frame.facing == WorkerFacing.left
            ? -sparkleOffset.dx
            : sparkleOffset.dx;
        paintSparkle(canvas, feet + Offset(dx, sparkleOffset.dy), sparkle);
      }
    }

    /// The union of every drawing call of [stage] over all the instants and
    /// still frames, checking on the way that each measurement is valid.
    Rect measure(BuildingStage stage) {
      final ids = visible(stage);
      final instants = [
        for (var k = 0; k <= 1483; k++) k / 100,
        for (final id in ids)
          for (final edge in cornerEdges[id] ?? const <double>[]) ...[
            edge - 0.001,
            edge + 0.001,
          ],
      ];
      Rect? box;
      void measureCanvas(SpyCanvas spy, String why) {
        expect(
          spy.calls.where((c) => transforms.contains(c.method)),
          isEmpty,
          reason: why,
        );
        for (final shape in spy.shapes) {
          expect(shape.bounds, isNotNull, reason: why);
          box = box == null
              ? shape.bounds!
              : box!.expandToInclude(shape.bounds!);
        }
      }

      for (final s in instants) {
        final spy = SpyCanvas();
        for (final id in ids) {
          paintFrame(spy, stage, id, workerFrameAt(id, s));
        }
        measureCanvas(spy, '$stage at $s');
      }
      final still = SpyCanvas();
      for (final id in ids) {
        paintFrame(still, stage, id, workerStillFrame(id));
      }
      measureCanvas(still, '$stage still');
      return box!;
    }

    // Planned highest drawing per stage: roof worker 1 at Q1 with the arm
    // up (roofWorkerHeight * 1.05 + 15.2 + 17.7 * 1.35) in stages 4-6; a
    // ground worker at the top corner (41.6 + 11.95 * 1.35) in stages 0-3.
    const plannedHeight = {
      BuildingStage.plotMarked: 57.7325,
      BuildingStage.excavation: 57.7325,
      BuildingStage.foundations: 57.7325,
      BuildingStage.structure: 57.7325,
      BuildingStage.lowerFloors: 97.895,
      BuildingStage.upperFloors: 131.495,
      BuildingStage.roofAndGlass: 127.295,
    };

    for (final MapEntry(key: stage, value: planned) in plannedHeight.entries) {
      test('4.1 / 7.2 $stage fits the framing and reaches the worst case', () {
        final box = measure(stage);
        expect(-box.top, lessThanOrEqualTo(maxHeight), reason: 'height');
        expect(-box.top, closeTo(planned, 0.05), reason: 'height');
        expect(box.left, greaterThanOrEqualTo(-maxHalfWidth), reason: 'left');
        expect(box.right, lessThanOrEqualTo(maxHalfWidth), reason: 'right');
        // A worker reaching the right corner facing right, and the left
        // corner facing left, 1 ms before the edge: its floor shadow.
        expect(box.right, inInclusiveRange(90.99, 91.04), reason: 'right');
        expect(box.left, inInclusiveRange(-91.04, -90.99), reason: 'left');
      });
    }
  });
}
