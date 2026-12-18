import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stage_picture_component.dart';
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
  late List<BuildingStage> painted;

  /// A painter that records the stages it is asked for and draws a dot.
  void spyPainter(Canvas canvas, BuildingStage stage) {
    painted.add(stage);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1, 1), Paint());
  }

  setUp(() => painted = []);

  test('1.1 records the stage on the first render and draws it', () {
    final c = StagePictureComponent(
      stage: BuildingStage.structure,
      painter: spyPainter,
    );
    expect(painted, isEmpty);
    final canvas = SpyCanvas();
    c.render(canvas);
    expect(painted, [BuildingStage.structure]);
    expect(canvas.pictures, hasLength(1));
    expect(
      identical(canvas.pictures.single, c.pictures[BuildingStage.structure]),
      isTrue,
    );

    c.show(BuildingStage.lowerFloors);
    c.render(canvas);
    expect(painted, [BuildingStage.structure, BuildingStage.lowerFloors]);
    expect(
      identical(canvas.pictures.last, c.pictures[BuildingStage.lowerFloors]),
      isTrue,
    );
    expect(identical(canvas.pictures.first, canvas.pictures.last), isFalse);
    c.onRemove();
  });

  test('1.1 records each stage once and reuses its picture', () {
    final c = StagePictureComponent(
      stage: BuildingStage.structure,
      painter: spyPainter,
    );
    final canvas = SpyCanvas();
    for (final stage in [
      BuildingStage.structure,
      BuildingStage.lowerFloors,
      BuildingStage.structure,
    ]) {
      c.show(stage);
      for (var i = 0; i < 3; i++) {
        c.render(canvas);
      }
    }
    expect(painted, [BuildingStage.structure, BuildingStage.lowerFloors]);
    expect(identical(canvas.pictures.first, canvas.pictures.last), isTrue);

    c
      ..show(BuildingStage.upperFloors)
      ..show(BuildingStage.roofAndGlass);
    expect(c.pictures.containsKey(BuildingStage.upperFloors), isFalse);
    c.onRemove();
  });

  test('5.2 (support) draws nothing without a stage', () {
    final c = StagePictureComponent(painter: spyPainter);
    final canvas = SpyCanvas();
    c.render(canvas);
    expect(canvas.calls, isEmpty);
    expect(painted, isEmpty);

    c.show(BuildingStage.plotMarked);
    c.render(canvas);
    expect(painted, [BuildingStage.plotMarked]);
    expect(canvas.pictures, hasLength(1));

    c.show(null);
    final after = SpyCanvas();
    c.render(after);
    expect(after.calls, isEmpty);
    c.onRemove();
  });

  test('disposes every picture on remove', () {
    final c = StagePictureComponent(
      stage: BuildingStage.structure,
      painter: spyPainter,
    );
    final canvas = SpyCanvas();
    c.render(canvas);
    c
      ..show(BuildingStage.lowerFloors)
      ..render(canvas);
    final recorded = c.pictures.values.toList();
    expect(recorded, hasLength(2));

    c.onRemove();

    for (final p in recorded) {
      expect(p.debugDisposed, isTrue);
    }
    expect(c.pictures, isEmpty);
  });
}
