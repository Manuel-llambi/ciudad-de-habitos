import 'package:ds_ui/ds_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_detail.dart';
import 'app_text_styles.dart';
import 'ds_theme.dart';
import 'habit_detail_texts.dart';

/// The habit card of the "Ver mis edificios" drawer. It reads no provider:
/// it takes the [detail] and the [onToggle] callback, so it is tested alone.
///
/// The card is the DS [DsCard], outlined. Its border tone is `success` when
/// the habit is completed today and `neutral` otherwise; the tone follows
/// [HabitDetail.completedToday], never [HabitDetail.checked]. The header is
/// the card's own: the large DS [DsCheckbox] as its leading part, the habit
/// name as its title and the building type as its description. Below it, the
/// purpose, which is left out when empty. The DS draws the surface, border,
/// radius, padding, header, separations and the whole checkbox (box, check,
/// colours, focus ring, disabled look and its 44×44 box).
///
/// Still to come, each blocked by a missing `ds_ui` piece (see
/// docs/specs/2026-12-22-habit-detail/tasks.md): the stage chip, percent and
/// meter (T11), and the footer (T12).
class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.detail, required this.onToggle});

  final HabitDetail detail;

  /// null disables the checkbox (detail.toggleEnabled == false). Whoever
  /// mounts the card decides it; the card never reads toggleEnabled.
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final purpose = detail.purpose;
    final onToggle = this.onToggle;
    return DsCard(
      tone: detail.completedToday ? DsCardTone.success : DsCardTone.neutral,
      // The DS checkbox has no label part: the app names it for the screen
      // reader, and merges that label with the checkbox's own node.
      leading: MergeSemantics(
        child: Semantics(
          label: checkTodayLabel(detail.name),
          child: DsCheckbox(
            value: detail.checked,
            onChanged: onToggle == null ? null : (_) => onToggle(),
            size: DsCheckboxSize.lg,
          ),
        ),
      ),
      title: Text(detail.name),
      description: const Text(buildingTypeLabel),
      // Body role of the app (14/20/400, text.default): the DS card sets no
      // style for its content.
      child: purpose.isEmpty
          ? null
          : Text(
              purpose,
              style: AppTextStyles.of(context).body
                  .copyWith(color: context.ds.textDefault),
            ),
    );
  }
}
