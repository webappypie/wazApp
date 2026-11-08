// lib/features/ads/domain/ad_policy.dart
//
// The one place WazApp's ad limits live. Every number has a safe local default; a build may tighten (never
// loosen past the hard maximums) with --dart-define, e.g.
//   --dart-define=AD_INTERSTITIAL_PER_DAY=3
//   --dart-define=AD_INTERSTITIAL_COOLDOWN_MIN=6
// WAPCentral may still switch formats/placements off server-side; this policy only ever narrows what it allows.
// Placement map: docs/ads/AD_PLACEMENT_MAP.md.

import 'package:flutter/foundation.dart';

@immutable
class AdPolicy {
  const AdPolicy({
    int interstitialPerDay = kDefaultInterstitialPerDay,
    this.interstitialCooldown = const Duration(minutes: 4),
    this.saveBatchesPerInterstitial = 3,
    this.startupGrace = const Duration(seconds: 90),
    this.afterSetupGrace = const Duration(minutes: 5),
    int rewardedPerDay = kMaxRewardedPerDay,
    this.adFreeReward = const Duration(minutes: 60),
    this.nativeMinOrganicBefore = kDefaultNativeMinOrganicBefore,
  }) : interstitialPerDay = interstitialPerDay < 0
           ? 0
           : (interstitialPerDay > kMaxInterstitialPerDay ? kMaxInterstitialPerDay : interstitialPerDay),
       rewardedPerDay = rewardedPerDay < 0
           ? 0
           : (rewardedPerDay > kMaxRewardedPerDay ? kMaxRewardedPerDay : rewardedPerDay);

  /// Hard ceilings. No configuration can exceed them.
  static const kMaxInterstitialPerDay = 3;
  static const kDefaultInterstitialPerDay = 2;
  static const kMaxRewardedPerDay = 2;
  static const kDefaultNativeMinOrganicBefore = 4;

  /// Full-screen (interstitial and app-open) impressions per local calendar day. Clamped to 0..3.
  final int interstitialPerDay;

  /// Minimum time between two full-screen impressions.
  final Duration interstitialCooldown;

  /// A save-batch interstitial is considered only on every Nth successful batch.
  final int saveBatchesPerInterstitial;

  /// No full-screen ad this soon after the app process started (never on app startup).
  final Duration startupGrace;

  /// No full-screen ad this soon after the user finished permission setup.
  final Duration afterSetupGrace;

  /// Completed rewarded ads per local calendar day. Clamped to 0..2.
  final int rewardedPerDay;

  /// What one completed rewarded ad grants: this long without banner, native or full-screen ads.
  final Duration adFreeReward;

  /// Organic cards that must precede a native ad in a content feed (and at most one native per feed).
  final int nativeMinOrganicBefore;

  /// Defaults, optionally tightened by build-time defines.
  factory AdPolicy.fromEnvironment() {
    const perDay = int.fromEnvironment('AD_INTERSTITIAL_PER_DAY', defaultValue: kDefaultInterstitialPerDay);
    const cooldownMin = int.fromEnvironment('AD_INTERSTITIAL_COOLDOWN_MIN', defaultValue: 4);
    const rewarded = int.fromEnvironment('AD_REWARDED_PER_DAY', defaultValue: kMaxRewardedPerDay);
    return AdPolicy(
      interstitialPerDay: perDay,
      // A cooldown shorter than 2 minutes is never accepted.
      interstitialCooldown: Duration(minutes: cooldownMin < 2 ? 2 : cooldownMin),
      rewardedPerDay: rewarded,
    );
  }
}
