// lib/features/ads/presentation/ad_placements.dart
//
// Presentation wrappers for inline ads. No ad-network SDK calls here: they render AdSlot, which is the only
// widget that talks to wap_ads_sdk. Both collapse to zero size when ads are not allowed or nothing loaded.
//
//   BannerAdPlacement  adaptive banner (AdMob inline adaptive size), slim and full width of its slot.
//   NativeAdPlacement  a native ad inside a clearly separated, labelled "Sponsored" frame, so it can never be
//                      mistaken for a festival template, an event or the user's media.

import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../integrations/wapcentral/ads/ad_slot.dart';
import '../application/ad_placement_manager.dart';

class BannerAdPlacement extends StatelessWidget {
  const BannerAdPlacement({super.key, required this.placement, this.padding = EdgeInsets.zero});

  final AdPlacementSpec placement;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    assert(placement.kind == AdKind.banner, '${placement.key} is not a banner placement');
    return AdSlot(placementKey: placement.key, format: AdSlotFormat.banner, padding: padding);
  }
}

class NativeAdPlacement extends StatelessWidget {
  const NativeAdPlacement({super.key, required this.placement, this.padding = EdgeInsets.zero});

  final AdPlacementSpec placement;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    assert(placement.kind == AdKind.native, '${placement.key} is not a native placement');
    final scheme = Theme.of(context).colorScheme;
    return AdSlot(
      placementKey: placement.key,
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      label: const SponsoredLabel(),
    );
  }
}

/// The caption on every native ad.
class SponsoredLabel extends StatelessWidget {
  const SponsoredLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Advertisement',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm + 4, AppSpacing.sm, AppSpacing.sm + 4, AppSpacing.xs),
        child: Row(
          children: [
            Icon(Icons.campaign_outlined, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              'Sponsored · Advertisement',
              style: AppTextStyles.labelSmall.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}
