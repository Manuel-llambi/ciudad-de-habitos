import 'package:material_ui/material_ui.dart';

/// App-local interface color tokens ("Núcleo de la interfaz" in
/// context/design-system.md) that have no design system role yet. The DS
/// semantic roles come from the `ds_tokens` package (`DsColors`, read with
/// `context.ds`). Scene colors live in `lib/game/`.
abstract final class AppColors {
  static const Color orange = Color(0xFFFF8A2B);
  static const Color ink = Color(0xFF2B2520);
  static const Color inkSoft = Color(0xFF6B5E50);
  static const Color peach = Color(0xFFFFE3C7);
  static const Color cream = Color(0xFFFFF8EE);
  static const Color green = Color(0xFF2A7F47);
  static const Color coral = Color(0xFFD6452F);
  static const Color checkboxBorder = Color(0xFF9C8A72);
  static const Color progressTrack = Color(0xFFF5E6D2);
}

/// App-local shape tokens, in logical pixels, with no design system name:
/// corner radii and the minimum touch target. The DS-named radius, border
/// width, spacing, size, opacity and shadow tokens come from the `ds_tokens`
/// package (`DsRadius`, `DsBorderWidth`, `DsSpacing`, `DsSize`, `DsOpacity`,
/// `DsShadow`).
abstract final class AppShapes {
  static const double radiusButton = 14;
  static const double radiusCard = 22;
  static const double touchTarget = 44;
}
