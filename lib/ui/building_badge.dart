import 'package:ds_tokens/ds_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'app_text_styles.dart';

/// Badge that floats over the habit's plot: the done checkbox and the habit
/// name ("Badge del edificio" in context/design-system.md), with no stage
/// badge. Presentational: what it shows depends only on its fields.
class BuildingBadge extends StatelessWidget {
  const BuildingBadge({
    super.key,
    required this.name,
    required this.checked,
    this.onToggle,
  });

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
  static const double _boxInset = DsSpacing.s6;

  /// The tap zone already reaches this far right of the box, so only the rest
  /// of the box-to-name gap is added after it.
  static const double _tapZoneRightOfBox =
      DsSize.s44 - _boxInset - DsSize.s32;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(
        height: DsSize.s44,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Only the tap zone reacts to taps; with a null onToggle it has
            // no action at all.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: SizedBox.square(
                key: tapZoneKey,
                dimension: DsSize.s44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: _boxInset),
                    child: Container(
                      key: checkboxKey,
                      width: DsSize.s32,
                      height: DsSize.s32,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(DsRadius.r8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: DsSpacing.s8 - _tapZoneRightOfBox),
            // Loose fit: a short name keeps its own width, a long one gets
            // what is left up to maxWidth and is cut with an ellipsis.
            Flexible(
              child: Text(
                name,
                style: AppTextStyles.of(context).bodyStrong,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: DsSpacing.s16),
          ],
        ),
      ),
    );
  }
}
