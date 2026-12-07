import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDate', () {
    test('7.1 two moments of the same local day map to the same date', () {
      final midnight = CalendarDate.fromLocal(DateTime(2026, 12, 7, 0, 0));
      final lateNight = CalendarDate.fromLocal(DateTime(2026, 12, 7, 23, 59));

      expect(midnight, lateNight);
      expect(midnight, const CalendarDate(2026, 12, 7));
    });

    test('7.2 local midnight separates two different dates', () {
      final before = CalendarDate.fromLocal(DateTime(2026, 12, 7, 23, 59));
      final after = CalendarDate.fromLocal(DateTime(2026, 12, 8, 0, 0));

      expect(before, isNot(after));
      expect(after, const CalendarDate(2026, 12, 8));
    });

    test('7.3 addDays crosses month and year boundaries', () {
      expect(
        const CalendarDate(2026, 1, 31).addDays(1),
        const CalendarDate(2026, 2, 1),
      );
      expect(
        const CalendarDate(2026, 12, 31).addDays(1),
        const CalendarDate(2027, 1, 1),
      );
    });

    test('7.4 dates with the same year, month and day are equal', () {
      // Built from a variable so Dart does not reuse one const instance.
      final year = 2026;
      final first = CalendarDate(year, 12, 7);
      final second = CalendarDate(year, 12, 7);

      expect(identical(first, second), isFalse);
      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect({first, second}, hasLength(1));
    });

    test('toString uses YYYY-MM-DD with leading zeros', () {
      expect(const CalendarDate(2026, 1, 5).toString(), '2026-01-05');
    });
  });
}
