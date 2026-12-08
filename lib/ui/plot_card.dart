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
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            ref.read(plotSelectionProvider.notifier).cancel(),
                        style: _buttonStyle(backgroundColor: AppColors.peach),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BuildButton(
                        onPressed: state.isValid
                            ? () => ref
                                  .read(plotSelectionProvider.notifier)
                                  .confirm()
                            : null,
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

/// Shared look of the plot buttons ("Botones de parcela" in the design
/// system). No textStyle: the label takes the theme labelLarge role and the
/// button only changes its color (foregroundColor / disabledForegroundColor).
ButtonStyle _buttonStyle({required Color backgroundColor}) =>
    FilledButton.styleFrom(
      minimumSize: const Size(0, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShapes.radiusButton),
      ),
      elevation: 0,
      foregroundColor: AppColors.ink,
      backgroundColor: backgroundColor,
      disabledBackgroundColor: AppColors.progressTrack,
      disabledForegroundColor: AppColors.inkSoft,
    );

/// "Construir acá": the main button. Enabled, it carries the main button
/// shadow, which Material elevation cannot express (custom color and
/// offset); disabled, it is flat.
class _BuildButton extends StatelessWidget {
  const _BuildButton({required this.onPressed});

  final VoidCallback? onPressed;

  static const _mainShadow = BoxShadow(
    color: Color(0x59D66414),
    offset: Offset(0, 6),
    blurRadius: 16,
  );

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed,
      style: _buttonStyle(backgroundColor: AppColors.orange),
      child: const Text('Construir acá'),
    );
    if (onPressed == null) return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppShapes.radiusButton),
        boxShadow: const [_mainShadow],
      ),
      child: button,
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
