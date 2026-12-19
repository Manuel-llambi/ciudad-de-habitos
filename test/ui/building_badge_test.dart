import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/building_badge.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _name = 'Leer 20 minutos';

/// Built once so re-pumping keeps an equal theme: `AppTextStyles` has no `==`,
/// so a new theme per pump would start a theme transition between pumps.
final _theme = buildAppTheme(textTheme: testTextTheme);

/// Mounts [badge] centered on the screen, with loose constraints so it takes
/// its own size, and no Scaffold or Material above it.
Future<void> pumpBadge(WidgetTester tester, BuildingBadge badge) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme,
      home: Center(child: badge),
    ),
  );
}

final _badge = find.byType(BuildingBadge);
final _pill = find.byKey(BuildingBadge.pillKey);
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

  testWidgets('2.3: the checkbox is 32x32 and its tap zone 56x56', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBadge(
      tester,
      BuildingBadge(name: _name, checked: false, onToggle: () {}),
    );

    expect(tester.getSize(_box), const Size(32, 32));
    expect(tester.getSize(_tapZone), const Size(56, 56));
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

    expect(badge.height, moreOrLessEquals(56, epsilon: 0.5));
    expect(box.left - badge.left, moreOrLessEquals(12, epsilon: 0.5));
    expect(box.top - badge.top, moreOrLessEquals(12, epsilon: 0.5));
    expect(badge.bottom - box.bottom, moreOrLessEquals(12, epsilon: 0.5));
    expect(name.left - box.right, moreOrLessEquals(12, epsilon: 0.5));
    expect(name.left - badge.left, moreOrLessEquals(56, epsilon: 0.5));
    expect(name.center.dy, moreOrLessEquals(badge.center.dy, epsilon: 0.5));
    expect(badge.width, moreOrLessEquals(56 + name.width + 20, epsilon: 0.5));
  });

  testWidgets('design: the name uses bodyStrong (14/20/700)', (tester) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

    final style = tester.widget<Text>(_nameText).style!;
    expect(style.fontSize, 14);
    expect(style.height, 20 / 14);
    expect(style.fontWeight, FontWeight.w700);
  });

  testWidgets('2.4: with onToggle null, tapping the checkbox changes nothing', (
    tester,
  ) async {
    await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));
    final badgeBefore = tester.getRect(_badge);
    final boxBefore = tester.getRect(_box);

    // With no action the zone may not take the hit; the tap must still be safe.
    await tester.tap(_tapZone, warnIfMissed: false);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(_name), findsOneWidget);
    expect(
      find.descendant(of: _badge, matching: find.byType(Icon)),
      findsNothing,
    );
    expect(tester.getRect(_badge), badgeBefore);
    expect(tester.getRect(_box), boxBefore);
  });

  testWidgets('2.4 (support): the tap zone calls onToggle, the name does not', (
    tester,
  ) async {
    var calls = 0;
    await pumpBadge(
      tester,
      BuildingBadge(name: _name, checked: false, onToggle: () => calls++),
    );

    await tester.tap(_tapZone);
    await tester.pump();
    expect(calls, 1);

    await tester.tap(_nameText);
    await tester.pump();
    expect(calls, 1);
  });

  testWidgets('2.5: a long name is cut with an ellipsis at 240 wide', (
    tester,
  ) async {
    const longName = 'WWWWWWWWWWWWWWWWWWWWWWWW';
    await pumpBadge(
      tester,
      const BuildingBadge(name: longName, checked: false),
    );
    final longText = find.descendant(of: _badge, matching: find.text(longName));

    final badge = tester.getRect(_badge);
    final name = tester.getRect(longText);
    expect(badge.width, moreOrLessEquals(BuildingBadge.maxWidth, epsilon: 0.5));
    expect(badge.width, moreOrLessEquals(240, epsilon: 0.5));
    expect(badge.height, moreOrLessEquals(56, epsilon: 0.5));
    expect(name.left - badge.left, moreOrLessEquals(56, epsilon: 0.5));
    expect(name.right - badge.left, moreOrLessEquals(220, epsilon: 0.5));

    final text = tester.widget<Text>(longText);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);

    final paragraph = tester.renderObject<RenderParagraph>(longText);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(paragraph.size.height, moreOrLessEquals(20, epsilon: 0.5));
  });

  group('style', () {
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

    testWidgets('2.6: the badge is a surface.overlay pill with shadow.md', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      final d = decorationOf(tester, _pill);
      expect(d.color, DsColors.light.surfaceOverlay);
      expect(d.borderRadius, BorderRadius.circular(DsRadius.full));
      expect(d.boxShadow, DsShadow.md);
      expect(d.border, isNull);
      expect(tester.getSize(_pill).height, moreOrLessEquals(56, epsilon: 0.5));
    });

    testWidgets('2.6: the empty checkbox has bg, a 2 px border and radius.8', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      final d = decorationOf(tester, _box);
      expect(d.color, DsColors.light.bgDefault);
      expect(
        d.border,
        Border.all(color: DsColors.light.borderStrong, width: 2),
      );
      expect(d.borderRadius, BorderRadius.circular(8));
      expect(tester.getSize(_box), const Size(32, 32));
    });

    testWidgets('2.6: the name is text.default and keeps 14/20/700', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      final style = tester.widget<Text>(_nameText).style!;
      expect(style.color, DsColors.light.textDefault);
      expect(style.fontSize, 14);
      expect(style.height, 20 / 14);
      expect(style.fontWeight, FontWeight.w700);
    });

    testWidgets('1.5: the checked checkbox is success.default with a check', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      final d = decorationOf(tester, _box);
      expect(d.color, DsColors.light.successDefault);
      expect(d.border, isNull);
      expect(d.borderRadius, BorderRadius.circular(8));

      final icons = find.descendant(of: _box, matching: find.byType(Icon));
      expect(icons, findsOneWidget);
      final icon = tester.widget<Icon>(icons);
      expect(icon.icon, LucideIcons.check);
      expect(icon.size, DsSize.s20);
      expect(icon.color, DsColors.light.successOn);
      expect(tester.getCenter(icons), tester.getCenter(_box));
    });

    testWidgets('1.5: the empty checkbox keeps its look and has no icon', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));

      expect(
        find.descendant(of: _badge, matching: find.byType(Icon)),
        findsNothing,
      );
      final d = decorationOf(tester, _box);
      expect(d.color, DsColors.light.bgDefault);
      expect(
        d.border,
        Border.all(color: DsColors.light.borderStrong, width: 2),
      );
    });

    testWidgets('design: checking does not move the checkbox or the name', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));
      final boxBefore = tester.getRect(_box);
      final nameBefore = tester.getRect(_nameText);

      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(tester.getSize(_box), const Size(32, 32));
      expect(tester.getSize(_tapZone), const Size(56, 56));
      expect(tester.getRect(_box), boxBefore);
      expect(tester.getRect(_nameText), nameBefore);
      expect(
        find.descendant(of: _badge, matching: find.byType(Text)),
        findsOneWidget,
      );
    });
  });

  group('pop', () {
    /// Visual scale of the box: getTopLeft/getBottomRight include the
    /// transform, unlike getSize, which gives the layout size.
    double scaleOfBox(WidgetTester tester) =>
        (tester.getBottomRight(_box).dx - tester.getTopLeft(_box).dx) / 32;

    BuildingBadge badge({required bool checked}) =>
        BuildingBadge(name: _name, checked: checked, onToggle: () {});

    testWidgets('1.5: checking pops the box 1 -> 1.15 -> 1 in 200 ms', (
      tester,
    ) async {
      await pumpBadge(tester, badge(checked: false));
      await pumpBadge(tester, badge(checked: true));
      expect(scaleOfBox(tester), moreOrLessEquals(1, epsilon: 0.001));

      await tester.pump(const Duration(milliseconds: 50));
      final quarter = scaleOfBox(tester);
      expect(quarter, greaterThan(1));
      expect(quarter, lessThan(1.15));

      await tester.pump(const Duration(milliseconds: 50));
      expect(scaleOfBox(tester), moreOrLessEquals(1.15, epsilon: 0.01));

      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOfBox(tester), moreOrLessEquals(1, epsilon: 0.001));
      // A controller reports done only once elapsed time exceeds its duration,
      // so it stops on the frame after the 200 ms mark.
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('1.5: the box scales from its center', (tester) async {
      await pumpBadge(tester, badge(checked: false));
      final centerBefore = tester.getCenter(_box);

      await pumpBadge(tester, badge(checked: true));
      await tester.pump(const Duration(milliseconds: 100));

      expect(scaleOfBox(tester), moreOrLessEquals(1.15, epsilon: 0.01));
      expect(tester.getCenter(_box), centerBefore);
    });

    testWidgets('1.5: no pop when mounted already checked', (tester) async {
      await pumpBadge(tester, badge(checked: true));
      expect(scaleOfBox(tester), moreOrLessEquals(1, epsilon: 0.001));

      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOfBox(tester), moreOrLessEquals(1, epsilon: 0.001));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('1.5: no pop when unchecking', (tester) async {
      await pumpBadge(tester, badge(checked: true));
      await pumpBadge(tester, badge(checked: false));

      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOfBox(tester), moreOrLessEquals(1, epsilon: 0.001));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('1.5: checking again pops again', (tester) async {
      await pumpBadge(tester, badge(checked: false));
      await pumpBadge(tester, badge(checked: true));
      await tester.pump(const Duration(milliseconds: 200));
      await pumpBadge(tester, badge(checked: false));
      await pumpBadge(tester, badge(checked: true));

      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOfBox(tester), moreOrLessEquals(1.15, epsilon: 0.01));
    });

    testWidgets('design: the pop does not change the layout', (tester) async {
      await pumpBadge(tester, badge(checked: false));
      final zoneBefore = tester.getRect(_tapZone);
      final nameBefore = tester.getRect(_nameText);

      await pumpBadge(tester, badge(checked: true));
      await tester.pump(const Duration(milliseconds: 100));

      expect(scaleOfBox(tester), moreOrLessEquals(1.15, epsilon: 0.01));
      expect(tester.getRect(_tapZone), zoneBefore);
      expect(tester.getRect(_nameText), nameBefore);
      expect(tester.getSize(_box), const Size(32, 32));
    });

    testWidgets('design: unmounting mid-pop leaves no exception', (
      tester,
    ) async {
      await pumpBadge(tester, badge(checked: false));
      await pumpBadge(tester, badge(checked: true));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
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
        .toList();

    void expectCheckedBox(WidgetTester tester) {
      final d =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: _box,
                          matching: find.byType(DecoratedBox),
                          matchRoot: true,
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(d.color, DsColors.light.successDefault);
      expect(
        find.descendant(of: _box, matching: find.byIcon(LucideIcons.check)),
        findsOneWidget,
      );
    }

    testWidgets('2.3: disabled and checked dims the box with opacity.40', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(opacitiesAbove(tester, _box), [DsOpacity.o40]);
      expectCheckedBox(tester);
    });

    testWidgets('2.3: only the box is dimmed, not the name or the tap zone', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));

      expect(opacitiesAbove(tester, _nameText).where((o) => o != 1), isEmpty);
      expect(opacitiesAbove(tester, _tapZone).where((o) => o != 1), isEmpty);
    });

    testWidgets('2.3: the dimming depends only on onToggle, not on checked', (
      tester,
    ) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: false));
      expect(opacitiesAbove(tester, _box), [DsOpacity.o40]);

      for (final checked in [true, false]) {
        await pumpBadge(
          tester,
          BuildingBadge(name: _name, checked: checked, onToggle: () {}),
        );
        expect(opacitiesAbove(tester, _box).where((o) => o != 1), isEmpty);
      }
    });

    testWidgets(
      '2.4: tapping a disabled box changes nothing and does not pop',
      (tester) async {
        await pumpBadge(
          tester,
          const BuildingBadge(name: _name, checked: true),
        );
        final rectBefore = tester.getRect(_box);

        await tester.tap(_tapZone, warnIfMissed: false);
        await tester.pump();

        expect(tester.takeException(), isNull);
        expectCheckedBox(tester);
        expect(opacitiesAbove(tester, _box), [DsOpacity.o40]);
        expect(tester.getRect(_box), rectBefore);
        expect(tester.hasRunningAnimations, isFalse);
      },
    );

    testWidgets('design: dimming does not change the layout', (tester) async {
      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));
      final rects = [_box, _tapZone, _nameText].map(tester.getRect).toList();

      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: true, onToggle: () {}),
      );

      expect([_box, _tapZone, _nameText].map(tester.getRect).toList(), rects);
    });
  });

  group('semantics', () {
    const label = 'Cumplir «Leer 20 minutos» hoy';

    testWidgets('5.1: the tap zone has the label, checked and enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: false, onToggle: () {}),
      );
      expect(
        tester.getSemantics(_tapZone),
        isSemantics(
          label: label,
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: true, onToggle: () {}),
      );
      expect(
        tester.getSemantics(_tapZone),
        isSemantics(
          label: label,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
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

      final byTap = find.semantics.byAction(SemanticsAction.tap);
      final byLabel = find.semantics.byLabel(label);
      expect(byTap, findsOne);
      expect(byLabel, findsOne);
      final node = tester.getSemantics(_tapZone);
      expect(byTap.evaluate().single, same(node));
      expect(byLabel.evaluate().single, same(node));
      expect(find.semantics.byLabel(_name), findsOne);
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

      await tester.tap(_tapZone);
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
        tester.getSemantics(_tapZone),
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

    testWidgets('5.3: the tap zone is 56x56 checked, enabled or disabled', (
      tester,
    ) async {
      await pumpBadge(
        tester,
        BuildingBadge(name: _name, checked: true, onToggle: () {}),
      );
      expect(tester.getSize(_tapZone), const Size(56, 56));

      await pumpBadge(tester, const BuildingBadge(name: _name, checked: true));
      expect(tester.getSize(_tapZone), const Size(56, 56));
    });
  });
}
