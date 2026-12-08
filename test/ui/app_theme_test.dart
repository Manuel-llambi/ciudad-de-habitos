import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Every test passes a textTheme: buildAppTheme() without one calls
// GoogleFonts, which starts a network request that fails under flutter test.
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
}
