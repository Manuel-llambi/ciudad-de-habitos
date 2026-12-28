import 'package:shared_preferences/shared_preferences.dart';

import '../domain/habit.dart';
import '../domain/habit_exceptions.dart';
import '../domain/habit_repository.dart';
import 'habit_json_codec.dart';

/// [HabitRepository] backed by shared_preferences, as versioned JSON under
/// [key].
class SharedPrefsHabitRepository implements HabitRepository {
  SharedPrefsHabitRepository(this._prefs);

  static const key = 'habit';

  final SharedPreferences _prefs;

  @override
  Habit? load() {
    // get() instead of getString(): getString throws a TypeError when the
    // key holds another type, and damaged data must read as null.
    final value = _prefs.get(key);
    return value is String ? HabitJsonCodec.decode(value) : null;
  }

  @override
  Future<void> save(Habit habit) async {
    final bool written;
    try {
      written = await _prefs.setString(key, HabitJsonCodec.encode(habit));
    } catch (error) {
      throw HabitStorageException('could not write the habit: $error');
    }
    if (!written) {
      throw const HabitStorageException('the habit was not written');
    }
  }

  @override
  Future<void> clear() async {
    final bool removed;
    try {
      removed = await _prefs.remove(key);
    } catch (error) {
      throw HabitStorageException('could not delete the habit: $error');
    }
    if (!removed) {
      throw const HabitStorageException('the habit was not deleted');
    }
  }
}
