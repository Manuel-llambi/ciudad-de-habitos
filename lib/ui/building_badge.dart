import 'package:ds_tokens/ds_tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';
import 'ds_theme.dart';

/// Badge that floats below the habit's plot: the done checkbox and the habit
/// name ("Badge del edificio" in context/design-system.md), with no stage
/// badge. Presentational: what it shows depends only on its fields, plus a
/// short "pop" of the box when [checked] goes from false to true.
class BuildingBadge extends StatefulWidget {
  const BuildingBadge({
    super.key,
    required this.name,
    required this.checked,
    this.onToggle,
  });

  /// Key of the pill: the 56 high container, up to [maxWidth] wide.
  static const pillKey = ValueKey('buildingBadge.pill');

  /// Key of the visible checkbox box.
  static const checkboxKey = ValueKey('buildingBadge.checkbox');

  /// Key of the checkbox tap zone.
  static const tapZoneKey = ValueKey('buildingBadge.tapZone');

  /// Widest the badge gets; longer names are cut with an ellipsis. A
  /// component constant, not a DS token (context/decisions.md, 2026-12-10).
  static const double maxWidth = 240;

  final String name;
  final bool checked;

  /// Called when the checkbox is tapped; `null` means it does nothing.
  final VoidCallback? onToggle;

  /// Inset of the box inside its tap zone, on the top, bottom and left.
  static const double _boxInset = DsSpacing.s12;

  /// Side of the tap zone, which is also the badge height (context/decisions.md,
  /// 2026-12-11); above the 44x44 minimum.
  static const double _tapZone = DsSize.s56;

  /// The tap zone already reaches this far right of the box, so only the rest
  /// of the box-to-name gap is added after it.
  static const double _tapZoneRightOfBox = _tapZone - _boxInset - DsSize.s32;

  @override
  State<BuildingBadge> createState() => _BuildingBadgeState();
}

class _BuildingBadgeState extends State<BuildingBadge>
    with SingleTickerProviderStateMixin {
  /// Peak scale of the "pop" (context/design-system.md, Casilla de cumplido).
  static const double _popPeak = 1.15;

  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: DsDuration.d200,
  );

  /// 1 -> 1.15 -> 1, peak at the middle. The rise eases out so it reaches the
  /// peak at rest, and the return eases in and out so it starts from rest
  /// there and settles at 1 with no velocity jump at either end.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: _popPeak,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: _popPeak,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 1,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(BuildingBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a change to checked pops: not mounting checked, not unchecking.
    // From 0, so it also pops again after a finished pop.
    if (!oldWidget.checked && widget.checked) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name;
    final checked = widget.checked;
    final onToggle = widget.onToggle;
    final colors = context.ds;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: BuildingBadge.maxWidth),
      child: DecoratedBox(
        key: BuildingBadge.pillKey,
        decoration: BoxDecoration(
          color: colors.surfaceOverlay,
          borderRadius: const BorderRadius.all(Radius.circular(DsRadius.full)),
          boxShadow: DsShadow.md,
        ),
        child: SizedBox(
          height: BuildingBadge._tapZone,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Only the tap zone reacts to taps; with a null onToggle it has
              // no action at all. The finger goes through the GestureDetector
              // and the screen reader through Semantics.onTap; the detector is
              // excluded from semantics so there is a single node with tap.
              Semantics(
                container: true,
                checked: checked,
                enabled: onToggle != null,
                label: 'Cumplir «$name» hoy',
                onTap: onToggle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: onToggle,
                  child: SizedBox.square(
                    key: BuildingBadge.tapZoneKey,
                    dimension: BuildingBadge._tapZone,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: BuildingBadge._boxInset,
                        ),
                        // Disabled (onToggle null) dims only the box, checked
                        // or not; no transition and no layout change.
                        child: Opacity(
                          opacity: widget.onToggle == null ? DsOpacity.o40 : 1,
                          // The pop scales only the box, from its center; a
                          // transform, so the layout does not move.
                          child: ScaleTransition(
                            scale: _scale,
                            child: Container(
                              key: BuildingBadge.checkboxKey,
                              width: DsSize.s32,
                              height: DsSize.s32,
                              // Checked: success.default with a centered check and
                              // no border. Empty: bg.default with a 2 px border.
                              // Only the look changes; the layout stays the same.
                              decoration: BoxDecoration(
                                color: checked
                                    ? colors.successDefault
                                    : colors.bgDefault,
                                border: checked
                                    ? null
                                    : Border.all(
                                        color: AppColors.checkboxBorder,
                                        width: DsBorderWidth.b2,
                                      ),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(DsRadius.r8),
                                ),
                              ),
                              child: checked
                                  ? Icon(
                                      LucideIcons.check,
                                      size: DsSize.s20,
                                      color: colors.successOn,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                width: DsSpacing.s12 - BuildingBadge._tapZoneRightOfBox,
              ),
              // Loose fit: a short name keeps its own width, a long one gets
              // what is left up to maxWidth and is cut with an ellipsis.
              Flexible(
                child: Text(
                  name,
                  style: AppTextStyles.of(context).bodyStrong
                      .copyWith(color: colors.textDefault),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: DsSpacing.s20),
            ],
          ),
        ),
      ),
    );
  }
}
