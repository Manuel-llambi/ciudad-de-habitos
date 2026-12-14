import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

/// Mounts [PlotCard] alone, bound to [container], the way `CityApp` mounts
/// it: aligned at the bottom with no Scaffold or Material above it.
///
/// Always passes a textTheme: buildAppTheme() without one calls GoogleFonts,
/// which starts a network request that fails under flutter test.
Future<void> pumpPlotCard(
  WidgetTester tester,
  ProviderContainer container, {
  TextTheme textTheme = testTextTheme,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: textTheme),
        home: const Align(alignment: Alignment.bottomCenter, child: PlotCard()),
      ),
    ),
  );
  await tester.pump();
}

/// Roles with families, sizes and weights unlike the DS ones, so a text only
/// matches the DS by ignoring the theme roles.
const oddTextTheme = TextTheme(
  titleMedium: TextStyle(
    fontFamily: 'TitleFont',
    fontSize: 30,
    fontWeight: FontWeight.w300,
  ),
  bodyMedium: TextStyle(
    fontFamily: 'BodyFont',
    fontSize: 11,
    fontWeight: FontWeight.w200,
  ),
  labelLarge: TextStyle(
    fontFamily: 'LabelFont',
    fontSize: 21,
    fontWeight: FontWeight.w100,
  ),
);

/// Effective style of a text: the one of the RichText its Text builds.
TextStyle effectiveStyle(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!;

const welcomeTitle = 'Elegí una parcela para construir tu hábito';
const validTitle = 'Parcela lista';
const validBody = 'Tocá otro lugar si querés moverla.';
const invalidTitle = 'Esa parcela se sale del terreno';
const invalidBody = 'Tocá un lugar más adentro para construir tu hábito.';

final Finder anyButton = find.byWidgetPredicate((w) => w is ButtonStyleButton);

Finder buttonWithText(String text) =>
    find.ancestor(of: find.text(text), matching: anyButton);

final Finder toast = find.byType(DsToast);

bool isEnabled(WidgetTester tester, String text) =>
    tester.widget<ButtonStyleButton>(buttonWithText(text)).enabled;

Future<ProviderContainer> pumpWithPlot(
  WidgetTester tester,
  Plot? plot, {
  TextTheme textTheme = testTextTheme,
}) async {
  final container = ProviderContainer.test();
  if (plot != null) {
    container.read(plotSelectionProvider.notifier).select(plot);
  }
  await pumpPlotCard(tester, container, textTheme: textTheme);
  return container;
}

/// The DS draws the icon: always `text.default`, `size.24`, in a
/// `brand.subtle` circle, whatever the state.
void expectDsIcon(WidgetTester tester, IconData icon) {
  final theme = IconTheme.of(tester.element(find.byIcon(icon)));
  expect(theme.color, DsColors.light.textDefault);
  expect(theme.size, DsSize.s24);
  final circle =
      tester.widget<DecoratedBox>(find.byKey(DsToast.iconBoxKey)).decoration
          as BoxDecoration;
  expect(circle.color, DsColors.light.brandSubtle);
  expect(circle.borderRadius, BorderRadius.circular(DsRadius.full));
}

void main() {
  group('content', () {
    testWidgets('every state is a neutral DS toast in card appearance', (
      tester,
    ) async {
      for (final plot in const [null, Plot(4, 7), Plot(15, 5)]) {
        await pumpWithPlot(tester, plot);

        final widget = tester.widget<DsToast>(toast);
        expect(widget.appearance, DsToastAppearance.card, reason: '$plot');
        expect(widget.type, DsToastType.neutral, reason: '$plot');
      }
    });

    testWidgets('NoPlot shows the welcome and reacts to a selection', (
      tester,
    ) async {
      final container = await pumpWithPlot(tester, null);

      expect(find.text(welcomeTitle), findsOneWidget);
      expectDsIcon(tester, LucideIcons.mapPin);
      expect(tester.widget<DsToast>(toast).description, isNull);
      expect(tester.widget<DsToast>(toast).actions, isEmpty);
      expect(find.text('Cancelar'), findsNothing);
      expect(find.text('Construir acá'), findsNothing);
      expect(anyButton, findsNothing);

      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await tester.pump();

      expect(find.text(welcomeTitle), findsNothing);
      expect(find.text(validTitle), findsOneWidget);
    });

    testWidgets('a valid plot shows the ready content and both buttons', (
      tester,
    ) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      expectDsIcon(tester, LucideIcons.check);
      expect(find.text(validTitle), findsOneWidget);
      expect(find.text(validBody), findsOneWidget);
      expect(buttonWithText('Cancelar'), findsOneWidget);
      expect(buttonWithText('Construir acá'), findsOneWidget);
      expect(isEnabled(tester, 'Cancelar'), isTrue);
      expect(isEnabled(tester, 'Construir acá'), isTrue);
    });

    testWidgets('an invalid plot shows the warning and disables building', (
      tester,
    ) async {
      await pumpWithPlot(tester, const Plot(15, 5));

      expectDsIcon(tester, LucideIcons.triangleAlert);
      expect(find.text(invalidTitle), findsOneWidget);
      expect(find.text(invalidBody), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsNothing);
      expect(isEnabled(tester, 'Cancelar'), isTrue);
      expect(isEnabled(tester, 'Construir acá'), isFalse);
    });

    testWidgets('a confirmed plot hides the card', (tester) async {
      final container = ProviderContainer.test();
      final notifier = container.read(plotSelectionProvider.notifier);
      notifier.select(const Plot(4, 7));
      notifier.confirm();
      await pumpPlotCard(tester, container);

      Finder under(Finder matching) =>
          find.descendant(of: find.byType(PlotCard), matching: matching);
      expect(under(find.byType(Text)), findsNothing);
      expect(under(find.byType(Icon)), findsNothing);
      expect(under(anyButton), findsNothing);
      expect(toast, findsNothing);
    });
  });

  group('style', () {
    testWidgets('the DS draws the card surface and texts', (tester) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      final surface =
          tester.widget<DecoratedBox>(find.byKey(DsToast.surfaceKey)).decoration
              as BoxDecoration;
      expect(surface.color, DsColors.light.surfaceOverlay);
      expect(surface.borderRadius, BorderRadius.circular(DsRadius.r24));
      expect(surface.boxShadow, DsShadow.lg);

      final title = effectiveStyle(tester, validTitle);
      expect(title.fontFamily, DsFontFamily.sans);
      expect(title.fontSize, DsFontSize.f16);
      expect(title.fontWeight, DsFontWeight.f700);
      expect(title.color, DsColors.light.textDefault);
      final body = effectiveStyle(tester, validBody);
      expect(body.fontFamily, DsFontFamily.sans);
      expect(body.fontSize, DsFontSize.f14);
      expect(body.fontWeight, DsFontWeight.f400);
      expect(body.color, DsColors.light.textMuted);
    });

    testWidgets('the app places the card at the bottom, spacing.16 away', (
      tester,
    ) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final card = tester.getRect(find.byKey(DsToast.surfaceKey));
      expect(card.left, DsSpacing.s16);
      expect(card.right, screen.width - DsSpacing.s16);
      expect(card.bottom, screen.height - DsSpacing.s16);
      expect(
        find.ancestor(of: toast, matching: find.byType(SafeArea)),
        findsOneWidget,
      );
    });

    testWidgets('the texts ignore the theme roles', (tester) async {
      await pumpWithPlot(tester, const Plot(15, 5), textTheme: oddTextTheme);

      final title = effectiveStyle(tester, invalidTitle);
      expect(title.fontFamily, DsFontFamily.sans);
      expect(title.fontSize, DsFontSize.f16);
      expect(title.fontWeight, DsFontWeight.f700);
      final body = effectiveStyle(tester, invalidBody);
      expect(body.fontFamily, DsFontFamily.sans);
      expect(body.fontSize, DsFontSize.f14);
      expect(body.fontWeight, DsFontWeight.f400);
      for (final text in [invalidTitle, invalidBody, 'Cancelar']) {
        final decoration = effectiveStyle(tester, text).decoration;
        expect(
          decoration == null || decoration == TextDecoration.none,
          isTrue,
          reason: 'no fallback underline on "$text", got $decoration',
        );
      }
    });

    testWidgets('a transparent Material wraps only the card', (tester) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      final materials = tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(PlotCard),
              matching: find.byType(Material),
            ),
          )
          .toList();
      final transparent = materials
          .where((m) => m.type == MaterialType.transparency)
          .toList();
      expect(transparent, hasLength(1));
      expect(
        materials.where((m) => m.type != MaterialType.transparency),
        everyElement(
          isA<Material>().having((m) => m.type, 'type', MaterialType.button),
        ),
      );

      final cardMaterial = find.byWidget(transparent.single);
      expect(find.ancestor(of: toast, matching: cardMaterial), findsOneWidget);
      expect(
        find.ancestor(of: cardMaterial, matching: find.byType(SafeArea)),
        findsOneWidget,
      );
    });
  });

  group('buttons', () {
    Finder cancelButton() => buttonWithText('Cancelar');
    Finder buildButton() => buttonWithText('Construir acá');

    // The Material a ButtonStyleButton paints, with the resolved style.
    Material paintedMaterial(WidgetTester tester, Finder button) =>
        tester.widget<Material>(
          find.descendant(of: button, matching: find.byType(Material)).first,
        );

    Iterable<double> opacitiesAbove(WidgetTester tester, Finder button) =>
        tester
            .widgetList<Opacity>(
              find.ancestor(of: button, matching: find.byType(Opacity)),
            )
            .map((o) => o.opacity);

    // Every shadow between the button and the screen, the card's included.
    Iterable<BoxShadow> shadowsAbove(WidgetTester tester, Finder button) =>
        tester
            .widgetList<DecoratedBox>(
              find.ancestor(of: button, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .expand((d) => d.boxShadow ?? const <BoxShadow>[]);

    testWidgets('the buttons are the actions of the DS card', (tester) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      expect(tester.widget<DsToast>(toast).actions, hasLength(2));
      for (final button in [cancelButton(), buildButton()]) {
        expect(
          find.ancestor(of: button, matching: find.byKey(DsToast.actionsKey)),
          findsOneWidget,
        );
      }
    });

    for (final plot in const [Plot(4, 7), Plot(15, 5)]) {
      testWidgets('Cancel from $plot goes back to the welcome', (tester) async {
        final container = await pumpWithPlot(tester, plot);

        await tester.tap(cancelButton());
        await tester.pump();

        expect(container.read(plotSelectionProvider), const NoPlot());
        expect(find.text(welcomeTitle), findsOneWidget);
        expect(anyButton, findsNothing);
      });
    }

    testWidgets('Build here on a valid plot confirms it and hides the card', (
      tester,
    ) async {
      final container = await pumpWithPlot(tester, const Plot(4, 7));

      await tester.tap(buildButton());
      await tester.pump();

      expect(
        container.read(plotSelectionProvider),
        const ConfirmedPlot(Plot(4, 7)),
      );
      Finder under(Finder matching) =>
          find.descendant(of: find.byType(PlotCard), matching: matching);
      expect(under(find.byType(Text)), findsNothing);
      expect(under(find.byType(Icon)), findsNothing);
      expect(under(anyButton), findsNothing);
    });

    testWidgets('Build here on an invalid plot does nothing (guard)', (
      tester,
    ) async {
      final container = await pumpWithPlot(tester, const Plot(15, 5));

      await tester.tap(buildButton());
      await tester.pump();

      expect(
        container.read(plotSelectionProvider),
        const ChoosingPlot(Plot(15, 5)),
      );
      expect(find.text(invalidTitle), findsOneWidget);
    });

    testWidgets('enabled buttons are DS secondary and primary buttons', (
      tester,
    ) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      final build = paintedMaterial(tester, buildButton());
      final cancel = paintedMaterial(tester, cancelButton());
      expect(cancel.color, DsColors.light.brandSubtle);
      expect(cancel.textStyle!.color, DsColors.light.textDefault);
      expect(build.color, DsColors.light.brandDefault);
      expect(build.textStyle!.color, DsColors.light.brandOn);
      for (final material in [build, cancel]) {
        expect(
          material.shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadius.full),
          ),
        );
        expect(material.elevation, 0);
      }
      for (final button in [buildButton(), cancelButton()]) {
        expect(opacitiesAbove(tester, button).where((o) => o < 1), isEmpty);
        // Only the card's own shadow: the buttons add none.
        expect(shadowsAbove(tester, button), DsShadow.lg);
      }
    });

    testWidgets('disabled Build here keeps its colors at 40 %', (tester) async {
      await pumpWithPlot(tester, const Plot(15, 5));

      final build = paintedMaterial(tester, buildButton());
      expect(build.color, DsColors.light.brandDefault);
      expect(build.textStyle!.color, DsColors.light.brandOn);
      expect(build.elevation, 0);
      expect(opacitiesAbove(tester, buildButton()), contains(DsOpacity.o40));
      expect(shadowsAbove(tester, buildButton()), DsShadow.lg);
      final cancel = paintedMaterial(tester, cancelButton());
      expect(cancel.color, DsColors.light.brandSubtle);
      expect(cancel.textStyle!.color, DsColors.light.textDefault);
      expect(
        opacitiesAbove(tester, cancelButton()).where((o) => o < 1),
        isEmpty,
      );
    });

    testWidgets('buttons share the row with equal width and a 12 gap', (
      tester,
    ) async {
      await pumpWithPlot(tester, const Plot(4, 7));

      final cancelSize = tester.getSize(cancelButton());
      final buildSize = tester.getSize(buildButton());
      expect(cancelSize.width, buildSize.width);
      expect(cancelSize.height, DsSize.s44);
      expect(buildSize.height, DsSize.s44);
      expect(
        tester.getTopRight(cancelButton()).dx + DsSpacing.s12,
        tester.getTopLeft(buildButton()).dx,
      );
      expect(
        tester.getTopLeft(cancelButton()).dy,
        tester.getTopLeft(buildButton()).dy,
      );
    });

    testWidgets('DsButton labels keep the DS label style', (tester) async {
      await pumpWithPlot(tester, const Plot(4, 7), textTheme: oddTextTheme);

      for (final (text, color) in [
        ('Cancelar', DsColors.light.textDefault),
        ('Construir acá', DsColors.light.brandOn),
      ]) {
        final style = effectiveStyle(tester, text);
        expect(style.fontFamily, DsFontFamily.sans);
        expect(style.fontSize, DsFontSize.f16);
        expect(style.fontWeight, DsFontWeight.f700);
        expect(style.color, color);
      }
    });
  });
}
