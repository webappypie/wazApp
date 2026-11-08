// ignore_for_file: prefer_initializing_formals
// lib/integrations/wapcentral/ads/full_screen_ads.dart
//
// When full-screen ads may appear in WazApp. WAPCentral still decides whether a format is on and which AdMob
// units are used (wap_ads_sdk also applies its own server-side caps); daily limits, cooldown and the
// startup/after-setup grace come from the central AdFrequencyManager (lib/features/ads). This file only picks
// the moments, and is deliberately conservative:
//
//   interstitial  after every 3rd successful status-save batch started from a status LIST (never from the
//                 status preview, where a video may be playing), after the result is shown.
//                 Never on failure/cancel, never while editing, never in the Private Folder.
//   app open      when the app returns after >= 10 minutes in the background, at most once per 4 hours, only on
//                 the main tabs (not Private, editors, viewer, setup). Shares the full-screen daily budget.
//   rewarded      see lib/features/ads/application/rewarded_ad_manager.dart (user tap only).
//
// Nothing is shown for Premium users, during a rewarded ad-free window, without the platform key, when
// WAPCentral disables ads, offline, or on no-fill. A failed or unfilled request is never counted.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wap_ads_sdk/wap_ads.dart';

import '../../../features/ads/application/ad_frequency_manager.dart';
import '../../../features/ads/application/ad_placement_manager.dart';

abstract final class FullScreenPlacements {
  // Same keys as WazAdPlacements (checked by test/features/ads/ad_policy_test.dart).
  static const interstitialAfterSave = 'interstitial_after_save';
  static const appOpenReturn = 'app_open_return';
  static const rewardedAdFree = 'rewarded_ad_free';
}

/// What the ad layer can do; the default talks to wap_ads_sdk, tests substitute a fake.
class FullScreenDriver {
  const FullScreenDriver();

  bool formatOn(AdFormat f) => WapAds.currentConfig?.isFormatEnabled(f) ?? false;

  Future<bool> interstitial(BuildContext c, String placement) => WapAds.showInterstitial(c, placementKey: placement);

  Future<bool> appOpen(BuildContext c, String placement) => WapAds.showAppOpen(c, placementKey: placement);

  Future<RewardedAdResult> rewarded(BuildContext c, String placement) =>
      WapAds.showRewarded(c, placementKey: placement);
}

final fullScreenDriverProvider = Provider<FullScreenDriver>((ref) => const FullScreenDriver());

class FullScreenAds {
  FullScreenAds(
    this._eligible, {
    required AdFrequencyManager frequency,
    DateTime Function()? clock,
    FullScreenDriver driver = const FullScreenDriver(),
  }) : _frequency = frequency,
       _now = clock ?? DateTime.now,
       _driver = driver;

  /// Base eligibility (ads on, entitlement verified and not Premium, no ad-free window).
  final bool Function() _eligible;
  final AdFrequencyManager _frequency;
  final DateTime Function() _now;
  final FullScreenDriver _driver;

  static const minBackground = Duration(minutes: 10);
  static const appOpenEvery = Duration(hours: 4);

  /// Routes where an app-open ad may cover the screen.
  static const appOpenRoutes = {'/', '/statuses', '/saved', '/tools'};

  int _saveBatches = 0;
  int _seq = 0;
  DateTime? _lastAppOpen;
  DateTime? _backgroundedAt;
  bool _showing = false;

  /// Why the last full-screen check said no (diagnostics/tests).
  FullScreenDecision? lastDecision;

  bool _base(AdFormat f) => !_showing && _eligible() && _driver.formatOn(f);

  /// Call after a status-save batch finished. [saved] is the number of items really saved.
  Future<bool> afterStatusSave(BuildContext context, int saved) async {
    if (saved <= 0 || !_base(AdFormat.interstitial)) return false;
    _saveBatches++;
    if (_saveBatches % _frequency.policy.saveBatchesPerInterstitial != 0) return false;
    if (!_allowedNow()) return false;
    return _show(() => _driver.interstitial(context, FullScreenPlacements.interstitialAfterSave));
  }

  void onBackgrounded() => _backgroundedAt = _now();

  /// Call when the app returns to the foreground. [route] is the current location, [context] a mounted context.
  Future<bool> onResumed(BuildContext context, {required String route, bool blocked = false}) async {
    final away = _backgroundedAt == null ? Duration.zero : _now().difference(_backgroundedAt!);
    _backgroundedAt = null;
    if (blocked || !_base(AdFormat.appOpen)) return false;
    if (away < minBackground || !appOpenRoutes.contains(route)) return false;
    if (_lastAppOpen != null && _now().difference(_lastAppOpen!) < appOpenEvery) return false;
    if (!_allowedNow()) return false;
    final shown = await _show(() => _driver.appOpen(context, FullScreenPlacements.appOpenReturn));
    if (shown) _lastAppOpen = _now();
    return shown;
  }

  bool _allowedNow() {
    lastDecision = _frequency.checkFullScreen();
    return lastDecision == FullScreenDecision.allowed;
  }

  Future<bool> _show(Future<bool> Function() show) async {
    _showing = true;
    try {
      final shown = await show();
      // Counted once, only when an ad was really displayed (a no-fill or failed show is never counted).
      if (shown) await _frequency.recordFullScreen('fs-${_now().microsecondsSinceEpoch}-${_seq++}');
      return shown;
    } catch (_) {
      return false;
    } finally {
      _showing = false;
    }
  }
}

final fullScreenAdsProvider = Provider<FullScreenAds>(
  (ref) => FullScreenAds(
    () => ref.read(adEligibilityProvider) == AdEligibility.allowed,
    frequency: ref.watch(adFrequencyManagerProvider),
    driver: ref.watch(fullScreenDriverProvider),
  ),
);
