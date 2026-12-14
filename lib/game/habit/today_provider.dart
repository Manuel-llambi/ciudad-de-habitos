import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/calendar_date.dart';

/// Current local time; tests override it with a fixed or advancing clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Time left from [now] until the next local midnight.
///
/// Built with the local `DateTime` constructor so 23- and 25-hour days
/// (daylight saving changes) are handled; never a fixed 24 hours.
Duration timeUntilNextMidnight(DateTime now) =>
    DateTime(now.year, now.month, now.day + 1).difference(now);

/// Today's local date, published again at each local midnight.
class TodayNotifier extends Notifier<CalendarDate> {
  Timer? _timer;

  @override
  CalendarDate build() {
    ref.onDispose(() => _timer?.cancel());
    final now = ref.read(clockProvider)();
    _scheduleFrom(now);
    return CalendarDate.fromLocal(now);
  }

  void _scheduleFrom(DateTime now) {
    _timer = Timer(timeUntilNextMidnight(now), _onTimer);
  }

  /// Reads the clock again, e.g. when the app comes back to the foreground
  /// after the midnight Timer could not run. Only when the date changed does
  /// it publish it and reschedule the Timer from the time read.
  void refresh() {
    final now = ref.read(clockProvider)();
    final today = CalendarDate.fromLocal(now);
    if (today == state) return;
    state = today;
    _timer?.cancel();
    _scheduleFrom(now);
  }

  // Reads the clock again: a Timer can fire early, so the date only changes
  // when the clock really reached the next day. Always reschedules.
  void _onTimer() {
    final now = ref.read(clockProvider)();
    final today = CalendarDate.fromLocal(now);
    if (today != state) state = today;
    _scheduleFrom(now);
  }
}

/// Today's local date for the badge and `toggleToday`.
final todayProvider =
    NotifierProvider<TodayNotifier, CalendarDate>(TodayNotifier.new);
