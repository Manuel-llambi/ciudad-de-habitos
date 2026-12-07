/// Habit fields that can fail validation.
enum HabitField { name, purpose, reminder }

/// Thrown when a habit is built with invalid data. Only a bug can cause it:
/// the UI is expected to block invalid input before reaching the domain.
class InvalidHabitException implements Exception {
  const InvalidHabitException(this.field, this.reason);

  final HabitField field;
  final String reason;

  @override
  String toString() => 'InvalidHabitException(${field.name}): $reason';
}
