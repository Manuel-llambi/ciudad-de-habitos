import 'dart:ui';

import 'package:ciudad_de_habitos/game/building/stages/stage_shapes.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  group('paintFence', () {
    late List<Shape> shapes;

    setUp(() {
      final canvas = SpyCanvas();
      paintFence(canvas);
      shapes = canvas.shapes.toList();
    });

    test('uses only the fence material, fill only', () {
      final allowed = {
        SceneColors.cream,
        SceneColors.fenceShadow,
        SceneColors.orange,
        SceneColors.fenceCapShadow,
      }.map(argb).toSet();
      expect(shapes, isNotEmpty);
      for (final s in shapes) {
        expect(allowed, contains(s.color), reason: '${s.paint!.color}');
        expect(s.paint!.style, PaintingStyle.fill);
      }
      expect(shapes.map((s) => s.color).toSet(), allowed);
    });

    test('is the back sides then the front sides', () {
      final all = SpyCanvas();
      paintFence(all);
      final parts = SpyCanvas();
      paintFenceBack(parts);
      paintFenceFront(parts);
      expectSameCalls(all.calls, parts.calls);
      final back = SpyCanvas();
      paintFenceBack(back);
      // Back sides stay behind the footprint: none reaches its front half.
      for (final s in back.shapes) {
        expect(s.bounds!.bottom, lessThanOrEqualTo(0.01), reason: '$s');
      }
    });

    test('surrounds the lot on its four sides, inside x -64..64', () {
      final union = shapes
          .map((s) => s.bounds!)
          .reduce((a, b) => a.expandToInclude(b));
      expect(union.left, lessThanOrEqualTo(-56));
      expect(union.right, greaterThanOrEqualTo(56));
      expect(union.bottom, greaterThanOrEqualTo(24));
      expect(shapes.any((s) => s.bounds!.bottom <= -16), isTrue);
      for (final s in shapes) {
        expect(s.bounds!.left, greaterThanOrEqualTo(-64), reason: '$s');
        expect(s.bounds!.right, lessThanOrEqualTo(64), reason: '$s');
      }
    });
  });

  test('paintStripedLot draws the whole diamond and its stripes', () {
    final canvas = SpyCanvas();
    paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe);
    final shapes = canvas.shapes.toList();
    expect(shapes.first.color, argb(SceneColors.soil));
    expect(shapes.first.bounds, const Rect.fromLTRB(-64, -32, 64, 32));
    expect(shapes.skip(1).map((s) => s.color).toSet(), {
      argb(SceneColors.soilStripe),
    });
  });

  test('the building footprint corners on screen', () {
    void near(Offset a, Offset b) {
      expect(a.dx, closeTo(b.dx, 0.01), reason: '$a vs $b');
      expect(a.dy, closeTo(b.dy, 0.01), reason: '$a vs $b');
    }

    near(tile(footprintMin, footprintMin), const Offset(0, -25.6));
    near(tile(footprintMax, footprintMin), const Offset(41.6, -4.8));
    near(tile(footprintMax, footprintMax), const Offset(0, 16));
    near(tile(footprintMin, footprintMax), const Offset(-41.6, -4.8));
  });

  group('paintGlassWindows', () {
    late List<Shape> glass;
    late List<Shape> open;

    setUp(() {
      final a = SpyCanvas();
      paintGlassWindows(a, 5);
      glass = a.shapes.toList();
      final b = SpyCanvas();
      paintOpenWindows(b, 5);
      open = b.shapes.toList();
    });

    List<Rect> boundsOf(List<Shape> list, Color c) => [
      for (final x in list)
        if (x.color == argb(c)) x.bounds!,
    ];

    void expectSameRects(List<Rect> a, List<Rect> b) {
      expect(a, hasLength(b.length));
      for (var i = 0; i < a.length; i++) {
        expect(a[i].left, closeTo(b[i].left, 0.01));
        expect(a[i].top, closeTo(b[i].top, 0.01));
        expect(a[i].right, closeTo(b[i].right, 0.01));
        expect(a[i].bottom, closeTo(b[i].bottom, 0.01));
      }
    }

    test('frames fill the open window holes exactly', () {
      expectSameRects(
        boundsOf(glass, SceneColors.cream),
        boundsOf(open, SceneColors.windowOpenLight),
      );
      expectSameRects(
        boundsOf(glass, SceneColors.glassFrameShadow),
        boundsOf(open, SceneColors.windowOpenShadow),
      );
    });

    test('glass inside a frame, reflection inside a glass', () {
      for (final (pane, frame) in [
        (SceneColors.glassLight, SceneColors.cream),
        (SceneColors.glassShadow, SceneColors.glassFrameShadow),
      ]) {
        final frames = boundsOf(glass, frame);
        final panes = boundsOf(glass, pane);
        expect(panes, isNotEmpty);
        for (final p in panes) {
          expect(frames.any((f) => rectContains(f, p, 0.01)), isTrue);
        }
      }
      final panes = [
        ...boundsOf(glass, SceneColors.glassLight),
        ...boundsOf(glass, SceneColors.glassShadow),
      ];
      final reflections = boundsOf(glass, SceneColors.glassReflection);
      expect(reflections, isNotEmpty);
      for (final r in reflections) {
        expect(panes.any((p) => rectContains(p, r, 0.01)), isTrue);
      }
    });
  });
}
