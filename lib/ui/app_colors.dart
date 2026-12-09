import 'package:material_ui/material_ui.dart';

/// Interface color tokens ("Núcleo de la interfaz" in
/// context/design-system.md). Scene colors live in `lib/game/`.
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

  // Design system semantic roles (DS names in camelCase), added as the
  // habit form uses them. The tokens above stay for PlotCard until the
  // tokens feature migrates it.

  /// `color.bg.backdrop` at 50 %: the veil behind the habit form.
  static const Color bgBackdrop = Color(0x80181A1C);
}

/// Shape tokens used by this feature: corner radii and the minimum touch
/// target, in logical pixels.
abstract final class AppShapes {
  static const double radiusButton = 14;
  static const double radiusCard = 22;
  static const double touchTarget = 44;
}
