/// Time left from [now] until the next local midnight.
///
/// Built with the local `DateTime` constructor so 23- and 25-hour days
/// (daylight saving changes) are handled; never a fixed 24 hours.
Duration timeUntilNextMidnight(DateTime now) =>
    DateTime(now.year, now.month, now.day + 1).difference(now);
