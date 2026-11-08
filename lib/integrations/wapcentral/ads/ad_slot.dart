// lib/integrations/wapcentral/ads/ad_slot.dart
//
// The only widget that asks wap_ads_sdk for an inline ad. Renders nothing (zero height) unless the central
// eligibility check allows ads (ads on, entitlement verified and not Premium, no ad-free window), and stays
// empty on offline/no-fill, so content never shifts for an empty slot; [label] and [padding] appear only once
// an ad has actually loaded. The ad widget keeps its place in the tree when the label appears, so a loaded ad
// is never reloaded by its own decoration.
//
// Screens use BannerAdPlacement / NativeAdPlacement (lib/features/ads/presentation/ad_placements.dart) instead
// of this class directly. Placement list: lib/features/ads/application/ad_placement_manager.dart.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wap_ads_sdk/wap_ads.dart';

import '../../../features/ads/application/ad_placement_manager.dart';

enum AdSlotFormat { banner, native }

abstract final class AdPlacements {
  // Same keys as WazAdPlacements (checked by test/features/ads/ad_policy_test.dart); const for const widgets.
  static const homeNative = 'home_native';
  static const savedBanner = 'saved_banner';
}

class AdSlot extends ConsumerStatefulWidget {
  const AdSlot({
    super.key,
    required this.placementKey,
    this.format = AdSlotFormat.native,
    this.padding = EdgeInsets.zero,
    this.label,
    this.decoration,
  });

  final String placementKey;
  final AdSlotFormat format;

  /// Applied only after an ad loads.
  final EdgeInsets padding;

  /// Shown above the ad only after it loads (e.g. a "Sponsored" caption).
  final Widget? label;

  /// Frame drawn around the ad only after it loads (visual separation from content).
  final Decoration? decoration;

  @override
  ConsumerState<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends ConsumerState<AdSlot> {
  bool _loaded = false;

  void _onLoaded() {
    if (mounted && !_loaded) setState(() => _loaded = true);
  }

  void _onFailed(String _) {
    if (mounted && _loaded) setState(() => _loaded = false);
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(adEligibilityProvider) != AdEligibility.allowed) return const SizedBox.shrink();
    final ad = widget.format == AdSlotFormat.banner
        ? WapAds.banner(placementKey: widget.placementKey, onLoaded: _onLoaded, onFailed: _onFailed)
        : WapAds.native(placementKey: widget.placementKey, onLoaded: _onLoaded, onFailed: _onFailed);
    final show = _loaded;
    return Padding(
      padding: show ? widget.padding : EdgeInsets.zero,
      child: DecoratedBox(
        decoration: show && widget.decoration != null ? widget.decoration! : const BoxDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Same child count and position for the ad in both states: the ad element is kept, not rebuilt.
            show && widget.label != null ? widget.label! : const SizedBox.shrink(),
            ad,
          ],
        ),
      ),
    );
  }
}
