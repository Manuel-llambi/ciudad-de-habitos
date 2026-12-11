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
    return SizedBox(
      height: DsSize.s44,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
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
          const SizedBox(width: DsSpacing.s8 - _tapZoneRightOfBox),
          Text(name, style: AppTextStyles.of(context).bodyStrong),
          const SizedBox(width: DsSpacing.s16),
        ],
      ),
    );
  }
}
