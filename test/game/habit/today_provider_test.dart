import 'package:ciudad_de_habitos/game/habit/today_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('timeUntilNextMidnight', () {
    test('counts down to the next local midnight in mid-December', () {
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15, 23)),
        const Duration(hours: 1),
      );
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15)),
        const Duration(hours: 24),
      );
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 15, 23, 59, 59)),
        const Duration(seconds: 1),
      );
    });

    test('rolls over the end of the month and the year', () {
      expect(
        timeUntilNextMidnight(DateTime(2026, 12, 31, 23)),
        const Duration(hours: 1),
      );
    });

    test('lands exactly on the next local midnight for every day of 2026',
        () {
      for (var day = DateTime(2026, 1, 1, 12);
          day.year == 2026;
          day = DateTime(day.year, day.month, day.day + 1, 12)) {
        expect(
          day.add(timeUntilNextMidnight(day)),
          DateTime(day.year, day.month, day.day + 1),
          reason: 'from $day',
        );
      }
    });
  });
}
