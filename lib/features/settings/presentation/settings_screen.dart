// lib/features/settings/presentation/settings_screen.dart
//
// Settings tab (design reference: "Settings"): grouped rows with tinted icon tiles. Each row opens a real
// page or sheet: Permissions & Access, App Lock, Appearance, Notifications, Storage, Premium, Promotions,
// About & privacy. Row subtitles show live state (theme, lock on/off, library size).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/format.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../../../integrations/wapcentral/ads/ads_controller.dart';
import '../../../integrations/wapcentral/ads/full_screen_ads.dart';
import '../../library/presentation/library_providers.dart';
import '../../permissions/domain/access_models.dart';
import '../../permissions/presentation/access_controller.dart';
import '../../private_folder/presentation/private_providers.dart';

/// Bytes used by WazApp's own library (media + thumbnails).
final libraryUsedBytesProvider = FutureProvider.autoDispose<int>((ref) async {
  ref.watch(libraryItemsProvider); // recompute when the library changes
  return ref.watch(libraryStorageProvider).usedBytes();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeModeProvider);
    final used = ref.watch(libraryUsedBytesProvider);
    final count = ref.watch(libraryItemsProvider).value?.length;
    final lockOn = ref.watch(privateLockSettingProvider).value ?? false;
    ref.watch(adsControllerProvider); // rebuild when ads become available/unavailable
    final supportAvailable = ref.read(fullScreenAdsProvider).canOfferRewarded;
    final overview = ref.watch(accessOverviewProvider).value;
    final problems = overview == null
        ? 0
        : overview.visible
              .where(
                (s) => const {
                  AccessStatus.revoked,
                  AccessStatus.folderMissing,
                  AccessStatus.permanentlyDenied,
                  AccessStatus.needsSystemSetup,
                }.contains(s.status),
              )
              .length;

    final themeLabel = switch (theme) {
      ThemeMode.system => 'System default',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.sm),
          RowGroup(
            children: [
              RowItem(
                icon: Icons.verified_user_outlined,
                title: 'Permissions & Access',
                subtitle: problems > 0
                    ? '$problems item${problems == 1 ? '' : 's'} need${problems == 1 ? 's' : ''} attention'
                    : 'Manage WhatsApp, media and notifications',
                trailing: problems > 0 ? const Icon(Icons.error_rounded, color: kColorWarning) : null,
                onTap: () => context.push(AppRoutes.accessSettings),
              ),
              RowItem(
                icon: Icons.lock_outline_rounded,
                title: 'App Lock',
                subtitle: lockOn
                    ? 'On · Private Folder asks for your device lock'
                    : 'Off · Fingerprint, face or screen lock',
                onTap: () => context.push(AppRoutes.appLock),
              ),
              RowItem(
                icon: Icons.palette_outlined,
                title: 'Appearance',
                subtitle: themeLabel,
                onTap: () => _pickTheme(context, ref, theme),
              ),
              RowItem(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: 'Inbox and message preferences',
                onTap: () => context.push(AppRoutes.notifications),
              ),
              RowItem(
                icon: Icons.sd_storage_outlined,
                title: 'Storage',
                subtitle: used.when(
                  data: (b) => '${count ?? 0} saved items · ${formatBytes(b)}',
                  loading: () => 'Calculating…',
                  error: (_, _) => 'Storage Manager',
                ),
                onTap: () => context.push(AppRoutes.storage),
              ),
            ],
          ),
          const GroupLabel('More'),
          RowGroup(
            children: [
              RowItem(
                icon: Icons.workspace_premium_outlined,
                iconColor: kPremiumGold,
                title: 'Premium',
                subtitle: 'Remove ads · coming soon',
                onTap: () => context.push(AppRoutes.premium),
              ),
              RowItem(
                icon: Icons.local_offer_outlined,
                title: 'Promotions',
                subtitle: 'News and offers from the WazApp team',
                onTap: () => context.push(AppRoutes.promotions),
              ),
              if (supportAvailable) const _SupportRow(),
              RowItem(
                icon: Icons.info_outline_rounded,
                title: 'About & Privacy',
                subtitle: 'Your data, service connection and licences',
                onTap: () => context.push(AppRoutes.about),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
            child: Text(
              'WazApp · Save. Style. Share.\nAn independent app, not affiliated with WhatsApp or Meta.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref, ThemeMode current) async {
    final picked = await showModalBottomSheet<ThemeMode>(
      useRootNavigator: true, // above the tab bar, not inside the tab
      context: context,
      builder: (ctx) => SafeArea(
        child: RadioGroup<ThemeMode>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Appearance', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              for (final (mode, label, icon) in const [
                (ThemeMode.system, 'System default', Icons.brightness_auto_outlined),
                (ThemeMode.light, 'Light', Icons.light_mode_outlined),
                (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
              ])
                RadioListTile<ThemeMode>(value: mode, title: Text(label), secondary: Icon(icon)),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (picked != null) ref.read(themeModeProvider.notifier).set(picked);
  }
}

/// Optional rewarded ad. Shown only when WAPCentral has rewarded ads on; nothing in WazApp is locked behind it.
class _SupportRow extends ConsumerWidget {
  const _SupportRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ads = ref.read(fullScreenAdsProvider);
    return RowItem(
      icon: Icons.favorite_border_rounded,
      title: 'Support WazApp',
      subtitle: 'Watch a short ad. Entirely optional; no feature is locked behind it.',
      trailing: const Icon(Icons.play_circle_outline),
      onTap: () async {
        final r = await ads.showSupportRewarded(context);
        if (!context.mounted) return;
        final msg = r == null || !r.success
            ? 'No ad is available right now. Please try again later.'
            : r.rewardGranted
            ? 'Thank you for supporting WazApp!'
            : 'The ad was closed early. Thanks for trying!';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      },
    );
  }
}
