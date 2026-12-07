import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('stageFor', () {
    test('2.1 maps 0 to 7 completed days to each stage in order', () {
      const expected = [
        BuildingStage.plotMarked,
        BuildingStage.excavation,
        BuildingStage.foundations,
        BuildingStage.structure,
        BuildingStage.lowerFloors,
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
        BuildingStage.inaugurated,
      ];

      for (var days = 0; days <= 7; days++) {
        expect(stageFor(days), expected[days], reason: 'for $days days');
      }
    });

    test('2.2 saturates at inaugurated for 8 or more days', () {
      expect(stageFor(8), BuildingStage.inaugurated);
      expect(stageFor(100), BuildingStage.inaugurated);
    });

    test('2.3 rejects a negative number of days', () {
      expect(() => stageFor(-1), throwsArgumentError);
    });
  });
}
