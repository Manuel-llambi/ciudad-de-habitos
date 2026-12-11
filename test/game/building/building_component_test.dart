import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records every call; keeps the pictures passed to `drawPicture`.
class SpyCanvas implements Canvas {
  final List<Invocation> calls = [];
  final List<Picture> pictures = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    if (invocation.memberName == #drawPicture) {
      pictures.add(invocation.positionalArguments.first as Picture);
    }
    return null;
  }
}

void main() {
  BuildingComponent building() => BuildingComponent(
    plot: const Plot(6, 7),
    stage: BuildingStage.plotMarked,
  );

  test('stands on the center of the plot diamond', () {
    final b = building();
    expect(b.position, Vector2(-32, 240));
    expect(b.plot, const Plot(6, 7));
    expect(b.stage, BuildingStage.plotMarked);
  });

  group('depth', () {
    late DecorPictures pictures;

    setUp(() => pictures = DecorPictures());
    tearDown(() => pictures.dispose());

    DecorComponent tree(double x, double y) =>
        DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures);

    test('sorts by the plot center, between decor behind and in front', () {
      final b = building();
      expect(b.priority, 15000);
      expect(tree(8, 8).priority, greaterThan(b.priority));
      expect(tree(6, 7).priority, lessThan(b.priority));
    });
  });

  test('draws nothing before loading', () {
    final b = building();
    expect(b.picture, isNull);
    final canvas = SpyCanvas();
    b.render(canvas);
    expect(canvas.calls, isEmpty);
  });

  test('records its picture once and draws that same picture', () async {
    final b = building();
    await b.onLoad();
    final recorded = b.picture;
    expect(recorded, isNotNull);

    final canvas = SpyCanvas();
    for (var i = 0; i < 3; i++) {
      b.render(canvas);
    }
    expect(canvas.pictures, hasLength(3));
    for (final drawn in canvas.pictures) {
      expect(identical(drawn, recorded), isTrue);
    }
    expect(identical(b.picture, recorded), isTrue);

    b.onRemove();
  });

  test('disposes its picture on remove', () async {
    final b = building();
    await b.onLoad();
    final recorded = b.picture!;

    b.onRemove();

    expect(recorded.debugDisposed, isTrue);
    expect(b.picture, isNull);
  });
}
