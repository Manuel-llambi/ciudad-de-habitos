import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the habit drawer is expanded. Interface state kept in memory only:
/// it starts folded every time the app opens and is never saved.
class HabitDrawerNotifier extends Notifier<bool> {
  @override
  bool build() => false; // folded

  /// Expands the drawer. Does not notify if it is already expanded.
  void expand() => state = true;

  /// Folds the drawer. Does not notify if it is already folded.
  void collapse() => state = false;

  /// Switches between folded and expanded.
  void toggle() => state = !state;
}

/// Not autoDispose, so the drawer does not fold on its own when nobody
/// listens for a moment.
final habitDrawerProvider = NotifierProvider<HabitDrawerNotifier, bool>(
  HabitDrawerNotifier.new,
);
