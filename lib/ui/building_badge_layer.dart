import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_providers.dart';
import 'building_badge.dart';

/// Shows the habit's [BuildingBadge] once there is a habit, and nothing
/// before. The checkbox stays inert in this feature (`onToggle: null`).
class BuildingBadgeLayer extends ConsumerWidget {
  const BuildingBadgeLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitStoreProvider);
    if (habit == null) return const SizedBox.shrink();
    return BuildingBadge(name: habit.name, checked: false, onToggle: null);
  }
}
