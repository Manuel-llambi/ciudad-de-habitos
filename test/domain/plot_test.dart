import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Plot', () {
    test('plots with the same origin tile are equal', () {
      // Built from a variable so Dart does not reuse one const instance.
      final x = 3;
      final first = Plot(x, 4);
      final second = Plot(x, 4);

      expect(identical(first, second), isFalse);
      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('plots with different origin tiles are not equal', () {
      expect(const Plot(3, 4), isNot(const Plot(4, 3)));
    });
  });
}
