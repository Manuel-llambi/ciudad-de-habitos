import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/plot/plot_selection.dart';

/// Bottom card that guides the plot choice. Its content follows the
/// selection state and it disappears once the plot is confirmed.
///
/// The card is the DS [DsToast] in its card appearance, type neutral in every
/// state, drawn by the DS. The app chooses the icon and the texts per state
/// and places the card at the bottom.
class PlotCard extends ConsumerWidget {
  const PlotCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(plotSelectionProvider);
    final (icon, title, description) = switch (state) {
      NoPlot() => (
        LucideIcons.mapPin,
        'Elegí una parcela para construir tu hábito',
        null,
      ),
      ChoosingPlot(isValid: true) => (
        LucideIcons.check,
        'Parcela lista',
        'Tocá otro lugar si querés moverla.',
      ),
      ChoosingPlot() => (
        LucideIcons.triangleAlert,
        'Esa parcela se sale del terreno',
        'Tocá un lugar más adentro para construir tu hábito.',
      ),
      ConfirmedPlot() => (null, null, null),
    };
    if (icon == null || title == null) return const SizedBox.shrink();

    // A transparent Material gives the texts a DefaultTextStyle without
    // painting anything or absorbing taps around the card.
    return SafeArea(
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DsSpacing.s16,
            0,
            DsSpacing.s16,
            DsSpacing.s16,
          ),
          child: DsToast(
            appearance: DsToastAppearance.card,
            type: DsToastType.neutral,
            icon: Icon(icon),
            title: title,
            description: description,
            // The DS card lays the actions out as a second row of equal parts.
            actions: [
              if (state is ChoosingPlot) ...[
                DsButton(
                  variant: DsButtonVariant.secondary,
                  size: DsButtonSize.lg,
                  onPressed: () =>
                      ref.read(plotSelectionProvider.notifier).cancel(),
                  child: const Text('Cancelar'),
                ),
                // DsButton dims itself to `opacity.40` when disabled.
                DsButton(
                  variant: DsButtonVariant.primary,
                  size: DsButtonSize.lg,
                  onPressed: state.isValid
                      ? () => ref.read(plotSelectionProvider.notifier).confirm()
                      : null,
                  child: const Text('Construir acá'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
