import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsData;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _name = 'Leer 20 minutos';

/// Built once so re-pumping keeps an equal theme: `AppTextStyles` has no `==`,
/// so a new theme per pump would start a theme transition between pumps.
final _theme = buildAppTheme(textTheme: testTextTheme);

/// Mounts [badge] centered on the screen, with loose constraints so it takes
/// its own size, and no Scaffold or Material above it.
Future<void> pumpBadge(
  WidgetTester tester,
  BuildingBadge badge, {
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? _theme,
      home: Center(child: badge),
    ),
  );
}

/// Roles with families, sizes and weights unlike the DS ones, so the name only
/// matches the DS by ignoring the theme roles.
const _oddTextTheme = TextTheme(
  bodyMedium: TextStyle(
    fontFamily: 'BodyFont',
    fontSize: 11,
    fontWeight: FontWeight.w300,
  ),
);

final _badge = find.byType(BuildingBadge);
final _chip = find.byType(DsCheckboxChip);
final _pill = find.byKey(DsCheckboxChip.pillKey);
final _box = find.byKey(DsCheckboxChip.boxKey);
final _indicator = find.byKey(DsCheckboxChip.indicatorKey);
final _nameText = find.descendant(of: _badge, matching: find.text(_name));

DsCheckboxChip chipOf(WidgetTester tester) =>
    tester.widget<DsCheckboxChip>(_chip);

/// The decoration of the first DecoratedBox at or below [of].
BoxDecoration decorationOf(WidgetTester tester, Finder of) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: of,
          matching: find.byType(DecoratedBox),
          matchRoot: true,
        )
        .first,
  );
  return box.decoration as BoxDecoration;
}

TextStyle effectiveStyle(WidgetTester tester, Finder text) => tester
    .widget<RichText>(
      find.descendant(of: text, matching: find.byType(RichText)),
    )
    .text
    .style!;

void main() {
  group('content', () {
    testWidgets('the badge is a DS checkbox chip with the name as its label', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      expect(_chip, findsOneWidget);
      expect(chipOf(tester).value, isFalse);
      expect(find.text(_name), findsOneWidget);
      expect(
        find.descendant(of: _badge, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(_indicator, findsNothing);
    });

    testWidgets('checked passes through to the chip value', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(chipOf(tester).value, isTrue);
      expect(_indicator, findsOneWidget);
    });

    testWidgets('2.2: the checkbox is to the left of the name', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      expect(
        tester.getTopRight(_box).dx,
        lessThan(tester.getTopLeft(_nameText).dx),
      );
    });

    testWidgets('2.5: a long name is cut with an ellipsis at 240 wide', (
      tester,
    ) async {
      const longName = 'WWWWWWWWWWWWWWWWWWWWWWWW';
      await pumpBadge(
        tester,
        const BuildingBadge(name: longName, checked: false),
      );
      final longText = find.descendant(
        of: _badge,
        matching: find.text(longName),
      );

      expect(
        tester.getSize(_pill).width,
        moreOrLessEquals(BuildingBadge.maxWidth, epsilon: 0.5),
      );
      expect(BuildingBadge.maxWidth, 240);

      final text = tester.widget<Text>(longText);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      final paragraph = tester.renderObject<RenderParagraph>(longText);
      expect(paragraph.didExceedMaxLines, isTrue);
    });

    testWidgets('a short name keeps the chip at its own width', (tester) async {
      await pumpBadge(
        tester,
        const BuildingBadge(name: 'Correr', checked: false),
      );

      expect(tester.getSize(_pill).width, lessThan(BuildingBadge.maxWidth));
    });
  });

  group('interaction', () {
    testWidgets('a tap anywhere on the chip, the name too, calls onToggle', (
      tester,
    ) async {
      var calls = 0;
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: false, onToggle: () => calls++),
      );

      await tester.tap(_box);
      await tester.pump();
      expect(calls, 1);

      await tester.tap(_nameText);
      await tester.pump();
      expect(calls, 2);
    });

    testWidgets('2.4: with onToggle null the chip is disabled and inert', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));
      expect(chipOf(tester).onChanged, isNull);
      final before = tester.getRect(_pill);

      await tester.tap(_pill, warnIfMissed: false);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(chipOf(tester).value, isTrue);
      expect(_indicator, findsOneWidget);
      expect(tester.getRect(_pill), before);
    });

    testWidgets('5.3: the chip meets the tap target guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: false, onToggle: () {}),
      );

      expect(tester.getSize(_pill).height, greaterThanOrEqualTo(DsSize.s44));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });

  group('style', () {
    testWidgets('the DS draws the empty chip', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      final pill = decorationOf(tester, _pill);
      expect(pill.color, DsColors.light.surfaceRaised);
      expect(
        pill.border,
        Border.all(color: DsColors.light.borderDefault, width: 2),
      );
      expect(pill.borderRadius, BorderRadius.circular(DsRadius.full));
      expect(pill.boxShadow, isNull);

      final box = decorationOf(tester, _box);
      expect(box.color, DsColors.light.bgDefault);
      expect(
        box.border,
        Border.all(color: DsColors.light.borderStrong, width: 2),
      );
      expect(box.borderRadius, BorderRadius.circular(DsRadius.r6));
      expect(tester.getSize(_box), const Size(DsSize.s24, DsSize.s24));
    });

    testWidgets('1.5: the DS draws the checked chip', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      final pill = decorationOf(tester, _pill);
      expect(
        pill.border,
        Border.all(color: DsColors.light.successBorder, width: 2),
      );
      final box = decorationOf(tester, _box);
      expect(box.color, DsColors.light.successDefault);
      expect(_indicator, findsOneWidget);
      expect(
        tester.getCenter(_indicator),
        tester.getCenter(find.byKey(DsCheckboxChip.boxContentKey)),
      );
    });

    testWidgets('the name takes the DS label style, not the theme roles', (
      tester,
    ) async {
      await pumpBadge(
        tester,
        const BuildingBadge(name: _name, checked: false),
        theme: buildAppTheme(textTheme: _oddTextTheme),
      );

      final style = effectiveStyle(tester, _nameText);
      expect(style.fontFamily, DsFontFamily.sans);
      expect(style.fontSize, DsFontSize.f16);
      expect(style.fontWeight, DsFontWeight.f700);
      expect(style.height, DsLineHeight.l24 / DsFontSize.f16);
      expect(style.color, DsColors.light.textDefault);
    });

    testWidgets('design: checking does not move the checkbox or the name', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));
      final boxBefore = tester.getRect(_box);
      final nameBefore = tester.getRect(_nameText);

      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(tester.getRect(_box), boxBefore);
      expect(tester.getRect(_nameText), nameBefore);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('disabled', () {
    /// Values of the Opacity widgets above [finder] inside the badge, so the
    /// ones MaterialApp might add are not counted.
    List<double> opacitiesAbove(WidgetTester tester, Finder finder) => tester
        .widgetList<Opacity>(
          find.descendant(
            of: _badge,
            matching: find.ancestor(of: finder, matching: find.byType(Opacity)),
          ),
        )
        .map((o) => o.opacity)
        .where((o) => o != 1)
        .toList();

    testWidgets('2.3: the DS dims the whole chip with opacity.40', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(opacitiesAbove(tester, _pill), [DsOpacity.o40]);
      expect(opacitiesAbove(tester, _nameText), [DsOpacity.o40]);
    });

    testWidgets('2.3: the dimming depends only on onToggle, not on checked', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));
      expect(opacitiesAbove(tester, _pill), [DsOpacity.o40]);

      for (final checked in [true, false]) {
        await pumpBadge(
          tester,
          BuildingBadge(name: _name, checked: checked, onToggle: () {}),
        );
        expect(opacitiesAbove(tester, _pill), isEmpty);
      }
    });

    testWidgets('design: dimming does not change the layout', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));
      final rects = [_pill, _box, _nameText].map(tester.getRect).toList();

      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: true, onToggle: () {}),
      );

      expect([_pill, _box, _nameText].map(tester.getRect).toList(), rects);
    });
  });

  group('semantics', () {
    const label = 'Cumplir «Leer 20 minutos» hoy';

    testWidgets('5.1: the chip has the label, checked and enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final checked in [false, true]) {
        await pumpBadge(
          tester,
          BuildingBadge(name: _name, checked: checked, onToggle: () {}),
        );
        expect(
          tester.getSemantics(_pill),
          isSemantics(
            label: label,
            hasCheckedState: true,
            isChecked: checked,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('5.1: a single node has the tap action and the label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: false, onToggle: () {}),
      );

      // The chip merges its parts into one node: count only the nodes the
      // screen reader sees, with their merged data.
      SemanticsFinder visible(bool Function(SemanticsData data) test) =>
          find.semantics.byPredicate(
            (n) => !n.isMergedIntoParent && test(n.getSemanticsData()),
          );
      final byTap = visible((d) => d.hasAction(SemanticsAction.tap));
      final byLabel = visible((d) => d.label == label);
      expect(byTap, findsOne);
      expect(byLabel, findsOne);
      final node = tester.getSemantics(_pill);
      expect(byTap.evaluate().single, same(node));
      expect(byLabel.evaluate().single, same(node));
      expect(visible((d) => d.label.contains(_name)), findsOne);
      handle.dispose();
    });

    testWidgets('5.1: the screen reader tap and the finger call onToggle', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: false, onToggle: () => calls++),
      );

      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pump();
      expect(calls, 1);

      await tester.tap(_pill);
      await tester.pump();
      expect(calls, 2);
      handle.dispose();
    });

    testWidgets('5.2: checked and disabled is not enabled and has no tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(
        tester.getSemantics(_pill),
        isSemantics(
          label: label,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(find.semantics.byAction(SemanticsAction.tap), findsNothing);
      handle.dispose();
    });
  });
}
