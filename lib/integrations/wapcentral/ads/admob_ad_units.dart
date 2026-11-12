// lib/integrations/wapcentral/ads/admob_ad_units.dart
//
// Local AdMob ad unit IDs. WAPCentral (`GET /api/platform/v1/ads/config`) is the primary source of every unit;
// these are used only when WAPCentral cannot supply a usable unit for a format (unreachable, timeout, HTTP error,
// invalid or incomplete config, and no valid cached WAPCentral config). See ads_config_service.dart.
//
// These are ad UNIT IDs (`ca-app-pub-<publisher>/<unit>`), never the AdMob APP ID (`ca-app-pub-<publisher>~<app>`).
// The App ID is a build setting: `manifestPlaceholders["admobAppId"]` in android/app/build.gradle.kts.
//
// Android only.

import 'package:wap_ads_sdk/wap_ads.dart';

abstract final class AdMobAdUnits {
  /// WazApp's AdMob publisher. Every production unit and the App ID must belong to it.
  static const publisherId = 'ca-app-pub-4918750794442822';

  /// WazApp's AdMob App ID (also in android/app/build.gradle.kts; kept here for tests and diagnostics).
  static const appId = '$publisherId~8675091503';

  /// WazApp's production units. Source: WAPCentral_WazApp_Integration_Guide.md section 8 "App-Specific Production
  /// Identifiers", identical to the live WAPCentral `/ads/config` (version ce980066e31c7149, read 2026-11-12).
  /// Used only by release builds, and only when WAPCentral is not in testing mode. Keep in sync with the dashboard.
  ///
  /// An empty string means "no local fallback for this format": it then serves only when WAPCentral supplies a unit.
  static const Map<AdFormat, String> production = {
    AdFormat.banner: '$publisherId/5243027238',
    AdFormat.native: '$publisherId/7299052775',
    AdFormat.interstitial: '$publisherId/8480272506',
    AdFormat.rewarded: '$publisherId/7167190836',
    AdFormat.appOpen: '$publisherId/1367447120',
    // Disabled in WAPCentral and "Not configured" in the guide.
    AdFormat.rewardedInterstitial: '',
  };

  /// Google's published Android sample units (developers.google.com/admob/android/test-ads#sample_ad_units).
  /// Always used by debug and profile builds, and by release builds while WAPCentral reports testing mode.
  static const Map<AdFormat, String> test = {
    AdFormat.banner: 'ca-app-pub-3940256099942544/9214589741',
    AdFormat.native: 'ca-app-pub-3940256099942544/2247696110',
    AdFormat.interstitial: 'ca-app-pub-3940256099942544/1033173712',
    AdFormat.rewarded: 'ca-app-pub-3940256099942544/5224354917',
    AdFormat.appOpen: 'ca-app-pub-3940256099942544/9257395921',
    AdFormat.rewardedInterstitial: 'ca-app-pub-3940256099942544/5354046379',
  };

  /// Formats WazApp may fall back to locally (rewarded interstitial is off in WAPCentral and unused by WazApp).
  static const List<AdFormat> fallbackFormats = [
    AdFormat.banner,
    AdFormat.native,
    AdFormat.interstitial,
    AdFormat.rewarded,
    AdFormat.appOpen,
  ];

  /// Pacing used for a format only when neither WAPCentral nor a cached WAPCentral config describes it. Mirrors
  /// what WAPCentral served on 2026-11-12, so a local fallback is never more aggressive than the dashboard.
  /// WazApp's own AdFrequencyManager rules apply on top in every case.
  static const Map<AdFormat, FormatFrequency> fallbackFrequency = {
    AdFormat.banner: FormatFrequency(minIntervalSeconds: 30, sessionCap: 100, dailyCap: 500),
    AdFormat.native: FormatFrequency(minIntervalSeconds: 15, sessionCap: 50, dailyCap: 200),
    AdFormat.interstitial: FormatFrequency(minIntervalSeconds: 45, cooldownSeconds: 45, sessionCap: 4, dailyCap: 12),
    AdFormat.rewarded: FormatFrequency(minIntervalSeconds: 10, cooldownSeconds: 10, sessionCap: 10, dailyCap: 25),
    AdFormat.appOpen: FormatFrequency(minIntervalSeconds: 60, cooldownSeconds: 60, sessionCap: 3, dailyCap: 8),
  };

  /// Banner refresh used with [fallbackFrequency] (WAPCentral: 60 s).
  static const int fallbackBannerRefreshSeconds = 60;

  /// The local unit for [format], or null when none is set.
  static String? unitFor(AdFormat format, {required bool production}) {
    final id = (production ? AdMobAdUnits.production : test)[format];
    return id == null || id.isEmpty ? null : id;
  }

  /// Whether [id] is a well-formed AdMob ad unit ID (not an App ID, no whitespace, numeric parts).
  static bool isAdUnitId(String id) => _unitPattern.hasMatch(id);

  static final _unitPattern = RegExp(r'^ca-app-pub-\d{16}/\d{10}$');
}
