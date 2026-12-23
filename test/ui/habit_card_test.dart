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
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _today = CalendarDate(2020, 12, 15);

const _purpose = 'Para dormir mejor';

/// The detail of a habit with [completed] days. By default all of them are
/// before [_today]; with [includeToday], one of them is [_today] and the
/// other completed - 1 are before it.
HabitDetail _detail({
  String purpose = _purpose,
  int completed = 0,
  bool includeToday = false,
}) => HabitDetail.of(
  Habit.restore(
    name: 'Leer 20 minutos',
    purpose: purpose,
    reminder: ReminderTime(8, 0),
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
Future<void> pumpCard(WidgetTester tester, HabitDetail detail) async {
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
          child: HabitCard(detail: detail, onToggle: null),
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
}
