import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/plot/plot_selection.dart';
import 'app_colors.dart';

/// Bottom card that guides the plot choice. Its content follows the
/// selection state and it disappears once the plot is confirmed.
class PlotCard extends ConsumerWidget {
  const PlotCard({super.key});

  static const _cardShadow = BoxShadow(
    color: Color(0x1F8A5A2B),
    offset: Offset(0, 6),
    blurRadius: 18,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(plotSelectionProvider);
    final content = switch (state) {
      NoPlot() => const _CardContent(
        circleColor: AppColors.peach,
        icon: Icons.location_on_outlined,
        iconColor: AppColors.ink,
        title: 'Elegí una parcela para construir tu hábito',
      ),
      ChoosingPlot(isValid: true) => const _CardContent(
        circleColor: AppColors.green,
        icon: Icons.check_rounded,
        iconColor: AppColors.cream,
        title: 'Parcela lista',
        body: 'Tocá otro lugar si querés moverla.',
      ),
      ChoosingPlot() => const _CardContent(
        circleColor: AppColors.coral,
        icon: Icons.priority_high_rounded,
        iconColor: AppColors.cream,
        title: 'Esa parcela se sale del terreno',
        body: 'Tocá un lugar más adentro para construir tu hábito.',
      ),
      ConfirmedPlot() => null,
    };
    if (content == null) return const SizedBox.shrink();

    // A transparent Material gives the texts the theme DefaultTextStyle
    // without painting anything or absorbing taps around the card.
    return SafeArea(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(AppShapes.radiusCard),
            boxShadow: const [_cardShadow],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              if (state is ChoosingPlot) ...[
                const SizedBox(height: 16),
                // The DS "plot buttons" pattern: two equal `lg` buttons.
                Row(
                  spacing: DsSpacing.s12,
                  children: [
                    Expanded(
                      child: DsButton(
                        variant: DsButtonVariant.secondary,
                        size: DsButtonSize.lg,
                        onPressed: () =>
                            ref.read(plotSelectionProvider.notifier).cancel(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    Expanded(
                      // DsButton dims itself to `opacity.40` when disabled.
                      child: DsButton(
                        variant: DsButtonVariant.primary,
                        size: DsButtonSize.lg,
                        onPressed: state.isValid
                            ? () => ref
                                  .read(plotSelectionProvider.notifier)
                                  .confirm()
                            : null,
                        child: const Text('Construir acá'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon circle plus title and optional body text.
class _CardContent extends StatelessWidget {
  const _CardContent({
    required this.circleColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.body,
  });

  final Color circleColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
          child: Icon(icon, size: 24, color: iconColor),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(color: AppColors.ink),
              ),
              if (body case final body?)
                Text(
                  body,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSoft,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
