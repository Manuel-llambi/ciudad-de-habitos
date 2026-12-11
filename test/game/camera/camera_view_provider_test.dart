import 'dart:math';

import 'package:ciudad_de_habitos/game/camera/camera_view_provider.dart';
import 'package:ciudad_de_habitos/game/iso/camera_math.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test());

  test('starts at the map center with the initial zoom', () {
    final view = container.read(cameraViewProvider);

    // tileToWorld(Point(8, 8)): neither the map corner (0, 0) nor the raw
    // tile (8, 8).
    expect(view.center, const Point<double>(0, 256));
    expect(view.zoom, 1);
  });

  test('set replaces the view and notifies listeners once', () {
    final notified = <CameraView>[];
    container.listen<CameraView>(
      cameraViewProvider,
      (_, next) => notified.add(next),
    );
    const view = CameraView(center: Point(10, 20), zoom: 2);

    container.read(cameraViewProvider.notifier).set(view);

    expect(container.read(cameraViewProvider), same(view));
    expect(notified, hasLength(1));
    expect(notified.single, same(view));
  });
}
