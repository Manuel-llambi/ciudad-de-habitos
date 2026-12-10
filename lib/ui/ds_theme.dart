import 'package:ds_tokens/ds_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the design system colour roles from the active theme, where
/// `buildAppTheme` registers `DsColors.light`.
extension DsTheme on BuildContext {
  /// The DS semantic colour roles of the active theme, or the package's
  /// fallback when the theme has none (a widget pumped without the app theme).
  DsColors get ds => Theme.of(this).extension<DsColors>() ?? DsColors.fallback;
}
