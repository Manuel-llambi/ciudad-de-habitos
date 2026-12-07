import 'dart:math';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/map_config.dart';
import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const plot = Plot(4, 4); // covers tiles [4, 6] x [4, 6]

  Decor big(double x, double y) => Decor(DecorKind.bigTree, Point(x, y));
  Decor flowers(double x, double y) => Decor(DecorKind.flowers, Point(x, y));

  group('touchesPlot', () {
    test('an element standing on the plot touches it', () {
      expect(touchesPlot(flowers(5, 5), plot), isTrue);
      expect(touchesPlot(big(4, 6), plot), isTrue); // on the corner
    });

    test('an element whose crown reaches the plot touches it', () {
      expect(touchesPlot(big(6.4, 5), plot), isTrue); // 0.4 < 0.5
      expect(touchesPlot(big(6.2, 6.3), plot), isTrue); // diagonal ~0.36
    });

    test('measures the real diagonal distance, not per axis', () {
      // Per axis the largest gap is 0.45 (< 0.5), but the real distance
      // to the plot corner is ~0.54.
      expect(touchesPlot(big(6.3, 6.45), plot), isFalse);
    });

    test('an element at its radius or farther stays', () {
      expect(touchesPlot(big(6.6, 5), plot), isFalse); // 0.6
      expect(touchesPlot(big(6.5, 5), plot), isFalse); // 0.5, edge only
      expect(touchesPlot(flowers(6.5, 5), plot), isFalse); // 0.5 >= 0.2
    });
  });

  group('decorOutsidePlot', () {
    test('keeps the order and drops only what touches the plot', () {
      final decor = scatterDecor(MapConfig.terrainSeed);
      const busyPlot = Plot(12, 3);

      final kept = decorOutsidePlot(decor, busyPlot);

      expect(kept, decor.where((d) => !touchesPlot(d, busyPlot)).toList());
      expect(kept.length, lessThan(decor.length));
      expect(kept.any((d) => touchesPlot(d, busyPlot)), isFalse);
    });
  });
}
