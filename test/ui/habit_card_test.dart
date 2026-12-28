import 'package:ciudad_de_habitos/domain/calendar_date.dart';
import 'package:ciudad_de_habitos/domain/habit.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_detail.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/habit_card.dart';
import 'package:ciudad_de_habitos/ui/habit_detail_texts.dart';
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
  group('header', () {
    TextStyle styleOf(WidgetTester tester, String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!;

    testWidgets('4.1: the name, and the day below it; no building type', (
      tester,
    ) async {
      await pumpCard(tester, _detail());

      expect(find.text('Leer 20 minutos'), findsOneWidget);
      expect(find.text('Día 0 de 7 · pendiente hoy'), findsOneWidget);
      expect(find.text('Edificio residencial'), findsNothing);
      expect(
        tester.getRect(find.text('Día 0 de 7 · pendiente hoy')).top,
        greaterThanOrEqualTo(
          tester.getRect(find.text('Leer 20 minutos')).bottom,
        ),
      );
      // Both are the DS card's own header: title and description.
      expect(_header, findsOneWidget);
      for (final text in ['Leer 20 minutos', 'Día 0 de 7 · pendiente hoy']) {
        expect(
          find.descendant(of: _header, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.2: a 90 character purpose is not shown', (tester) async {
      const longPurpose =
          'Para dormir mejor y despertarme con energía, leo un libro antes '
          'de apagar la luz de noche.';
      expect(longPurpose.length, 90);

      final detail = _detail(purpose: longPurpose);
      await pumpCard(tester, detail);

      // The detail still has it; the card does not show it.
      expect(detail.purpose, longPurpose);
      expect(find.text(longPurpose), findsNothing);
    });

    testWidgets('4.3: the purpose does not change the height; no empty text', (
      tester,
    ) async {
      await pumpCard(tester, _detail(purpose: _purpose));
      final withPurpose = tester.getRect(_card).height;

      await pumpCard(tester, _detail(purpose: ''));

      expect(tester.getRect(_card).height, withPurpose);
      final texts = tester.widgetList<Text>(
        find.descendant(of: _card, matching: find.byType(Text)),
      );
      for (final text in texts) {
        expect(text.data?.trim(), isNotEmpty);
      }
    });

    testWidgets('the day has the DS card description style', (tester) async {
      await pumpCard(tester, _detail(completed: 3));

      final style = styleOf(tester, 'Día 3 de 7 · pendiente hoy');
      expect(style.fontSize, 14);
      expect(style.height, 20 / 14);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.color, DsColors.light.textMuted);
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
    testWidgets('4.4: the DS chip in the header names the stage, no icon', (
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
          find.descendant(of: _header, matching: find.byType(DsBadge)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: _chip, matching: find.text(stage)),
          findsOneWidget,
        );
        expect(tester.widget<DsBadge>(_chip).icon, isNull);
        expect(
          find.descendant(of: _chip, matching: find.byType(Icon)),
          findsNothing,
        );
        // The meter has no label part: the chip is not its label.
        expect(_meterWidget(tester).label, isNull);
        expect(find.byKey(DsMeter.labelKey), findsNothing);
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

    testWidgets('location: chip at the end of the header, percent at the end '
        'of the meter, bar below', (tester) async {
      await pumpCard(tester, _detail(completed: 3));

      final chip = tester.getRect(_chip);
      final name = tester.getRect(find.text('Leer 20 minutos'));
      final day = tester.getRect(find.text('Día 3 de 7 · pendiente hoy'));
      final header = tester.getRect(_header);
      final percent = tester.getRect(find.text('43%'));
      final meter = tester.getRect(_meter);
      final track = tester.getRect(
        find.descendant(of: _meter, matching: find.byKey(DsMeter.trackKey)),
      );
      // The chip is right of the name and the day, in the header's row, at
      // the right edge of the meter.
      expect(chip.left, greaterThan(name.right));
      expect(chip.left, greaterThan(day.right));
      expect(chip.center.dy, inInclusiveRange(header.top, header.bottom));
      expect(chip.right, meter.right);
      // The chip keeps its own width: it does not stretch across the row.
      expect(chip.width, lessThan(meter.width / 2));
      // The percent is at the end of the meter, above the bar.
      expect(percent.right, meter.right);
      expect(track.top, greaterThan(percent.bottom));
      expect(track.top, greaterThan(chip.bottom));
      expect(track.width, meter.width);
    });

    testWidgets('location: the meter is spacing.8 below the header', (
      tester,
    ) async {
      for (final purpose in [_purpose, '']) {
        await pumpCard(tester, _detail(purpose: purpose, completed: 3));

        expect(
          tester.getRect(_meter).top - tester.getRect(_header).bottom,
          DsSpacing.s8,
        );
      }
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

    testWidgets('the meter is announced once, with the percent and no label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, _detail(completed: 3));

      expect(
        tester.getSemantics(find.byKey(DsMeter.rootKey)),
        isSemantics(label: '', value: '43%'),
      );
      expect(_visible((d) => d.value == '43%'), findsOne);
      // The chip no longer names the bar.
      expect(
        _visible((d) => d.label == 'Estructura' && d.value.isNotEmpty),
        findsNothing,
      );
      // The screen reader still reads the stage, from the chip.
      expect(find.bySemanticsLabel(RegExp('Estructura')), findsAtLeast(1));
      handle.dispose();
    });
  });

  group('day and border', () {
    /// The day text, inside the DS card header.
    Finder dayInHeader(String day) =>
        find.descendant(of: _header, matching: find.text(day));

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

        expect(dayInHeader(day), findsOneWidget);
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

        expect(dayInHeader(day), findsOneWidget);
        expect(_dsCard(tester).tone, DsCardTone.neutral);
      }
      // Seven days on other days: checked, yet the border follows today.
      expect(_detail(completed: 7).checked, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.9: neither the bell nor the reminder time is shown', (
      tester,
    ) async {
      for (final (reminder, time) in [
        (ReminderTime(8, 0), '08:00'),
        (ReminderTime(21, 30), '21:30'),
      ]) {
        await pumpCard(tester, _detail(reminder: reminder));

        expect(
          find.descendant(of: _card, matching: find.byIcon(LucideIcons.bell)),
          findsNothing,
        );
        expect(find.text(time), findsNothing);
      }
    });
  });

  group('view on map', () {
    const label = 'Ver en el mapa';

    /// The DS button of the card, found by type.
    Finder button() =>
        find.descendant(of: _card, matching: find.byType(DsButton));

    testWidgets('4.12: one disabled ghost sm DS button, with no icon', (
      tester,
    ) async {
      expect(viewOnMapLabel, label);
      await pumpCard(tester, _detail(completed: 3), onToggle: () {});

      expect(button(), findsOneWidget);
      expect(
        find.descendant(of: button(), matching: find.text(label)),
        findsOneWidget,
      );
      expect(find.text(label), findsOneWidget);
      final widget = tester.widget<DsButton>(button());
      expect(widget.variant, DsButtonVariant.ghost);
      expect(widget.size, DsButtonSize.sm);
      expect(widget.onPressed, isNull);
      expect(widget.icon, isNull);
      expect(
        find.descendant(of: button(), matching: find.byType(Icon)),
        findsNothing,
      );
      final opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
          )
          .map((o) => o.opacity);
      expect(opacities, contains(DsOpacity.o40));
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.12 location: the card footer, below the bar, at the right', (
      tester,
    ) async {
      for (final purpose in [_purpose, '']) {
        await pumpCard(tester, _detail(purpose: purpose, completed: 3));

        expect(
          find.descendant(
            of: find.byKey(DsCard.footerKey),
            matching: find.byType(DsButton),
          ),
          findsOneWidget,
        );
        final rect = tester.getRect(button());
        final meter = tester.getRect(_meter);
        expect(rect.top - meter.bottom, DsSpacing.s8);
        expect(rect.right, meter.right);
        expect(rect.height, DsSize.s32);
        // It keeps its own width: it does not stretch across the card.
        expect(rect.width, lessThan(meter.width / 2));
      }
    });

    testWidgets('4.12: tapping it does nothing', (tester) async {
      var calls = 0;
      await pumpCard(tester, _detail(completed: 3), onToggle: () => calls++);

      await tester.tap(find.text(label), warnIfMissed: false);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(calls, 0);
      expect(_checkboxWidget(tester).value, isFalse);
      expect(find.text('Día 3 de 7 · pendiente hoy'), findsOneWidget);
    });

    testWidgets('4.12: announced as a disabled button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, _detail(completed: 3), onToggle: () {});

      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(_visible((d) => d.label == label), findsOne);
      handle.dispose();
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
      for (final text in ['Leer 20 minutos', 'Día 0 de 7 · pendiente hoy']) {
        expect(
          find.descendant(of: _header, matching: find.text(text)),
          findsOneWidget,
        );
      }
      final box = tester.getRect(_checkbox);
      final header = tester.getRect(_header);
      final name = tester.getRect(find.text('Leer 20 minutos'));
      final type = tester.getRect(find.text('Día 0 de 7 · pendiente hoy'));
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
