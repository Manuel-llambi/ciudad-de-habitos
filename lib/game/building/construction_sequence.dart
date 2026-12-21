import 'dart:math';

import 'package:flame/components.dart';

import '../../domain/building_stage.dart';
import '../scatter/scatter.dart';
import 'building_component.dart';
import 'confetti_component.dart';
import 'dust_cloud_component.dart';
import 'sequence_timeline.dart';
import 'stage_transition.dart';
import 'truck_component.dart';
import 'truck_route.dart';

/// Plays the change of [building] to the stage [to]: it adds up its own
/// time and puts the building, the truck and the dust in the frame of that
/// instant, and lets the confetti go when the frame says so. When the
/// timeline is done it removes itself and its pieces.
class ConstructionSequence extends Component {
  ConstructionSequence({
    required this.building,
    required this.kind,
    required this.to,
    required this.style,
  }) : from = building.stage,
       route = truckRouteFor(building.plot);

  /// Has to be mounted before the sequence: the pieces go to its parent.
  final BuildingComponent building;
  final StageTransition kind;

  /// The stage shown when the sequence was created; null is an empty plot.
  final BuildingStage? from;
  final BuildingStage to;
  final SequenceStyle style;

  /// The truck's way from its map edge to the plot; its travel time is the
  /// V of the timeline.
  final TruckRoute route;

  // Each piece is null before it comes in and once it is taken away.
  TruckComponent? _truck;
  DustCloudComponent? _dust;
  ConfettiComponent? _confetti;

  /// Seconds played, only from the `dt` of the game.
  double _t = 0;

  bool _swapped = false;

  /// Set by [finishNow] or at the end of the timeline: nothing plays after.
  bool _finished = false;

  @override
  void onMount() {
    super.onMount();
    if (_finished) {
      // Ended before the game mounted it.
      removeFromParent();
      return;
    }
    // The correction and the reduced style have no truck in any frame.
    final first = sequenceFrame(kind, style, 0, travel: route.travelTime);
    final hasTruck = first.truckProgress != null;
    if (hasTruck) {
      // The truck takes its own priority, from its place on the map.
      _truck = TruckComponent(plot: building.plot, route: route);
      building.parent!.add(_truck!);
    }
    // The dust follows the truck, when there is one.
    _dust = _bring(
      DustCloudComponent(
        plot: building.plot,
        from: from,
        to: to,
        route: hasTruck ? route : null,
      ),
      _top + 1,
    );
  }

  /// The layer the dust and the confetti go over: the building's or the
  /// parked truck's on the map, whichever is in front. The correction uses
  /// it too, though it has no truck.
  int get _top {
    final plot = building.plot;
    final parked = route.parkedUV;
    return max(
      building.priority,
      depthPriority(Point(plot.x + parked.dx, plot.y + parked.dy)),
    );
  }

  /// Adds [piece] next to the building, at [priority].
  T _bring<T extends Component>(T piece, int priority) {
    building.parent!.add(piece..priority = priority);
    return piece;
  }

  @override
  void update(double dt) {
    // Removed but not yet taken out of the tree.
    if (_finished) return;
    _t += dt;
    final frame = sequenceFrame(kind, style, _t, travel: route.travelTime);
    if (frame.stageSwapped && !_swapped) {
      _swapped = true;
      building.showStage(to);
    }
    // The stage swaps before the jib swings: setBoomAngle finds a crane
    // only when the new stage has one.
    building
      ..setBounce(frame.bounceX, frame.bounceY)
      ..setBoomAngle(frame.boomAngle);
    if (frame.truckProgress case final progress?) {
      _truck?.apply(progress, frame.truckBedTilt);
    } else {
      _removeTruck();
    }
    _dust?.apply(frame.dustPhase, frame.dustSpread, frame.dustOpacity);
    // There is no dust before the swap either, while the truck arrives.
    if (frame.stageSwapped && frame.dustPhase == DustPhase.none) _removeDust();
    if (frame.confettiStarted) {
      _confetti ??= _bring(
        ConfettiComponent(
          plot: building.plot,
          pieces: switch (style) {
            SequenceStyle.full => confettiPieces,
            SequenceStyle.reduced => reducedConfettiPieces,
          },
        ),
        _top + 2,
      );
    }
    if (frame.done) _finish();
  }

  /// Jumps to the end right away: the building in [to] and at rest, and
  /// every piece gone. Does nothing once the sequence has ended.
  void finishNow() {
    if (_finished) return;
    if (!_swapped) {
      _swapped = true;
      building.showStage(to);
    }
    _finish();
  }

  void _removeTruck() {
    _truck?.removeFromParent();
    _truck = null;
  }

  void _removeDust() {
    _dust?.removeFromParent();
    _dust = null;
  }

  /// Leaves the building at rest and takes everything else away.
  void _finish() {
    _finished = true;
    building
      ..setBounce(1, 1)
      ..setBoomAngle(0);
    _removeTruck();
    _removeDust();
    // It may have landed and removed itself already.
    _confetti?.removeFromParent();
    _confetti = null;
    removeFromParent();
  }
}
