import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_providers.dart';
import '../game/plot/plot_selection.dart';
import 'habit_form_sheet.dart';
import 'plot_card.dart';

/// Decides what sits at the bottom of the screen: nothing once the habit
/// exists, the habit form while a plot is confirmed, and the plot card
/// otherwise.
class BottomPanel extends ConsumerWidget {
  const BottomPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(habitStoreProvider) != null) return const SizedBox.shrink();
    if (ref.watch(plotSelectionProvider) is ConfirmedPlot) {
      // The text fields need a Material ancestor; a transparent one paints
      // nothing and absorbs no taps around the form.
      return const Material(
        type: MaterialType.transparency,
        child: HabitFormSheet(),
      );
    }
    return const PlotCard();
  }
}
