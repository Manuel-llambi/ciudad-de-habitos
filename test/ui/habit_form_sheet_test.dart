import 'dart:async';

import 'package:ciudad_de_habitos/domain/habit_exceptions.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/game/habit/habit_providers.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_text_styles.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/habit_form_sheet.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../game/habit/fake_habit_repository.dart';
import 'test_text_theme.dart';

/// Mounts [HabitFormSheet] alone, under a [Material] and without a
/// Scaffold. [use24h] goes through the app builder so it also reaches the
/// dialogs the form opens. [atBottom] aligns the form at the bottom, the way
/// `BottomPanel` places it in `CityApp`.
Future<void> pumpForm(
  WidgetTester tester, {
  List<Override> overrides = const [],
  bool use24h = true,
  bool atBottom = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24h),
          child: child!,
        ),
        home: atBottom
            ? const Material(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: HabitFormSheet(),
                ),
              )
            : const Material(child: HabitFormSheet()),
      ),
    ),
  );
}

/// The button ([ButtonStyleButton]) that shows [label].
Finder buttonOf(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

ButtonStyleButton buttonWidget(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(buttonOf(label));

TextField textFieldAt(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byType(TextField).at(index));

/// Text currently held by the form text field at [index] (0 name, 1 purpose).
String fieldText(WidgetTester tester, int index) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byType(TextField).at(index),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

Finder get _dialog => find.byType(TimePickerDialog);

Finder get _dialogFields =>
    find.descendant(of: _dialog, matching: find.byType(TextField));

/// Opens the time picker from the field showing [shown].
Future<void> openPicker(WidgetTester tester, String shown) async {
  await tester.tap(find.text(shown));
  await tester.pumpAndSettle();
}

/// In the open picker, switches to input mode and types [hour]:[minute].
Future<void> typeTime(WidgetTester tester, String hour, String minute) async {
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  await tester.enterText(_dialogFields.at(0), hour);
  await tester.enterText(_dialogFields.at(1), minute);
  await tester.pump();
}

MaterialLocalizations _dialogLabels(WidgetTester tester) =>
    MaterialLocalizations.of(tester.element(_dialog));

Future<void> confirmPicker(WidgetTester tester) async {
  await tester.tap(find.text(_dialogLabels(tester).okButtonLabel));
  await tester.pumpAndSettle();
}

Future<void> cancelPicker(WidgetTester tester) async {
  await tester.tap(find.text(_dialogLabels(tester).cancelButtonLabel));
  await tester.pumpAndSettle();
}

/// Sets a 400 x [height] logical screen with a keyboard (bottom view inset)
/// of [keyboard] logical pixels.
void setScreen(WidgetTester tester, double height, {double keyboard = 0}) {
  tester.view
    ..physicalSize = Size(400, height)
    ..devicePixelRatio = 1
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// Mounts the form with [fake] as the repository and seed 42, and brings
/// the selection to a confirmed [plot]. Returns the provider container.
Future<ProviderContainer> pumpFormOnPlot(
  WidgetTester tester,
  FakeHabitRepository fake, {
  Plot plot = const Plot(4, 7),
}) async {
  await pumpForm(
    tester,
    overrides: [
      habitRepositoryProvider.overrideWithValue(fake),
      habitSeedProvider.overrideWithValue(() => 42),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(HabitFormSheet)),
  );
  container.read(plotSelectionProvider.notifier)
    ..select(plot)
    ..confirm();
  await tester.pump();
  return container;
}

/// Effective style of the text [label] (the one its [RichText] paints).
TextStyle styleOf(WidgetTester tester, String label) => tester
    .widget<RichText>(
      find.descendant(of: find.text(label), matching: find.byType(RichText)),
    )
    .text
    .style!;

Finder get _sheet => find.byType(HabitFormSheet);

void main() {
  group('initial content', () {
    testWidgets('1.1: shows the title and both buttons', (tester) async {
      await pumpForm(tester);

      expect(find.text('Nuevo hábito'), findsOneWidget);
      expect(buttonOf('Volver'), findsOneWidget);
      expect(buttonOf('Empezar obra'), findsOneWidget);
    });

    testWidgets('2.1: the name field is empty, single line, with its hint', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(find.text('¿Qué hábito querés construir?'), findsOneWidget);
      final name = textFieldAt(tester, 0);
      expect(name.decoration?.hintText, 'Leer 20 minutos');
      expect(name.maxLines, 1);
      final editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(TextField).at(0),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.controller.text, isEmpty);
    });

    testWidgets('3.1: the purpose field is empty, multiline, with its hint', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(find.text('¿Para qué?'), findsOneWidget);
      expect(find.byType(DsTextArea), findsOneWidget);
      final purpose = textFieldAt(tester, 1);
      expect(purpose.decoration?.hintText, 'Para dormir mejor');
      expect(purpose.maxLines, isNull);
      final editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(TextField).at(1),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.controller.text, isEmpty);
    });

    testWidgets('4.1: shows the reminder at 21:00, not as a text field', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(find.text('Recordatorio'), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('5.1: shows a fixed 7 day duration that takes no input', (
      tester,
    ) async {
      await pumpForm(tester);

      final duration = find.text('Duración: 7 días', findRichText: true);
      expect(duration, findsOneWidget);
      for (final type in [
        EditableText,
        InkWell,
        GestureDetector,
        ButtonStyleButton,
      ]) {
        expect(
          find.ancestor(
            of: duration,
            matching: find.descendant(
              of: find.byType(HabitFormSheet),
              matching: find.byType(type),
            ),
          ),
          findsNothing,
          reason: 'the duration strip must not sit inside a $type',
        );
        expect(
          find.descendant(of: duration, matching: find.byType(type)),
          findsNothing,
        );
      }
    });

    testWidgets('6.1: "Empezar obra" starts disabled, "Volver" enabled', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNull);
      expect(buttonWidget(tester, 'Volver').onPressed, isNotNull);
    });
  });

  group('typing', () {
    testWidgets('2.3: the name stops at 24 characters', (tester) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(0), 'a' * 24);
      await tester.enterText(find.byType(TextField).at(0), '${'a' * 24}b');
      await tester.pump();
      expect(fieldText(tester, 0), 'a' * 24);

      await tester.enterText(find.byType(TextField).at(0), '');
      await tester.enterText(find.byType(TextField).at(0), 'b' * 25);
      await tester.pump();
      expect(fieldText(tester, 0), 'b' * 24);
    });

    testWidgets('2.3: the name limit counts visible characters', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(0), '${'a' * 23}📚');
      await tester.pump();
      expect(fieldText(tester, 0), '${'a' * 23}📚');

      await tester.enterText(
        find.byType(TextField).at(0),
        '${'a' * 23}👨‍👩‍👧',
      );
      await tester.pump();
      expect(fieldText(tester, 0), '${'a' * 23}👨‍👩‍👧');
    });

    testWidgets('3.3: the purpose stops at 90 characters', (tester) async {
      await pumpForm(tester);

      final purpose = find.descendant(
        of: find.byType(DsTextArea),
        matching: find.byType(TextField),
      );
      await tester.enterText(purpose, 'a' * 90);
      await tester.enterText(purpose, '${'a' * 90}b');
      await tester.pump();
      expect(fieldText(tester, 1), 'a' * 90);
    });

    testWidgets('shows no character counter, empty or at the limit', (
      tester,
    ) async {
      await pumpForm(tester);
      final counter = find.textContaining(RegExp(r'\d+/\d+'));
      expect(counter, findsNothing);

      await tester.enterText(find.byType(TextField).at(0), 'a' * 24);
      await tester.enterText(find.byType(TextField).at(1), 'a' * 90);
      await tester.pump();
      expect(counter, findsNothing);
    });

    testWidgets('6.1: blank name keeps "Empezar obra" disabled', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(0), '   ');
      await tester.pump();
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNull);

      await tester.enterText(find.byType(TextField).at(0), '');
      await tester.enterText(find.byType(TextField).at(1), 'Para dormir');
      await tester.pump();
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNull);
    });

    testWidgets('6.2: a non blank name enables "Empezar obra" and back', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(0), ' a ');
      await tester.pump();
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNotNull);

      await tester.enterText(find.byType(TextField).at(0), '');
      await tester.pump();
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNull);

      final padded = ' ${'a' * 22} ';
      await tester.enterText(find.byType(TextField).at(0), padded);
      await tester.pump();
      expect(fieldText(tester, 0), padded);
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNotNull);
    });
  });

  group('reminder', () {
    testWidgets('4.2: tapping the time opens the clock picker at 21:00', (
      tester,
    ) async {
      await pumpForm(tester);

      await openPicker(tester, '21:00');

      expect(_dialog, findsOneWidget);
      expect(
        tester.widget<TimePickerDialog>(_dialog).initialTime,
        const TimeOfDay(hour: 21, minute: 0),
      );
      expect(_dialogFields, findsNothing);
    });

    testWidgets('4.3: a confirmed time shows in the field and reopens', (
      tester,
    ) async {
      await pumpForm(tester);

      await openPicker(tester, '21:00');
      await typeTime(tester, '7', '30');
      await confirmPicker(tester);

      expect(_dialog, findsNothing);
      expect(find.text('07:30'), findsOneWidget);
      expect(find.text('21:00'), findsNothing);

      await openPicker(tester, '07:30');
      expect(
        tester.widget<TimePickerDialog>(_dialog).initialTime,
        const TimeOfDay(hour: 7, minute: 30),
      );
    });

    testWidgets('4.3: a cancelled pick keeps the previous time', (
      tester,
    ) async {
      await pumpForm(tester);

      await openPicker(tester, '21:00');
      await typeTime(tester, '7', '30');
      await cancelPicker(tester);

      expect(_dialog, findsNothing);
      expect(find.text('21:00'), findsOneWidget);

      await openPicker(tester, '21:00');
      expect(
        tester.widget<TimePickerDialog>(_dialog).initialTime,
        const TimeOfDay(hour: 21, minute: 0),
      );
    });
  });

  group('keyboard', () {
    testWidgets('1.5: a form taller than the screen scrolls', (tester) async {
      setScreen(tester, 200);
      await pumpForm(tester, atBottom: true);
      expect(tester.takeException(), isNull);

      final before = tester.getTopLeft(find.text('Nuevo hábito')).dy;
      await tester.drag(find.text('Nuevo hábito'), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Nuevo hábito')).dy, lessThan(before));
    });

    testWidgets('1.5: the form rises above the keyboard', (tester) async {
      setScreen(tester, 800, keyboard: 300);
      await pumpForm(tester, atBottom: true);

      await tester.ensureVisible(buttonOf('Empezar obra'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(buttonOf('Empezar obra')).bottom,
        lessThanOrEqualTo(500),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '1.5: with the keyboard, the form still scrolls to the button',
      (tester) async {
        setScreen(tester, 500, keyboard: 300);
        await pumpForm(tester, atBottom: true);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(buttonOf('Empezar obra'));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(buttonOf('Empezar obra')).bottom,
          lessThanOrEqualTo(200),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('actions', () {
    testWidgets('1.3: "Volver" goes back to choosing the same plot', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      final container = await pumpFormOnPlot(tester, fake);
      expect(
        container.read(plotSelectionProvider),
        const ConfirmedPlot(Plot(4, 7)),
      );

      await tester.tap(buttonOf('Volver'));
      await tester.pump();

      expect(
        container.read(plotSelectionProvider),
        const ChoosingPlot(Plot(4, 7)),
      );
      expect(fake.saveCount, 0);
      expect(container.read(habitStoreProvider), isNull);
    });

    testWidgets('6.3: "Empezar obra" saves and publishes the habit', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      final container = await pumpFormOnPlot(tester, fake);

      await tester.enterText(find.byType(TextField).at(0), '  Leer  ');
      await tester.enterText(find.byType(TextField).at(1), '  Para dormir  ');
      await openPicker(tester, '21:00');
      await typeTime(tester, '7', '30');
      await confirmPicker(tester);
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();

      expect(fake.saveCount, 1);
      final habit = fake.saved!;
      expect(habit.name, 'Leer');
      expect(habit.purpose, 'Para dormir');
      expect(habit.reminder, ReminderTime(7, 30));
      expect(habit.plot, const Plot(4, 7));
      expect(habit.seed, 42);
      expect(habit.completedDates, isEmpty);
      expect(container.read(habitStoreProvider), same(habit));
    });

    testWidgets('3.4: an untouched purpose and time still create the habit', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake, plot: const Plot(10, 2));

      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.pump();
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();

      final habit = fake.saved!;
      expect(habit.purpose, '');
      expect(habit.plot, const Plot(10, 2));
      expect(habit.reminder, ReminderTime(21, 0));
    });

    testWidgets('6.7: "Empezar obra" is disabled while saving', (tester) async {
      final fake = FakeHabitRepository();
      final container = await pumpFormOnPlot(tester, fake);
      final pending = fake.pending = Completer<void>();

      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.pump();
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNull);
      expect(fake.saveCount, 1);

      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();
      expect(fake.saveCount, 1);

      pending.complete();
      await tester.pump();
      expect(fake.saveCount, 1);
      expect(container.read(habitStoreProvider), isNotNull);
    });
  });

  group('save error', () {
    /// Fills the form with 'Leer', 'Para dormir' and 7:30, then taps
    /// "Empezar obra" with the next save failing.
    Future<void> failOnce(WidgetTester tester, FakeHabitRepository fake) async {
      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.enterText(find.byType(TextField).at(1), 'Para dormir');
      await openPicker(tester, '21:00');
      await typeTime(tester, '7', '30');
      await confirmPicker(tester);
      fake.failNext = true;
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();
    }

    testWidgets('7.1: a failed save re-enables "Empezar obra"', (tester) async {
      final fake = FakeHabitRepository();
      final container = await pumpFormOnPlot(tester, fake);

      await failOnce(tester, fake);

      expect(tester.takeException(), isNull);
      expect(buttonWidget(tester, 'Empezar obra').onPressed, isNotNull);
      expect(container.read(habitStoreProvider), isNull);
      expect(fake.saved, isNull);
      expect(fake.saveCount, 1);
    });

    testWidgets('7.1: a failed save keeps what was typed', (tester) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake);

      await failOnce(tester, fake);

      expect(fieldText(tester, 0), 'Leer');
      expect(fieldText(tester, 1), 'Para dormir');
      expect(find.text('07:30'), findsOneWidget);
    });

    testWidgets('7.3: retrying after a failure creates the habit', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      final container = await pumpFormOnPlot(tester, fake);

      await failOnce(tester, fake);
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();

      expect(fake.saveCount, 2);
      final habit = fake.saved!;
      expect(habit.name, 'Leer');
      expect(habit.purpose, 'Para dormir');
      expect(habit.reminder, ReminderTime(7, 30));
      expect(habit.plot, const Plot(4, 7));
      expect(habit.seed, 42);
      expect(container.read(habitStoreProvider), same(habit));
    });

    testWidgets('7.1: a failed save shows the error above the buttons', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake);

      await failOnce(tester, fake);

      final message = find.text('No se pudo guardar. Probá de nuevo.');
      expect(message, findsOneWidget);
      expect(
        tester.getRect(message).bottom,
        lessThanOrEqualTo(tester.getRect(buttonOf('Volver')).top),
      );
    });

    testWidgets('7.1: the error has the DS field error look', (tester) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake);

      await failOnce(tester, fake);

      final message = find.text('No se pudo guardar. Probá de nuevo.');
      final style = tester.widget<Text>(message).style!;
      expect(style.color, DsColors.light.dangerText);
      expect(style.fontSize, 12);
      expect(style.height, 16 / 12);
      expect(style.fontWeight, FontWeight.w400);

      final row = find.ancestor(of: message, matching: find.byType(Row)).first;
      final icon = find.descendant(
        of: row,
        matching: find.byIcon(LucideIcons.circleX),
      );
      expect(icon, findsOneWidget);
      expect(tester.widget<Icon>(icon).size, 16);
      expect(tester.widget<Icon>(icon).color, DsColors.light.dangerText);
      expect(tester.getRect(message).left - tester.getRect(icon).right, 6);
    });

    testWidgets('7.1: no error before a failed save', (tester) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake);
      final message = find.text('No se pudo guardar. Probá de nuevo.');
      expect(message, findsNothing);

      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.pump();
      expect(message, findsNothing);
    });

    testWidgets('a save failing after the form is gone throws nothing', (
      tester,
    ) async {
      final fake = FakeHabitRepository();
      await pumpFormOnPlot(tester, fake);
      final pending = fake.pending = Completer<void>();

      await tester.enterText(find.byType(TextField).at(0), 'Leer');
      await tester.pump();
      await tester.tap(buttonOf('Empezar obra'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());

      pending.completeError(const HabitStorageException('gone'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('style', () {
    testWidgets('1.1: the form is a bottom DS drawer titled "Nuevo hábito"', (
      tester,
    ) async {
      await pumpForm(tester, atBottom: true);

      final drawer = tester.widget<DsDrawer>(
        find.descendant(of: _sheet, matching: find.byType(DsDrawer)),
      );
      expect(drawer.side, DsDrawerSide.bottom);
      expect((drawer.title! as Text).data, 'Nuevo hábito');
      expect(drawer.description, isNull);

      final decoration =
          tester
                  .widget<DecoratedBox>(find.byKey(DsDrawer.surfaceKey))
                  .decoration
              as BoxDecoration;
      expect(decoration.color, DsColors.light.surfaceOverlay);
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(24)),
      );
      expect(
        decoration.border,
        Border.all(color: DsColors.light.borderSubtle, width: 1),
      );
      expect(decoration.boxShadow, DsShadow.xl);
      expect(
        tester.getRect(find.byKey(DsDrawer.surfaceKey)),
        tester.getRect(_sheet),
      );
    });

    testWidgets('1.1: the DS drawer draws its grab handle above the title', (
      tester,
    ) async {
      await pumpForm(tester);

      final grabber = find.descendant(
        of: _sheet,
        matching: find.byKey(DsDrawer.grabberKey),
      );
      expect(grabber, findsOneWidget);

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: grabber,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, DsColors.light.borderStrong);

      // The grab handle is a centred 40×4 bar, first in the drawer, below its
      // top padding; the CSS box is `border-box`, so the border adds to the
      // padding. The title follows it, `spacing.16` below.
      final sheet = tester.getRect(_sheet);
      final bar = tester.getRect(grabber);
      expect(bar.size, const Size(40, 4));
      expect(bar.center.dx, sheet.center.dx);
      expect(bar.top - sheet.top, 12 + 1);
      expect(tester.getRect(find.text('Nuevo hábito')).top - bar.bottom, 16);
    });

    testWidgets('1.1: the title has the DS drawer title style', (tester) async {
      await pumpForm(tester);

      final style = styleOf(tester, 'Nuevo hábito');
      expect(style.fontSize, 20);
      expect(style.height, 28 / 20);
      expect(style.fontWeight, FontWeight.w700);
      expect(style.fontFamily, DsFontFamily.sans);
      expect(style.color, DsColors.light.textDefault);
      // 24 padding plus the 1 border, as the CSS `border-box` draws it.
      expect(
        tester.getRect(find.text('Nuevo hábito')).left -
            tester.getRect(_sheet).left,
        24 + 1,
      );
    });

    group('fields', () {
      const labels = [
        '¿Qué hábito querés construir?',
        '¿Para qué?',
        'Recordatorio',
      ];

      /// The [Material] that paints the time field frame.
      Finder timeFrame() => find
          .ancestor(
            of: find.text('21:00'),
            matching: find.descendant(
              of: _sheet,
              matching: find.byType(Material),
            ),
          )
          .first;

      testWidgets('2.1 / 3.1 / 4.1: labels have the DS field label style', (
        tester,
      ) async {
        await pumpForm(tester);

        for (final label in labels) {
          final style = styleOf(tester, label);
          expect(style.fontSize, 14, reason: label);
          expect(style.height, 20 / 14, reason: label);
          expect(style.fontWeight, FontWeight.w700, reason: label);
          expect(style.fontFamily, 'TestFont', reason: label);
          expect(style.color, DsColors.light.textDefault, reason: label);
        }
        expect(find.textContaining('opcional'), findsNothing);

        // Each label sits 6 above its field, 16 below the previous one.
        double gap(Finder above, Finder below) =>
            tester.getRect(below).top - tester.getRect(above).bottom;
        final name = find.byType(DsInput);
        final purpose = find.byType(DsTextArea);
        expect(gap(find.text(labels[0]), name), 6);
        expect(gap(name, find.text(labels[1])), 16);
        expect(gap(find.text(labels[1]), purpose), 6);
        expect(gap(purpose, find.text(labels[2])), 16);
        expect(gap(find.text(labels[2]), timeFrame()), 6);
      });

      testWidgets('2.1: the name field is a DS input 44 high', (tester) async {
        await pumpForm(tester);

        final field = find.byType(DsInput);
        expect(tester.getSize(field).height, 44);
        // It fills the form width, like the purpose field.
        expect(
          tester.getSize(field).width,
          tester.getSize(find.byType(DsTextArea)).width,
        );
        BoxDecoration box() =>
            tester.widget<DecoratedBox>(find.byKey(DsInput.boxKey)).decoration
                as BoxDecoration;
        expect(box().color, DsColors.light.bgDefault);
        expect(box().borderRadius, BorderRadius.circular(12));
        expect(
          box().border,
          Border.all(color: DsColors.light.borderDefault, width: 1),
        );
        final decoration = textFieldAt(tester, 0).decoration!;
        expect(decoration.hintStyle?.color, DsColors.light.textSubtle);
        expect(decoration.hintStyle?.fontSize, 14);
        expect(decoration.hintStyle?.fontWeight, FontWeight.w400);
        final text = textFieldAt(tester, 0).style!;
        expect(text.fontSize, 14);
        expect(text.height, 20 / 14);
        expect(text.fontWeight, FontWeight.w400);
        expect(text.color, DsColors.light.textDefault);

        // Focus turns the border and an inset ring to `border.focus`
        // without moving the content.
        final editable = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        final before = tester.getRect(editable);
        await tester.tap(field);
        await tester.pumpAndSettle();
        expect(
          box().border,
          Border.all(color: DsColors.light.borderFocus, width: 1),
        );
        final ring =
            tester
                    .widget<DecoratedBox>(find.byKey(DsInput.focusRingKey))
                    .decoration
                as ShapeDecoration;
        expect(
          (ring.shape as RoundedRectangleBorder).side,
          BorderSide(color: DsColors.light.borderFocus, width: 1),
        );
        expect(tester.getSize(field).height, 44);
        expect(tester.getRect(editable), before);
      });

      testWidgets('3.1: the purpose field is a DS text area 80 high', (
        tester,
      ) async {
        await pumpForm(tester);

        final field = find.byType(DsTextArea);
        expect(tester.getSize(field).height, 80);
        BoxDecoration box() =>
            tester
                    .widget<DecoratedBox>(find.byKey(DsTextArea.boxKey))
                    .decoration
                as BoxDecoration;
        expect(box().color, DsColors.light.bgDefault);
        expect(box().borderRadius, BorderRadius.circular(12));
        expect(
          box().border,
          Border.all(color: DsColors.light.borderDefault, width: 1),
        );
        final decoration = textFieldAt(tester, 1).decoration!;
        expect(decoration.hintStyle?.color, DsColors.light.textSubtle);
        expect(decoration.hintStyle?.fontSize, 14);
        expect(decoration.hintStyle?.fontWeight, FontWeight.w400);

        // Focus turns the border and an inset ring to `border.focus`
        // without moving the content or growing the box.
        final editable = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        final before = tester.getRect(editable);
        await tester.tap(field);
        await tester.pumpAndSettle();
        expect(
          box().border,
          Border.all(color: DsColors.light.borderFocus, width: 1),
        );
        final ring =
            tester
                    .widget<DecoratedBox>(find.byKey(DsTextArea.focusRingKey))
                    .decoration
                as ShapeDecoration;
        expect(
          (ring.shape as RoundedRectangleBorder).side,
          BorderSide(color: DsColors.light.borderFocus, width: 1),
        );
        expect(tester.getRect(editable), before);

        // At most 90 characters: typing more is cut, and long text
        // scrolls inside the fixed box instead of growing it.
        final input = find.descendant(
          of: field,
          matching: find.byType(TextField),
        );
        await tester.enterText(input, '${'a' * 90}b');
        await tester.pump();
        expect(fieldText(tester, 1), 'a' * 90);
        expect(tester.getSize(field).height, 80);
      });

      testWidgets('4.1: the time field has the input frame and icons', (
        tester,
      ) async {
        await pumpForm(tester);

        final frame = tester.widget<Material>(timeFrame());
        expect(frame.color, DsColors.light.bgDefault);
        expect(
          frame.shape,
          RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            side: BorderSide(color: DsColors.light.borderDefault, width: 1),
          ),
        );
        expect(tester.getSize(timeFrame()).height, 44);

        final time = tester.getCenter(find.text('21:00')).dx;
        for (final icon in [LucideIcons.bell, LucideIcons.clock]) {
          final widget = tester.widget<Icon>(find.byIcon(icon));
          expect(widget.size, 16);
          expect(widget.color, DsColors.light.textSubtle);
        }
        expect(
          tester.getCenter(find.byIcon(LucideIcons.bell)).dx,
          lessThan(time),
        );
        expect(
          tester.getCenter(find.byIcon(LucideIcons.clock)).dx,
          greaterThan(time),
        );
        final timeStyle = styleOf(tester, '21:00');
        expect(timeStyle.fontSize, 14);
        expect(timeStyle.fontWeight, FontWeight.w400);
        expect(timeStyle.color, DsColors.light.textDefault);
        expect(find.byType(TextField), findsNWidgets(2));

        // The whole 44 high frame answers the tap.
        final inkWell = find.ancestor(
          of: find.text('21:00'),
          matching: find.byType(InkWell),
        );
        expect(tester.getSize(inkWell.first).height, 44);
      });
    });

    testWidgets('5.1: the duration strip has the DS toast look', (
      tester,
    ) async {
      await pumpForm(tester);

      final text = find.text('Duración: 7 días', findRichText: true);
      final strip = find
          .ancestor(
            of: text,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color ==
                      DsColors.light.brandSubtle,
            ),
          )
          .first;
      final decoration =
          tester.widget<DecoratedBox>(strip).decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(8));
      expect(decoration.border, isNull);
      expect(decoration.boxShadow, isNull);

      final calendar = find.descendant(
        of: strip,
        matching: find.byIcon(LucideIcons.calendar),
      );
      expect(calendar, findsOneWidget);
      final icon = tester.widget<Icon>(calendar);
      expect(icon.size, 20);
      expect(icon.color, DsColors.light.brandDefault);
      final stripRect = tester.getRect(strip);
      final iconRect = tester.getRect(calendar);
      expect(iconRect.left - stripRect.left, 16);
      expect(iconRect.top - stripRect.top, 16);
      expect(tester.getRect(text).left - iconRect.right, 12);

      // "Duración: " in the body style, "7 días" in bold, both default text.
      final spans = <TextSpan>[];
      tester.widget<RichText>(text).text.visitChildren((span) {
        if (span is TextSpan && span.text != null) spans.add(span);
        return true;
      });
      final label = spans.singleWhere((s) => s.text == 'Duración: ');
      final days = spans.singleWhere((s) => s.text == '7 días');
      expect(label.style?.fontWeight, FontWeight.w400);
      expect(label.style?.color, DsColors.light.textDefault);
      expect(days.style?.fontWeight, FontWeight.w700);
      expect(days.style?.color, DsColors.light.textDefault);
      expect(days.style?.fontFamily, 'TestFont');
    });

    group('buttons', () {
      // The Material a ButtonStyleButton paints, with the resolved style
      // (same technique as plot_card_test.dart).
      Material paintedMaterial(WidgetTester tester, String label) =>
          tester.widget<Material>(
            find
                .descendant(
                  of: buttonOf(label),
                  matching: find.byType(Material),
                )
                .first,
          );

      Iterable<Opacity> opacitiesAbove(WidgetTester tester, String label) =>
          tester.widgetList<Opacity>(
            find.ancestor(of: buttonOf(label), matching: find.byType(Opacity)),
          );

      void expectButtonText(WidgetTester tester, Material material, Color c) {
        final button = AppTextStyles.of(tester.element(_sheet)).button;
        final style = material.textStyle!;
        expect(style.color, c);
        expect(style.fontSize, button.fontSize);
        expect(style.height, button.height);
        expect(style.fontWeight, button.fontWeight);
      }

      testWidgets('1.1: "Volver" is a DS outline button', (tester) async {
        await pumpForm(tester);

        final material = paintedMaterial(tester, 'Volver');
        expect(material.color, DsColors.light.bgDefault);
        expect(
          material.shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadius.full),
            side: BorderSide(color: DsColors.light.borderDefault, width: 1),
          ),
        );
        expect(material.elevation, 0);
        expectButtonText(tester, material, DsColors.light.textDefault);
        expect(tester.getSize(buttonOf('Volver')).height, 44);
      });

      testWidgets('1.1: an enabled "Empezar obra" is a DS primary button', (
        tester,
      ) async {
        await pumpForm(tester);
        await tester.enterText(find.byType(TextField).first, 'Leer');
        await tester.pump();

        expect(buttonWidget(tester, 'Empezar obra').enabled, isTrue);
        final material = paintedMaterial(tester, 'Empezar obra');
        expect(material.color, DsColors.light.brandDefault);
        expect(
          material.shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadius.full),
          ),
        );
        expect(material.elevation, 0);
        expectButtonText(tester, material, DsColors.light.brandOn);
        expect(tester.getSize(buttonOf('Empezar obra')).height, 44);
        expect(
          opacitiesAbove(tester, 'Empezar obra').where((o) => o.opacity < 1),
          isEmpty,
        );

        // No shadow above the button but the drawer's own.
        final shadows = tester
            .widgetList<DecoratedBox>(
              find.ancestor(
                of: buttonOf('Empezar obra'),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .where((d) => d.boxShadow?.isNotEmpty ?? false)
            .toList();
        expect(shadows, hasLength(1));
        expect(shadows.single.boxShadow, DsShadow.xl);
      });

      testWidgets('1.1: a disabled "Empezar obra" keeps its colors at 40 %', (
        tester,
      ) async {
        await pumpForm(tester);

        expect(buttonWidget(tester, 'Empezar obra').enabled, isFalse);
        final material = paintedMaterial(tester, 'Empezar obra');
        expect(material.color, DsColors.light.brandDefault);
        expect(material.textStyle!.color, DsColors.light.brandOn);
        expect(
          opacitiesAbove(tester, 'Empezar obra').map((o) => o.opacity),
          contains(DsOpacity.o40),
        );
      });

      testWidgets('1.1: two equal buttons 12 apart with 20 side padding', (
        tester,
      ) async {
        await pumpForm(tester);

        final back = tester.getRect(buttonOf('Volver'));
        final start = tester.getRect(buttonOf('Empezar obra'));
        expect(back.width, start.width);
        expect(start.left - back.right, 12);
        // The CSS box is `border-box`: the outline border sits inside the
        // 20 padding edge, so DsButton adds its width to the padding.
        for (final (label, border) in [
          ('Volver', 1.0),
          ('Empezar obra', 0.0),
        ]) {
          final padding = buttonWidget(
            tester,
            label,
          ).style!.padding!.resolve({})!.resolve(TextDirection.ltr);
          expect(padding.left, 20 + border);
          expect(padding.right, 20 + border);
        }
      });
    });
  });
}
