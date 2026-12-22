import 'package:ciudad_de_habitos/ui/habit_detail_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('drawer texts', () {
    test('the drawer title is "Ver mis edificios"', () {
      expect(drawerTitle, 'Ver mis edificios');
    });

    test('the building count is singular for 1 and plural otherwise', () {
      expect(buildingCountLabel(1), '1 edificio');
      expect(buildingCountLabel(0), '0 edificios');
      expect(buildingCountLabel(4), '4 edificios');
    });

    test('the title row label joins the title and the building count', () {
      expect(drawerTitleSemantics(1), 'Ver mis edificios, 1 edificio');
      expect(drawerTitleSemantics(4), 'Ver mis edificios, 4 edificios');
    });
  });
}
