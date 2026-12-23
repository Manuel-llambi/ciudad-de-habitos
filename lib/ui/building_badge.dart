import 'package:ds_ui/ds_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'habit_detail_texts.dart';

/// Badge that floats below the habit's plot: the done checkbox and the habit
/// name ("Badge del edificio" in context/design-system.md), with no stage
/// badge. Presentational: what it shows depends only on its fields.
///
/// The badge is the DS [DsCheckboxChip], drawn by the DS: pill, box, check,
/// label style, focus ring and disabled look. The app gives it the state, the
/// name and the accessible label, and caps its width.
class BuildingBadge extends StatelessWidget {
  const BuildingBadge({
    super.key,
    required this.name,
    required this.checked,
    this.onToggle,
  });

  /// Widest the badge gets; longer names are cut with an ellipsis. A layout
  /// constant around the DS chip, not a DS token (context/decisions.md,
  /// 2026-12-10).
  static const double maxWidth = 240;

  final String name;
  final bool checked;

  /// Called when the chip is tapped; `null` disables it.
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final onToggle = this.onToggle;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: DsCheckboxChip(
        value: checked,
        onChanged: onToggle == null ? null : (_) => onToggle(),
        // The chip merges its label into the checkbox node; the screen reader
        // hears the app's label, the eye reads the name.
        child: Semantics(
          label: checkTodayLabel(name),
          excludeSemantics: true,
          child: Text(
            name,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
