import 'dart:math';
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';

import 'dart:math' as math;

import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/crane_component.dart';
import 'package:ciudad_de_habitos/game/building/workers_component.dart';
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

/// Mounts [building] in an empty [FlameGame] and waits until it is added.
Future<BuildingComponent> mountBuilding(
  WidgetTester tester,
  BuildingComponent building,
) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  game.add(building);
  await tester.runAsync(game.ready);
  return building;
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
    // inaugurated has no crane and no workers: the stage picture is its
    // only child.
    final b = await mountBuilding(
      tester,
      BuildingComponent(
        plot: const Plot(6, 7),
        stage: BuildingStage.inaugurated,
      ),
    );

    expect(b.children.toList(), [b.stagePicture]);
    expect(b.stagePicture.position, Vector2.zero());

    final canvas = SpyCanvas();
    for (final stage in BuildingStage.values) {
      b.showStage(stage);
      expect(() => b.stagePicture.render(canvas), returnsNormally);
    }
    expect(canvas.pictures, hasLength(BuildingStage.values.length));
  });

  group('bounce', () {
    void near(Vector2 actual, double x, double y) {
      expect(actual.x, closeTo(x, 0.001), reason: '$actual');
      expect(actual.y, closeTo(y, 0.001), reason: '$actual');
    }

    testWidgets('2.1 scales the stage picture from the plot center', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.setBounce(1.012, 1.05);
      final picture = b.stagePicture;
      expect(picture.scale, Vector2(1.012, 1.05));
      near(picture.absolutePositionOf(Vector2(0, 0)), -32, 240);
      near(picture.absolutePositionOf(Vector2(0, -100)), -32, 135);
      near(picture.absolutePositionOf(Vector2(50, -100)), 18.6, 135);
    });

    testWidgets('2.1 only the picture bounces, not the container', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.setBounce(1.012, 1.05);
      expect(b.scale, Vector2(1, 1));
      expect(b.position, Vector2(-32, 240));
      expect(b.priority, 15000);
    });

    testWidgets('2.1 the bounce survives a stage change', (tester) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      final picture = b.stagePicture;
      b
        ..setBounce(1.012, 1.05)
        ..showStage(BuildingStage.lowerFloors);
      expect(identical(b.stagePicture, picture), isTrue);
      expect(b.stagePicture.scale, Vector2(1.012, 1.05));
    });

    testWidgets('2.5 (support) back to its normal size', (tester) async {
      final b = await mountBuilding(tester, building());
      b
        ..setBounce(1.012, 1.05)
        ..setBounce(1, 1);
      expect(b.stagePicture.scale == Vector2(1, 1), isTrue);
      near(b.stagePicture.absolutePositionOf(Vector2(0, -100)), -32, 140);
    });
  });

  group('crane', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    List<CraneComponent> cranesOf(BuildingComponent b) =>
        b.children.whereType<CraneComponent>().toList();

    testWidgets('6.3 only structure, lower and upper floors have a crane', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      for (final stage in [null, ...BuildingStage.values]) {
        b.showStage(stage);
        await settle(tester, b);
        final expected = stageHasCrane(stage) ? 1 : 0;
        expect(cranesOf(b), hasLength(expected), reason: '$stage');
        expect(b.crane == null, expected == 0, reason: '$stage');
      }
    });

    testWidgets('6.3 a crane from the start, or none', (tester) async {
      final withCrane = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.lowerFloors,
        ),
      );
      expect(cranesOf(withCrane), hasLength(1));
      expect(withCrane.crane, isNotNull);

      final without = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.roofAndGlass,
        ),
      );
      expect(cranesOf(without), isEmpty);
      expect(without.crane, isNull);
    });

    testWidgets('6.3 the same crane from structure to upper floors', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      final crane = b.crane!;
      b.setBoomAngle(12);
      for (final stage in [
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        expect(identical(b.crane, crane), isTrue, reason: '$stage');
        expect(b.crane!.jib.angle, closeTo(12 * math.pi / 180, 1e-9));
      }
      b.showStage(BuildingStage.roofAndGlass);
      await settle(tester, b);
      expect(b.crane, isNull);
      b.showStage(BuildingStage.upperFloors);
      await settle(tester, b);
      expect(identical(b.crane, crane), isFalse);
      expect(b.crane!.jib.angle, 0);
    });

    testWidgets('6.4 (support) setBoomAngle turns the jib, or does nothing', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      for (final stage in [
        null,
        BuildingStage.plotMarked,
        BuildingStage.roofAndGlass,
      ]) {
        b.showStage(stage);
        await settle(tester, b);
        final before = b.children.length;
        expect(() => b.setBoomAngle(12), returnsNormally);
        await settle(tester, b);
        expect(b.children.length, before);
      }
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      b.setBoomAngle(12);
      expect(b.crane!.jib.angle, closeTo(12 * math.pi / 180, 1e-9));
    });

    testWidgets('the crane is drawn before the stage and does not bounce', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      final order = b.children.toList();
      expect(order.indexOf(b.crane!), lessThan(order.indexOf(b.stagePicture)));
      final before = b.crane!.absolutePositionOf(Vector2(0, -100));
      b.setBounce(1.012, 1.05);
      expect(b.crane!.scale, Vector2(1, 1));
      expect(b.crane!.absolutePositionOf(Vector2(0, -100)), before);
    });
  });

  group('workers', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    List<WorkersComponent> workersOf(BuildingComponent b) =>
        b.children.whereType<WorkersComponent>().toList();

    bool hasWorkers(BuildingStage? stage) =>
        stage != null && stage != BuildingStage.inaugurated;

    testWidgets('6.1 / 6.2 workers from plot marked to roof and glass', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      for (final stage in [null, ...BuildingStage.values]) {
        b.showStage(stage);
        await settle(tester, b);
        final expected = hasWorkers(stage) ? 1 : 0;
        expect(workersOf(b), hasLength(expected), reason: '$stage');
        expect(b.workers == null, expected == 0, reason: '$stage');
      }
    });

    testWidgets('6.1 / 6.2 workers from the start, or none', (tester) async {
      final withWorkers = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.excavation,
        ),
      );
      expect(workersOf(withWorkers), hasLength(1));
      expect(withWorkers.workers, isNotNull);

      final without = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.inaugurated,
        ),
      );
      expect(workersOf(without), isEmpty);
      expect(without.workers, isNull);
    });

    testWidgets('6.1 the same loop goes on between stages', (tester) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      final game = b.findGame()!;
      final workers = b.workers!;
      game.update(0.3);
      b.showStage(BuildingStage.lowerFloors);
      await settle(tester, b);
      game.update(0.3);
      expect(identical(b.workers, workers), isTrue);
      expect(b.workers!.pose, WorkerPose.b);

      b.showStage(BuildingStage.inaugurated);
      await settle(tester, b);
      expect(b.workers, isNull);
      b.showStage(BuildingStage.roofAndGlass);
      await settle(tester, b);
      expect(identical(b.workers, workers), isFalse);
      expect(b.workers!.pose, WorkerPose.a);
    });

    testWidgets('6.5 the workers stay in place after 10 s', (tester) async {
      final b = await mountBuilding(tester, building());
      final game = b.findGame()!;
      for (var i = 0; i < 100; i++) {
        game.update(0.1);
      }
      expect(b.workers!.position, Vector2.zero());
    });

    testWidgets('drawn after the stage and the crane, without bounce', (
      tester,
    ) async {
      final b = await mountBuilding(tester, building());
      expect(b.children.toList(), [b.stagePicture, b.workers]);

      b.showStage(BuildingStage.structure);
      await settle(tester, b);
      expect(b.children.toList(), [b.crane, b.stagePicture, b.workers]);

      final before = b.workers!.absolutePositionOf(Vector2(0, -100));
      b.setBounce(1.012, 1.05);
      expect(b.workers!.scale, Vector2(1, 1));
      expect(b.workers!.absolutePositionOf(Vector2(0, -100)), before);
    });
  });

  group('reduce motion', () {
    Future<void> settle(WidgetTester tester, BuildingComponent b) =>
        tester.runAsync(b.findGame()!.ready);

    testWidgets('8.2 reaches the current workers and the new ones', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(
          plot: const Plot(6, 7),
          stage: BuildingStage.structure,
        ),
      );
      b.reduceMotion = true;
      expect(b.workers!.reduceMotion, isTrue);

      final old = b.workers;
      b.showStage(BuildingStage.inaugurated);
      await settle(tester, b);
      b.showStage(BuildingStage.roofAndGlass);
      await settle(tester, b);
      expect(identical(b.workers, old), isFalse);
      expect(b.workers!.reduceMotion, isTrue);
    });

    testWidgets('8.2 an empty plot passes it to its first workers', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(plot: const Plot(6, 7)),
      );
      b.reduceMotion = true;
      b.showStage(BuildingStage.plotMarked);
      await settle(tester, b);
      expect(b.workers!.reduceMotion, isTrue);
    });

    testWidgets('8.2 turned off, new workers are born without it', (
      tester,
    ) async {
      final b = await mountBuilding(
        tester,
        BuildingComponent(plot: const Plot(6, 7)),
      );
      b.reduceMotion = true;
      b.reduceMotion = false;
      b.showStage(BuildingStage.plotMarked);
      await settle(tester, b);
      expect(b.workers!.reduceMotion, isFalse);
    });
  });
}
