import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/habit.dart';
import '../../domain/habit_exceptions.dart';
import '../../domain/habit_repository.dart';
import '../../domain/plot.dart';
import '../../domain/reminder_time.dart';
import 'today_provider.dart';

/// Where the habit is saved. Overridden in main with the real repository.
final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => throw UnimplementedError('overridden in main'),
);

/// The habit loaded before runApp, or null if there is none.
final initialHabitProvider = Provider<Habit?>((ref) => null);

/// Picks the seed of a new habit.
final habitSeedProvider = Provider<int Function()>(
  (ref) =>
      () => Random().nextInt(1 << 31),
);

/// The app's habit, or null before it is created.
class HabitStore extends Notifier<Habit?> {
  @override
  Habit? build() => ref.read(initialHabitProvider);

  /// Builds and saves the habit, and only then publishes it. Rethrows
  /// [HabitStorageException]; the state does not change on failure.
  Future<void> create({
    required String name,
    required String purpose,
    required ReminderTime reminder,
    required Plot plot,
  }) async {
    final habit = Habit.create(
      name: name,
      purpose: purpose,
      reminder: reminder,
      plot: plot,
      seed: ref.read(habitSeedProvider)(),
    );
    await ref.read(habitRepositoryProvider).save(habit);
    state = habit;
  }

  /// Completes today, or undoes it if it is already completed. Publishes the
  /// new habit at once, then saves. Does nothing without a habit. On
  /// [HabitStorageException] restores the previous habit, unless a newer
  /// toggle already replaced it, and rethrows. [HabitAlreadyCompletedException]
  /// propagates without touching the state.
  Future<void> toggleToday() async {
    final before = state;
    if (before == null) return;
    final today = ref.read(todayProvider);
    final after = before.isCompletedOn(today)
        ? before.uncomplete(today)
        : before.complete(today);
    state = after;
    try {
      await ref.read(habitRepositoryProvider).save(after);
    } on HabitStorageException {
      // A newer tap may have replaced the state; only undo our own change.
      if (identical(state, after)) state = before;
      rethrow;
    }
  }

  /// Moves every completed date one day back (dev tools), so today is free
  /// again. Publishes the new habit at once, then saves. Does nothing without
  /// a habit. On [HabitStorageException] restores the previous habit, unless
  /// a newer change already replaced it, and rethrows.
  Future<void> advanceDay() async {
    final before = state;
    if (before == null) return;
    final after = before.shiftedBackOneDay();
    state = after;
    try {
      await ref.read(habitRepositoryProvider).save(after);
    } on HabitStorageException {
      // A newer change may have replaced the state; only undo our own change.
      if (identical(state, after)) state = before;
      rethrow;
    }
  }
}

final habitStoreProvider = NotifierProvider<HabitStore, Habit?>(HabitStore.new);
