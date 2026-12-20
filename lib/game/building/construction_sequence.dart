import 'package:flame/components.dart';

import '../../domain/building_stage.dart';
import 'building_component.dart';
import 'dust_cloud_component.dart';
import 'sequence_timeline.dart';
import 'stage_transition.dart';
import 'truck_component.dart';

/// Plays the change of [building] to the stage [to]: it adds up its own
/// time and puts the building, the truck and the dust in the frame of that
/// instant. When the timeline is done it removes itself and its pieces.
class ConstructionSequence extends Component {
  ConstructionSequence({
    required this.building,
    required this.kind,
    required this.to,
    required this.style,
  }) : from = building.stage;

  /// Has to be mounted before the sequence: the pieces go to its parent.
  final BuildingComponent building;
  final StageTransition kind;

  /// The stage shown when the sequence was created; null is an empty plot.
  final BuildingStage? from;
  final BuildingStage to;
  final SequenceStyle style;

  /// Null when the timeline has no truck in its first frame.
  late final _truck = sequenceFrame(kind, style, 0).truckProgress == null
      ? null
      : TruckComponent(plot: building.plot);
  late final _dust = DustCloudComponent(
    plot: building.plot,
    from: from,
    to: to,
  );

  /// Seconds played, only from the `dt` of the game.
  double _t = 0;

  bool _swapped = false;

  @override
  void onMount() {
    super.onMount();
    building.parent!.addAll([
      ?_truck?..priority = building.priority + 1,
      _dust..priority = building.priority + 2,
    ]);
  }

  @override
  void update(double dt) {
    _t += dt;
    final frame = sequenceFrame(kind, style, _t);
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
    }
    _dust.apply(frame.dustPhase, frame.dustSpread, frame.dustOpacity);
    if (frame.done) _finish();
  }

  /// Leaves the building at rest and takes everything else away.
  void _finish() {
    building
      ..setBounce(1, 1)
      ..setBoomAngle(0);
    _truck?.removeFromParent();
    _dust.removeFromParent();
    removeFromParent();
  }
}
