import 'dart:math';

import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pickKind', () {
    test('picks the kind whose cumulative weight band contains r', () {
      const limits = <(double, DecorKind, DecorKind)>[
        (0.22, DecorKind.roundTree, DecorKind.bigTree),
        (0.32, DecorKind.bigTree, DecorKind.pine),
        (0.54, DecorKind.pine, DecorKind.cherry),
        (0.59, DecorKind.cherry, DecorKind.bush),
        (0.75, DecorKind.bush, DecorKind.flowers),
        (0.88, DecorKind.flowers, DecorKind.rock),
      ];
      for (final (limit, before, after) in limits) {
        expect(pickKind(limit - 1e-9), before, reason: 'just below $limit');
        expect(pickKind(limit + 1e-9), after, reason: 'just above $limit');
      }
      expect(pickKind(0), DecorKind.roundTree);
      expect(pickKind(0.999999), DecorKind.rock);
    });

    test('rejects values outside [0, 1)', () {
      expect(() => pickKind(1.0), throwsA(isA<AssertionError>()));
      expect(() => pickKind(-0.1), throwsA(isA<AssertionError>()));
    });
  });

  group('DecorKind', () {
    test('the cherry tree is the rarest and weights add up to 1', () {
      for (final kind in DecorKind.values) {
        if (kind == DecorKind.cherry) continue;
        expect(DecorKind.cherry.weight, lessThan(kind.weight), reason: '$kind');
      }
      final total = DecorKind.values.fold(0.0, (sum, k) => sum + k.weight);
      expect(total, closeTo(1, 1e-9));
    });
  });

  group('Decor', () {
    test('compares by kind and position', () {
      const a = Decor(DecorKind.pine, Point(1.5, 2.0));
      // Built at runtime so Dart does not reuse one const instance.
      final x = 1.5;
      final b = Decor(DecorKind.pine, Point(x, 2.0));

      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const Decor(DecorKind.rock, Point(1.5, 2.0))));
      expect(a, isNot(const Decor(DecorKind.pine, Point(1.5, 2.5))));
    });
  });
}
