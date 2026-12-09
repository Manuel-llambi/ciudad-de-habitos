import 'dart:async';

import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/habit_repository.dart';

/// In-memory [HabitRepository] for tests, with knobs to make a save fail
/// or wait.
class FakeHabitRepository implements HabitRepository {
  /// The last habit whose save finished successfully.
  Habit? saved;

  /// Calls to [save], counted on entry, including failed ones.
  int saveCount = 0;

  /// When true, the next [save] throws [HabitStorageException] and resets
  /// this flag.
  bool failNext = false;

  /// When set, [save] waits for it before finishing.
  Completer<void>? pending;

  @override
  Habit? load() => saved;

  @override
  Future<void> save(Habit habit) async {
    saveCount++;
    if (failNext) {
      failNext = false;
      throw const HabitStorageException('fake failure');
    }
    final wait = pending;
    if (wait != null) await wait.future;
    saved = habit;
  }
}
