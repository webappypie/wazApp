// lib/features/daily_discover/daily_discover/discover_ad_slot.dart
//
// Daily Discover ad placements, drawn through the central ad layer (lib/features/ads): eligibility (ads on,
// verified entitlement, no Premium, no rewarded ad-free window) is decided once in AdPlacementManager, and
// every native ad is framed and labelled "Sponsored · Advertisement" (NativeAdPlacement) so it is never
// mistaken for a festival template or an event. Placement map: docs/ads/AD_PLACEMENT_MAP.md.
//
//   home_native              one native card between Daily Discover sections (Nearby Events → Quotes)
//   discover_gallery_native  one native card after the 4th organic template in a gallery, never more than one

import 'package:flutter/material.dart';

import '../../ads/application/ad_placement_manager.dart';
import '../../ads/domain/ad_policy.dart';
import '../../ads/presentation/ad_placements.dart';

abstract final class DiscoverAdPlacements {
  static const homeFeed = 'home_native';
  static const gallery = 'discover_gallery_native';

  /// Organic template cards shown before the single gallery ad.
  static const galleryAfter = AdPolicy.kDefaultNativeMinOrganicBefore;
}

class DiscoverAdSlot extends StatelessWidget {
  const DiscoverAdSlot({super.key, required this.placementKey, this.padding = EdgeInsets.zero});

  final String placementKey;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final spec = placementKey == DiscoverAdPlacements.gallery
        ? WazAdPlacements.discoverGalleryNative
        : WazAdPlacements.discoverFeedNative;
    return NativeAdPlacement(placement: spec, padding: padding);
  }
}
