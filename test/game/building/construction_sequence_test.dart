import 'dart:math' as math;

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/building_component.dart';
import 'package:ciudad_de_habitos/game/building/confetti_component.dart';
import 'package:ciudad_de_habitos/game/building/construction_sequence.dart';
import 'package:ciudad_de_habitos/game/building/crane_component.dart';
import 'package:ciudad_de_habitos/game/building/dust_cloud_component.dart';
import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:ciudad_de_habitos/game/building/truck_component.dart';
import 'package:ciudad_de_habitos/game/building/truck_route.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

const plot = Plot(7, 7);

/// The truck's travel time (V) for [plot], the middle of the map: 2.35 s.
final travel = truckRouteFor(plot).travelTime;

/// Seconds that [kind] lasts in full on [plot].
double lengthOf(StageTransition kind) =>
    sequenceLength(kind, SequenceStyle.full, travel: travel).inMicroseconds /
    Duration.microsecondsPerSecond;

/// A building that records the stages it is asked to show.
class SpyBuilding extends BuildingComponent {
  SpyBuilding({super.stage, super.plot = const Plot(7, 7)});

  final shown = <BuildingStage?>[];

  @override
  void showStage(BuildingStage? stage) {
    shown.add(stage);
    super.showStage(stage);
  }
}

/// A sequence running in its own game. The engine is paused, so only
/// [step] moves its time.
class Scene {
  Scene(this.game, this.building, this.sequence);

  final FlameGame game;
  final SpyBuilding building;
  final ConstructionSequence sequence;

  /// Seconds played, added up step by step like the sequence does, so both
  /// cross every threshold in the same step.
  double t = 0;

  void step([double dt = 0.01]) {
    game.update(dt);
    t += dt;
  }

  /// Plays until [seconds], to the nearest step.
  void playTo(double seconds, {double dt = 0.01}) {
    while (t < seconds - dt / 2) {
      step(dt);
    }
  }

  /// Plays up to the step that crosses [seconds].
  void playPast(double seconds) {
    while (t < seconds) {
      step();
    }
  }

  /// The [T] children of the world, once additions and removals are done.
  List<T> inWorld<T extends Component>() {
    game.update(0);
    return game.world.children.whereType<T>().toList();
  }

  TruckComponent get truck => inWorld<TruckComponent>().single;
  DustCloudComponent get dust => inWorld<DustCloudComponent>().single;
}

/// Mounts a building in [from] and then its sequence to [to], at time 0.
Future<Scene> mountSequence(
  WidgetTester tester, {
  required StageTransition kind,
  required BuildingStage? from,
  required BuildingStage to,
  SequenceStyle style = SequenceStyle.full,
  Plot plot = const Plot(7, 7),
}) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  game.pauseEngine();
  final building = SpyBuilding(stage: from, plot: plot);
  game.world.add(building);
  await tester.runAsync(game.ready);
  final sequence = ConstructionSequence(
    building: building,
    kind: kind,
    to: to,
    style: style,
  );
  game.world.add(sequence);
  await tester.runAsync(game.ready);
  return Scene(game, building, sequence);
}

/// The layer the dust and the confetti go over: the building's or the parked
/// truck's on the map, whichever is in front.
int topOf(BuildingComponent building) {
  final plot = building.plot;
  final parked = truckRouteFor(plot).parkedUV;
  return math.max(
    building.priority,
    depthPriority(math.Point(plot.x + parked.dx, plot.y + parked.dy)),
  );
}

/// An advance from `structure` to `lowerFloors` on [plot], at time 0.
Future<Scene> mountAdvanceOn(WidgetTester tester, Plot plot) => mountSequence(
  tester,
  kind: StageTransition.advance,
  from: BuildingStage.structure,
  to: BuildingStage.lowerFloors,
  plot: plot,
);

/// A truck of its own, put where the frame of a full advance at the
/// scene's time puts the sequence's truck.
TruckComponent controlTruck(Scene scene) {
  final route = scene.sequence.route;
  final frame = sequenceFrame(
    StageTransition.advance,
    SequenceStyle.full,
    scene.t,
    travel: route.travelTime,
  );
  return TruckComponent(plot: scene.building.plot, route: route)
    ..apply(frame.truckProgress!, frame.truckBedTilt);
}

/// Plays [scene] in 10 ms steps, from the first one until the truck is
/// gone, and calls [onStep] on each step with a truck; [crossesV] is true
/// on the step that crosses V (the truck parks).
void playTheTruck(
  Scene scene,
  void Function(TruckComponent truck, bool crossesV) onStep,
) {
  final travel = scene.sequence.route.travelTime;
  var steps = 0;
  while (true) {
    final before = scene.t;
    scene.step();
    final trucks = scene.inWorld<TruckComponent>();
    if (trucks.isEmpty) break;
    steps++;
    onStep(trucks.single, before < travel && scene.t >= travel);
  }
  expect(steps, greaterThan(1));
}

/// The sequence is over: its pieces and itself are gone.
void expectOnlyTheBuilding(Scene scene) {
  expect(scene.inWorld<Component>(), [scene.building]);
}

void main() {
  group('advance', () {
    Future<Scene> mountAdvance(
      WidgetTester tester, [
      BuildingStage from = BuildingStage.structure,
      BuildingStage to = BuildingStage.lowerFloors,
    ]) => mountSequence(
      tester,
      kind: StageTransition.advance,
      from: from,
      to: to,
    );

    test('tells its kind and the stage it goes to', () {
      final sequence = ConstructionSequence(
        building: BuildingComponent(plot: plot, stage: BuildingStage.structure),
        kind: StageTransition.advance,
        to: BuildingStage.lowerFloors,
        style: SequenceStyle.full,
      );
      expect(sequence.kind, StageTransition.advance);
      expect(sequence.to, BuildingStage.lowerFloors);
      expect(sequence.route, truckRouteFor(plot));
    });

    testWidgets('2.1 brings one truck and one dust cloud', (tester) async {
      final scene = await mountAdvance(tester);
      // Mounted, before any frame: the depth of its spawn point, (9.3, 0.5)
      // of the map; the sequence does not give it a layer.
      final added = scene.game.world.children.whereType<TruckComponent>();
      expect(added.single.priority, 9800);
      scene.step();
      final priority = scene.building.priority;

      expect(scene.inWorld<TruckComponent>(), hasLength(1));
      // The truck takes the depth of its place: it starts behind.
      expect(scene.truck.priority, controlTruck(scene).priority);
      expect(scene.truck.priority, lessThan(priority));
      expect(scene.truck.plot, plot);

      expect(scene.inWorld<DustCloudComponent>(), hasLength(1));
      // Parked at (9.3, 7.55) of the map: 16 850, in front of the building.
      expect(priority, 16000);
      expect(scene.dust.priority, topOf(scene.building) + 1);
      expect(scene.dust.priority, 16851);
      expect(scene.dust.plot, plot);
      expect(
        scene.dust.coverHeight,
        dustCoverHeight(BuildingStage.structure, BuildingStage.lowerFloors),
      );
      expect(scene.dust.coverCrane, isTrue);
    });

    testWidgets('2.4 the dust goes over the parked truck, on either lane', (
      tester,
    ) async {
      // (plot, building, parked depth, dust): the front lane parks in front
      // of the building; the back lane (Plot(14, 0)) parks behind it.
      for (final (plot, building, parked, dust) in [
        (const Plot(7, 7), 16000, 16850, 16851),
        (const Plot(12, 3), 17000, 18750, 18751),
        (const Plot(14, 0), 16000, 14250, 16001),
      ]) {
        final scene = await mountSequence(
          tester,
          kind: StageTransition.advance,
          from: BuildingStage.structure,
          to: BuildingStage.lowerFloors,
          plot: plot,
        );
        scene.step();
        final uv = truckRouteFor(plot).parkedUV;
        final depth = depthPriority(math.Point(plot.x + uv.dx, plot.y + uv.dy));
        expect(scene.building.priority, building, reason: '$plot');
        expect(depth, parked, reason: '$plot');
        expect(scene.dust.priority, topOf(scene.building) + 1, reason: '$plot');
        expect(scene.dust.priority, dust, reason: '$plot');
        expect(scene.dust.priority, greaterThan(building), reason: '$plot');
        expect(scene.dust.priority, greaterThan(depth), reason: '$plot');
      }
    });

    testWidgets('2.10 the truck takes the depth of each place on its way', (
      tester,
    ) async {
      for (final plot in [const Plot(7, 7), const Plot(12, 3)]) {
        final scene = await mountAdvanceOn(tester, plot);
        final building = scene.building.priority;
        final seen = <int>{};
        playTheTruck(scene, (truck, crossesV) {
          expect(
            truck.priority,
            controlTruck(scene).priority,
            reason: '$plot ${scene.t}',
          );
          if (seen.isEmpty && plot == const Plot(7, 7)) {
            // It comes out from behind the building.
            expect(truck.priority, lessThan(building), reason: '$plot');
          }
          if (crossesV && plot == const Plot(7, 7)) {
            // Parked on the front lane: it covers the building.
            expect(truck.priority, greaterThan(building), reason: '$plot');
          }
          seen.add(truck.priority);
        });
        expect(seen.length, greaterThan(1), reason: '$plot');
      }
    });

    testWidgets('2.7 on the back lane the building covers the truck', (
      tester,
    ) async {
      const plot = Plot(14, 0);
      final scene = await mountAdvanceOn(tester, plot);
      final building = scene.building.priority;
      expect(building, 16000);
      var parked = false;
      playTheTruck(scene, (truck, crossesV) {
        expect(truck.priority, lessThan(building), reason: '${scene.t}');
        if (crossesV) {
          parked = true;
          expect(truck.priority, 14250);
        }
      });
      expect(parked, isTrue);
    });

    testWidgets('2.4 the dust stays over the truck in the peak', (
      tester,
    ) async {
      for (final plot in [
        const Plot(7, 7),
        const Plot(12, 3),
        const Plot(14, 0),
      ]) {
        final scene = await mountAdvanceOn(tester, plot);
        final travel = scene.sequence.route.travelTime;
        final building = scene.building.priority;
        var steps = 0;
        scene.playTo(travel + 0.4);
        while (scene.t < travel + 0.8 - 0.005) {
          final reason = '$plot ${scene.t}';
          expect(
            scene.dust.priority,
            greaterThan(scene.truck.priority),
            reason: reason,
          );
          expect(scene.dust.priority, greaterThan(building), reason: reason);
          steps++;
          scene.step();
        }
        expect(steps, greaterThanOrEqualTo(39), reason: '$plot');
      }
    });

    testWidgets('2.1 the truck follows the timeline', (tester) async {
      final scene = await mountAdvance(tester);
      final control = TruckComponent(plot: plot, route: scene.sequence.route);

      for (final seconds in [0.5, travel]) {
        scene.playPast(seconds);
        final frame = sequenceFrame(
          StageTransition.advance,
          SequenceStyle.full,
          scene.t,
          travel: scene.sequence.route.travelTime,
        );
        control.apply(frame.truckProgress!, frame.truckBedTilt);
        final truck = scene.truck;
        expect(truck.position.x, closeTo(control.position.x, 0.01));
        expect(truck.position.y, closeTo(control.position.y, 0.01));
        expect(truck.bed.angle, closeTo(control.bed.angle, 0.01));
      }

      // Parked at V.
      control.apply(1, 0);
      expect(scene.truck.position.x, closeTo(control.position.x, 0.01));
      expect(scene.truck.position.y, closeTo(control.position.y, 0.01));
    });

    testWidgets('2.6 / 2.9 the truck drives the route of its plot', (
      tester,
    ) async {
      const southEast = Plot(12, 3);
      final scene = await mountSequence(
        tester,
        kind: StageTransition.advance,
        from: BuildingStage.structure,
        to: BuildingStage.lowerFloors,
        plot: southEast,
      );
      final route = scene.sequence.route;
      final travel = route.travelTime;
      final control = TruckComponent(plot: southEast, route: route);

      scene.step();
      final truck = scene.truck;
      expect(truck.route, route);
      final frame = sequenceFrame(
        StageTransition.advance,
        SequenceStyle.full,
        0.01,
        travel: travel,
      );
      control.apply(frame.truckProgress!, frame.truckBedTilt);
      expect(truck.position.x, closeTo(control.position.x, 0.01));
      expect(truck.position.y, closeTo(control.position.y, 0.01));

      // Parked in the step that crosses V.
      scene.playPast(travel);
      control.apply(1, 0);
      expect(truck.position.x, closeTo(control.position.x, 0.01));
      expect(truck.position.y, closeTo(control.position.y, 0.01));
    });

    testWidgets('2.4 the dust follows the truck of its route', (tester) async {
      final scene = await mountSequence(
        tester,
        kind: StageTransition.advance,
        from: BuildingStage.structure,
        to: BuildingStage.lowerFloors,
        plot: const Plot(12, 3),
      );
      scene.step();
      expect(scene.dust.route, scene.sequence.route);

      // Without a truck, the dust has no route.
      for (final (kind, from, to, style) in [
        (
          StageTransition.correction,
          BuildingStage.lowerFloors,
          BuildingStage.structure,
          SequenceStyle.full,
        ),
        (
          StageTransition.advance,
          BuildingStage.structure,
          BuildingStage.lowerFloors,
          SequenceStyle.reduced,
        ),
      ]) {
        final other = await mountSequence(
          tester,
          kind: kind,
          from: from,
          to: to,
          style: style,
        );
        other.step();
        expect(other.inWorld<TruckComponent>(), isEmpty, reason: '$kind');
        expect(other.dust.route, isNull, reason: '$kind $style');
      }
    });

    testWidgets('2.1 the dust follows the timeline', (tester) async {
      final scene = await mountAdvance(tester);
      Iterable<Shape> circles() =>
          callsOf(scene.dust.render).where((c) => c.method == #drawCircle);

      scene.playTo(0.3);
      expect(circles(), isEmpty);
      scene.playTo(travel + 0.5);
      expect(circles(), isNotEmpty);
    });

    testWidgets('2.2 / 2.3 swaps the stage once, at V + 0.6 s', (tester) async {
      final scene = await mountAdvance(tester);
      scene.playTo(travel + 0.59);
      expect(scene.building.stage, BuildingStage.structure);
      expect(scene.building.shown, isEmpty);

      scene.playTo(travel + 0.61);
      expect(scene.building.stage, BuildingStage.lowerFloors);

      scene.playTo(travel + 1.4);
      expect(scene.building.shown, [BuildingStage.lowerFloors]);
    });

    testWidgets('2.1 the building bounces while the dust fades', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      var maxX = 0.0, maxY = 0.0;
      while (scene.t < travel + 1.4) {
        scene.step();
        final Vector2(:x, :y) = scene.building.stagePicture.scale;
        if (scene.t < travel + 0.8) {
          expect((x, y), (1, 1), reason: 'at ${scene.t}');
        } else {
          maxX = math.max(maxX, x);
          maxY = math.max(maxY, y);
        }
      }
      expect(maxX, closeTo(1.012, 0.001));
      expect(maxY, closeTo(1.05, 0.001));
    });

    for (final (from, to) in [
      (BuildingStage.foundations, BuildingStage.structure),
      (BuildingStage.structure, BuildingStage.lowerFloors),
    ]) {
      testWidgets('6.4 the jib swings from ${from.name} to ${to.name}', (
        tester,
      ) async {
        final scene = await mountAdvance(tester, from, to);
        scene.playTo(travel + 0.79);
        final angles = <double>[];
        while (scene.t < travel + 1.4) {
          scene.step();
          if (scene.t < travel + 1.4) {
            angles.add(scene.building.crane!.jib.angle);
          }
        }
        final degrees = angles.reduce(math.max) * 180 / math.pi;
        expect(degrees, closeTo(12, 0.1));
        expect(angles.last, lessThan(angles.reduce(math.max)));
      });
    }

    testWidgets('6.3 / 6.4 the crane leaves under the dust, without turning', (
      tester,
    ) async {
      final scene = await mountAdvance(
        tester,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
      );
      final building = scene.building;
      scene.playTo(travel + 0.59);
      expect(scene.dust.coverCrane, isTrue);
      expect(building.crane, isNotNull);
      expect(building.crane!.jib.angle, 0);

      // Up to the end, while the truck backs out after the bounce.
      while (scene.t < lengthOf(StageTransition.advance)) {
        scene.step();
        if (scene.t < travel + 0.605) continue;
        scene.game.update(0);
        expect(building.crane, isNull, reason: 'at ${scene.t}');
        expect(building.children.whereType<CraneComponent>(), isEmpty);
      }
      expect(scene.inWorld<ConstructionSequence>(), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2.5 leaves only the finished building at the end', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      final end = lengthOf(StageTransition.advance);
      scene.playTo(end - 0.01);
      expect(scene.inWorld<TruckComponent>(), hasLength(1));
      // The dust left at V + 1.4 s, while the truck backs out.
      expect(scene.inWorld<DustCloudComponent>(), isEmpty);
      expect(scene.inWorld<ConstructionSequence>(), [scene.sequence]);

      scene.playPast(end);
      expect(scene.inWorld<TruckComponent>(), isEmpty);
      expect(scene.inWorld<DustCloudComponent>(), isEmpty);
      expect(scene.inWorld<ConstructionSequence>(), isEmpty);
      expect(scene.inWorld<BuildingComponent>(), [scene.building]);
      expect(scene.building.stage, BuildingStage.lowerFloors);
      expect(scene.building.stagePicture.scale, Vector2(1, 1));
      expect(scene.building.crane!.jib.angle, 0);
    });

    testWidgets('9.2 only dt moves its time', (tester) async {
      final scene = await mountAdvance(tester);
      scene.playTo(0.5);
      final truck = scene.truck;
      final position = truck.position.clone();
      for (var i = 0; i < 10; i++) {
        scene.game.update(0);
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      scene.game.update(0);
      expect(scene.building.stage, BuildingStage.structure);
      expect(truck.position, position);
      expect(scene.building.stagePicture.scale, Vector2(1, 1));
    });

    testWidgets('9.2 the frame rate does not change it', (tester) async {
      final positions = <Vector2>[];
      final stages = <BuildingStage?>[];
      for (final dt in [0.01, 0.05]) {
        final scene = await mountAdvance(tester);
        scene.playTo(0.4, dt: dt);
        positions.add(scene.truck.position.clone());
        scene.playTo(travel + 0.7, dt: dt);
        stages.add(scene.building.stage);
      }
      expect(positions.last.x, closeTo(positions.first.x, 0.01));
      expect(positions.last.y, closeTo(positions.first.y, 0.01));
      expect(stages, [BuildingStage.lowerFloors, BuildingStage.lowerFloors]);
    });
  });

  group('correction', () {
    Future<Scene> mountCorrection(WidgetTester tester) => mountSequence(
      tester,
      kind: StageTransition.correction,
      from: BuildingStage.lowerFloors,
      to: BuildingStage.structure,
    );

    testWidgets('4.2 only dust: no truck and no confetti', (tester) async {
      final scene = await mountCorrection(tester);
      scene.step();
      expect(scene.inWorld<DustCloudComponent>(), hasLength(1));
      // The same rule as with a truck, though there is none.
      expect(scene.dust.priority, topOf(scene.building) + 1);
      expect(scene.dust.priority, 16851);
      expect(scene.dust.coverCrane, isTrue);

      while (scene.t < 0.7) {
        expect(scene.inWorld<TruckComponent>(), isEmpty, reason: '${scene.t}');
        expect(
          scene.inWorld<ConfettiComponent>(),
          isEmpty,
          reason: '${scene.t}',
        );
        scene.step();
      }
    });

    testWidgets('4.1 goes back one stage, once, at 0.3 s', (tester) async {
      final scene = await mountCorrection(tester);
      scene.playTo(0.29);
      expect(scene.building.stage, BuildingStage.lowerFloors);
      expect(scene.building.shown, isEmpty);

      scene.playTo(0.31);
      expect(scene.building.stage, BuildingStage.structure);

      scene.playTo(1);
      expect(scene.building.shown, [BuildingStage.structure]);
    });

    testWidgets('4.1 bounces while the dust fades, without turning the jib', (
      tester,
    ) async {
      final scene = await mountCorrection(tester);
      var maxX = 0.0, maxY = 0.0;
      while (scene.t < 0.6) {
        scene.step();
        final Vector2(:x, :y) = scene.building.stagePicture.scale;
        if (scene.t < 0.305) {
          // The step at 0.3 s may land a rounding error after it.
          expect(x, closeTo(1, 1e-9), reason: 'at ${scene.t}');
          expect(y, closeTo(1, 1e-9), reason: 'at ${scene.t}');
        } else {
          maxX = math.max(maxX, x);
          maxY = math.max(maxY, y);
        }
        expect(scene.building.crane!.jib.angle, 0, reason: 'at ${scene.t}');
      }
      expect(maxX, closeTo(1.012, 0.001));
      expect(maxY, closeTo(1.05, 0.001));
    });

    testWidgets('4.3 leaves only the building at 0.6 s', (tester) async {
      final scene = await mountCorrection(tester);
      scene.playTo(0.59);
      expect(scene.inWorld<DustCloudComponent>(), hasLength(1));
      expect(scene.inWorld<ConstructionSequence>(), [scene.sequence]);

      while (scene.t < 0.6) {
        scene.step();
      }
      expect(scene.inWorld<DustCloudComponent>(), isEmpty);
      expect(scene.inWorld<ConstructionSequence>(), isEmpty);
      expect(scene.building.stage, BuildingStage.structure);
      expect(scene.building.stagePicture.scale, Vector2(1, 1));
      expect(scene.building.crane!.jib.angle, 0);
    });
  });

  group('inauguration', () {
    Future<Scene> mountInauguration(
      WidgetTester tester, [
      SequenceStyle style = SequenceStyle.full,
    ]) => mountSequence(
      tester,
      kind: StageTransition.inauguration,
      from: BuildingStage.roofAndGlass,
      to: BuildingStage.inaugurated,
      style: style,
    );

    testWidgets('3.1 one burst of confetti, in front, from V + 0.8 s', (
      tester,
    ) async {
      final scene = await mountInauguration(tester);
      scene.playTo(travel + 0.79);
      expect(scene.inWorld<ConfettiComponent>(), isEmpty);

      scene.playTo(travel + 0.81);
      final confetti = scene.inWorld<ConfettiComponent>().single;
      expect(confetti.pieces, confettiPieces);
      expect(confetti.plot, plot);
      expect(confetti.priority, topOf(scene.building) + 2);
      expect(confetti.priority, 16852);
      expect(scene.building.stage, BuildingStage.inaugurated);

      while (scene.t < lengthOf(StageTransition.inauguration)) {
        scene.step();
        final now = scene.inWorld<ConfettiComponent>();
        expect(now, anyOf(isEmpty, [confetti]), reason: '${scene.t}');
      }
    });

    testWidgets(
      '2.5 the dust leaves at V + 1.4 s and the truck at 2V + 0.8 s',
      (tester) async {
        final scene = await mountInauguration(tester);
        scene.playTo(travel + 1.39);
        expect(scene.inWorld<TruckComponent>(), hasLength(1));
        expect(scene.inWorld<DustCloudComponent>(), hasLength(1));

        scene.playPast(travel + 1.4);
        expect(scene.inWorld<DustCloudComponent>(), isEmpty);
        expect(scene.inWorld<TruckComponent>(), hasLength(1));
        expect(scene.inWorld<ConfettiComponent>(), hasLength(1));
        expect(scene.inWorld<ConstructionSequence>(), [scene.sequence]);
        while (scene.t < 2 * travel + 0.8) {
          expect(
            scene.building.stagePicture.scale,
            Vector2(1, 1),
            reason: '${scene.t}',
          );
          scene.step();
        }
        expect(scene.inWorld<TruckComponent>(), isEmpty);
      },
    );

    testWidgets('3.5 ends once the confetti and the truck are done', (
      tester,
    ) async {
      final scene = await mountInauguration(tester);
      final end = lengthOf(StageTransition.inauguration);
      scene.playTo(end - 0.01);
      // In the middle of the map the truck backs out after the confetti.
      expect(scene.inWorld<TruckComponent>(), hasLength(1));
      expect(scene.inWorld<ConstructionSequence>(), [scene.sequence]);

      scene.playPast(end);
      expectOnlyTheBuilding(scene);
      expect(scene.building.stage, BuildingStage.inaugurated);
      expect(scene.building.shown, [BuildingStage.inaugurated]);
    });

    testWidgets('3.5 one very long frame leaves nothing behind', (
      tester,
    ) async {
      final scene = await mountInauguration(tester);
      scene.step(lengthOf(StageTransition.inauguration) + 1);
      expectOnlyTheBuilding(scene);
      expect(scene.building.stage, BuildingStage.inaugurated);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3.4 no other change has confetti', (tester) async {
      final stages = BuildingStage.values;
      for (final (kind, from, to) in [
        (StageTransition.start, null, BuildingStage.plotMarked),
        for (var n = 0; n < BuildingStage.roofAndGlass.index; n++)
          (StageTransition.advance, stages[n], stages[n + 1]),
      ]) {
        final scene = await mountSequence(
          tester,
          kind: kind,
          from: from,
          to: to,
        );
        while (scene.t < lengthOf(kind)) {
          scene.step();
          expect(
            scene.inWorld<ConfettiComponent>(),
            isEmpty,
            reason: '$from > $to at ${scene.t}',
          );
        }
        expect(scene.building.stage, to);
      }
    });

    testWidgets('8.3 reduced: 12 pieces from 0.15 s and no truck', (
      tester,
    ) async {
      final scene = await mountInauguration(tester, SequenceStyle.reduced);
      void play(double seconds) {
        while (scene.t < seconds - 0.005) {
          scene.step();
          expect(
            scene.inWorld<TruckComponent>(),
            isEmpty,
            reason: '${scene.t}',
          );
        }
      }

      play(0.14);
      expect(scene.inWorld<ConfettiComponent>(), isEmpty);
      play(0.16);
      final confetti = scene.inWorld<ConfettiComponent>().single;
      expect(confetti.pieces, reducedConfettiPieces);
      expect(confetti.priority, topOf(scene.building) + 2);
      expect(confetti.priority, 16852);
      play(0.29);
      expect(scene.inWorld<DustCloudComponent>(), hasLength(1));
      play(0.31);
      expect(scene.inWorld<DustCloudComponent>(), isEmpty);
      play(1.64);
      expect(scene.inWorld<ConfettiComponent>(), hasLength(1));
      expect(scene.inWorld<ConstructionSequence>(), [scene.sequence]);
      play(1.66);
      expectOnlyTheBuilding(scene);
    });
  });

  group('finishNow', () {
    Future<Scene> mountAdvance(WidgetTester tester) => mountSequence(
      tester,
      kind: StageTransition.advance,
      from: BuildingStage.structure,
      to: BuildingStage.lowerFloors,
    );

    testWidgets('7.1 before the swap: jumps to the new stage at once', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      scene.playTo(0.5);
      scene.sequence.finishNow();
      expect(scene.building.stage, BuildingStage.lowerFloors);
      expect(scene.building.shown, [BuildingStage.lowerFloors]);
      expectOnlyTheBuilding(scene);
    });

    testWidgets('7.1 in the bounce and the swing: back to rest for good', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      scene.playTo(travel + 1.0);
      final building = scene.building;
      expect(building.stagePicture.scale, isNot(Vector2(1, 1)));
      expect(building.crane!.jib.angle, isNot(0));
      // The truck is backing out.
      expect(scene.inWorld<TruckComponent>(), hasLength(1));

      scene.sequence.finishNow();
      expect(building.stage, BuildingStage.lowerFloors);
      expect(building.stagePicture.scale, Vector2(1, 1));
      expect(building.crane!.jib.angle, 0);

      scene.game.update(0.3);
      expect(building.stagePicture.scale, Vector2(1, 1));
      expect(building.crane!.jib.angle, 0);
      expect(building.shown, [BuildingStage.lowerFloors]);
      expectOnlyTheBuilding(scene);
    });

    for (final after in [0.9, 1.5]) {
      testWidgets('7.1 a frame already on its way plays nothing', (
        tester,
      ) async {
        // Another component may end it earlier in the same tick: the game
        // still updates it once before taking it out of the tree.
        final scene = await mountAdvance(tester);
        scene.playTo(travel + 1.0);
        scene.sequence
          ..finishNow()
          ..update(0.1);
        expect(scene.building.stagePicture.scale, Vector2(1, 1));
        expect(scene.building.crane!.jib.angle, 0);
        expect(scene.building.shown, [BuildingStage.lowerFloors]);
      });

      testWidgets('7.1 takes the confetti away at V + $after s', (
        tester,
      ) async {
        final scene = await mountSequence(
          tester,
          kind: StageTransition.inauguration,
          from: BuildingStage.roofAndGlass,
          to: BuildingStage.inaugurated,
        );
        scene.playTo(travel + after);
        expect(scene.inWorld<ConfettiComponent>(), hasLength(1));
        // The truck is backing out.
        expect(scene.inWorld<TruckComponent>(), hasLength(1));

        scene.sequence.finishNow();
        expect(scene.building.stage, BuildingStage.inaugurated);
        expectOnlyTheBuilding(scene);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('7.1 ends a correction at once', (tester) async {
      final scene = await mountSequence(
        tester,
        kind: StageTransition.correction,
        from: BuildingStage.lowerFloors,
        to: BuildingStage.structure,
      );
      scene.playTo(0.1);
      scene.sequence.finishNow();
      expect(scene.building.stage, BuildingStage.structure);
      expectOnlyTheBuilding(scene);
    });

    testWidgets('7.1 before it is even mounted', (tester) async {
      final scene = await mountAdvance(tester);
      // The first sequence is over; a second one is added and ended
      // before any update mounts it.
      scene.playPast(lengthOf(StageTransition.advance));
      final sequence = ConstructionSequence(
        building: scene.building,
        kind: StageTransition.advance,
        to: BuildingStage.upperFloors,
        style: SequenceStyle.full,
      );
      scene.game.world.add(sequence);
      sequence.finishNow();
      expect(scene.building.stage, BuildingStage.upperFloors);

      scene.game.update(0.01);
      expectOnlyTheBuilding(scene);
      expect(scene.building.stage, BuildingStage.upperFloors);
    });

    testWidgets('7.3 the next sequence starts from the final stage', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      scene.playTo(0.5);
      scene.sequence.finishNow();
      final next = ConstructionSequence(
        building: scene.building,
        kind: StageTransition.advance,
        to: BuildingStage.upperFloors,
        style: SequenceStyle.full,
      );
      scene.game.world.add(next);

      scene.game.update(0.01);
      expect(scene.inWorld<TruckComponent>(), hasLength(1));
      expect(scene.inWorld<ConstructionSequence>(), [next]);
      expect(
        scene.dust.coverHeight,
        dustCoverHeight(BuildingStage.lowerFloors, BuildingStage.upperFloors),
      );
    });

    testWidgets('calling it again, or after the end, does nothing', (
      tester,
    ) async {
      final scene = await mountAdvance(tester);
      scene.playTo(0.5);
      scene.sequence
        ..finishNow()
        ..finishNow();
      expect(scene.building.shown, [BuildingStage.lowerFloors]);

      final ended = await mountAdvance(tester);
      ended.playPast(lengthOf(StageTransition.advance));
      ended.sequence.finishNow();
      expect(ended.building.stage, BuildingStage.lowerFloors);
      expect(ended.building.shown, [BuildingStage.lowerFloors]);
      expect(tester.takeException(), isNull);
    });
  });
}
