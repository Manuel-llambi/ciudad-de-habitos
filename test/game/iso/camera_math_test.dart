import 'dart:math';

import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:flutter_test/flutter_test.dart';

import 'point_matchers.dart';

void main() {
  group('clampToMap', () {
    test('leaves a point inside the map unchanged', () {
      expect(clampToMap(const Point(0, 256)), isPointCloseTo(0, 256));
      expect(clampToMap(const Point(100, 200)), isPointCloseTo(100, 200));
    });

    test('leaves the four diamond corners unchanged (inclusive edge)', () {
      expect(clampToMap(const Point(0, 0)), isPointCloseTo(0, 0));
      expect(clampToMap(const Point(512, 256)), isPointCloseTo(512, 256));
      expect(clampToMap(const Point(-512, 256)), isPointCloseTo(-512, 256));
      expect(clampToMap(const Point(0, 512)), isPointCloseTo(0, 512));
    });

    test('brings points outside the map back to its edge', () {
      expect(clampToMap(const Point(1000, 256)), isPointCloseTo(512, 256));
      expect(clampToMap(const Point(0, -100)), isPointCloseTo(0, 0));
    });

    test('limits every side of the map', () {
      expect(clampToMap(const Point(-1000, 256)), isPointCloseTo(-512, 256));
      expect(clampToMap(const Point(0, 900)), isPointCloseTo(0, 512));
    });
  });

  const screenCenter = Point<double>(200, 400);
  const zooms = [0.5, 1.0, 2.5];

  group('screenToWorld', () {
    test('the screen center shows the camera center', () {
      for (final zoom in zooms) {
        final view = CameraView(center: const Point(0, 256), zoom: zoom);
        expect(
          screenToWorld(screenCenter, view, screenCenter),
          isPointCloseTo(0, 256),
          reason: 'zoom $zoom',
        );
      }
    });
  });

  group('anchoredView', () {
    test('keeps the anchor world point under the focal point', () {
      const anchor = Point<double>(0, 256);
      const focal = Point<double>(300, 400);
      for (final zoom in zooms) {
        final view = anchoredView(
          anchorWorld: anchor,
          focalScreen: focal,
          screenCenter: screenCenter,
          zoom: zoom,
        );
        expect(view.zoom, zoom, reason: 'zoom $zoom');
        expect(
          screenToWorld(focal, view, screenCenter),
          isPointCloseTo(anchor.x, anchor.y),
          reason: 'zoom $zoom',
        );
      }
    });

    test('divides the focal offset by the zoom', () {
      final view = anchoredView(
        anchorWorld: const Point(0, 256),
        focalScreen: const Point(300, 400),
        screenCenter: screenCenter,
        zoom: 2,
      );
      expect(view.center, isPointCloseTo(-50, 256));
    });

    test('a one-finger drag moves the center by (-dx / z, -dy / z)', () {
      const start = CameraView(center: Point(0, 256), zoom: 2);
      final anchor = screenToWorld(const Point(100, 100), start, screenCenter);

      // Finger moved (dx, dy) = (30, -20).
      final view = anchoredView(
        anchorWorld: anchor,
        focalScreen: const Point(130, 80),
        screenCenter: screenCenter,
        zoom: 2,
      );

      expect(view.center, isPointCloseTo(-15, 266));
    });

    test('the pinch zoom is the start zoom times the scale, limited', () {
      CameraView pinch(double startZoom, double scale) => anchoredView(
        anchorWorld: const Point(0, 256),
        focalScreen: const Point(300, 400),
        screenCenter: screenCenter,
        zoom: startZoom * scale,
      );

      expect(pinch(1, 1.8).zoom, closeTo(1.8, 1e-9));
      expect(pinch(2, 5).zoom, 2.5);
      expect(pinch(1, 0.1).zoom, 0.5);
    });

    test('anchors with the limited zoom, not the requested one', () {
      const anchor = Point<double>(0, 256);
      const focal = Point<double>(300, 400);
      final view = anchoredView(
        anchorWorld: anchor,
        focalScreen: focal,
        screenCenter: screenCenter,
        zoom: 2.0 * 5, // requested 10, limited to 2.5
      );

      expect(view.center, isPointCloseTo(-40, 256));
      expect(
        screenToWorld(focal, view, screenCenter),
        isPointCloseTo(anchor.x, anchor.y),
      );
    });
  });

  group('clampZoom', () {
    test('limits the zoom to 0.5x..2.5x', () {
      expect(clampZoom(3), 2.5);
      expect(clampZoom(2.5), 2.5);
      expect(clampZoom(0.2), 0.5);
      expect(clampZoom(0.5), 0.5);
      expect(clampZoom(1.7), 1.7);
    });

    test('turns zero or negative zoom into the minimum', () {
      expect(clampZoom(0), 0.5);
      expect(clampZoom(-1), 0.5);
    });
  });
}
