// lib/core/design/tokens.dart
//
// Design tokens - the ONLY place colours, type scale, spacing, radii and
// elevation are defined. No widget may hardcode any of these values.
//
// Brand: original deep-teal / green "status" identity (docs/UI_UX_SPEC.md).
// Not derived from any third-party logo or official asset.

import 'package:flutter/material.dart';

import 'waz_theme.dart';

// ---------------------------------------------------------------------------
// Colour palette
// ---------------------------------------------------------------------------

// Palette from the WazApp design reference: deep forest green, brand green, bright accent green,
// white and a teal highlight.
const kBrandDeepTeal = Color(0xFF0B4D2C); // deep forest green (splash, hero backgrounds)
const kBrandGreen = Color(0xFF0E8540); // primary brand green (buttons, selected states)
const kBrandAccent = Color(0xFF25D366); // bright accent (rings, checks, highlights)
const kBrandMint = Color(0xFF12A884); // teal highlight
const kBrandGreenLight = Color(0xFF22B455); // light end of the primary gradient

/// Premium (gold) accent used only by the Premium surfaces.
const kPremiumGold = Color(0xFFF2A900);
const kPremiumSurface = Color(0xFFFFF4D6);
const kPremiumOnSurface = Color(0xFF5A3D00);

const _kSurfaceLight = Color(0xFFF3F7F4);
const _kSurfaceDark = Color(0xFF0C1410);
const _kCardLight = Color(0xFFFFFFFF);
const _kCardDark = Color(0xFF16211B);

/// Semantic colours - same in both themes.
const kColorSuccess = Color(0xFF1E8A4C);
const kColorWarning = Color(0xFFB45309);
const kColorDestructive = Color(0xFFDC2626);
const kColorDestructiveSurface = Color(0xFFFEF2F2);

class AppColors {
  const AppColors._();

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: kBrandGreen,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD7F5E2),
    onPrimaryContainer: Color(0xFF00210E),
    secondary: kBrandMint,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD3F3EA),
    onSecondaryContainer: Color(0xFF00201A),
    tertiary: Color(0xFF0B7A4B),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFC4F5DA),
    onTertiaryContainer: Color(0xFF002111),
    error: kColorDestructive,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: _kSurfaceLight,
    onSurface: Color(0xFF14201A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFEDF3EF),
    surfaceContainerHigh: Color(0xFFE6EEE9),
    surfaceContainerHighest: Color(0xFFDFE8E2),
    onSurfaceVariant: Color(0xFF55635B),
    outline: Color(0xFF6F7D75),
    outlineVariant: Color(0xFFD3DDD7),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2C3532),
    onInverseSurface: Color(0xFFEDF3F0),
    inversePrimary: Color(0xFF5BD98A),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF5BD98A),
    onPrimary: Color(0xFF00391A),
    primaryContainer: Color(0xFF0E5A30),
    onPrimaryContainer: Color(0xFFC2F5D4),
    secondary: Color(0xFF6FDCC0),
    onSecondary: Color(0xFF00382C),
    secondaryContainer: Color(0xFF0B4F40),
    onSecondaryContainer: Color(0xFFD3F3EA),
    tertiary: kBrandAccent,
    onTertiary: Color(0xFF00391A),
    tertiaryContainer: Color(0xFF00522B),
    onTertiaryContainer: Color(0xFFC4F5DA),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: _kSurfaceDark,
    onSurface: Color(0xFFDCE6E0),
    surfaceContainerLowest: Color(0xFF08100C),
    surfaceContainerLow: Color(0xFF16211B),
    surfaceContainer: Color(0xFF1B2721),
    surfaceContainerHigh: Color(0xFF223029),
    surfaceContainerHighest: Color(0xFF2E3D35),
    onSurfaceVariant: Color(0xFFBAC8C0),
    outline: Color(0xFF85948B),
    outlineVariant: Color(0xFF34423A),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFDCE6E0),
    onInverseSurface: Color(0xFF26312B),
    inversePrimary: kBrandGreen,
  );

  /// Card surface colour - use instead of colorScheme.surface for cards.
  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? _kCardLight : _kCardDark;
}

// ---------------------------------------------------------------------------
// Type scale — Material 3 compliant, no arbitrary sizes
// ---------------------------------------------------------------------------

/// Display face for headlines, titles and big numbers. Devanagari falls back to Hind.
const kDisplayFont = 'Sora';
const kBodyFont = 'PlusJakartaSans';
const kFontFallback = ['Hind'];

class AppTextStyles {
  AppTextStyles._();

  // Display
  static const displayLarge = TextStyle(fontSize: 57, height: 1.12, letterSpacing: -0.25, fontWeight: FontWeight.w400);
  static const displayMedium = TextStyle(fontSize: 45, height: 1.16, fontWeight: FontWeight.w400);
  static const displaySmall = TextStyle(fontSize: 36, height: 1.22, fontWeight: FontWeight.w400);

  // Headline
  static const headlineLarge = TextStyle(
    fontFamily: kDisplayFont,
    fontSize: 32,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );
  static const headlineMedium = TextStyle(
    fontFamily: kDisplayFont,
    fontSize: 28,
    height: 1.29,
    fontWeight: FontWeight.w600,
  );
  static const headlineSmall = TextStyle(
    fontFamily: kDisplayFont,
    fontSize: 24,
    height: 1.33,
    fontWeight: FontWeight.w600,
  );

  // Title
  static const titleLarge = TextStyle(
    fontFamily: kDisplayFont,
    fontSize: 22,
    height: 1.27,
    fontWeight: FontWeight.w600,
  );
  static const titleMedium = TextStyle(
    fontFamily: kDisplayFont,
    fontSize: 16,
    height: 1.50,
    letterSpacing: 0.15,
    fontWeight: FontWeight.w600,
  );
  static const titleSmall = TextStyle(fontSize: 14, height: 1.43, letterSpacing: 0.1, fontWeight: FontWeight.w600);

  // Body
  static const bodyLarge = TextStyle(fontSize: 16, height: 1.50, letterSpacing: 0.15, fontWeight: FontWeight.w400);
  static const bodyMedium = TextStyle(fontSize: 14, height: 1.43, letterSpacing: 0.25, fontWeight: FontWeight.w400);
  static const bodySmall = TextStyle(fontSize: 12, height: 1.33, letterSpacing: 0.4, fontWeight: FontWeight.w400);

  // Label
  static const labelLarge = TextStyle(fontSize: 14, height: 1.43, letterSpacing: 0.1, fontWeight: FontWeight.w600);
  static const labelMedium = TextStyle(fontSize: 12, height: 1.33, letterSpacing: 0.5, fontWeight: FontWeight.w600);
  static const labelSmall = TextStyle(fontSize: 11, height: 1.45, letterSpacing: 0.5, fontWeight: FontWeight.w600);

  static TextTheme get textTheme => const TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}

// ---------------------------------------------------------------------------
// Spacing scale (8-pt grid)
// ---------------------------------------------------------------------------

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;

  /// Standard page horizontal padding.
  static const double pagePadding = md;

  /// Standard card inner padding.
  static const double cardPadding = md;

  /// Vertical gap between sections.
  static const double sectionGap = lg;
}

// ---------------------------------------------------------------------------
// Radius scale
// ---------------------------------------------------------------------------

class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999; // pill / fully-rounded

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(full));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius bottomSheetRadius = BorderRadius.vertical(top: Radius.circular(xl));
}

// ---------------------------------------------------------------------------
// Elevation scale
// ---------------------------------------------------------------------------

class AppElevation {
  AppElevation._();

  static const double none = 0;
  static const double low = 1;
  static const double card = 2;
  static const double modal = 6;
  static const double dialog = 12;
}

// ---------------------------------------------------------------------------
// AppTheme — assembles tokens into ThemeData
// ---------------------------------------------------------------------------

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(AppColors.light);
  static ThemeData dark() => _build(AppColors.dark);

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: kBodyFont,
      fontFamilyFallback: kFontFallback,
      colorScheme: scheme,
      extensions: [scheme.brightness == Brightness.light ? WazTheme.light() : WazTheme.dark()],
      textTheme: AppTextStyles.textTheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: AppElevation.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl - 2),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
        ),
        color: scheme.brightness == Brightness.light ? _kCardLight : _kCardDark,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg - 4, vertical: AppSpacing.sm + 4),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: AppTextStyles.labelLarge),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.brightness == Brightness.light ? _kCardLight : _kCardDark,
          textStyle: AppTextStyles.labelMedium,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? scheme.onPrimary : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? scheme.primary : null),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
        inactiveTrackColor: scheme.primary.withValues(alpha: 0.18),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: const CircleBorder(),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.md))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.bottomSheetRadius),
        showDragHandle: true,
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.xl))),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52), // ≥ 48dp tap target (REQ-SET-03)
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: AppTextStyles.labelLarge,
          elevation: AppElevation.none,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chipRadius),
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        // Explicit colour: a colour-less themed labelStyle replaces the chip's own and leaves the label unpainted-white.
        // A state colour (resolved by the chip) so the selected label is readable on the green fill.
        labelStyle: AppTextStyles.labelMedium.copyWith(
          color: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(type: BottomNavigationBarType.fixed),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.brightness == Brightness.light ? _kCardLight : _kCardDark,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => AppTextStyles.labelSmall.copyWith(
            color: s.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        indicatorShape: const StadiumBorder(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.xs,
        // No titleTextStyle here: a themed style with a colour would override the white titles of the
        // dark viewer bars (their foregroundColor). The default (textTheme.titleLarge) takes foregroundColor.
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + AppSpacing.xs),
      ),
    );
  }
}
