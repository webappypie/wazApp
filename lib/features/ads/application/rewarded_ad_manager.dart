// ignore_for_file: prefer_initializing_formals
// lib/features/ads/application/rewarded_ad_manager.dart
//
// The one optional rewarded ad in WazApp: "Take an ad-free hour". Nothing in WazApp is locked behind an ad, so
// the only fitting reward is less advertising: one COMPLETED rewarded ad pauses banner, native and full-screen
// ads for AdPolicy.adFreeReward (60 minutes). It is never shown automatically, never offered to Premium users,
// and limited to AdPolicy.rewardedPerDay (2) completed ads per local day.
//
// The reward is granted only when the ad network reports the reward as earned. A failed load, a skip or an early
// close grants and counts nothing. A repeated callback for the same request id is ignored.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wap_ads_sdk/wap_ads.dart';

import '../../../integrations/wapcentral/ads/ads_controller.dart';
import '../../../integrations/wapcentral/ads/full_screen_ads.dart';
import '../../premium/domain/premium_entitlement.dart';
import 'ad_frequency_manager.dart';

/// Whether the ad-free offer can be shown, and if not, why.
enum RewardedAvailability {
  available,

  /// Premium users never need it; the offer is hidden.
  premium,

  /// Ads are off/unconfigured, the rewarded format is disabled, or the entitlement is still verifying.
  unavailable,

  /// Today's allowance is used up.
  dailyLimit,
}

enum RewardedOutcome {
  /// The network confirmed completion; ad-free time was added.
  granted,

  /// The ad was closed before the reward was earned. Nothing granted or counted.
  notCompleted,

  /// No ad could be loaded or shown. Nothing granted or counted.
  noFill,

  /// Already at today's limit; no ad was requested.
  dailyLimit,

  /// The same reward was already honoured (duplicate callback).
  duplicate,

  /// Another full-screen ad is in progress, or the offer is not available.
  unavailable,
}

class RewardedAdManager {
  RewardedAdManager({
    required AdFrequencyManager frequency,
    required bool Function() adsOn,
    required bool? Function() premium,
    FullScreenDriver driver = const FullScreenDriver(),
  }) : _frequency = frequency,
       _adsOn = adsOn,
       _premium = premium,
       _driver = driver;

  final AdFrequencyManager _frequency;
  final bool Function() _adsOn;

  /// null while the entitlement is being verified.
  final bool? Function() _premium;
  final FullScreenDriver _driver;
  bool _busy = false;

  int get remainingToday => _frequency.rewardedRemaining;

  RewardedAvailability get availability {
    final premium = _premium();
    if (premium == true) return RewardedAvailability.premium;
    if (premium == null || !_adsOn() || !_driver.formatOn(AdFormat.rewarded)) return RewardedAvailability.unavailable;
    if (_frequency.checkRewarded() != RewardedDecision.allowed) {
      return _frequency.loaded ? RewardedAvailability.dailyLimit : RewardedAvailability.unavailable;
    }
    return RewardedAvailability.available;
  }

  /// Shows one rewarded ad. Call only from an explicit user tap after the reward has been explained.
  Future<RewardedOutcome> watchForAdFreeTime(BuildContext context) async {
    switch (availability) {
      case RewardedAvailability.dailyLimit:
        return RewardedOutcome.dailyLimit;
      case RewardedAvailability.premium || RewardedAvailability.unavailable:
        return RewardedOutcome.unavailable;
      case RewardedAvailability.available:
        break;
    }
    if (_busy) return RewardedOutcome.unavailable;
    _busy = true;
    try {
      final RewardedAdResult r;
      try {
        r = await _driver.rewarded(context, FullScreenPlacements.rewardedAdFree);
      } catch (_) {
        return RewardedOutcome.noFill;
      }
      // A failed load/show (success false) never grants or counts, whatever else the result says.
      if (!r.success) return RewardedOutcome.noFill;
      if (!r.rewardGranted) {
        // Shown but closed early: nothing granted or counted; only the interstitial cooldown restarts.
        await _frequency.noteUserInitiatedFullScreen();
        return RewardedOutcome.notCompleted;
      }
      final granted = await _frequency.recordRewardCompleted('rw-${r.provider}-${r.requestId}');
      return granted ? RewardedOutcome.granted : RewardedOutcome.duplicate;
    } finally {
      _busy = false;
    }
  }
}

final rewardedAdManagerProvider = Provider<RewardedAdManager>(
  (ref) => RewardedAdManager(
    frequency: ref.watch(adFrequencyManagerProvider),
    adsOn: () => ref.read(adsControllerProvider),
    premium: () {
      final e = ref.read(premiumEntitlementProvider);
      return e.hasValue ? e.value!.adFree : null;
    },
    driver: ref.watch(fullScreenDriverProvider),
  ),
);
