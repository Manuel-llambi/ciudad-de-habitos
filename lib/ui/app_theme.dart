import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// App theme built from the design tokens.
///
/// Without [textTheme] it uses Nunito through GoogleFonts, which downloads the
/// font at runtime. A given [textTheme] is used as is and never goes through
/// GoogleFonts, so tests can build the theme without a network request.
ThemeData buildAppTheme({TextTheme? textTheme}) => ThemeData(
  colorScheme: const ColorScheme.light(
    primary: AppColors.orange,
    onPrimary: AppColors.ink,
    secondary: AppColors.peach,
    onSecondary: AppColors.ink,
    surface: AppColors.cream,
    onSurface: AppColors.ink,
    error: AppColors.coral,
  ),
  textTheme: textTheme ?? GoogleFonts.nunitoTextTheme(),
);
