import 'dart:math';

import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/map_config.dart';
import 'package:ciudad_de_habitos/game/plot/plot_placement.dart';
import 'package:ciudad_de_habitos/game/scatter/plot_clearing.dart';
import 'package:ciudad_de_habitos/game/scatter/scatter.dart';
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
  group('isPlotValid', () {
    test('the plot is 2 tiles per side', () {
      expect(MapConfig.plotSize, 2);
    });

    test('plots fully inside the map are valid, corners included', () {
      for (final plot in const [
        Plot(0, 0),
        Plot(14, 0),
        Plot(0, 14),
        Plot(14, 14),
        Plot(7, 7),
      ]) {
        expect(isPlotValid(plot), isTrue, reason: '$plot');
      }
    });

    test('a plot with a tile outside the map is invalid', () {
      for (final plot in const [
        Plot(-1, 5),
        Plot(15, 5),
        Plot(5, -1),
        Plot(5, 15),
      ]) {
        expect(isPlotValid(plot), isFalse, reason: '$plot');
      }
    });

    test('a touch on the background gives an invalid plot', () {
      expect(isPlotValid(plotAt(const Point(-3, 20))), isFalse);
    });

    test('decor on the plot does not make it invalid', () {
      const plot = Plot(12, 3);
      final decor = scatterDecor(MapConfig.terrainSeed);
      expect(decor.any((d) => touchesPlot(d, plot)), isTrue);
      expect(isPlotValid(plot), isTrue);
    });
  });
}
