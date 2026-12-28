import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/habit_exceptions.dart';
import '../game/habit/habit_providers.dart';
import 'app_root.dart';
import 'habit_toggle.dart';
import 'toast_provider.dart';

/// "Avanzar un día": moves the habit one day back in time. A failed save,
/// already rolled back by [HabitStore.advanceDay], shows [saveErrorToast].
Future<void> advanceDayOrToast(WidgetRef ref) async {
  try {
    await ref.read(habitStoreProvider.notifier).advanceDay();
  } on HabitStorageException {
    ref.read(toastProvider.notifier).show(saveErrorToast);
  }
}

/// "Reiniciar": deletes the saved habit and then restarts the app as on
/// the first launch. If the delete fails, nothing is restarted and
/// [saveErrorToast] is shown.
Future<void> resetOrToast(WidgetRef ref) async {
  // Read before the await: after the restart the old container is gone.
  final restart = ref.read(appRestartProvider);
  try {
    await ref.read(habitRepositoryProvider).clear();
  } on HabitStorageException {
    ref.read(toastProvider.notifier).show(saveErrorToast);
    return;
  }
  restart();
}
