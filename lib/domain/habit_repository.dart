import 'habit.dart';

/// Where the habit is kept between app launches.
abstract interface class HabitRepository {
  /// The saved habit, or null if there is none or it cannot be read.
  /// Never throws: damaged data reads as null and is left untouched.
  Habit? load();

  /// Saves [habit], replacing any previous one. Throws
  /// [HabitStorageException] if it could not be written.
  Future<void> save(Habit habit);

  /// Deletes the saved habit, if any. Deleting when there is none is not an
  /// error. Throws [HabitStorageException] if it could not be deleted.
  Future<void> clear();
}
