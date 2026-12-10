import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/ds_theme.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

/// Pumps a widget under [theme] and returns what `context.ds` gave it.
Future<DsColors> readDs(WidgetTester tester, ThemeData theme) async {
  late DsColors colors;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          colors = context.ds;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return colors;
}

void main() {
  testWidgets('context.ds reads DsColors.light from the app theme', (
    tester,
  ) async {
    final colors = await readDs(
      tester,
      buildAppTheme(textTheme: testTextTheme),
    );

    expect(colors, DsColors.light);
    expect(colors.bgDefault, DsColors.light.bgDefault);
  });

  testWidgets('context.ds falls back to DsColors.fallback without it', (
    tester,
  ) async {
    final colors = await readDs(tester, ThemeData());

    expect(colors, DsColors.fallback);
  });
}
