import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:flutter_test/flutter_test.dart';

const StageTransition? n = null;
const s = StageTransition.start;
const a = StageTransition.advance;
const i = StageTransition.inauguration;
const c = StageTransition.correction;
const j = StageTransition.jump;

/// Row and column order of [expected]: null, then BuildingStage.values.
const List<BuildingStage?> order = [null, ...BuildingStage.values];

/// Hand-written expected result: expected[from][to].
const List<List<StageTransition?>> expected = [
  //        null pM  ex  fo  st  lo  up  ro  in
  /* null */ [n, s, j, j, j, j, j, j, j],
  /* pM   */ [n, n, a, j, j, j, j, j, j],
  /* ex   */ [n, c, n, a, j, j, j, j, j],
  /* fo   */ [n, j, c, n, a, j, j, j, j],
  /* st   */ [n, j, j, c, n, a, j, j, j],
  /* lo   */ [n, j, j, j, c, n, a, j, j],
  /* up   */ [n, j, j, j, j, c, n, a, j],
  /* ro   */ [n, j, j, j, j, j, c, n, i],
  /* in   */ [n, j, j, j, j, j, j, c, n],
];

void main() {
  group('transitionFor', () {
    test('matches the hand-written table for every pair', () {
      for (var row = 0; row < order.length; row++) {
        for (var col = 0; col < order.length; col++) {
          expect(
            transitionFor(order[row], order[col]),
            expected[row][col],
            reason: '${order[row]} -> ${order[col]}',
          );
        }
      }
    });

    test('creating the habit starts the works', () {
      expect(transitionFor(null, BuildingStage.plotMarked), s);
      expect(transitionFor(null, BuildingStage.excavation), j);
    });

    test('roofAndGlass -> inaugurated is the only inauguration', () {
      final pairs = [
        for (final from in order)
          for (final to in order)
            if (transitionFor(from, to) == i) (from, to),
      ];
      expect(pairs, [(BuildingStage.roofAndGlass, BuildingStage.inaugurated)]);
    });

    test('a failed save is classified both ways', () {
      expect(
        transitionFor(BuildingStage.structure, BuildingStage.lowerFloors),
        a,
      );
      expect(
        transitionFor(BuildingStage.lowerFloors, BuildingStage.structure),
        c,
      );
    });

    test('jumps of more than one stage have no animation', () {
      expect(
        transitionFor(BuildingStage.plotMarked, BuildingStage.structure),
        j,
      );
      expect(
        transitionFor(BuildingStage.inaugurated, BuildingStage.plotMarked),
        j,
      );
    });
  });
}
