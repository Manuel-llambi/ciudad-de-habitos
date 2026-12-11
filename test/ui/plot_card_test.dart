import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// Roles with families, sizes and weights unlike the design ones, so a widget
/// only matches them by taking the theme role and changing just the color.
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

const cardShadow = BoxShadow(
  color: Color(0x1F8A5A2B),
  offset: Offset(0, 6),
  blurRadius: 18,
);

final Finder anyButton = find.byWidgetPredicate((w) => w is ButtonStyleButton);

Finder buttonWithText(String text) =>
    find.ancestor(of: find.text(text), matching: anyButton);

final Finder circle = find.byWidgetPredicate(
  (w) =>
      w is Container &&
      w.decoration is BoxDecoration &&
      (w.decoration! as BoxDecoration).shape == BoxShape.circle,
);

final Finder card = find.byWidgetPredicate(
  (w) =>
      w is Container &&
      w.decoration is BoxDecoration &&
      (w.decoration! as BoxDecoration).color == AppColors.cream,
);

Color? circleColor(WidgetTester tester) =>
    (tester.widget<Container>(circle).decoration! as BoxDecoration).color;

bool isEnabled(WidgetTester tester, String text) =>
    tester.widget<ButtonStyleButton>(buttonWithText(text)).enabled;

void main() {
  group('content', () {
    testWidgets('NoPlot shows the welcome and reacts to a selection', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      await pumpPlotCard(tester, container);

      expect(find.text(welcomeTitle), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.location_on_outlined));
      expect(icon.color, AppColors.ink);
      expect(icon.size, 24);
      expect(circleColor(tester), AppColors.peach);
      expect(tester.getSize(circle), const Size(48, 48));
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
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await pumpPlotCard(tester, container);

      final icon = tester.widget<Icon>(find.byIcon(Icons.check_rounded));
      expect(icon.color, AppColors.cream);
      expect(circleColor(tester), AppColors.green);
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
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(const Plot(15, 5));
      await pumpPlotCard(tester, container);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.priority_high_rounded),
      );
      expect(icon.color, AppColors.cream);
      expect(circleColor(tester), AppColors.coral);
      expect(find.text(invalidTitle), findsOneWidget);
      expect(find.text(invalidBody), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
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
      expect(card, findsNothing);
    });
  });

  group('style', () {
    testWidgets('card box and text styles follow the design system', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await pumpPlotCard(tester, container);

      final box = tester.widget<Container>(card);
      expect(box.padding, const EdgeInsets.all(20));
      expect(box.margin, const EdgeInsets.fromLTRB(16, 0, 16, 16));
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.cream);
      expect(decoration.borderRadius, BorderRadius.circular(22));
      expect(decoration.boxShadow, [cardShadow]);
      expect(
        find.ancestor(of: card, matching: find.byType(SafeArea)),
        findsOneWidget,
      );

      final title = tester.widget<Text>(find.text(validTitle)).style!;
      expect(title.fontSize, 17);
      expect(title.fontWeight, FontWeight.w800);
      expect(title.color, AppColors.ink);
      final body = tester.widget<Text>(find.text(validBody)).style!;
      expect(body.fontSize, 14);
      expect(body.fontWeight, FontWeight.w600);
      expect(body.color, AppColors.inkSoft);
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

    // Every shadow between the button and the card, the card's excluded.
    Iterable<BoxShadow> shadowsAbove(WidgetTester tester, Finder button) =>
        tester
            .widgetList<DecoratedBox>(
              find.ancestor(of: button, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .expand((d) => d.boxShadow ?? const <BoxShadow>[]);

    Future<ProviderContainer> pumpWithPlot(
      WidgetTester tester,
      Plot plot,
    ) async {
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(plot);
      await pumpPlotCard(tester, container);
      return container;
    }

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
        expect(shadowsAbove(tester, button), [cardShadow]);
      }
    });

    testWidgets('disabled Build here keeps its colors at 40 %', (tester) async {
      await pumpWithPlot(tester, const Plot(15, 5));

      final build = paintedMaterial(tester, buildButton());
      expect(build.color, DsColors.light.brandDefault);
      expect(build.textStyle!.color, DsColors.light.brandOn);
      expect(build.elevation, 0);
      expect(opacitiesAbove(tester, buildButton()), contains(DsOpacity.o40));
      expect(shadowsAbove(tester, buildButton()), [cardShadow]);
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
      expect(cancelSize.height, 44);
      expect(buildSize.height, 44);
      expect(
        tester.getTopRight(cancelButton()).dx + 12,
        tester.getTopLeft(buildButton()).dx,
      );
      expect(
        tester.getTopLeft(cancelButton()).dy,
        tester.getTopLeft(buildButton()).dy,
      );
    });
  });

  group('theme roles', () {
    void expectRole(
      TextStyle style, {
      required String family,
      required double size,
      required FontWeight weight,
      required Color color,
    }) {
      expect(style.fontFamily, family);
      expect(style.fontSize, size);
      expect(style.fontWeight, weight);
      expect(style.color, color);
      expect(
        style.decoration == null || style.decoration == TextDecoration.none,
        isTrue,
        reason: 'no fallback underline, got ${style.decoration}',
      );
    }

    void expectTitle(WidgetTester tester, String text) => expectRole(
      effectiveStyle(tester, text),
      family: 'TitleFont',
      size: 30,
      weight: FontWeight.w300,
      color: AppColors.ink,
    );

    void expectBody(WidgetTester tester, String text) => expectRole(
      effectiveStyle(tester, text),
      family: 'BodyFont',
      size: 11,
      weight: FontWeight.w200,
      color: AppColors.inkSoft,
    );

    // DsButton sets its own label style, so the theme labelLarge role does
    // not reach it: Nunito 16/700.
    void expectLabel(WidgetTester tester, String text, Color color) =>
        expectRole(
          effectiveStyle(tester, text),
          family: DsFontFamily.sans,
          size: DsFontSize.f16,
          weight: DsFontWeight.f700,
          color: color,
        );

    Future<void> pumpOdd(WidgetTester tester, Plot? plot) async {
      final container = ProviderContainer.test();
      if (plot != null) {
        container.read(plotSelectionProvider.notifier).select(plot);
      }
      await pumpPlotCard(tester, container, textTheme: oddTextTheme);
    }

    testWidgets('the welcome title takes the titleMedium role', (tester) async {
      await pumpOdd(tester, null);

      expectTitle(tester, welcomeTitle);
    });

    testWidgets('a valid plot takes the roles, buttons the DS label', (
      tester,
    ) async {
      await pumpOdd(tester, const Plot(4, 7));

      expectTitle(tester, validTitle);
      expectBody(tester, validBody);
      expectLabel(tester, 'Cancelar', DsColors.light.textDefault);
      expectLabel(tester, 'Construir acá', DsColors.light.brandOn);
    });

    testWidgets('an invalid plot takes the roles, disabled label unchanged', (
      tester,
    ) async {
      await pumpOdd(tester, const Plot(15, 5));

      expectTitle(tester, invalidTitle);
      expectBody(tester, invalidBody);
      // Disabled, the label keeps its color: the 40 % opacity dims it.
      expectLabel(tester, 'Construir acá', DsColors.light.brandOn);
    });

    testWidgets('a transparent Material wraps only the card', (tester) async {
      final container = ProviderContainer.test();
      container.read(plotSelectionProvider.notifier).select(const Plot(4, 7));
      await pumpPlotCard(tester, container);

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
      expect(find.ancestor(of: card, matching: cardMaterial), findsOneWidget);
      expect(
        find.ancestor(of: cardMaterial, matching: find.byType(SafeArea)),
        findsOneWidget,
      );
      expect(tester.getSize(cardMaterial), tester.getSize(card));
    });
  });
}
