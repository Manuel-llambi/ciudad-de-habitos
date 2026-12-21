import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';

import '../../domain/building_stage.dart';
import '../../domain/habit.dart';
import '../../domain/plot.dart';
import '../building/building_component.dart';
import '../building/construction_sequence.dart';
import '../building/sequence_timeline.dart';
import '../building/stage_transition.dart';
import '../city_game.dart';
import '../habit/habit_providers.dart';
import '../motion/reduce_motion_provider.dart';

/// Where the habit's building stands. When the habit is created it clears
/// the plot, centers the camera on it, adds an empty building and plays the
/// start on it; when it mounts with a saved habit it adds that habit's
/// building, with no sequence. Every later change of the habit plays its
/// sequence on that same building. It passes "reduce motion" on to that
/// building and to every sequence it starts.
class HabitSiteComponent extends Component
    with HasGameReference<CityGame>, RiverpodComponentMixin {
  BuildingComponent? _building;

  /// The last sequence added; it may have ended on its own.
  ConstructionSequence? _sequence;

  @override
  void onMount() {
    // Must be registered before super.onMount(): RiverpodComponentMixin
    // copies the build callbacks to the game only once, inside onMount.
    addToGameWidgetBuild(
      () => ref.listen(habitStoreProvider, (previous, habit) {
        if (previous == null && habit != null) {
          game
            ..clearPlot(habit.plot)
            ..centerOnPlot(habit.plot);
          _addBuilding(habit.plot, null);
          // After the building: the sequence then mounts behind it, and its
          // pieces go next to it.
          final sequence = _sequence = ConstructionSequence(
            building: _building!,
            kind: StageTransition.start,
            to: habit.stage,
            style: _style(),
          );
          game.world.add(sequence);
        } else if (habit != null && _building != null) {
          _playChange(habit);
        }
      }),
    );
    addToGameWidgetBuild(
      () => ref.listen(
        reduceMotionProvider,
        (_, value) => _building?.reduceMotion = value,
      ),
    );
    super.onMount();
    // After super.onMount(): it is what gives ref its game, so ref.read
    // fails before it.
    final saved = ref.read(habitStoreProvider);
    if (saved != null) {
      _addBuilding(saved.plot, saved.stage);
    }
  }

  /// Adds the building on [plot] showing [stage]; null is an empty plot.
  void _addBuilding(Plot plot, BuildingStage? stage) {
    final building = _building = BuildingComponent(plot: plot, stage: stage)
      ..reduceMotion = ref.read(reduceMotionProvider);
    game.world.add(building);
  }

  /// Moves the building to [habit]'s stage. It starts from where the
  /// running sequence is going, not from what the building shows yet: the
  /// same stage published again does not cut it, and going back ends it
  /// first.
  void _playChange(Habit habit) {
    final building = _building!;
    final current = _sequence?.to ?? building.stage;
    final kind = transitionFor(current, habit.stage);
    if (kind == null) return;
    // Synchronous: the building is already in the old sequence's `to`.
    _sequence?.finishNow();
    _sequence = null;
    if (kind == StageTransition.jump) {
      building.showStage(habit.stage);
      return;
    }
    final sequence = _sequence = ConstructionSequence(
      building: building,
      kind: kind,
      to: habit.stage,
      style: _style(),
    );
    game.world.add(sequence);
  }

  /// The style of a sequence starting now. It is read once, when the
  /// sequence is created: a running one keeps its style.
  SequenceStyle _style() => ref.read(reduceMotionProvider)
      ? SequenceStyle.reduced
      : SequenceStyle.full;
}
