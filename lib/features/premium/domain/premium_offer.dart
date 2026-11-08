// lib/features/premium/domain/premium_offer.dart
//
// What the Premium (Remove Ads) surfaces may say. The PRD requires platform billing with an
// owner-configured product ID and forbids hard-coded entitlements or prices. No product ID has been
// supplied (docs/audit/WAPCENTRAL_INTEGRATION_STATUS.md, blocker 6), so the offer is "not available":
// the UI shows what Premium will do, never a price, and the purchase button stays disabled.

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PremiumAvailability {
  /// No store product is configured in this build; nothing can be bought or restored.
  notConfigured,
}

class PremiumOffer {
  const PremiumOffer(this.availability);

  final PremiumAvailability availability;

  bool get canPurchase => false;

  /// Premium is never active without a verified store entitlement. Ad decisions read
  /// premiumEntitlementProvider (premium_entitlement.dart), never this value.
  bool get isActive => false;

  /// The single real benefit: everything else in WazApp is free for everyone.
  static const benefits = [
    'Remove all ads (Home, Saved and Daily Discover)',
    'No full-screen ads, ever',
    'Support the development of WazApp',
  ];
}

final premiumOfferProvider = Provider<PremiumOffer>((ref) => const PremiumOffer(PremiumAvailability.notConfigured));
