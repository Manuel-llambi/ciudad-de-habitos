import 'package:ds_tokens/ds_tokens.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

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
  colorScheme: ColorScheme.light(
    primary: DsColors.light.brandDefault,
    onPrimary: DsColors.light.brandOn,
    primaryContainer: DsColors.light.brandSubtle,
    onPrimaryContainer: DsColors.light.textDefault,
    secondary: DsColors.light.brandSecondaryDefault,
    onSecondary: DsColors.light.brandSecondaryOn,
    surface: DsColors.light.surfaceOverlay,
    onSurface: DsColors.light.textDefault,
    onSurfaceVariant: DsColors.light.textMuted,
    outline: DsColors.light.borderDefault,
    outlineVariant: DsColors.light.borderSubtle,
    error: DsColors.light.dangerDefault,
    onError: DsColors.light.dangerOn,
  ),
  textTheme: textTheme ?? _nunitoTextTheme(),
  extensions: [
    textTheme == null
        ? AppTextStyles.nunito()
        : AppTextStyles.local(textTheme.bodyMedium?.fontFamily),
    DsColors.light,
  ],
);

/// Nunito text theme with the roles the app uses, from the typography roles
/// of the design system (context/design-system.md): `titleMedium` is the card
/// title, `bodyMedium` the body and `labelLarge` the button.
///
/// Each role is a GoogleFonts style with its own weight, so it loads the font
/// file of that weight (for example `Nunito_700`). Changing the weight of a
/// GoogleFonts style with `copyWith` keeps the loaded file and renders a
/// synthetic bold instead. Widgets take these roles and only change the color.
TextTheme _nunitoTextTheme() =>
    GoogleFonts.getTextTheme(DsFontFamily.sans).copyWith(
      titleMedium: dsTextStyle(
        dsSansFont,
        DsFontSize.f18,
        DsLineHeight.l24,
        DsFontWeight.f700,
      ),
      bodyMedium: dsTextStyle(
        dsSansFont,
        DsFontSize.f14,
        DsLineHeight.l20,
        DsFontWeight.f400,
      ),
      labelLarge: dsTextStyle(
        dsSansFont,
        DsFontSize.f16,
        DsLineHeight.l24,
        DsFontWeight.f700,
      ),
    );
