import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/habit_card.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _today = CalendarDate(2020, 12, 15);

const _purpose = 'Para dormir mejor';

/// The detail of a habit with [completed] days. By default all of them are
/// before [_today]; with [includeToday], one of them is [_today] and the
/// other completed - 1 are before it. The reminder is [reminder], 08:00 by
/// default.
HabitDetail _detail({
  String purpose = _purpose,
  int completed = 0,
  bool includeToday = false,
  ReminderTime? reminder,
}) => HabitDetail.of(
  Habit.restore(
    name: 'Leer 20 minutos',
    purpose: purpose,
    reminder: reminder ?? ReminderTime(8, 0),
    plot: const Plot(4, 7),
    seed: 42,
    completedDates: includeToday
        ? {for (var i = 0; i < completed; i++) _today.addDays(-i)}
        : {for (var i = 1; i <= completed; i++) _today.addDays(-i)},
  ),
  _today,
);

/// Mounts [HabitCard] alone at the bottom of a 390×844 screen, with the
/// app theme and no ProviderScope: the card reads no provider.
Future<void> pumpCard(
  WidgetTester tester,
  HabitDetail detail, {
  VoidCallback? onToggle,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(textTheme: testTextTheme),
      home: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.s16),
          child: HabitCard(detail: detail, onToggle: onToggle),
        ),
      ),
    ),
  );
}

Finder get _card => find.byType(HabitCard);

Finder get _header => find.byKey(DsCard.headerKey);

BoxDecoration _surface(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(DsCard.surfaceKey)).decoration
        as BoxDecoration;

DsCard _dsCard(WidgetTester tester) => tester.widget<DsCard>(
  find.descendant(of: _card, matching: find.byType(DsCard)),
);

/// The DS checkbox of the card, found by type, not by its label.
Finder get _checkbox =>
    find.descendant(of: _card, matching: find.byType(DsCheckbox));

/// The DS box: the control the finger and the screen reader reach.
Finder get _box =>
    find.descendant(of: _checkbox, matching: find.byKey(DsCheckbox.boxKey));

DsCheckbox _checkboxWidget(WidgetTester tester) =>
    tester.widget<DsCheckbox>(_checkbox);

/// The DS meter of the card, found by type.
Finder get _meter => find.descendant(of: _card, matching: find.byType(DsMeter));

DsMeter _meterWidget(WidgetTester tester) => tester.widget<DsMeter>(_meter);

/// The DS stage chip of the card, found by type.
Finder get _chip => find.descendant(of: _card, matching: find.byType(DsBadge));

/// The meter's value part, where the percent is drawn.
Finder get _value =>
    find.descendant(of: _meter, matching: find.byKey(DsMeter.valueKey));

Color? _colorOf(WidgetTester tester, Key key) =>
    (tester
                .widget<DecoratedBox>(
                  find.descendant(of: _meter, matching: find.byKey(key)),
                )
                .decoration
            as BoxDecoration)
        .color;

/// Nodes the screen reader sees (not merged into a parent) whose merged data
/// passes [test].
SemanticsFinder _visible(bool Function(SemanticsData data) test) => find
    .semantics
    .byPredicate((n) => !n.isMergedIntoParent && test(n.getSemanticsData()));

void main() {
  group('header and purpose', () {
    testWidgets('4.1: the name, and "Edificio residencial" below it', (
      tester,
    ) async {
      await pumpCard(tester, _detail());

      expect(find.text('Leer 20 minutos'), findsOneWidget);
      expect(find.text('Edificio residencial'), findsOneWidget);
      expect(
        tester.getRect(find.text('Edificio residencial')).top,
        greaterThanOrEqualTo(
          tester.getRect(find.text('Leer 20 minutos')).bottom,
        ),
      );
      // Both are the DS card's own header: title and description.
      expect(_header, findsOneWidget);
      for (final text in ['Leer 20 minutos', 'Edificio residencial']) {
        expect(
          find.descendant(of: _header, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.2: a 90 character purpose shows whole, below the header', (
      tester,
    ) async {
      const longPurpose =
          'Para dormir mejor y despertarme con energía, leo un libro antes '
          'de apagar la luz de noche.';
      expect(longPurpose.length, 90);

      await pumpCard(tester, _detail(purpose: longPurpose));

      final purpose = find.text(longPurpose);
      expect(purpose, findsOneWidget);
      expect(
        tester.getRect(purpose).top,
        greaterThan(tester.getRect(_header).bottom),
      );
      final paragraph = tester.renderObject<RenderParagraph>(purpose);
      expect(paragraph.didExceedMaxLines, isFalse);
    });

    testWidgets('4.3: an empty purpose leaves no text and no gap', (
      tester,
    ) async {
      await pumpCard(tester, _detail(purpose: _purpose));
      final withPurpose = tester.getRect(_card).height;
      final gap =
          tester.getRect(find.text(_purpose)).bottom -
          tester.getRect(_header).bottom;

      await pumpCard(tester, _detail(purpose: ''));

      expect(find.text(_purpose), findsNothing);
      final texts = tester.widgetList<Text>(
        find.descendant(of: _card, matching: find.byType(Text)),
      );
      for (final text in texts) {
        expect(text.data?.trim(), isNotEmpty);
      }
      expect(withPurpose - tester.getRect(_card).height, gap);
    });

    testWidgets('the purpose has the body style in text.default', (
      tester,
    ) async {
      await pumpCard(tester, _detail());

      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text(_purpose),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style.fontSize, 14);
      expect(style.height, 20 / 14);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.color, DsColors.light.textDefault);
    });
  });

  group('style', () {
    testWidgets('the card is an outlined DS card', (tester) async {
      await pumpCard(tester, _detail());

      final card = _dsCard(tester);
      expect(card.variant, DsCardVariant.outlined);
      final surface = _surface(tester);
      expect(surface.color, DsColors.light.surfaceDefault);
      expect(surface.borderRadius, BorderRadius.circular(DsRadius.r24));
      expect(surface.boxShadow, isNull);
      expect(
        tester.getRect(find.byKey(DsCard.surfaceKey)),
        tester.getRect(_card),
      );
      // It fills the width it is given: 390 minus 16 on each side.
      expect(tester.getRect(_card).width, 390 - 2 * DsSpacing.s16);
    });

    testWidgets('4.7: completed today, the border is success.default', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 3, includeToday: true));

      expect(_dsCard(tester).tone, DsCardTone.success);
      expect(
        _surface(tester).border,
        Border.all(
          color: DsColors.light.successDefault,
          width: DsBorderWidth.b2,
        ),
      );
    });

    testWidgets('4.8: pending today, the border is the neutral one', (
      tester,
    ) async {
      for (final detail in [_detail(completed: 3), _detail()]) {
        await pumpCard(tester, detail);

        expect(_dsCard(tester).tone, DsCardTone.neutral);
        expect(
          _surface(tester).border,
          Border.all(
            color: DsColors.light.borderDefault,
            width: DsBorderWidth.b2,
          ),
        );
      }
    });

    testWidgets(
      '4.8: finished on another day, the border follows today, not the check',
      (tester) async {
        final detail = _detail(completed: Habit.goalDays);
        expect(detail.checked, isTrue);

        await pumpCard(tester, detail);

        expect(_dsCard(tester).tone, DsCardTone.neutral);
      },
    );

    testWidgets('4.7: finished today, the border is success.default', (
      tester,
    ) async {
      await pumpCard(
        tester,
        _detail(completed: Habit.goalDays, includeToday: true),
      );

      expect(_dsCard(tester).tone, DsCardTone.success);
    });
  });

  group('stage, percent and meter', () {
    testWidgets('4.4: the DS chip names the stage, with the building icon', (
      tester,
    ) async {
      for (final (completed, stage) in [
        (0, 'Parcela marcada'),
        (3, 'Estructura'),
        (6, 'Techo y vidrios'),
      ]) {
        await pumpCard(tester, _detail(completed: completed));

        expect(_chip, findsOneWidget);
        expect(
          find.descendant(of: _chip, matching: find.text(stage)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _chip,
            matching: find.byIcon(LucideIcons.building),
          ),
          findsOneWidget,
        );
        // The chip is the meter's label part.
        expect(
          find.descendant(
            of: find.byKey(DsMeter.labelKey),
            matching: find.byType(DsBadge),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('4.5: the percent is the meter value, with no space', (
      tester,
    ) async {
      for (final (completed, percent) in [(0, '0%'), (4, '57%'), (6, '86%')]) {
        await pumpCard(tester, _detail(completed: completed));

        expect(find.text(percent), findsOneWidget);
        expect(
          find.descendant(of: _value, matching: find.text(percent)),
          findsOneWidget,
        );
        expect(_meterWidget(tester).showValue, isTrue);
        expect(_meterWidget(tester).valueText, percent);
      }
    });

    testWidgets('4.6: one DS meter, filled at N/7 of its length', (
      tester,
    ) async {
      for (final completed in [0, 3, 6]) {
        await pumpCard(tester, _detail(completed: completed));

        expect(_meter, findsOneWidget);
        final meter = _meterWidget(tester);
        expect(meter.min, 0);
        expect(meter.max, 1);
        expect(meter.value, closeTo(completed / 7, 1e-9));
        final track = tester.getRect(
          find.descendant(of: _meter, matching: find.byKey(DsMeter.trackKey)),
        );
        final indicator = tester.getRect(
          find.descendant(
            of: _meter,
            matching: find.byKey(DsMeter.indicatorKey),
          ),
        );
        expect(indicator.left, track.left);
        expect(indicator.width, closeTo(track.width * completed / 7, 0.01));
      }
    });

    testWidgets('4.11: seven days, "Inaugurado", 100% and a full bar', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 7));

      expect(
        find.descendant(of: _chip, matching: find.text('Inaugurado')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _chip, matching: find.byIcon(LucideIcons.building)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _value, matching: find.text('100%')),
        findsOneWidget,
      );
      expect(_meterWidget(tester).value, 1.0);
      expect(
        tester.getRect(
          find.descendant(
            of: _meter,
            matching: find.byKey(DsMeter.indicatorKey),
          ),
        ),
        tester.getRect(
          find.descendant(of: _meter, matching: find.byKey(DsMeter.trackKey)),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('location: chip at the start, percent at the end, bar below', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 3));

      final chip = tester.getRect(_chip);
      final percent = tester.getRect(find.text('43%'));
      final meter = tester.getRect(_meter);
      final track = tester.getRect(
        find.descendant(of: _meter, matching: find.byKey(DsMeter.trackKey)),
      );
      expect(percent.left, greaterThan(chip.right));
      expect(percent.center.dy, inInclusiveRange(chip.top, chip.bottom));
      expect(percent.right, meter.right);
      expect(chip.left, meter.left);
      expect(track.top, greaterThan(chip.bottom));
      expect(track.top, greaterThan(percent.bottom));
      expect(track.width, meter.width);
      // The chip keeps its own width: it does not stretch across the row.
      expect(chip.width, lessThan(meter.width / 2));
    });

    testWidgets('location: the same gap below the purpose or the header', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 3));
      final withPurpose =
          tester.getRect(_chip).top -
          tester.getRect(find.text(_purpose)).bottom;
      expect(withPurpose, greaterThan(0));

      await pumpCard(tester, _detail(purpose: '', completed: 3));
      final withoutPurpose =
          tester.getRect(_chip).top - tester.getRect(_header).bottom;

      expect(withoutPurpose, withPurpose);
      expect(withPurpose, DsSpacing.s8);
    });

    testWidgets('the DS look: brand fill whatever the progress, muted track', (
      tester,
    ) async {
      for (var completed = 0; completed <= 7; completed++) {
        await pumpCard(tester, _detail(completed: completed));

        expect(
          _colorOf(tester, DsMeter.indicatorKey),
          DsColors.light.brandDefault,
        );
        expect(_colorOf(tester, DsMeter.trackKey), DsColors.light.bgMuted);
      }
      final chipSurface =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: _chip,
                      matching: find.byKey(DsBadge.surfaceKey),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(chipSurface.color, DsColors.light.brandSubtle);
    });

    testWidgets('the meter is announced once, by the stage, with the percent', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, _detail(completed: 3));

      expect(
        tester.getSemantics(find.byKey(DsMeter.rootKey)),
        isSemantics(label: 'Estructura', value: '43%'),
      );
      expect(_visible((d) => d.value == '43%'), findsOne);
      handle.dispose();
    });
  });

  group('footer and border', () {
    Finder bell() =>
        find.descendant(of: _card, matching: find.byIcon(LucideIcons.bell));

    TextStyle styleOf(WidgetTester tester, String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!;

    testWidgets('4.7: completed today, "cumplido hoy" and the success border', (
      tester,
    ) async {
      for (final (completed, day) in [
        (3, 'Día 3 de 7 · cumplido hoy'),
        (7, 'Día 7 de 7 · cumplido hoy'),
      ]) {
        await pumpCard(
          tester,
          _detail(completed: completed, includeToday: true),
        );

        expect(find.text(day), findsOneWidget);
        expect(_dsCard(tester).tone, DsCardTone.success);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.8: pending today, "pendiente hoy" and the neutral border', (
      tester,
    ) async {
      for (final (completed, day) in [
        (3, 'Día 3 de 7 · pendiente hoy'),
        (0, 'Día 0 de 7 · pendiente hoy'),
        (7, 'Día 7 de 7 · pendiente hoy'),
      ]) {
        final detail = _detail(completed: completed);
        await pumpCard(tester, detail);

        expect(find.text(day), findsOneWidget);
        expect(_dsCard(tester).tone, DsCardTone.neutral);
      }
      // Seven days on other days: checked, yet the border follows today.
      expect(_detail(completed: 7).checked, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.9: one bell and the reminder time in 24 h', (tester) async {
      for (final (reminder, time) in [
        (ReminderTime(8, 0), '08:00'),
        (ReminderTime(21, 30), '21:30'),
      ]) {
        await pumpCard(tester, _detail(reminder: reminder));

        expect(bell(), findsOneWidget);
        expect(find.text(time), findsOneWidget);
      }
    });

    testWidgets('4.9: day on the left, bell and time on the right, one row', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 3));

      final day = tester.getRect(find.text('Día 3 de 7 · pendiente hoy'));
      final icon = tester.getRect(bell());
      final time = tester.getRect(find.text('08:00'));
      final meter = tester.getRect(_meter);
      expect(icon.center.dy, inInclusiveRange(day.top, day.bottom));
      expect(time.center.dy, inInclusiveRange(day.top, day.bottom));
      expect(icon.left, greaterThan(day.right));
      expect(time.left, greaterThan(icon.right));
      expect(time.right, meter.right);
      expect(day.left, meter.left);
      // The footer is the DS card's own footer part.
      for (final finder in [find.text('Día 3 de 7 · pendiente hoy'), bell()]) {
        expect(
          find.descendant(of: find.byKey(DsCard.footerKey), matching: finder),
          findsOneWidget,
        );
      }
    });

    testWidgets('order: the footer is below the meter', (tester) async {
      await pumpCard(tester, _detail(completed: 3));

      final meterBottom = tester.getRect(_meter).bottom;
      for (final finder in [
        find.text('Día 3 de 7 · pendiente hoy'),
        bell(),
        find.text('08:00'),
      ]) {
        expect(tester.getRect(finder).top, greaterThan(meterBottom));
      }
    });

    testWidgets('style: 14/20/400 text.muted, bell of size.16 in text.subtle', (
      tester,
    ) async {
      await pumpCard(tester, _detail(completed: 3));

      for (final text in ['Día 3 de 7 · pendiente hoy', '08:00']) {
        final style = styleOf(tester, text);
        expect(style.fontSize, 14);
        expect(style.height, 20 / 14);
        expect(style.fontWeight, FontWeight.w400);
        expect(style.color, DsColors.light.textMuted);
      }
      final icon = tester.widget<Icon>(bell());
      expect(icon.size, DsSize.s16);
      expect(icon.color, DsColors.light.textSubtle);
      expect(
        tester.getRect(find.text('08:00')).left - tester.getRect(bell()).right,
        DsSpacing.s8,
      );
    });
  });

  group('checkbox', () {
    const label = 'Cumplir «Leer 20 minutos» hoy';

    testWidgets('value: one DS checkbox that follows detail.checked', (
      tester,
    ) async {
      final cases = <(HabitDetail, bool)>[
        (_detail(completed: 3, includeToday: true), true),
        (_detail(completed: 3), false),
        (_detail(), false),
        (_detail(completed: Habit.goalDays), true),
      ];
      for (final (detail, value) in cases) {
        await pumpCard(tester, detail);

        expect(_checkbox, findsOneWidget);
        expect(_checkboxWidget(tester).value, value);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the checkbox is the large DS size', (tester) async {
      await pumpCard(tester, _detail());

      expect(_checkboxWidget(tester).size, DsCheckboxSize.lg);
      expect(_checkboxWidget(tester).indeterminate, isFalse);
      expect(tester.getSize(_box), const Size(DsSize.s44, DsSize.s44));
    });

    testWidgets('location: inside the header, left of the name, same row', (
      tester,
    ) async {
      await pumpCard(tester, _detail());

      expect(
        find.descendant(of: _header, matching: find.byType(DsCheckbox)),
        findsOneWidget,
      );
      expect(_header, findsOneWidget);
      for (final text in ['Leer 20 minutos', 'Edificio residencial']) {
        expect(
          find.descendant(of: _header, matching: find.text(text)),
          findsOneWidget,
        );
      }
      final box = tester.getRect(_checkbox);
      final header = tester.getRect(_header);
      final name = tester.getRect(find.text('Leer 20 minutos'));
      final type = tester.getRect(find.text('Edificio residencial'));
      expect(box.top, greaterThanOrEqualTo(header.top));
      expect(box.bottom, lessThanOrEqualTo(header.bottom));
      expect(box.right, lessThanOrEqualTo(name.left));
      expect(box.right, lessThanOrEqualTo(type.left));
      expect(box.top, lessThan(name.bottom));
      expect(box.bottom, greaterThan(name.top));
    });

    testWidgets('5.1 / 5.2: a tap calls onToggle; the card does not change', (
      tester,
    ) async {
      for (final (detail, value) in [
        (_detail(completed: 3), false),
        (_detail(completed: 3, includeToday: true), true),
      ]) {
        var calls = 0;
        await pumpCard(tester, detail, onToggle: () => calls++);

        await tester.tap(_box);
        await tester.pump();
        expect(calls, 1);
        await tester.tap(_box);
        await tester.pump();
        expect(calls, 2);
        expect(_checkboxWidget(tester).value, value);
      }
    });

    testWidgets('5.5: finished on another day, checked and disabled', (
      tester,
    ) async {
      final detail = _detail(completed: Habit.goalDays);
      expect(detail.checked, isTrue);
      expect(detail.toggleEnabled, isFalse);

      await pumpCard(tester, detail);

      expect(_checkboxWidget(tester).value, isTrue);
      expect(_checkboxWidget(tester).onChanged, isNull);
      await tester.tap(_box, warnIfMissed: false);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_checkboxWidget(tester).value, isTrue);
    });

    testWidgets('enabled depends only on onToggle', (tester) async {
      await pumpCard(tester, _detail(completed: 3));
      expect(_checkboxWidget(tester).onChanged, isNull);

      var calls = 0;
      await pumpCard(
        tester,
        _detail(completed: Habit.goalDays),
        onToggle: () => calls++,
      );
      expect(_checkboxWidget(tester).onChanged, isNotNull);
      await tester.tap(_box);
      await tester.pump();
      expect(calls, 1);
    });

    testWidgets('6.2: announced with the label, checked state and enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (detail, checked) in [
        (_detail(completed: 3), false),
        (_detail(completed: 3, includeToday: true), true),
      ]) {
        await pumpCard(tester, detail, onToggle: () {});

        expect(
          tester.getSemantics(_box),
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

    testWidgets('6.2: 5.5 is announced checked and disabled, with no tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, _detail(completed: Habit.goalDays));

      expect(
        tester.getSemantics(_box),
        isSemantics(
          label: label,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('6.2: one node has the label and the tap, and it reaches '
        'onToggle', (tester) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await pumpCard(tester, _detail(completed: 3), onToggle: () => calls++);

      final byTap = _visible((d) => d.hasAction(SemanticsAction.tap));
      final byLabel = _visible((d) => d.label == label);
      expect(byTap, findsOne);
      expect(byLabel, findsOne);
      final node = tester.getSemantics(_box);
      expect(byTap.evaluate().single, same(node));
      expect(byLabel.evaluate().single, same(node));

      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pump();
      expect(calls, 1);
      handle.dispose();
    });

    testWidgets('6.3: the touch target is at least 44×44', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, _detail(completed: 3), onToggle: () {});

      final rect = tester.getSemantics(_box).rect;
      expect(rect.width, greaterThanOrEqualTo(DsSize.s44));
      expect(rect.height, greaterThanOrEqualTo(DsSize.s44));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });
  });
}
