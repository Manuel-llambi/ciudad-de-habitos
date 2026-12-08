import 'package:material_ui/material_ui.dart';

/// Text theme for widget tests: the design system roles with their sizes and
/// weights, on a local font name so no test triggers a GoogleFonts download.
const TextTheme testTextTheme = TextTheme(
  titleMedium: TextStyle(
    fontFamily: 'TestFont',
    fontSize: 17,
    fontWeight: FontWeight.w800,
  ),
  bodyMedium: TextStyle(
    fontFamily: 'TestFont',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  ),
  labelLarge: TextStyle(
    fontFamily: 'TestFont',
    fontSize: 15,
    fontWeight: FontWeight.w800,
  ),
);
