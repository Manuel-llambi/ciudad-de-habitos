import 'package:ds_ui/ds_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_detail.dart';
import 'habit_detail_texts.dart';

/// The habit card of the "Ver mis edificios" drawer. It reads no provider:
/// it takes the [detail] and the [onToggle] callback, so it is tested alone.
///
/// The card is the DS [DsCard], outlined. Its border tone is `success` when
/// the habit is completed today and `neutral` otherwise; the tone follows
/// [HabitDetail.completedToday], never [HabitDetail.checked]. The header is
/// the card's own row: the large DS [DsCheckbox] as its leading part, the
/// habit name as its title, the day progress as its description and the
/// stage chip (the DS [DsBadge], with no icon) as its trailing part, at the
/// end of the row. Below it, the card's content: one DS [DsMeter] with no
/// label, whose value is the percent and whose bar is filled at
/// [HabitDetail.progress]. Below the meter, the card's footer: the DS
/// [DsButton] "Ver en el mapa" (ghost, sm, no icon), disabled, at the end of
/// the row; it has no behaviour yet. The card shows neither the purpose nor
/// the reminder. The DS draws the surface, border, radius, padding, header,
/// separations, text styles, the whole checkbox (box, check, colours, focus
/// ring, disabled look and its 44×44 box), the chip, the percent, the bar and
/// the button (with its disabled look).
class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.detail, required this.onToggle});

  final HabitDetail detail;

  /// null disables the checkbox (detail.toggleEnabled == false). Whoever
  /// mounts the card decides it; the card never reads toggleEnabled.
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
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
      // The DS card sets the description style (body.md in text.muted).
      description: Text(
        dayProgressLabel(
          detail.completedDays,
          completedToday: detail.completedToday,
        ),
      ),
      // The header row ends with the chip, at its own width.
      trailing: DsBadge(child: Text(stageLabel(detail.stage))),
      // Below the meter, aligned to the end by the DS card. The button does
      // nothing yet: disabled, with no callback.
      footer: const DsButton(
        variant: DsButtonVariant.ghost,
        size: DsButtonSize.sm,
        onPressed: null,
        child: Text(viewOnMapLabel),
      ),
      // With no label and with the value, the meter keeps the row above the
      // bar, with the percent at its end.
      child: DsMeter(
        value: detail.progress,
        min: 0,
        max: 1,
        showValue: true,
        valueText: percentLabel(detail.percent),
      ),
    );
  }
}
