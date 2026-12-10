import 'package:ds_tokens/ds_tokens.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// App theme built from the design tokens.
///
/// Without [textTheme] it uses Nunito through GoogleFonts, which downloads the
/// font at runtime, with the typography roles of the design system built by
/// [_nunitoTextTheme]. A given [textTheme] is used as is and never goes
/// through GoogleFonts, so tests can build the theme without a network request;
/// the form text styles ([AppTextStyles]) then take its `bodyMedium` family.
///
/// The design system colour roles are registered as [DsColors.light] and read
/// through `context.ds` (`ds_theme.dart`).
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
  textTheme: textTheme ?? _nunitoTextTheme(),
  extensions: [
    textTheme == null
        ? AppTextStyles.nunito()
        : AppTextStyles.local(textTheme.bodyMedium?.fontFamily),
    DsColors.light,
  ],
);

/// Nunito text theme with the roles the app uses.
///
/// Each role is a `GoogleFonts.nunito` style with its own weight, so it loads
/// the font file of that weight (for example `Nunito_800`). Changing the weight
/// of a GoogleFonts style with `copyWith` keeps the loaded file and renders a
/// synthetic bold instead. Widgets take these roles and only change the color.
TextTheme _nunitoTextTheme() => GoogleFonts.nunitoTextTheme().copyWith(
  titleMedium: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800),
  bodyMedium: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
  labelLarge: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800),
);
