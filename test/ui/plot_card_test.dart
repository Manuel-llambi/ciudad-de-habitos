import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/plot/plot_selection.dart';
import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/plot_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Mounts [PlotCard] alone, bound to [container].
///
/// Always passes a textTheme: buildAppTheme() without one calls GoogleFonts,
/// which starts a network request that fails under flutter test.
Future<void> pumpPlotCard(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontFamily: 'TestFont'),
          ),
        ),
        home: const Scaffold(body: PlotCard()),
      ),
    ),
  );
  await tester.pump();
}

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
}
