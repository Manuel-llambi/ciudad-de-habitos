import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/dev_tools_button.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

/// Logical status bar height simulated at the top of the screen.
const _topPadding = 24.0;
const _screenWidth = 400.0;

/// Mounts [DevToolsButton] as the app home on a 400 x 800 screen with a
/// simulated status bar, with no Scaffold or Material above it (as in the
/// CityApp Stack). [overrides] lets later tasks add providers.
Future<void> pumpDevToolsButton(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(_screenWidth, 800);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: _topPadding);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(textTheme: testTextTheme),
        home: const DevToolsButton(),
      ),
    ),
  );
}

void main() {
  group('DevToolsButton', () {
    Finder buttonFinder() => find.ancestor(
      of: find.byIcon(LucideIcons.wrench),
      matching: find.byType(IconButton),
    );

    testWidgets('1.1: the wrench sits top right inside the safe area', (
      tester,
    ) async {
      await pumpDevToolsButton(tester);

      expect(find.byIcon(LucideIcons.wrench), findsOne);
      final rect = tester.getRect(buttonFinder());
      expect(rect.right, _screenWidth - DsSpacing.s8);
      expect(rect.top, _topPadding + DsSpacing.s8);
    });

    testWidgets('1.3: the tap target is at least 44 x 44', (tester) async {
      await pumpDevToolsButton(tester);

      final size = tester.getSize(buttonFinder());
      expect(size.width, greaterThanOrEqualTo(DsSize.s44));
      expect(size.height, greaterThanOrEqualTo(DsSize.s44));
    });

    testWidgets('1.5: one button node is read as "Herramientas de prueba"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpDevToolsButton(tester);

      const label = 'Herramientas de prueba';
      SemanticsFinder visible(bool Function(SemanticsData data) test) =>
          find.semantics.byPredicate(
            (n) => !n.isMergedIntoParent && test(n.getSemanticsData()),
          );
      final byLabel = visible(
        (d) =>
            d.flagsCollection.isButton &&
            (d.tooltip == label || d.label == label),
      );
      expect(byLabel, findsOne);
      // The tooltip is read once: no other node repeats it.
      expect(
        visible((d) => d.tooltip.contains(label) || d.label.contains(label)),
        findsOne,
      );
      handle.dispose();
    });

    testWidgets('mounts without a Scaffold or Material and sizes the icon', (
      tester,
    ) async {
      await pumpDevToolsButton(tester);

      expect(tester.takeException(), isNull);
      final icon = tester.widget<Icon>(find.byIcon(LucideIcons.wrench));
      expect(icon.size, DsSize.s20);
    });  });
}
