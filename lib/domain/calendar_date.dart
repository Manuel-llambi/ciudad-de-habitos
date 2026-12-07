/// A local calendar date without time of day.
///
/// This is the only place where "local midnight" is resolved: any moment is
/// reduced to its local year, month and day.
class CalendarDate {
  const CalendarDate(this.year, this.month, this.day);

  factory CalendarDate.fromLocal(DateTime moment) {
    final local = moment.toLocal();
    return CalendarDate(local.year, local.month, local.day);
  }

  final int year;
  final int month;
  final int day;

  /// Returns the date [days] days later. DateTime normalizes overflowing
  /// days, so month and year boundaries are handled for us.
  CalendarDate addDays(int days) {
    final moved = DateTime(year, month, day + days);
    return CalendarDate(moved.year, moved.month, moved.day);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() {
    final mm = month.toString().padLeft(2, '0');
    final dd = day.toString().padLeft(2, '0');
    return '$year-$mm-$dd';
  }
}
