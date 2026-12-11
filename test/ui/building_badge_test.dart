import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _name = 'Leer 20 minutos';

/// Mounts [badge] centered on the screen, with loose constraints so it takes
/// its own size, and no Scaffold or Material above it.
Future<void> pumpBadge(WidgetTester tester, BuildingBadge badge) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(textTheme: testTextTheme),
      home: Center(child: badge),
    ),
  );
}

final _badge = find.byType(BuildingBadge);
final _box = find.byKey(BuildingBadge.checkboxKey);
final _tapZone = find.byKey(BuildingBadge.tapZoneKey);
final _nameText = find.descendant(of: _badge, matching: find.text(_name));

void main() {
  testWidgets('2.2: shows only the name and an empty checkbox, no icon', (
    tester,
  ) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

    expect(find.text(_name), findsOneWidget);
    expect(
      find.descendant(of: _badge, matching: find.byType(Text)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _badge, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets('2.2: the checkbox is to the left of the name', (tester) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

    expect(
      tester.getTopRight(_box).dx,
      lessThan(tester.getTopLeft(_nameText).dx),
    );
  });

  testWidgets('2.3: the checkbox is 32x32 and its tap zone 44x44', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBadge(
      tester,
      BuildingBadge(name: _name, checked: false, onToggle: () {}),
    );

    expect(tester.getSize(_box), const Size(32, 32));
    expect(tester.getSize(_tapZone), const Size(44, 44));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('design: measurements from the top left of the badge', (
    tester,
  ) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

    final badge = tester.getRect(_badge);
    final box = tester.getRect(_box);
    final name = tester.getRect(_nameText);

    expect(badge.height, moreOrLessEquals(44, epsilon: 0.5));
    expect(box.left - badge.left, moreOrLessEquals(6, epsilon: 0.5));
    expect(box.top - badge.top, moreOrLessEquals(6, epsilon: 0.5));
    expect(badge.bottom - box.bottom, moreOrLessEquals(6, epsilon: 0.5));
    expect(name.left - badge.left, moreOrLessEquals(46, epsilon: 0.5));
    expect(name.center.dy, moreOrLessEquals(badge.center.dy, epsilon: 0.5));
    expect(
      badge.width,
      moreOrLessEquals(46 + name.width + 16, epsilon: 0.5),
    );
  });

  testWidgets('design: the name uses bodyStrong (14/20/700)', (tester) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

    final style = tester.widget<Text>(_nameText).style!;
    expect(style.fontSize, 14);
    expect(style.height, 20 / 14);
    expect(style.fontWeight, FontWeight.w700);
  });
}
