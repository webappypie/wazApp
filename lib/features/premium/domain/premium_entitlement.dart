// lib/features/premium/domain/premium_entitlement.dart
//
// The ONLY source of truth for "is this user ad-free?". Ad eligibility asks this service; nothing reads a local
// flag. The PRD requires a store-verified entitlement (Google Play Billing) with an owner-supplied product ID.
// No product ID has been supplied yet (docs/audit/WAPCENTRAL_INTEGRATION_STATUS.md, blocker 6), so this build
// ships [UnconfiguredPremiumEntitlementService]: purchases and restore are honestly reported as unavailable,
// and nobody is treated as Premium. When billing is added, implement [PremiumEntitlementService] with the store
// (verify on start and on resume, restore on request) and override [premiumEntitlementServiceProvider].

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'premium_offer.dart';

@immutable
class PremiumEntitlement {
  const PremiumEntitlement({required this.availability, required this.adFree, required this.verifiedAt});

  /// No store product is configured in this build.
  const PremiumEntitlement.notConfigured()
    : availability = PremiumAvailability.notConfigured,
      adFree = false,
      verifiedAt = null;

  final PremiumAvailability availability;

  /// True only for a store-verified Remove Ads entitlement.
  final bool adFree;

  /// When the store last confirmed this entitlement (null: never verified).
  final DateTime? verifiedAt;

  bool get purchasesAvailable => availability != PremiumAvailability.notConfigured;
}

enum RestoreOutcome { restored, nothingToRestore, unavailable, failed }

abstract interface class PremiumEntitlementService {
  /// Asks the store for the current entitlement. Never throws.
  Future<PremiumEntitlement> verify();

  /// Restores past purchases from the store account. Never throws.
  Future<RestoreOutcome> restore();
}

class UnconfiguredPremiumEntitlementService implements PremiumEntitlementService {
  const UnconfiguredPremiumEntitlementService();

  @override
  Future<PremiumEntitlement> verify() async => const PremiumEntitlement.notConfigured();

  @override
  Future<RestoreOutcome> restore() async => RestoreOutcome.unavailable;
}

final premiumEntitlementServiceProvider = Provider<PremiumEntitlementService>(
  (ref) => const UnconfiguredPremiumEntitlementService(),
);

/// The verified entitlement. While it is loading (or if verification failed) the user is not treated as
/// Premium for ad decisions, but inline ads also wait until it has resolved (see AdPlacementManager).
class PremiumEntitlementController extends AsyncNotifier<PremiumEntitlement> {
  @override
  Future<PremiumEntitlement> build() => ref.watch(premiumEntitlementServiceProvider).verify();

  Future<void> reverify() async {
    state = AsyncData(await ref.read(premiumEntitlementServiceProvider).verify());
  }

  Future<RestoreOutcome> restore() async {
    final r = await ref.read(premiumEntitlementServiceProvider).restore();
    if (r == RestoreOutcome.restored) await reverify();
    return r;
  }
}

final premiumEntitlementProvider = AsyncNotifierProvider<PremiumEntitlementController, PremiumEntitlement>(
  PremiumEntitlementController.new,
);
