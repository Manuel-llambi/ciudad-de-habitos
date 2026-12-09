import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

// Every test outside the 'default text theme' group passes a textTheme:
// buildAppTheme() without one calls GoogleFonts, which would start a network
// request. That group turns runtime fetching off, so the font load fails
// locally (only a debugPrint) and no request is made.
const TextTheme base = TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont'));

void main() {
  group('AppColors', () {
    test('orange', () => expect(AppColors.orange, const Color(0xFFFF8A2B)));
    test('ink', () => expect(AppColors.ink, const Color(0xFF2B2520)));
    test('inkSoft', () => expect(AppColors.inkSoft, const Color(0xFF6B5E50)));
    test('peach', () => expect(AppColors.peach, const Color(0xFFFFE3C7)));
    test('cream', () => expect(AppColors.cream, const Color(0xFFFFF8EE)));
    test('green', () => expect(AppColors.green, const Color(0xFF2A7F47)));
    test('coral', () => expect(AppColors.coral, const Color(0xFFD6452F)));
    test(
      'checkboxBorder',
      () => expect(AppColors.checkboxBorder, const Color(0xFF9C8A72)),
    );
    test(
      'progressTrack',
      () => expect(AppColors.progressTrack, const Color(0xFFF5E6D2)),
    );
    test(
      'bgBackdrop',
      () => expect(AppColors.bgBackdrop, const Color(0x80181A1C)),
    );
  });

  test('AppShapes has the button and card radii and the touch target', () {
    expect(AppShapes.radiusButton, 14);
    expect(AppShapes.radiusCard, 22);
    expect(AppShapes.touchTarget, 44);
  });

  group('buildAppTheme', () {
    test('maps the color scheme to the design tokens', () {
      final scheme = buildAppTheme(textTheme: base).colorScheme;

      expect(scheme.primary, AppColors.orange);
      expect(scheme.onPrimary, AppColors.ink);
      expect(scheme.secondary, AppColors.peach);
      expect(scheme.onSecondary, AppColors.ink);
      expect(scheme.surface, AppColors.cream);
      expect(scheme.onSurface, AppColors.ink);
      expect(scheme.error, AppColors.coral);
    });

    test('uses the given textTheme as is, without GoogleFonts', () {
      final theme = buildAppTheme(textTheme: base);

      expect(theme.textTheme.bodyMedium?.fontFamily, 'TestFont');
    });
  });

  group('default text theme', () {
    setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

    test('titleMedium is Nunito 17/800 from the 800 file', () {
      final style = buildAppTheme().textTheme.titleMedium;

      expect(style?.fontSize, 17);
      expect(style?.fontWeight, FontWeight.w800);
      expect(style?.fontFamily, 'Nunito_800');
    });

    test('bodyMedium is Nunito 14/600 from the 600 file', () {
      final style = buildAppTheme().textTheme.bodyMedium;

      expect(style?.fontSize, 14);
      expect(style?.fontWeight, FontWeight.w600);
      expect(style?.fontFamily, 'Nunito_600');
    });

    test('labelLarge is Nunito 15/800 from the 800 file', () {
      final style = buildAppTheme().textTheme.labelLarge;

      expect(style?.fontSize, 15);
      expect(style?.fontWeight, FontWeight.w800);
      expect(style?.fontFamily, 'Nunito_800');
    });

    test('the other roles keep the Nunito text theme', () {
      expect(buildAppTheme().textTheme.bodyLarge?.fontFamily, 'Nunito_regular');
    });
  });
}
