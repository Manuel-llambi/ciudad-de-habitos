import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../domain/habit_exceptions.dart';
import '../domain/reminder_time.dart';
import '../game/habit/habit_providers.dart';
import '../game/plot/plot_selection.dart';
import 'app_colors.dart';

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
    final textTheme = Theme.of(context).textTheme;
    final title = textTheme.titleMedium?.copyWith(color: AppColors.ink);
    final label = textTheme.bodyMedium?.copyWith(color: AppColors.ink);

    // CityApp has no Scaffold, so this padding is what lifts the form
    // above the keyboard.
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Nuevo hábito', style: title),
          Text('¿Qué hábito querés construir?', style: label),
          TextField(
            controller: _name,
            maxLength: Habit.maxNameLength,
            buildCounter: _noCounter,
            decoration: const InputDecoration(hintText: 'Leer 20 minutos'),
          ),
          Text('¿Para qué?', style: label),
          TextField(
            controller: _purpose,
            minLines: 3,
            maxLines: null,
            maxLength: Habit.maxPurposeLength,
            buildCounter: _noCounter,
            decoration: const InputDecoration(hintText: 'Para dormir mejor'),
          ),
          Text('Recordatorio', style: label),
          InkWell(
            onTap: _pickTime,
            child: Text(_reminder.format(context), style: label),
          ),
          Text('Duración: 7 días', style: label),
          // The message color is style work (T27); here it takes the role.
          if (_error)
            Text(
              'No se pudo guardar. Probá de nuevo.',
              style: textTheme.bodyMedium,
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(plotSelectionProvider.notifier).back(),
                  child: const Text('Volver'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: _canStart ? _start : null,
                  child: const Text('Empezar obra'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hides the counter Flutter adds with `maxLength`: the form shows none.
Widget? _noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => null;
