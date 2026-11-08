// lib/features/permissions/presentation/permission_setup_screen.dart
//
// Guided first-launch setup. Shows the real state of every item WazApp can use, explains what each
// one is for, and lets the user grant, retry or skip. Nothing is requested automatically: every
// system prompt or picker appears only after the user taps its button.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../../ads/application/ad_frequency_manager.dart';
import '../domain/access_models.dart';
import 'access_controller.dart';
import 'widgets/access_card.dart';

class PermissionSetupScreen extends ConsumerStatefulWidget {
  const PermissionSetupScreen({super.key});

  @override
  ConsumerState<PermissionSetupScreen> createState() => _PermissionSetupScreenState();
}

class _PermissionSetupScreenState extends ConsumerState<PermissionSetupScreen> {
  bool _finishing = false;
  late final AdFrequencyManager _adFrequency;

  @override
  void initState() {
    super.initState();
    _adFrequency = ref.read(adFrequencyManagerProvider);
  }

  /// However setup is left (Continue, back, system back), full-screen ads are held for a while afterwards.
  @override
  void dispose() {
    _adFrequency.markSetupCompleted();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await ref.read(onboardingServiceProvider).markOnboardingComplete();
    } catch (_) {
      // If the flag cannot be stored the setup simply shows again next launch.
    }
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(accessOverviewProvider);
    final scheme = Theme.of(context).colorScheme;
    final supported = ref.watch(statusAccessServiceProvider).isSupported;
    final canGoBack = GoRouter.of(context).canPop();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canGoBack ? const BackButton() : null,
        actions: [
          IconButton(
            tooltip: 'Check again',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(accessOverviewProvider.notifier).refresh(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Semantics(
              header: true,
              child: Text(
                'Set Up Access',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.lg),
              child: Text(
                supported
                    ? 'Allow the required access for a smooth experience. Tap an item to set it up; '
                          'nothing is requested until you do, and you can change everything later in Settings.'
                    : 'WazApp cannot look inside WhatsApp on this device. Import photos and videos from '
                          'Photos or Files instead, and choose the optional extras below.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: overview.when(
                loading: () => const SkeletonListLoader(),
                error: (e, _) => ErrorState(
                  message: 'Could not read permission states.',
                  onRetry: () => ref.invalidate(accessOverviewProvider),
                ),
                data: (data) {
                  final items = data.visible;
                  // Setup order: sources first, then optional extras.
                  const order = [
                    AccessItem.whatsapp,
                    AccessItem.whatsappBusiness,
                    AccessItem.media,
                    AccessItem.notifications,
                    AccessItem.locker,
                  ];
                  items.sort((a, b) => order.indexOf(a.item).compareTo(order.indexOf(b.item)));
                  return ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    children: [
                      RowGroup(children: [for (final s in items) AccessRow(snapshot: s)]),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
              child: GradientButton(label: 'Continue', loading: _finishing, onPressed: _finishing ? null : _finish),
            ),
            TextButton(onPressed: _finishing ? null : _finish, child: const Text('Skip for now')),
          ],
        ),
      ),
    );
  }
}
