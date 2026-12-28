import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/habit_exceptions.dart';
import '../game/habit/habit_providers.dart';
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
