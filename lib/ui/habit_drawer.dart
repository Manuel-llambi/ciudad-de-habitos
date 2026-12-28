import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/habit_detail.dart';
import '../game/motion/reduce_motion_provider.dart';
import 'app_text_styles.dart';
import 'ds_theme.dart';
import 'habit_card.dart';
import 'habit_detail_texts.dart';
import 'habit_drawer_provider.dart';
import 'habit_toggle.dart';

/// The "Ver mis edificios" drawer, shown at the bottom once the habit exists.
///
/// The drawer is the DS [DsDrawer] from the bottom, with its grab handle
/// (`showGrabber`), the title as `Drawer.Title` and the building count as
/// its `trailing`, on the right of the title. The DS draws the surface,
/// border, radius, shadow, padding, grab handle, title and separations.
///
/// Expanded or collapsed comes from [habitDrawerProvider]. [DsDrawer] is only
/// a surface, with no state of its own: expanded, the drawer gets its content
/// (the disabled "Construir nuevo hábito" button and, below it, the
/// [HabitCard] of the watched detail, whose checkbox goes to
/// [toggleTodayOrToast]); collapsed, it gets none. The drawer is as tall as
/// its content: no height is set here.
///
/// The tap on the title row is the app's (DS ADR 0024, rule 12): a
/// transparent band laid over the top of the drawer, from its top edge to
/// the bottom of the header row (grab handle, title and count), measured from
/// the real layout. The band is the row's only screen reader node: a button
/// with its expanded state and "Ver mis edificios, 1 edificio" as label; the
/// title and the count are excluded from semantics. The content stays below
/// the band, so tapping it never collapses the drawer.
///
/// The drag is the app's too: a vertical drag from anywhere on the drawer,
/// the content included, asks for the state its direction points to when the
/// finger lifts: up expands, down collapses, never a toggle. No threshold of
/// its own: Flutter's drag slop already tells a drag from a tap. The drawer
/// does not follow the finger. If the content ever scrolls, this drag
/// competes with the scroll and has to be revisited.
///
/// The motion is the app's: an [AnimatedSize] around the drawer animates its
/// height. The drawer sits on the bottom edge, so as it grows or shrinks its
/// top edge and the title row slide; the child is aligned to the top, so the
/// content is revealed from below. [motionDuration] is DS `duration.300`;
/// the curve is [expandCurve] to expand and [collapseCurve] to collapse (DS
/// motion DR5: ease out to enter, ease in to leave). The DS authors no easing
/// tokens yet (motion OQ1): if it does, they replace these Flutter curves.
/// With reduce motion ([reduceMotionProvider]) there is no [AnimatedSize]:
/// the change takes one frame.
///
/// Folding is unfolding in reverse: the content is not dropped in the frame
/// the drawer folds. [AnimatedSize] only animates when its child's height
/// changes, so while folding the drawer, still with its content, sits in an
/// [Align] whose `heightFactor` makes it report the folded height while it
/// paints whole: it overflows downwards and the [AnimatedSize] clip covers
/// it from below. Both heights come from the real layout (the expanded
/// drawer and the gap from the bottom of the header row, the title's as for
/// the band, to the bottom of the content), never from a number.
/// When the [AnimatedSize] ends, the content and the [Align] go: the drawer
/// already has the folded height and does not jump. Expanding half way
/// through keeps the content and grows from where the drawer was. With
/// reduce motion there is no [AnimatedSize] and no end: folded, there is no
/// content in the same frame.
///
/// Nothing is drawn without the habit detail: `BottomPanel` decides when the
/// drawer shows, but this widget reads a provider that can be null.
class HabitDrawer extends ConsumerStatefulWidget {
  const HabitDrawer({super.key});

  /// Duration of the expand and collapse: DS `duration.300`.
  static const Duration motionDuration = DsDuration.d300;

  /// Curve while expanding: ease out, as an element entering (DS DR5).
  static const Curve expandCurve = Curves.easeOut;

  /// Curve while collapsing: ease in, as an element leaving (DS DR5).
  static const Curve collapseCurve = Curves.easeIn;

  @override
  ConsumerState<HabitDrawer> createState() => _HabitDrawerState();
}

class _HabitDrawerState extends ConsumerState<HabitDrawer> {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();

  /// Height of the title band, from the top of the drawer to the bottom of
  /// the header row; null until the first layout is measured.
  double? _bandHeight;

  /// Whether the content is drawn: from the frame the drawer expands until
  /// the fold ends.
  bool _contentShown = false;

  /// Height of the drawer with its content, and the folded height derived
  /// from it; null until the content is laid out once.
  double? _unfoldedHeight;
  double? _foldedHeight;

  /// Vertical distance of the current drag; negative is up.
  double _dragDistance = 0;

  void _toggle() => ref.read(habitDrawerProvider.notifier).toggle();

  void _endDrag(DragEndDetails _) {
    final drawer = ref.read(habitDrawerProvider.notifier);
    if (_dragDistance < 0) drawer.expand();
    if (_dragDistance > 0) drawer.collapse();
    _dragDistance = 0;
  }

  /// Measures the bottom of the title in the drawer after layout. The header
  /// row centres the count on the title, so its bottom is the title's.
  void _measureBand(Duration _) {
    if (!mounted) return;
    final stack = _stackKey.currentContext?.findRenderObject();
    final title = _titleKey.currentContext?.findRenderObject();
    if (stack is! RenderBox || title is! RenderBox) return;
    if (!stack.hasSize || !title.hasSize) return;
    final bottom = title
        .localToGlobal(Offset(0, title.size.height), ancestor: stack)
        .dy;
    // Never a target under 44 (DS size.44), whatever the layout gives.
    final height = bottom < DsSize.s44 ? DsSize.s44 : bottom;
    final heights = _contentShown ? _measureHeights(stack, bottom) : null;
    final changed =
        height != _bandHeight ||
        (heights != null &&
            (heights.unfolded != _unfoldedHeight ||
                heights.folded != _foldedHeight));
    if (!changed) return;
    setState(() {
      _bandHeight = height;
      if (heights != null) {
        _unfoldedHeight = heights.unfolded;
        _foldedHeight = heights.folded;
      }
    });
  }

  /// Measures the drawer with its content: its height, and the folded height,
  /// that height less the gap from the bottom of the header row
  /// ([headerBottom], the title's, as for the band) to the bottom of the
  /// content.
  ({double unfolded, double folded})? _measureHeights(
    RenderBox stack,
    double headerBottom,
  ) {
    final content = _contentKey.currentContext?.findRenderObject();
    if (content is! RenderBox || !content.hasSize) return null;
    final contentBottom = content
        .localToGlobal(Offset(0, content.size.height), ancestor: stack)
        .dy;
    final unfolded = stack.size.height;
    return (
      unfolded: unfolded,
      folded: unfolded - (contentBottom - headerBottom),
    );
  }

  /// The [AnimatedSize] ended: a finished fold drops the content.
  void _onMotionEnd() {
    if (!mounted || ref.read(habitDrawerProvider) || !_contentShown) return;
    setState(() => _contentShown = false);
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(habitDetailProvider);
    if (detail == null) return const SizedBox.shrink();
    final expanded = ref.watch(habitDrawerProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    // Expanded, the content is drawn. Folded, it stays until the fold ends
    // (_onMotionEnd), except with reduce motion or without both heights
    // measured: there is no fold to wait for, so it goes at once.
    final folded = _foldedHeight;
    final unfolded = _unfoldedHeight;
    final canFold = folded != null && unfolded != null && unfolded > 0;
    if (expanded) _contentShown = true;
    if (!expanded && (reduceMotion || !canFold)) _contentShown = false;
    WidgetsBinding.instance.addPostFrameCallback(_measureBand);

    final drawer = DsDrawer(
      showGrabber: true,
      // The band reads the row once: the title and the count are excluded.
      title: ExcludeSemantics(
        child: KeyedSubtree(key: _titleKey, child: const Text(drawerTitle)),
      ),
      // The DS gives `trailing` no text style: the count takes the style of
      // `Drawer.Description` (Body role, 14/20/400, text.muted).
      trailing: ExcludeSemantics(
        child: Text(
          buildingCountLabel(1),
          style: AppTextStyles.of(context).body
              .copyWith(color: context.ds.textMuted),
        ),
      ),
      // The drawer takes a single child and stretches it across the surface:
      // the button and the card are stacked in a column, spacing.16 apart,
      // the gap the bottom drawer puts between its parts. The button is
      // disabled (onPressed: null): the MVP has a single habit. The card
      // shows the same detail this drawer watches, so midnight reaches it
      // through habitDetailProvider. Its checkbox toggles today exactly as
      // the badge does, error toast included, and never folds the drawer.
      child: _contentShown
          ? Column(
              key: _contentKey,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.s16,
              children: [
                DsButton(
                  onPressed: null,
                  variant: DsButtonVariant.primary,
                  size: DsButtonSize.lg,
                  icon: const Icon(LucideIcons.plus),
                  child: const Text(buildNewHabitLabel),
                ),
                HabitCard(
                  detail: detail,
                  onToggle: detail.toggleEnabled
                      ? () => toggleTodayOrToast(ref)
                      : null,
                ),
              ],
            )
          : null,
    );

    final band = _bandHeight;
    final surface = Stack(
      key: _stackKey,
      children: [
        drawer,
        if (band != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: band,
            child: Semantics(
              container: true,
              button: true,
              expanded: expanded,
              label: drawerTitleSemantics(1),
              onTap: _toggle,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _toggle,
              ),
            ),
          ),
      ],
    );

    final drawerWithDrag = GestureDetector(
      onVerticalDragStart: (_) => _dragDistance = 0,
      onVerticalDragUpdate: (details) =>
          _dragDistance += details.primaryDelta ?? 0,
      onVerticalDragEnd: _endDrag,
      child: surface,
    );
    // Reduce motion: no AnimatedSize, so the size changes in the same frame.
    // An AnimatedSize with Duration.zero is not an option: its animation
    // completes inside its own layout and Flutter asserts.
    if (reduceMotion) return drawerWithDrag;
    // Folding with the content: the drawer reports the folded height, so the
    // AnimatedSize animates to it, and paints whole, covered from below by
    // the AnimatedSize clip.
    final folding = !expanded && _contentShown;
    return AnimatedSize(
      duration: HabitDrawer.motionDuration,
      curve: expanded ? HabitDrawer.expandCurve : HabitDrawer.collapseCurve,
      alignment: Alignment.topCenter,
      onEnd: _onMotionEnd,
      child: folding
          ? Align(
              alignment: Alignment.topCenter,
              heightFactor: folded! / unfolded!,
              child: drawerWithDrag,
            )
          : drawerWithDrag,
    );
  }
}
