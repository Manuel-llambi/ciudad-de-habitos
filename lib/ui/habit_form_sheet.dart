import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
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
  TimeOfDay _reminder = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() {
    super.initState();
    // Rebuilds on every change so the button follows the name.
    _name = TextEditingController()..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _canStart => _name.text.trim().isNotEmpty;

  /// Opens the native Material time picker at the chosen time and keeps
  /// the new one only if the user confirms.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder,
    );
    if (picked != null && mounted) setState(() => _reminder = picked);
  }

  /// Creates the habit: wired in T16.
  void _start() {}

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
          const TextField(
            minLines: 3,
            maxLines: null,
            maxLength: Habit.maxPurposeLength,
            buildCounter: _noCounter,
            decoration: InputDecoration(hintText: 'Para dormir mejor'),
          ),
          Text('Recordatorio', style: label),
          InkWell(
            onTap: _pickTime,
            child: Text(_reminder.format(context), style: label),
          ),
          Text('Duración: 7 días', style: label),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  // Goes back to choosing the plot: wired in T16.
                  onPressed: () {},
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
