import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_component.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:flame/game.dart';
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

  test('1.1 holds its stage in the stage picture, also before mounting', () {
    final b = BuildingComponent(
      plot: const Plot(6, 7),
      stage: BuildingStage.structure,
    );
    expect(b.stage, BuildingStage.structure);
    expect(b.stagePicture.stage, BuildingStage.structure);
    b.showStage(BuildingStage.lowerFloors);
    expect(b.stage, BuildingStage.lowerFloors);
    expect(b.stagePicture.stage, BuildingStage.lowerFloors);
  });

  test('1.3 / 1.5 same position and depth for any stage', () {
    for (final initial in [null, BuildingStage.inaugurated]) {
      final b = BuildingComponent(plot: const Plot(6, 7), stage: initial);
      expect(b.position, Vector2(-32, 240));
      expect(b.priority, 15000);
      expect(b.stage, initial);
      for (final stage in BuildingStage.values) {
        b.showStage(stage);
        expect(b.position, Vector2(-32, 240));
        expect(b.priority, 15000);
      }
    }
  });

  testWidgets('1.1 mounted, its only child is the stage picture at (0, 0)', (
    tester,
  ) async {
    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() => game.loaded);
    final b = building();
    game.add(b);
    await tester.runAsync(game.ready);

    expect(b.children.toList(), [b.stagePicture]);
    expect(b.stagePicture.position, Vector2.zero());

    final canvas = SpyCanvas();
    for (final stage in BuildingStage.values) {
      b.showStage(stage);
      expect(() => b.stagePicture.render(canvas), returnsNormally);
    }
    expect(canvas.pictures, hasLength(BuildingStage.values.length));
  });
}
