// lib/core/design/waz_theme.dart
//
// Semantic design tokens that do not fit Material's ColorScheme: the hero gradient, card shadow,
// the one bright "signature" green, on-photo scrims and the motion scale. Pattern adapted from the
// Clenzy reference project (ThemeExtension + AppMotion); colours are WazApp's own teal/green identity.

import 'package:flutter/material.dart';

@immutable
class WazTheme extends ThemeExtension<WazTheme> {
  const WazTheme({
    required this.heroGradient,
    required this.heroGradientAlt,
    required this.cardShadow,
    required this.onHero,
    required this.onHeroMuted,
    required this.signature,
    required this.onSignature,
    required this.imageScrim,
    required this.warning,
    required this.success,
    required this.brandGradient,
    required this.splashGradient,
    required this.premiumGradient,
    required this.premiumOn,
    required this.tileBackground,
    required this.softShadow,
  });

  /// Primary call-to-action fill (light green to brand green), as in the design reference.
  final Gradient brandGradient;

  /// Full-screen brand background (splash).
  final Gradient splashGradient;

  /// Premium banner fill (warm gold).
  final Gradient premiumGradient;
  final Color premiumOn;

  /// Tint behind tool icons and list-row icons.
  final Color tileBackground;

  /// Subtle shadow for white cards on the tinted page background.
  final List<BoxShadow> softShadow;

  /// Brand surface: source cards, hero areas.
  final Gradient heroGradient;

  /// Second brand gradient (WhatsApp Business card) so the two sources are told apart at a glance.
  final Gradient heroGradientAlt;
  final List<BoxShadow> cardShadow;
  final Color onHero;
  final Color onHeroMuted;

  /// The single bright brand green: rings, primary calls to action on dark surfaces.
  final Color signature;
  final Color onSignature;

  /// Painted over photos so white labels stay legible.
  final Color imageScrim;
  final Color warning;
  final Color success;

  static WazTheme light() => const WazTheme(
    heroGradient: LinearGradient(
      colors: [Color(0xFF22B455), Color(0xFF0E8540)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroGradientAlt: LinearGradient(
      colors: [Color(0xFF14A37A), Color(0xFF0B6E52)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardShadow: [BoxShadow(color: Color(0x1A0F8A43), blurRadius: 24, offset: Offset(0, 10))],
    onHero: Color(0xFFF2FFF8),
    onHeroMuted: Color(0xC0F2FFF8),
    signature: Color(0xFF25D366),
    onSignature: Color(0xFF06241A),
    imageScrim: Color(0xB3000000),
    warning: Color(0xFFB45309),
    success: Color(0xFF1E8A4C),
    brandGradient: LinearGradient(
      colors: [Color(0xFF22B455), Color(0xFF0E8540)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    splashGradient: LinearGradient(
      colors: [Color(0xFF1A9A4B), Color(0xFF0B4D2C)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    premiumGradient: LinearGradient(colors: [Color(0xFFFFF1C9), Color(0xFFFFE08A)]),
    premiumOn: Color(0xFF4A3300),
    tileBackground: Color(0xFFE5F6EB),
    softShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4))],
  );

  static WazTheme dark() => const WazTheme(
    heroGradient: LinearGradient(
      colors: [Color(0xFF0E5A30), Color(0xFF0A3F22)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroGradientAlt: LinearGradient(
      colors: [Color(0xFF0B4F40), Color(0xFF073A2E)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardShadow: [],
    onHero: Color(0xFFEFFBF4),
    onHeroMuted: Color(0xB8EFFBF4),
    signature: Color(0xFF3DDC84),
    onSignature: Color(0xFF04210F),
    imageScrim: Color(0xCC000000),
    warning: Color(0xFFF2B04E),
    success: Color(0xFF6FDCA5),
    brandGradient: LinearGradient(
      colors: [Color(0xFF1E9E4C), Color(0xFF0D7238)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    splashGradient: LinearGradient(
      colors: [Color(0xFF14743A), Color(0xFF062C19)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    premiumGradient: LinearGradient(colors: [Color(0xFF3A2E10), Color(0xFF4F3B0C)]),
    premiumOn: Color(0xFFFFE3A3),
    tileBackground: Color(0xFF173A26),
    softShadow: [],
  );

  @override
  WazTheme copyWith() => this;

  @override
  WazTheme lerp(ThemeExtension<WazTheme>? other, double t) => t < 0.5 ? this : (other as WazTheme? ?? this);
}

extension WazThemeContext on BuildContext {
  WazTheme get waz => Theme.of(this).extension<WazTheme>() ?? WazTheme.light();
}

/// Motion scale. Animations are short and purposeful; the OS "remove animations" setting is honoured.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 380);
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}
