import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../domain/habit_exceptions.dart';
import '../domain/reminder_time.dart';
import '../game/habit/habit_providers.dart';
import '../game/plot/plot_selection.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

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
    final title = styles.drawerTitle.copyWith(color: AppColors.textDefault);
    final label = styles.fieldLabel.copyWith(color: AppColors.textDefault);
    final body = styles.body.copyWith(color: AppColors.textDefault);

    // The DS drawer: its two layer shadow does not fit Material elevation.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceOverlay,
        border: Border.all(
          color: AppColors.borderSubtle,
          width: AppShapes.borderWidth1,
        ),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppShapes.radius24),
        ),
        boxShadow: AppShapes.shadowXl,
      ),
      // CityApp has no Scaffold, so the keyboard inset in this padding is
      // what lifts the form above the keyboard.
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppShapes.spacing24,
          AppShapes.spacing12,
          AppShapes.spacing24,
          AppShapes.spacing24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppShapes.spacing16,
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
                  hint: 'Leer 20 minutos',
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppShapes.spacing12,
                    vertical: AppShapes.spacing12,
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
                      hint: 'Para dormir mejor',
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppShapes.spacing12,
                        vertical: AppShapes.spacing8,
                      ),
                    ).copyWith(
                      constraints: const BoxConstraints(
                        minHeight: AppShapes.size80,
                      ),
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
              days: styles.bodyStrong.copyWith(color: AppColors.textDefault),
            ),
            // The DS `Field.Error`: icon and text in the danger text color.
            if (_error)
              Row(
                spacing: AppShapes.spacing6,
                children: [
                  const Icon(
                    LucideIcons.circleX,
                    size: AppShapes.size16,
                    color: AppColors.dangerText,
                  ),
                  Expanded(
                    child: Text(
                      'No se pudo guardar. Probá de nuevo.',
                      style: styles.error.copyWith(
                        color: AppColors.dangerText,
                      ),
                    ),
                  ),
                ],
              ),
            // The DS "plot buttons" pattern: two equal `lg` buttons.
            Row(
              spacing: AppShapes.spacing12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.read(plotSelectionProvider.notifier).back(),
                    style: _buttonStyle(
                      styles,
                      background: AppColors.bgDefault,
                      foreground: AppColors.textDefault,
                      side: const BorderSide(
                        color: AppColors.borderDefault,
                        width: AppShapes.borderWidth1,
                      ),
                    ),
                    child: const Text('Volver'),
                  ),
                ),
                Expanded(
                  // A disabled DS button keeps its colors at 40 % (A5). The
                  // Opacity stays in the tree so the button keeps its state.
                  child: Opacity(
                    opacity: _canStart ? 1 : AppShapes.opacity40,
                    child: FilledButton(
                      onPressed: _canStart ? _start : null,
                      style: _buttonStyle(
                        styles,
                        background: AppColors.brandDefault,
                        foreground: AppColors.brandOn,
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
  AppTextStyles styles, {
  required String hint,
  required EdgeInsets padding,
}) => InputDecoration(
  hintText: hint,
  hintStyle: styles.body.copyWith(color: AppColors.textSubtle),
  filled: true,
  fillColor: AppColors.bgDefault,
  isDense: true,
  contentPadding: padding,
  enabledBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppShapes.radius12)),
    borderSide: BorderSide(
      color: AppColors.borderDefault,
      width: AppShapes.borderWidth1,
    ),
  ),
  focusedBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppShapes.radius12)),
    borderSide: BorderSide(
      color: AppColors.borderFocus,
      width: AppShapes.borderWidth2,
    ),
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
    EdgeInsets.symmetric(horizontal: AppShapes.spacing20),
  ),
  minimumSize: const WidgetStatePropertyAll(Size.square(AppShapes.size44)),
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
    spacing: AppShapes.spacing6,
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
  Widget build(BuildContext context) => Material(
    color: AppColors.bgDefault,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppShapes.radius12)),
      side: BorderSide(
        color: AppColors.borderDefault,
        width: AppShapes.borderWidth1,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: AppShapes.size44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppShapes.spacing12),
          child: Row(
            spacing: AppShapes.spacing8,
            children: [
              const Icon(
                LucideIcons.bell,
                size: AppShapes.size16,
                color: AppColors.textSubtle,
              ),
              Expanded(child: Text(time, style: style)),
              const Icon(
                LucideIcons.clock,
                size: AppShapes.size16,
                color: AppColors.textSubtle,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The drawer grab handle: a fully rounded 40 x 4 bar.
class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: AppShapes.size40,
    height: AppShapes.size4,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.borderStrong,
        borderRadius: BorderRadius.all(Radius.circular(AppShapes.radiusFull)),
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
    decoration: const BoxDecoration(
      color: AppColors.brandSubtle,
      borderRadius: BorderRadius.all(Radius.circular(AppShapes.radius8)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppShapes.spacing16),
      child: Row(
        spacing: AppShapes.spacing12,
        children: [
          const Icon(
            LucideIcons.calendar,
            size: AppShapes.size20,
            color: AppColors.brandDefault,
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
