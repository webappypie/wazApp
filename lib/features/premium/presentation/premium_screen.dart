// lib/features/premium/presentation/premium_screen.dart
//
// Premium / Remove Ads (design reference: "Premium / Upgrade"). Lists what Premium really does (it only
// removes ads; every tool is already free) and the real purchase state. This build has no store product
// configured (premium_offer.dart), so no price is shown and the purchase and restore buttons are
// disabled with an explanation: nothing pretends a purchase is possible or has happened.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/widgets/waz_components.dart';
import '../domain/premium_entitlement.dart';
import '../domain/premium_offer.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final offer = ref.watch(premiumOfferProvider);
    final entitlement = ref.watch(premiumEntitlementProvider).value;
    final active = entitlement?.adFree ?? false;
    final canRestore = entitlement?.purchasesAvailable ?? false;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
        children: [
          const Center(child: Icon(Icons.workspace_premium_rounded, size: 72, color: kPremiumGold)),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            header: true,
            child: Text(
              'Go Premium',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'A one-time purchase that removes ads.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          RowGroup(
            margin: EdgeInsets.zero,
            children: [
              for (final b in PremiumOffer.benefits)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 4),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: scheme.primary),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(child: Text(b, style: AppTextStyles.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              gradient: context.waz.premiumGradient,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: context.waz.premiumOn),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Everything else in WazApp is free for everyone: saving statuses, the editors, the Status Maker, '
                    'the Private Folder and the Storage Cleaner.',
                    style: AppTextStyles.bodySmall.copyWith(color: context.waz.premiumOn),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          GradientButton(
            label: active ? 'Premium is active' : (offer.canPurchase ? 'Upgrade Now' : 'Not available yet'),
            onPressed: null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Purchases are not open in this version of WazApp. When they are, the price will come from Google Play, '
            'and you will be able to restore your purchase on any device signed in to the same account. '
            'Until then nothing is charged and ads stay as they are.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: canRestore
                  ? () async {
                      final r = await ref.read(premiumEntitlementProvider.notifier).restore();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(switch (r) {
                            RestoreOutcome.restored => 'Purchase restored. Ads are removed.',
                            RestoreOutcome.nothingToRestore => 'No purchase was found for this Google account.',
                            RestoreOutcome.unavailable => 'Purchases are not available in this version.',
                            RestoreOutcome.failed => 'Could not reach Google Play. Please try again.',
                          }),
                        ),
                      );
                    }
                  : null,
              child: const Text('Restore purchase'),
            ),
          ),
        ],
      ),
    );
  }
}
