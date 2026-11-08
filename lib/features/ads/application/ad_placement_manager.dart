// lib/features/ads/application/ad_placement_manager.dart
//
// Every ad placement in WazApp and the single eligibility decision for inline (banner/native) ads.
// Keep this list in sync with docs/ads/AD_PLACEMENT_MAP.md. Placement keys are passed to wap_ads_sdk, which
// lets WAPCentral switch any one of them off; an unknown key falls back to its format's settings.
//
// Never place an ad in: the Private Folder, the media viewer/status preview, the photo/video/design editors,
// permission setup, Settings, or next to a destructive action.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../integrations/wapcentral/ads/ads_controller.dart';
import '../../premium/domain/premium_entitlement.dart';
import 'ad_frequency_manager.dart';

enum AdKind { banner, native, interstitial, appOpen, rewarded }

@immutable
class AdPlacementSpec {
  const AdPlacementSpec(this.key, this.kind, this.screen, this.rule);
  final String key;
  final AdKind kind;
  final String screen;
  final String rule;
}

abstract final class WazAdPlacements {
  static const homeBanner = AdPlacementSpec(
    'home_banner',
    AdKind.banner,
    'Home',
    'Adaptive banner at the very end of the Home feed, below all content. Never overlaps the tab bar.',
  );
  static const savedBanner = AdPlacementSpec(
    'saved_banner',
    AdKind.banner,
    'Saved',
    'Adaptive banner under the grid; hidden while selecting items.',
  );
  static const discoverFeedNative = AdPlacementSpec(
    'home_native',
    AdKind.native,
    'Home > Daily Discover',
    'One labelled native card between Daily Discover sections (not inside a section).',
  );
  static const discoverGalleryNative = AdPlacementSpec(
    'discover_gallery_native',
    AdKind.native,
    'Festival Wishes / Quotes gallery',
    'One labelled native card after the first 4 organic templates; never more than one per gallery.',
  );
  static const interstitialAfterSave = AdPlacementSpec(
    'interstitial_after_save',
    AdKind.interstitial,
    'Statuses (multi-save)',
    'After every 3rd successful save batch from a status list, after the result is shown. Daily cap + cooldown.',
  );
  static const appOpenReturn = AdPlacementSpec(
    'app_open_return',
    AdKind.appOpen,
    'Main tabs',
    'On return after 10+ minutes away, at most once per 4 hours; shares the full-screen daily cap.',
  );
  static const rewardedAdFree = AdPlacementSpec(
    'rewarded_ad_free',
    AdKind.rewarded,
    'Settings > Premium',
    'Optional, user-initiated: watch one ad for 60 minutes without ads. Max 2 completed per day.',
  );

  static const all = [
    homeBanner,
    savedBanner,
    discoverFeedNative,
    discoverGalleryNative,
    interstitialAfterSave,
    appOpenReturn,
    rewardedAdFree,
  ];
}

/// Why an inline ad may or may not be requested.
enum AdEligibility {
  allowed,

  /// Ads are off: no platform key, WAPCentral disabled them, not started yet, or offline at start.
  adsOff,

  /// The entitlement is still being verified; nothing is requested until it resolves.
  verifyingEntitlement,

  /// Store-verified Remove Ads entitlement.
  premium,

  /// A rewarded ad-free window is active.
  adFreeWindow,
}

/// Single decision for every banner/native slot (and the base check for full-screen ads).
final adEligibilityProvider = Provider<AdEligibility>((ref) {
  if (!ref.watch(adsControllerProvider)) return AdEligibility.adsOff;
  final entitlement = ref.watch(premiumEntitlementProvider);
  if (!entitlement.hasValue) return AdEligibility.verifyingEntitlement;
  if (entitlement.value!.adFree) return AdEligibility.premium;
  if (ref.watch(adFreeWindowProvider)) return AdEligibility.adFreeWindow;
  return AdEligibility.allowed;
});

/// True when the user must never see ads because of a verified Premium entitlement.
final isPremiumAdFreeProvider = Provider<bool>((ref) => ref.watch(premiumEntitlementProvider).value?.adFree ?? false);
