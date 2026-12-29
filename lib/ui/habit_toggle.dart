import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/habit_exceptions.dart';
import '../game/habit/habit_providers.dart';
import 'toast_provider.dart';

/// The toast shown when saving or deleting the habit fails (Content System,
/// 7.9, "Error al guardar"). Shared by the checkbox and the dev tools actions
/// so they all show the same message.
const saveErrorToast = ToastMessage(
  title: 'No pudimos guardar los cambios.',
  description: 'Probá de nuevo en un rato.',
);

/// Toggles today on the habit, as both the badge's and the card's checkbox
/// do. A tap that crossed midnight on a finished habit does nothing; a failed
/// save, already rolled back by [HabitStore.toggleToday], shows
/// [saveErrorToast].
Future<void> toggleTodayOrToast(WidgetRef ref) async {
  try {
    await ref.read(habitStoreProvider.notifier).toggleToday();
  } on HabitAlreadyCompletedException {
    // A tap that crossed midnight on a finished habit: nothing to do.
  } on HabitStorageException {
    ref.read(toastProvider.notifier).show(saveErrorToast);
  }
}
