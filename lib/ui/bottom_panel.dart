import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_providers.dart';
import '../game/plot/plot_selection.dart';
import 'ds_theme.dart';
import 'habit_drawer.dart';
import 'habit_form_sheet.dart';
import 'plot_card.dart';

/// Decides what sits at the bottom of the screen: the habit drawer ("Ver mis
/// edificios") once the habit exists, the habit form while a plot is
/// confirmed, and the plot card otherwise.
class BottomPanel extends ConsumerWidget {
  const BottomPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(habitStoreProvider) != null) return const HabitDrawer();
    if (ref.watch(plotSelectionProvider) is ConfirmedPlot) {
      // The veil dims the whole map behind the form. It only paints: map
      // drags and taps outside the form still reach the scene.
      return SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(color: context.ds.bgBackdrop),
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              // The text fields need a Material ancestor; a transparent one
              // paints nothing and absorbs no taps around the form.
              child: Material(
                type: MaterialType.transparency,
                child: HabitFormSheet(),
              ),
            ),
          ],
        ),
      );
    }
    return const PlotCard();
  }
}
