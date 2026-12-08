import 'package:ciudad_de_habitos/game/city_game.dart';
import 'package:ciudad_de_habitos/ui/city_app.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the city scene fills the whole screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CityApp()));

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final gameWidget = find.byType(RiverpodAwareGameWidget<CityGame>);
    expect(
      find.descendant(of: find.byType(ProviderScope), matching: gameWidget),
      findsOneWidget,
    );
    expect(tester.getSize(gameWidget), screen);
  });

  testWidgets('ships with the performance overlay off', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CityApp()));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.showPerformanceOverlay, isFalse);
  });
}
