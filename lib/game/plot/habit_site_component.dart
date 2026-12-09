import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';

import '../city_game.dart';
import '../habit/habit_providers.dart';

/// Where the habit's building stands. For now it only reacts to the habit
/// being created: clears the plot and centers the camera on it.
class HabitSiteComponent extends Component
    with HasGameReference<CityGame>, RiverpodComponentMixin {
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
        }
      }),
    );
    super.onMount();
  }
}
