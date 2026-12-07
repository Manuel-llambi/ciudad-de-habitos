import 'package:ciudad_de_habitos/game/scatter/seeded_random.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> firstValues(SeededRandom rng, int n) => [
  for (var i = 0; i < n; i++) rng.nextUint32(),
];

void main() {
  group('SeededRandom', () {
    test('produces the reference mulberry32 sequence', () {
      expect(firstValues(SeededRandom(2026), 5), [
        1955961175,
        1324980858,
        2839649622,
        2656330836,
        654038057,
      ]);
      expect(firstValues(SeededRandom(0), 5), [
        1144304738,
        1416247,
        958946056,
        627933444,
        2007157716,
      ]);
    });

    test('nextDouble divides the next value by 2^32', () {
      expect(
        SeededRandom(2026).nextDouble(),
        closeTo(1955961175 / 4294967296, 1e-15),
      );
    });

    test('the same seed always gives the same sequence', () {
      expect(
        firstValues(SeededRandom(2026), 100),
        firstValues(SeededRandom(2026), 100),
      );
    });

    test('nextDouble stays in [0, 1)', () {
      final rng = SeededRandom(2026);
      for (var i = 0; i < 10000; i++) {
        final d = rng.nextDouble();
        expect(d >= 0 && d < 1, isTrue, reason: 'value $d at $i');
      }
    });

    test('the seed is reduced to 32 bits', () {
      expect(
        firstValues(SeededRandom(2026 + 0x100000000), 5),
        firstValues(SeededRandom(2026), 5),
      );
    });
  });
}
