import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Text styles of the habit form, from the typography of the design system
/// (context/design-system.md). They live apart from the [TextTheme] roles,
/// which PlotCard still uses with the earlier values.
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
        font(weight).copyWith(fontSize: size, height: lineHeight / size);
    return AppTextStyles(
      drawerTitle: style(20, 28, FontWeight.w700),
      fieldLabel: style(14, 20, FontWeight.w700),
      body: style(14, 20, FontWeight.w400),
      bodyStrong: style(14, 20, FontWeight.w700),
      button: style(16, 24, FontWeight.w700),
      error: style(12, 16, FontWeight.w400),
    );
  }

  /// Nunito through GoogleFonts: each weight loads its own font file.
  factory AppTextStyles.nunito() =>
      AppTextStyles.build((weight) => GoogleFonts.nunito(fontWeight: weight));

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
