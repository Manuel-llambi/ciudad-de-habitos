import 'package:ciudad_de_habitos/ui/app_colors.dart';
import 'package:ciudad_de_habitos/ui/app_text_styles.dart';
import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ds_tokens/ds_tokens.dart';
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
  });

  // The DS roles the app once copied by hand, with the values it copied.
  group('DsColors.light', () {
    test(
      'bgBackdrop',
      () => expect(DsColors.light.bgBackdrop, const Color(0x80181A1C)),
    );
    test(
      'surfaceOverlay',
      () => expect(DsColors.light.surfaceOverlay, const Color(0xFFFFF8EE)),
    );
    test(
      'borderSubtle',
      () => expect(DsColors.light.borderSubtle, const Color(0xFFFFF1DD)),
    );
    test(
      'borderStrong',
      () => expect(DsColors.light.borderStrong, const Color(0xFFB5AA9C)),
    );
    test(
      'textDefault',
      () => expect(DsColors.light.textDefault, const Color(0xFF1A1511)),
    );
    test(
      'dangerText',
      () => expect(DsColors.light.dangerText, const Color(0xFFA42E1C)),
    );
    test(
      'brandSubtle',
      () => expect(DsColors.light.brandSubtle, const Color(0xFFFFE8DA)),
    );
    test(
      'brandDefault',
      () => expect(DsColors.light.brandDefault, const Color(0xFFFF8A2B)),
    );
    test(
      'bgDefault',
      () => expect(DsColors.light.bgDefault, const Color(0xFFFFFFFF)),
    );
    test(
      'borderDefault',
      () => expect(DsColors.light.borderDefault, const Color(0xFFEADFCB)),
    );
    test(
      'borderFocus',
      () => expect(DsColors.light.borderFocus, const Color(0xFFD67016)),
    );
    test(
      'textSubtle',
      () => expect(DsColors.light.textSubtle, const Color(0xFF7A6F63)),
    );
    test(
      'brandOn',
      () => expect(DsColors.light.brandOn, const Color(0xFF2B2520)),
    );
  });

  test('AppShapes has the button and card radii and the touch target', () {
    expect(AppShapes.radiusButton, 14);
    expect(AppShapes.radiusCard, 22);
    expect(AppShapes.touchTarget, 44);
  });

  test('ds_tokens has the DS tokens of the form buttons', () {
    expect(DsSpacing.s20, 20);
    expect(DsOpacity.o40, 0.4);
  });

  test('ds_tokens has the DS tokens of the duration strip', () {
    expect(DsRadius.r8, 8);
    expect(DsSize.s20, 20);
  });

  test('ds_tokens has the DS tokens of the form fields', () {
    expect(DsRadius.r12, 12);
    expect(DsBorderWidth.b2, 2);
    expect(DsSpacing.s6, 6);
    expect(DsSpacing.s8, 8);
    expect(DsSize.s16, 16);
    expect(DsSize.s44, 44);
    expect(DsSize.s80, 80);
  });

  test('ds_tokens has the DS tokens of the form drawer', () {
    expect(DsRadius.r24, 24);
    expect(DsRadius.full, 9999);
    expect(DsBorderWidth.b1, 1);
    expect(DsSpacing.s12, 12);
    expect(DsSpacing.s16, 16);
    expect(DsSpacing.s24, 24);
    expect(DsSize.s4, 4);
    expect(DsSize.s40, 40);
    expect(DsShadow.xl, const [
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
    ]);
  });

  test('ds_tokens has the DS tokens of the building badge', () {
    expect(DsSize.s32, 32);
    expect(DsShadow.md, const [
      BoxShadow(
        color: Color(0x1A181A1C),
        offset: Offset(0, 4),
        blurRadius: 8,
        spreadRadius: -2,
      ),
      BoxShadow(
        color: Color(0x0F181A1C),
        offset: Offset(0, 2),
        blurRadius: 4,
        spreadRadius: -2,
      ),
    ]);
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

    test('registers the DS colour roles as DsColors.light', () {
      final theme = buildAppTheme(textTheme: base);

      expect(theme.extension<DsColors>(), DsColors.light);
    });

    test('form text styles take the given textTheme font family', () {
      final styles = buildAppTheme(textTheme: base).extension<AppTextStyles>()!;

      for (final style in styles.all) {
        expect(style.fontFamily, 'TestFont');
      }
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

    test('form text styles have the DS sizes, line heights and weights', () {
      final styles = buildAppTheme().extension<AppTextStyles>()!;

      void expectStyle(
        TextStyle style,
        double size,
        double lineHeight,
        FontWeight weight,
        String family,
      ) {
        expect(style.fontSize, size);
        expect(style.height, lineHeight / size);
        expect(style.fontWeight, weight);
        expect(style.fontFamily, family);
      }

      expectStyle(styles.drawerTitle, 20, 28, FontWeight.w700, 'Nunito_700');
      expectStyle(styles.fieldLabel, 14, 20, FontWeight.w700, 'Nunito_700');
      expectStyle(styles.body, 14, 20, FontWeight.w400, 'Nunito_regular');
      expectStyle(styles.bodyStrong, 14, 20, FontWeight.w700, 'Nunito_700');
      expectStyle(styles.button, 16, 24, FontWeight.w700, 'Nunito_700');
      expectStyle(styles.error, 12, 16, FontWeight.w400, 'Nunito_regular');
    });

    test('the other roles keep the Nunito text theme', () {
      expect(buildAppTheme().textTheme.bodyLarge?.fontFamily, 'Nunito_regular');
    });
  });
}
