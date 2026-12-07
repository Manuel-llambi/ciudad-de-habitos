import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/ui/city_app.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the city scene fills the whole screen', (tester) async {
    await tester.pumpWidget(const CityApp());

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(tester.getSize(find.byType(GameWidget<CityGame>)), screen);
  });

  testWidgets('ships with the performance overlay off', (tester) async {
    await tester.pumpWidget(const CityApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.showPerformanceOverlay, isFalse);
  });
}
