import 'package:ds_tokens/ds_tokens.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The design system sans family ([DsFontFamily.sans]) through GoogleFonts,
/// with its own font file for [weight].
TextStyle dsSansFont(FontWeight weight) =>
    GoogleFonts.getFont(DsFontFamily.sans, fontWeight: weight);

/// A style of the design system typography scale: [font] gives the base style
/// of [weight], and [lineHeight] is in pixels, as in the DS.
TextStyle dsTextStyle(
  TextStyle Function(FontWeight weight) font,
  double size,
  double lineHeight,
  FontWeight weight,
) => font(weight).copyWith(fontSize: size, height: lineHeight / size);

/// Text styles of the habit form, from the typography of the design system
/// (context/design-system.md).
///
/// Each style is built with its own weight, never by changing the weight of a
/// GoogleFonts style with `copyWith` (that renders a synthetic bold). Widgets
/// take a style and only change its color.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.drawerTitle,
    required this.fieldLabel,
    required this.body,
    required this.bodyStrong,
    required this.button,
    required this.error,
  });

  /// Builds every style from [font], which gives the base style of a weight.
  factory AppTextStyles.build(TextStyle Function(FontWeight weight) font) {
    TextStyle style(double size, double lineHeight, FontWeight weight) =>
        dsTextStyle(font, size, lineHeight, weight);
    return AppTextStyles(
      drawerTitle: style(DsFontSize.f20, DsLineHeight.l28, DsFontWeight.f700),
      fieldLabel: style(DsFontSize.f14, DsLineHeight.l20, DsFontWeight.f700),
      body: style(DsFontSize.f14, DsLineHeight.l20, DsFontWeight.f400),
      bodyStrong: style(DsFontSize.f14, DsLineHeight.l20, DsFontWeight.f700),
      button: style(DsFontSize.f16, DsLineHeight.l24, DsFontWeight.f700),
      error: style(DsFontSize.f12, DsLineHeight.l16, DsFontWeight.f400),
    );
  }

  /// The design system sans family through GoogleFonts: each weight loads its
  /// own font file.
  factory AppTextStyles.nunito() => AppTextStyles.build(dsSansFont);

  /// A local [fontFamily], without GoogleFonts (tests).
  factory AppTextStyles.local(String? fontFamily) => AppTextStyles.build(
    (weight) => TextStyle(fontFamily: fontFamily, fontWeight: weight),
  );

  /// Title of a bottom drawer (`Drawer.Title`): 20/28/700.
  final TextStyle drawerTitle;

  /// Field label (`Field.Label`): 14/20/700.
  final TextStyle fieldLabel;

  /// Body and input text: 14/20/400.
  final TextStyle body;

  /// Bold body text: 14/20/700.
  final TextStyle bodyStrong;

  /// Button of size `lg`: 16/24/700.
  final TextStyle button;

  /// Field error (`Field.Error`): 12/16/400.
  final TextStyle error;

  List<TextStyle> get all => [
    drawerTitle,
    fieldLabel,
    body,
    bodyStrong,
    button,
    error,
  ];

  static AppTextStyles of(BuildContext context) =>
      Theme.of(context).extension<AppTextStyles>()!;

  @override
  AppTextStyles copyWith({
    TextStyle? drawerTitle,
    TextStyle? fieldLabel,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? button,
    TextStyle? error,
  }) => AppTextStyles(
    drawerTitle: drawerTitle ?? this.drawerTitle,
    fieldLabel: fieldLabel ?? this.fieldLabel,
    body: body ?? this.body,
    bodyStrong: bodyStrong ?? this.bodyStrong,
    button: button ?? this.button,
    error: error ?? this.error,
  );

  /// The app has a single theme, so there is nothing to interpolate.
  @override
  AppTextStyles lerp(AppTextStyles? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
