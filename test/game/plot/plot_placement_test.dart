import 'dart:math';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/plot/plot_placement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('plotAt', () {
    test('centers the plot on the nearest tile corner', () {
      // Corner (5, 8) is the nearest; the 2x2 plot starts one tile before.
      expect(plotAt(const Point(5.4, 7.6)), const Plot(4, 7));
    });

    test('a touch near each corner of tile (5, 7) picks that corner', () {
      expect(plotAt(const Point(5.1, 7.1)), const Plot(4, 6));
      expect(plotAt(const Point(5.9, 7.1)), const Plot(5, 6));
      expect(plotAt(const Point(5.1, 7.9)), const Plot(4, 7));
      expect(plotAt(const Point(5.9, 7.9)), const Plot(5, 7));
    });

    test('halfway between corners rounds away from zero', () {
      expect(plotAt(const Point(5.5, 3.0)), const Plot(5, 2));
      // Round-half-to-even would give Plot(3, 1).
      expect(plotAt(const Point(4.5, 2.5)), const Plot(4, 2));
    });

    test('works with negative coordinates and outside the map', () {
      // (x + 0.5).floor() would give Plot(-1, -1).
      expect(plotAt(const Point(-0.5, -0.4)), const Plot(-2, -1));
      expect(plotAt(const Point(-3, 20)), const Plot(-4, 19));
    });
  });
}
