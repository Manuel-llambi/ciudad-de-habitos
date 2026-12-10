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

  /// `color.surface.overlay`: the habit form drawer.
  static const Color surfaceOverlay = Color(0xFFFFF8EE);

  /// `color.border.subtle`: the drawer border.
  static const Color borderSubtle = Color(0xFFFFF1DD);

  /// `color.border.strong`: the drawer grab handle.
  static const Color borderStrong = Color(0xFFB5AA9C);

  /// `color.text.default`.
  static const Color textDefault = Color(0xFF1A1511);

  /// `color.danger.text`: the save error message and its icon.
  static const Color dangerText = Color(0xFFA42E1C);

  /// `color.brand.subtle`: the duration strip.
  static const Color brandSubtle = Color(0xFFFFE8DA);

  /// `color.brand.default`.
  static const Color brandDefault = Color(0xFFFF8A2B);

  /// `color.text.subtle`: placeholders and supporting icons.
  static const Color textSubtle = Color(0xFF7A6F63);

  /// `color.bg.default`: input and outline button fill.
  static const Color bgDefault = Color(0xFFFFFFFF);

  /// `color.border.default`: input and outline button border.
  static const Color borderDefault = Color(0xFFEADFCB);

  /// `color.border.focus`: focused input border.
  static const Color borderFocus = Color(0xFFD67016);

  /// `color.brand.on`: text on the brand fill (never white).
  static const Color brandOn = Color(0xFF2B2520);
}

/// Shape and layout tokens, in logical pixels: corner radii, the minimum
/// touch target and, with their DS names, the radius, border width,
/// spacing, size and shadow tokens the habit form uses.
abstract final class AppShapes {
  static const double radiusButton = 14;
  static const double radiusCard = 22;
  static const double touchTarget = 44;

  static const double radius8 = 8;
  static const double radius12 = 12;
  static const double radius24 = 24;
  static const double radiusFull = 9999;

  static const double borderWidth1 = 1;
  static const double borderWidth2 = 2;

  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;

  static const double size4 = 4;
  static const double size16 = 16;
  static const double size20 = 20;
  static const double size40 = 40;
  static const double size44 = 44;
  static const double size80 = 80;

  /// `opacity.40`: a disabled button, colors unchanged.
  static const double opacity40 = 0.4;

  /// `shadow.xl`: bottom drawers and dialogs.
  static const List<BoxShadow> shadowXl = [
    BoxShadow(
      color: Color(0x1F181A1C),
      offset: Offset(0, 20),
      blurRadius: 24,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x0A181A1C),
      offset: Offset(0, 8),
      blurRadius: 8,
      spreadRadius: -4,
    ),
  ];
}
