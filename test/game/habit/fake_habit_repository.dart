import 'dart:async';

import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/habit_repository.dart';

/// In-memory [HabitRepository] for tests, with knobs to make a save or a
/// clear fail or wait.
class FakeHabitRepository implements HabitRepository {
  /// The last habit whose save finished successfully; null after a
  /// successful clear.
  Habit? saved;

  /// Calls to [save], counted on entry, including failed ones.
  int saveCount = 0;

  /// When true, the next [save] throws [HabitStorageException] and resets
  /// this flag.
  bool failNext = false;

  /// Calls to [clear], counted on entry, including failed ones.
  int clearCount = 0;

  /// When true, the next [clear] throws [HabitStorageException], leaves
  /// [saved] untouched and resets this flag.
  bool failNextClear = false;

  /// When set, save and clear wait for it before finishing.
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

  @override
  Future<void> clear() async {
    clearCount++;
    if (failNextClear) {
      failNextClear = false;
      throw const HabitStorageException('fake failure');
    }
    final wait = pending;
    if (wait != null) await wait.future;
    saved = null;
  }
}
