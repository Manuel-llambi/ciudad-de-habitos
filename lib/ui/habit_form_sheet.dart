import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../domain/habit_exceptions.dart';
import '../domain/reminder_time.dart';
import '../game/habit/habit_providers.dart';
import '../game/plot/plot_selection.dart';

import 'package:ds_tokens/ds_tokens.dart';

import 'app_text_styles.dart';
import 'ds_theme.dart';

/// Bottom form that creates the habit on the confirmed plot: name,
/// purpose, reminder time and the fixed 7 day duration.
class HabitFormSheet extends ConsumerStatefulWidget {
  const HabitFormSheet({super.key});

  @override
  ConsumerState<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends ConsumerState<HabitFormSheet> {
  late final TextEditingController _name;
  final TextEditingController _purpose = TextEditingController();
  TimeOfDay _reminder = const TimeOfDay(hour: 21, minute: 0);

  /// True while the habit is being saved, so a second tap cannot create
  /// another one.
  bool _saving = false;

  /// True after a failed save, until the form goes away.
  bool _error = false;

  @override
  void initState() {
    super.initState();
    // Rebuilds on every change so the button follows the name.
    _name = TextEditingController()..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _purpose.dispose();
    super.dispose();
  }

  bool get _canStart => _name.text.trim().isNotEmpty && !_saving;

  /// Opens the native Material time picker at the chosen time and keeps
  /// the new one only if the user confirms.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder,
    );
    if (picked != null && mounted) setState(() => _reminder = picked);
  }

  /// Creates the habit on the confirmed plot. The texts go as typed:
  /// [Habit.create] trims them.
  Future<void> _start() async {
    // BottomPanel only shows the form with a confirmed plot.
    final plot = (ref.read(plotSelectionProvider) as ConfirmedPlot).plot;
    setState(() => _saving = true);
    try {
      await ref
          .read(habitStoreProvider.notifier)
          .create(
            name: _name.text,
            purpose: _purpose.text,
            reminder: ReminderTime(_reminder.hour, _reminder.minute),
            plot: plot,
          );
    } on HabitStorageException {
      // The form may be gone (for example after "Volver" while saving).
      if (!mounted) return;
      // Keeps what was typed so the user can retry.
      setState(() {
        _saving = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final colors = context.ds;
    final title = styles.drawerTitle.copyWith(color: colors.textDefault);
    final label = styles.fieldLabel.copyWith(color: colors.textDefault);
    final body = styles.body.copyWith(color: colors.textDefault);

    // The DS drawer: its two layer shadow does not fit Material elevation.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceOverlay,
        border: Border.all(color: colors.borderSubtle, width: DsBorderWidth.b1),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DsRadius.r24),
        ),
        boxShadow: DsShadow.xl,
      ),
      // CityApp has no Scaffold, so the keyboard inset in this padding is
      // what lifts the form above the keyboard.
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          DsSpacing.s24,
          DsSpacing.s12,
          DsSpacing.s24,
          DsSpacing.s24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpacing.s16,
          children: [
            const Center(child: _GrabHandle()),
            Text('Nuevo hábito', style: title),
            _Field(
              label: Text('¿Qué hábito querés construir?', style: label),
              child: TextField(
                controller: _name,
                maxLength: Habit.maxNameLength,
                buildCounter: _noCounter,
                style: body,
                decoration: _inputDecoration(
                  styles,
                  colors,
                  hint: 'Leer 20 minutos',
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsSpacing.s12,
                    vertical: DsSpacing.s12,
                  ),
                ),
              ),
            ),
            _Field(
              label: Text('¿Para qué?', style: label),
              child: TextField(
                controller: _purpose,
                minLines: 3,
                maxLines: null,
                maxLength: Habit.maxPurposeLength,
                buildCounter: _noCounter,
                style: body,
                decoration:
                    _inputDecoration(
                      styles,
                      colors,
                      hint: 'Para dormir mejor',
                      padding: const EdgeInsets.symmetric(
                        horizontal: DsSpacing.s12,
                        vertical: DsSpacing.s8,
                      ),
                    ).copyWith(
                      constraints: const BoxConstraints(minHeight: DsSize.s80),
                    ),
              ),
            ),
            _Field(
              label: Text('Recordatorio', style: label),
              child: _TimeField(
                time: _reminder.format(context),
                style: body,
                onTap: _pickTime,
              ),
            ),
            _DurationStrip(
              label: body,
              days: styles.bodyStrong.copyWith(color: colors.textDefault),
            ),
            // The DS `Field.Error`: icon and text in the danger text color.
            if (_error)
              Row(
                spacing: DsSpacing.s6,
                children: [
                  Icon(
                    LucideIcons.circleX,
                    size: DsSize.s16,
                    color: colors.dangerText,
                  ),
                  Expanded(
                    child: Text(
                      'No se pudo guardar. Probá de nuevo.',
                      style: styles.error.copyWith(color: colors.dangerText),
                    ),
                  ),
                ],
              ),
            // The DS "plot buttons" pattern: two equal `lg` buttons.
            Row(
              spacing: DsSpacing.s12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.read(plotSelectionProvider.notifier).back(),
                    style: _buttonStyle(
                      styles,
                      background: colors.bgDefault,
                      foreground: colors.textDefault,
                      side: BorderSide(
                        color: colors.borderDefault,
                        width: DsBorderWidth.b1,
                      ),
                    ),
                    child: const Text('Volver'),
                  ),
                ),
                Expanded(
                  // A disabled DS button keeps its colors at 40 % (A5). The
                  // Opacity stays in the tree so the button keeps its state.
                  child: Opacity(
                    opacity: _canStart ? 1 : DsOpacity.o40,
                    child: FilledButton(
                      onPressed: _canStart ? _start : null,
                      style: _buttonStyle(
                        styles,
                        background: colors.brandDefault,
                        foreground: colors.brandOn,
                      ),
                      child: const Text('Empezar obra'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The DS `Input` decoration shared by the two text fields: white fill,
/// 1 px border that turns into a 2 px focus border without moving the
/// content, and the hint in the subtle text color.
InputDecoration _inputDecoration(
  AppTextStyles styles,
  DsColors colors, {
  required String hint,
  required EdgeInsets padding,
}) => InputDecoration(
  hintText: hint,
  hintStyle: styles.body.copyWith(color: colors.textSubtle),
  filled: true,
  fillColor: colors.bgDefault,
  isDense: true,
  contentPadding: padding,
  enabledBorder: OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(DsRadius.r12)),
    borderSide: BorderSide(
      color: colors.borderDefault,
      width: DsBorderWidth.b1,
    ),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(DsRadius.r12)),
    borderSide: BorderSide(color: colors.borderFocus, width: DsBorderWidth.b2),
  ),
);

/// The DS `Button` `lg`: a 44 high pill without shadow, 20 side padding
/// and the button text style in [foreground]. The colors hold in every
/// state, so a disabled button is not greyed out (the caller dims it).
ButtonStyle _buttonStyle(
  AppTextStyles styles, {
  required Color background,
  required Color foreground,
  BorderSide? side,
}) => ButtonStyle(
  backgroundColor: WidgetStatePropertyAll(background),
  foregroundColor: WidgetStatePropertyAll(foreground),
  textStyle: WidgetStatePropertyAll(styles.button.copyWith(color: foreground)),
  elevation: const WidgetStatePropertyAll(0),
  side: side == null ? null : WidgetStatePropertyAll(side),
  shape: const WidgetStatePropertyAll(StadiumBorder()),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: DsSpacing.s20),
  ),
  minimumSize: const WidgetStatePropertyAll(Size.square(DsSize.s44)),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// A DS `Field`: the label 6 above its input.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final Widget label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DsSpacing.s6,
    children: [label, child],
  );
}

/// The reminder time inside the `Input` frame, between a bell and a clock.
/// It is not a text field: the whole 44 high frame opens the time picker.
class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.time,
    required this.style,
    required this.onTap,
  });

  final String time;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Material(
      color: colors.bgDefault,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(DsRadius.r12)),
        side: BorderSide(color: colors.borderDefault, width: DsBorderWidth.b1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: DsSize.s44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpacing.s12),
            child: Row(
              spacing: DsSpacing.s8,
              children: [
                Icon(
                  LucideIcons.bell,
                  size: DsSize.s16,
                  color: colors.textSubtle,
                ),
                Expanded(child: Text(time, style: style)),
                Icon(
                  LucideIcons.clock,
                  size: DsSize.s16,
                  color: colors.textSubtle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawer grab handle: a fully rounded 40 x 4 bar.
class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: DsSize.s40,
    height: DsSize.s4,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.ds.borderStrong,
        borderRadius: const BorderRadius.all(Radius.circular(DsRadius.full)),
      ),
    ),
  );
}

/// The fixed duration of the habit, with the metrics of the DS `Toast`.
/// It shows information only: nothing in it responds to taps.
class _DurationStrip extends StatelessWidget {
  const _DurationStrip({required this.label, required this.days});

  final TextStyle label;
  final TextStyle days;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.ds.brandSubtle,
      borderRadius: const BorderRadius.all(Radius.circular(DsRadius.r8)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(DsSpacing.s16),
      child: Row(
        spacing: DsSpacing.s12,
        children: [
          Icon(
            LucideIcons.calendar,
            size: DsSize.s20,
            color: context.ds.brandDefault,
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Duración: ', style: label),
                  TextSpan(text: '7 días', style: days),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Hides the counter Flutter adds with `maxLength`: the form shows none.
Widget? _noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => null;
