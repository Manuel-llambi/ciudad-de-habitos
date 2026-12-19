import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';

import '../../domain/habit.dart';
import '../building/building_component.dart';
import '../city_game.dart';
import '../habit/habit_providers.dart';
import '../motion/reduce_motion_provider.dart';

/// Where the habit's building stands. When the habit is created it clears
/// the plot, centers the camera on it and adds the habit's building; when it
/// mounts with a saved habit it adds that habit's building. It passes
/// "reduce motion" on to that building.
class HabitSiteComponent extends Component
    with HasGameReference<CityGame>, RiverpodComponentMixin {
  BuildingComponent? _building;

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
          _addBuilding(habit);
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
      _addBuilding(saved);
    }
  }

  void _addBuilding(Habit habit) {
    final building = _building = BuildingComponent(
      plot: habit.plot,
      stage: habit.stage,
    )..reduceMotion = ref.read(reduceMotionProvider);
    game.world.add(building);
  }
}
