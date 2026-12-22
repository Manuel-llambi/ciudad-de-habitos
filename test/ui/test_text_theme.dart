import 'package:ds_tokens/ds_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Text theme for widget tests: the design system roles with their sizes,
/// line heights and weights, on a local font name so no test triggers a
/// GoogleFonts download.
const TextTheme testTextTheme = TextTheme(
  titleMedium: TextStyle(
    fontFamily: 'TestFont',
    fontSize: DsFontSize.f18,
    height: DsLineHeight.l24 / DsFontSize.f18,
    fontWeight: DsFontWeight.f700,
  ),
  bodyMedium: TextStyle(
    fontFamily: 'TestFont',
    fontSize: DsFontSize.f14,
    height: DsLineHeight.l20 / DsFontSize.f14,
    fontWeight: DsFontWeight.f400,
  ),
  labelLarge: TextStyle(
    fontFamily: 'TestFont',
    fontSize: DsFontSize.f16,
    height: DsLineHeight.l24 / DsFontSize.f16,
    fontWeight: DsFontWeight.f700,
  ),
);
