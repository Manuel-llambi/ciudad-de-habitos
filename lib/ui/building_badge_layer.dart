import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/camera/camera_view_provider.dart';
import '../game/habit/habit_providers.dart';
import '../game/iso/camera_math.dart';
import '../game/iso/iso_projection.dart';
import '../game/map_config.dart';
import 'building_badge.dart';

/// Shows the habit's [BuildingBadge] once there is a habit, and nothing
/// before. The badge floats above the plot: its bottom center follows the
/// camera view at the top of the building frame, at a fixed screen size.
/// The checkbox stays inert in this feature (`onToggle: null`).
class BuildingBadgeLayer extends ConsumerWidget {
  const BuildingBadgeLayer({super.key});

  /// Maximum height of the building frame in world pixels ("Base y altura"
  /// in the design system): the badge sits this far above the plot center.
  static const double buildingFrameHeight = 128;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitStoreProvider);
    if (habit == null) return const SizedBox.shrink();
    final view = ref.watch(cameraViewProvider);

    const half = MapConfig.plotSize / 2;
    final plotCenter = tileToWorld(
      Point(habit.plot.x + half, habit.plot.y + half),
    );
    final top = Point(plotCenter.x, plotCenter.y - buildingFrameHeight);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final anchor = worldToScreen(
          top,
          view,
          Point(size.width / 2, size.height / 2),
        );
        return Stack(
          children: [
            Positioned(
              left: anchor.x,
              top: anchor.y,
              child: FractionalTranslation(
                translation: const Offset(-0.5, -1),
                child: BuildingBadge(
                  name: habit.name,
                  checked: false,
                  onToggle: null,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
