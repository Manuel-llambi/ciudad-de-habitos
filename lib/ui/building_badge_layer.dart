import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit_exceptions.dart';
import '../game/camera/camera_view_provider.dart';
import '../game/habit/habit_providers.dart';
import '../game/habit/today_provider.dart';
import '../game/iso/camera_math.dart';
import '../game/iso/iso_projection.dart';
import '../game/map_config.dart';
import 'building_badge.dart';
import 'toast_provider.dart';

/// Shows the habit's [BuildingBadge] once there is a habit, and nothing
/// before. The badge floats below the plot, so the building growing upward
/// never hides behind it: its top center follows the camera view [gap] screen
/// pixels below the plot's south corner, at a fixed screen size.
/// The checkbox state is derived from the habit and today, never stored:
/// checked when today is completed or the habit is finished, and disabled
/// once the habit was finished on another day. A tap toggles today; a failed
/// save shows the error toast.
class BuildingBadgeLayer extends ConsumerWidget {
  const BuildingBadgeLayer({super.key});

  /// Screen gap between the plot's south corner and the badge's top edge; a
  /// component constant that does not scale with zoom (context/decisions.md,
  /// 2026-12-11).
  static const double gap = 8;

  Future<void> _toggle(WidgetRef ref) async {
    try {
      await ref.read(habitStoreProvider.notifier).toggleToday();
    } on HabitAlreadyCompletedException {
      // A tap that crossed midnight on a finished habit: nothing to do.
    } on HabitStorageException {
      // toggleToday already rolled the box back; tell the user
      // (Content System, 7.9, "Error al guardar").
      ref
          .read(toastProvider.notifier)
          .show(
            const ToastMessage(
              title: 'No pudimos guardar los cambios.',
              description: 'Probá de nuevo en un rato.',
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitStoreProvider);
    if (habit == null) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
    final completedToday = habit.isCompletedOn(today);
    final checked = completedToday || habit.isCompleted;
    final enabled = !habit.isCompleted || completedToday;
    final view = ref.watch(cameraViewProvider);

    // The south corner is the plot's lowest point on screen.
    const side = MapConfig.plotSize * 1.0;
    final southCorner = tileToWorld(
      Point(habit.plot.x + side, habit.plot.y + side),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final anchor = worldToScreen(
          southCorner,
          view,
          Point(size.width / 2, size.height / 2),
        );
        return Stack(
          children: [
            Positioned(
              left: anchor.x,
              top: anchor.y + gap,
              child: FractionalTranslation(
                translation: const Offset(-0.5, 0),
                child: BuildingBadge(
                  name: habit.name,
                  checked: checked,
                  onToggle: enabled ? () => _toggle(ref) : null,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
