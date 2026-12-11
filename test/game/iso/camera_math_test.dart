import 'dart:math';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/map_config.dart';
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

  group('worldToScreen', () {
    const viewCenter = Point<double>(0, 256);

    test('the camera center goes to the screen center at any zoom', () {
      for (final zoom in zooms) {
        final view = CameraView(center: viewCenter, zoom: zoom);
        expect(
          worldToScreen(viewCenter, view, screenCenter),
          isPointCloseTo(200, 400),
          reason: 'zoom $zoom',
        );
      }
    });

    test('multiplies the world offset by the zoom from the screen center', () {
      const point = Point<double>(-32, 112);
      const expected = [
        (zoom: 1.0, screen: Point<double>(168, 256)),
        (zoom: 0.5, screen: Point<double>(184, 328)),
        (zoom: 2.0, screen: Point<double>(136, 112)),
        (zoom: 2.5, screen: Point<double>(120, 40)),
      ];
      for (final (:zoom, :screen) in expected) {
        final view = CameraView(center: viewCenter, zoom: zoom);
        expect(
          worldToScreen(point, view, screenCenter),
          isPointCloseTo(screen.x, screen.y),
          reason: 'zoom $zoom',
        );
      }
    });

    const roundTripZooms = [0.5, 1.0, 1.7, 2.5];

    test('screenToWorld undoes worldToScreen', () {
      const worldPoints = [
        Point<double>(0, 256),
        Point<double>(-32, 112),
        Point<double>(5000, -3000), // off screen
      ];
      for (final zoom in roundTripZooms) {
        final view = CameraView(center: viewCenter, zoom: zoom);
        for (final p in worldPoints) {
          expect(
            screenToWorld(
              worldToScreen(p, view, screenCenter),
              view,
              screenCenter,
            ),
            isPointCloseTo(p.x, p.y),
            reason: 'zoom $zoom, point $p',
          );
        }
      }
    });

    test('worldToScreen undoes screenToWorld', () {
      const screenPoints = [
        Point<double>(0, 0),
        Point<double>(200, 400),
        Point<double>(-500, 1200),
      ];
      for (final zoom in roundTripZooms) {
        final view = CameraView(center: viewCenter, zoom: zoom);
        for (final s in screenPoints) {
          expect(
            worldToScreen(
              screenToWorld(s, view, screenCenter),
              view,
              screenCenter,
            ),
            isPointCloseTo(s.x, s.y),
            reason: 'zoom $zoom, point $s',
          );
        }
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

  group('anchoredView keeps the center inside the map', () {
    test('a zoom-out pinch past the top edge stops at the edge', () {
      final view = anchoredView(
        anchorWorld: const Point(0, 0),
        focalScreen: const Point(200, 600),
        screenCenter: screenCenter,
        zoom: 0.5,
      ); // unclamped center would be (0, -400)

      expect(view.center, isPointCloseTo(0, 0));
      expect(view.zoom, 0.5);
    });

    test('an exaggerated drag stops at the map corner', () {
      const start = CameraView(center: Point(0, 256), zoom: 0.5);
      final anchor = screenToWorld(screenCenter, start, screenCenter);

      final view = anchoredView(
        anchorWorld: anchor,
        focalScreen: const Point(-4800, 400), // finger moved 5000 px left
        screenCenter: screenCenter,
        zoom: 0.5,
      ); // unclamped center would be (10000, 256)

      expect(view.center, isPointCloseTo(512, 256));
      expect(worldToTile(view.center), isPointCloseTo(16, 0));
    });
  });

  group('zoomAfterScroll', () {
    test('scrolling up zooms in and scrolling down zooms out', () {
      expect(zoomAfterScroll(1, -100), closeTo(1.1618, 1e-4));
      expect(zoomAfterScroll(1, 100), closeTo(0.8607, 1e-4));
    });

    test('the wheel never takes the camera zoom out of range', () {
      CameraView wheel(double zoom, double dy) => anchoredView(
        anchorWorld: const Point(0, 256),
        focalScreen: screenCenter,
        screenCenter: screenCenter,
        zoom: zoomAfterScroll(zoom, dy),
      );

      expect(wheel(2.5, -100).zoom, 2.5);
      expect(wheel(0.5, 100).zoom, 0.5);
    });

    test('does not limit by itself and keeps the zoom without scroll', () {
      expect(zoomAfterScroll(2.5, -100), closeTo(2.9046, 1e-4));
      expect(zoomAfterScroll(1.3, 0), 1.3);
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

  group('centeredOnPlot', () {
    test('6.6 centers on the middle of the 2x2 plot, zoom unchanged', () {
      final view = centeredOnPlot(const Plot(4, 7), 1.7);

      expect(view.center, isPointCloseTo(-96, 208));
      expect(view.zoom, equals(1.7));
    });

    test('6.6 plots in the valid corners', () {
      final first = centeredOnPlot(const Plot(0, 0), 0.5);
      final last = centeredOnPlot(const Plot(14, 14), 2.5);

      expect(first.center, isPointCloseTo(0, 32));
      expect(first.zoom, equals(0.5));
      expect(last.center, isPointCloseTo(0, 480));
      expect(last.zoom, equals(2.5));
    });

    test('6.6 keeps the center inside the map', () {
      final view = centeredOnPlot(const Plot(-4, 19), MapConfig.initialZoom);

      expect(view.center, isPointCloseTo(-512, 256));
      expect(view.zoom, equals(MapConfig.initialZoom));
    });
  });
}
