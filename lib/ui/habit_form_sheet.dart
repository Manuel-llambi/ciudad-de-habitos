import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Bottom form that creates the habit on the confirmed plot: name,
/// purpose, reminder time and the fixed 7 day duration.
class HabitFormSheet extends ConsumerStatefulWidget {
  const HabitFormSheet({super.key});

  @override
  ConsumerState<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends ConsumerState<HabitFormSheet> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = textTheme.titleMedium?.copyWith(color: AppColors.ink);
    final label = textTheme.bodyMedium?.copyWith(color: AppColors.ink);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nuevo hábito', style: title),
        Text('¿Qué hábito querés construir?', style: label),
        const TextField(
          decoration: InputDecoration(hintText: 'Leer 20 minutos'),
        ),
        Text('¿Para qué?', style: label),
        const TextField(
          minLines: 3,
          maxLines: null,
          decoration: InputDecoration(hintText: 'Para dormir mejor'),
        ),
        Text('Recordatorio', style: label),
        Text('21:00', style: label),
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
            const Expanded(
              child: FilledButton(onPressed: null, child: Text('Empezar obra')),
            ),
          ],
        ),
      ],
    );
  }
}
