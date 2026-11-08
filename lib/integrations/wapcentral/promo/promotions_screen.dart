// lib/integrations/wapcentral/promo/promotions_screen.dart
//
// Promotions page (design reference: "Promotions (WAPCentral)"). Shows only what WAPCentral really
// serves: the current RS256-verified campaign from wap_promo_sdk, rendered by [PromoCard] (which counts
// impressions/clicks). Without a valid campaign, or in a build without the platform key, it says so:
// no sample offers, discounts or app listings are ever invented.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/state_widgets.dart';
import 'promo_card.dart';
import 'promo_controller.dart';

class PromotionsScreen extends ConsumerStatefulWidget {
  const PromotionsScreen({super.key});

  @override
  ConsumerState<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends ConsumerState<PromotionsScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      final c = ref.read(promoControllerProvider.notifier);
      await c.start();
      await c.refresh();
    } catch (_) {
      // Offline or not configured: the page simply shows its empty state.
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    final promo = ref.watch(promoControllerProvider);
    final configured = ref.watch(promoBackendProvider).isConfigured;
    return Scaffold(
      appBar: AppBar(title: const Text('Promotions')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            if (promo != null)
              const PromoCard(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), large: true)
            else if (_refreshing)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              SizedBox(
                height: 420,
                child: EmptyState(
                  icon: Icons.local_offer_outlined,
                  title: 'No promotions right now',
                  body: configured
                      ? 'Offers and news from the WazApp team appear here when there are any. Pull down to check again.'
                      : 'This build is not connected to WAPCentral, so there are no promotions. WazApp works fully '
                            'without them.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
