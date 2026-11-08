// lib/features/settings/presentation/settings_screen.dart
//
// Settings, laid out like WappTidy's: a Premium banner on top (free users only), then Appearance first, then
// one card per section with only the options people actually use. Every row is backed by real state or a real
// action:
//
//   Premium banner        Remove Ads invitation (hidden once a store-verified entitlement exists)
//   1 Appearance          theme (System/Light/Dark), media grid size
//   2 Premium             Remove Ads status; optional ad-free hour (rewarded) when an ad can be offered
//   3 Permissions         one row with the live "needs attention" state; details on its own page
//   4 Privacy & Security  App Lock (on/off), Private Folder
//   5 Notifications       inbox, preferences
//   6 Storage             Storage Manager (usage), clear temporary files
//   7 Promotions          kept apart and labelled "Promotional"
//   8 Help & About        help & FAQs, rate, share, privacy, about (with the version), licences
//
// Not shown because WazApp has no implementation behind them: app language, default WhatsApp app / save
// location, auto-refresh, haptics, download quality, Daily Discover reminders, contact support, terms.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_info.dart';
import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/format.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../../../integrations/wapcentral/presentation/service_gate.dart' show urlOpenerProvider;
import '../../ads/application/ad_frequency_manager.dart';
import '../../ads/application/ad_placement_manager.dart';
import '../../ads/application/rewarded_ad_manager.dart';
import '../../library/presentation/library_providers.dart';
import '../../permissions/domain/access_models.dart';
import '../../permissions/presentation/access_controller.dart';
import '../../premium/domain/premium_entitlement.dart';
import '../../private_folder/presentation/private_providers.dart';
import '../domain/app_preferences.dart';
import 'widgets/settings_components.dart';

/// Bytes used by WazApp's own library (media + thumbnails).
final libraryUsedBytesProvider = FutureProvider.autoDispose<int>((ref) async {
  ref.watch(libraryItemsProvider); // recompute when the library changes
  return ref.watch(libraryStorageProvider).usedBytes();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    // Rebuild when any state shown in the rows changes.
    final overview = ref.watch(accessOverviewProvider).value;
    ref.watch(adFrequencyProvider);
    final entitlement = ref.watch(premiumEntitlementProvider).value;
    final rewarded = ref.watch(rewardedAdManagerProvider).availability;
    final premium = ref.watch(isPremiumAdFreeProvider);

    final sections = settingsSections(
      overview: overview,
      entitlement: entitlement,
      offerAdFreeHour: rewarded == RewardedAvailability.available || rewarded == RewardedAvailability.dailyLimit,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          // The one Premium invitation in Settings (free users only); status and the ad-free hour stay below.
          if (!premium)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
              child: PremiumBanner(
                title: 'Go Premium',
                subtitle: 'Remove ads · coming soon',
                onTap: () => context.push(AppRoutes.premium),
              ),
            ),
          for (final s in sections) SettingsSection(key: ValueKey(s.id), data: s),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
            child: Text(
              'WazApp · Save. Style. Share.\nAn independent app, not affiliated with WhatsApp or Meta.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Section definitions
// -----------------------------------------------------------------------------

const _problemStates = {
  AccessStatus.revoked,
  AccessStatus.folderMissing,
  AccessStatus.permanentlyDenied,
  AccessStatus.needsSystemSetup,
};

SettingsEntry _row(String id, SettingsRowBuilder build) => SettingsEntry(id: id, title: id, build: build);

/// Every Settings section. [overview] is the live permission state (null while loading), [entitlement] the
/// verified Premium state (null while verifying); [offerAdFreeHour] whether the optional rewarded ad may be offered.
List<SettingsSectionData> settingsSections({
  required AccessOverview? overview,
  required PremiumEntitlement? entitlement,
  required bool offerAdFreeHour,
}) {
  final problems = overview?.visible.where((s) => _problemStates.contains(s.status)).length ?? 0;
  return [
    SettingsSectionData(
      id: 'appearance',
      title: 'Appearance',
      icon: Icons.palette_outlined,
      entries: [
        _row('theme', (context, ref) => const _ThemeRow()),
        _row('grid', (context, ref) {
          final size = ref.watch(mediaGridSizeProvider);
          return SettingsOptionTile(
            icon: Icons.grid_view_rounded,
            title: 'Media grid size',
            description: size.label,
            onTap: () => _pickGrid(context, ref, size),
          );
        }),
      ],
    ),
    SettingsSectionData(
      id: 'premium',
      title: 'Premium',
      icon: Icons.workspace_premium_outlined,
      entries: [
        _row('remove_ads', (context, ref) {
          final StatusPill pill;
          if (entitlement == null) {
            pill = const StatusPill(label: 'Checking');
          } else if (entitlement.adFree) {
            pill = const StatusPill(label: 'Active', tone: StatusTone.good);
          } else if (!entitlement.purchasesAvailable) {
            pill = const StatusPill(label: 'Not available');
          } else {
            pill = const StatusPill(label: 'Not purchased');
          }
          return SettingsOptionTile(
            icon: Icons.workspace_premium_rounded,
            iconColor: kPremiumGold,
            title: 'Remove Ads',
            description: 'Purchase status and benefits',
            status: pill,
            onTap: () => context.push(AppRoutes.premium),
          );
        }),
        // Restore only where the store can actually restore something.
        if (entitlement?.purchasesAvailable ?? false)
          _row(
            'restore',
            (context, ref) => SettingsOptionTile(
              icon: Icons.restore_rounded,
              title: 'Restore purchases',
              onTap: () => _restore(context, ref),
            ),
          ),
        // Never offered to Premium users, nor when no rewarded ad can be served.
        if (offerAdFreeHour) _row('ad_free_hour', (context, ref) => const _AdFreeHourRow()),
      ],
    ),
    SettingsSectionData(
      id: 'permissions',
      title: 'Permissions',
      icon: Icons.verified_user_outlined,
      entries: [
        _row(
          'permissions',
          (context, ref) => SettingsOptionTile(
            icon: Icons.verified_user_outlined,
            title: 'Permissions & Access',
            description: 'WhatsApp, media and notifications',
            status: overview == null
                ? null
                : problems > 0
                ? StatusPill(label: '$problems to fix', tone: StatusTone.warning)
                : const StatusPill(label: 'All set', tone: StatusTone.good),
            onTap: () => context.push(AppRoutes.accessSettings),
          ),
        ),
      ],
    ),
    SettingsSectionData(
      id: 'privacy',
      title: 'Privacy & Security',
      icon: Icons.shield_outlined,
      entries: [
        _row('app_lock', (context, ref) {
          final on = ref.watch(privateLockSettingProvider).value ?? false;
          return SettingsOptionTile(
            icon: Icons.fingerprint_rounded,
            title: 'App Lock',
            description: 'Fingerprint, face or screen lock',
            status: StatusPill(label: on ? 'On' : 'Off', tone: on ? StatusTone.good : StatusTone.neutral),
            onTap: () => context.push(AppRoutes.appLock),
          );
        }),
        _row(
          'private_folder',
          (context, ref) => SettingsOptionTile(
            icon: Icons.lock_outline_rounded,
            title: 'Private Folder',
            description: 'Hidden photos and videos',
            onTap: () => context.push(AppRoutes.private),
          ),
        ),
      ],
    ),
    SettingsSectionData(
      id: 'notifications',
      title: 'Notifications',
      icon: Icons.notifications_none_rounded,
      entries: [
        _row(
          'notif_inbox',
          (context, ref) => SettingsOptionTile(
            icon: Icons.inbox_outlined,
            title: 'Notification inbox',
            description: 'Updates and announcements',
            onTap: () => context.push(AppRoutes.notifications),
          ),
        ),
        _row(
          'notif_prefs',
          (context, ref) => SettingsOptionTile(
            icon: Icons.tune_rounded,
            title: 'Notification preferences',
            description: 'Choose what WazApp may send',
            onTap: () => context.push(AppRoutes.notificationPreferences),
          ),
        ),
      ],
    ),
    SettingsSectionData(
      id: 'storage',
      title: 'Storage',
      icon: Icons.sd_storage_outlined,
      entries: [
        _row('storage_usage', (context, ref) {
          final used = ref.watch(libraryUsedBytesProvider);
          final count = ref.watch(libraryItemsProvider).value?.length;
          return SettingsOptionTile(
            icon: Icons.pie_chart_outline_rounded,
            title: 'Storage Manager',
            description: used.when(
              data: (b) => '${count ?? 0} saved items · ${formatBytes(b)}',
              loading: () => 'Calculating…',
              error: (_, _) => 'Usage, duplicates and clean-up',
            ),
            onTap: () => context.push(AppRoutes.storage),
          );
        }),
        _row('clear_temp', (context, ref) => const _ClearTempRow()),
      ],
    ),
    SettingsSectionData(
      id: 'promotions',
      title: 'Promotions',
      icon: Icons.local_offer_outlined,
      promotional: true,
      entries: [
        _row(
          'promotions',
          (context, ref) => SettingsOptionTile(
            icon: Icons.local_offer_outlined,
            iconColor: kPremiumGold,
            title: 'Offers & other apps',
            description: 'From the WazApp team',
            onTap: () => context.push(AppRoutes.promotions),
          ),
        ),
      ],
    ),
    SettingsSectionData(
      id: 'help',
      title: 'Help & About',
      icon: Icons.support_agent_rounded,
      entries: [
        _row(
          'help',
          (context, ref) => SettingsOptionTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & FAQs',
            description: 'How to use, missing statuses, troubleshooting',
            onTap: () => context.push(AppRoutes.help),
          ),
        ),
        _row(
          'rate',
          (context, ref) => SettingsOptionTile(
            icon: Icons.star_outline_rounded,
            title: 'Rate WazApp',
            onTap: () => _rate(context, ref),
          ),
        ),
        _row(
          'share',
          (context, ref) => SettingsOptionTile(
            icon: Icons.share_outlined,
            title: 'Share WazApp',
            onTap: () => SharePlus.instance.share(
              ShareParams(text: 'Save, style and share statuses with WazApp: ${AppLinks.playStoreWeb}'),
            ),
          ),
        ),
        _row(
          'privacy_policy',
          (context, ref) => SettingsOptionTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            description: 'What stays on your device',
            onTap: () => context.push(AppRoutes.about),
          ),
        ),
        _row(
          'about',
          (context, ref) => SettingsOptionTile(
            icon: Icons.info_outline_rounded,
            title: 'About WazApp',
            description: ref
                .watch(appVersionProvider)
                .when(data: (v) => 'Version ${v.label}', loading: () => null, error: (_, _) => null),
            onTap: () => context.push(AppRoutes.about),
          ),
        ),
        _row(
          'licences',
          (context, ref) => SettingsOptionTile(
            icon: Icons.description_outlined,
            title: 'Open-source licences',
            onTap: () => showLicensePage(context: context, applicationName: 'WazApp'),
          ),
        ),
      ],
    ),
  ];
}

// -----------------------------------------------------------------------------
// Rows with their own behaviour
// -----------------------------------------------------------------------------

/// Theme choice, as in WappTidy's Appearance card: title, one line of help, and a full-width segmented control.
class _ThemeRow extends ConsumerWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm + 2, AppSpacing.md, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.contrast_rounded, size: 40),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('App theme', style: AppTextStyles.titleSmall.copyWith(color: scheme.onSurface)),
                    const SizedBox(height: 2),
                    Text(
                      'Light, dark, or match your phone',
                      style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
              ],
              selected: {theme},
              onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClearTempRow extends ConsumerStatefulWidget {
  const _ClearTempRow();

  @override
  ConsumerState<_ClearTempRow> createState() => _ClearTempRowState();
}

class _ClearTempRowState extends ConsumerState<_ClearTempRow> {
  bool _busy = false;

  Future<void> _run() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear temporary files?'),
        content: const Text(
          'Removes scratch files left over from editing and exporting. Your saved items, Private Folder and the '
          'original media in WhatsApp or your gallery are never touched.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    int bytes;
    try {
      bytes = await ref.read(storageServiceProvider).clearTemp();
    } catch (_) {
      bytes = -1;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final msg = bytes < 0
        ? 'Could not clear temporary files. Please try again.'
        : bytes == 0
        ? 'There were no temporary files to clear.'
        : 'Cleared ${formatBytes(bytes)} of temporary files.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) => SettingsOptionTile(
    icon: Icons.cleaning_services_outlined,
    title: 'Clear temporary files',
    description: 'Never touches your media',
    trailing: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : null,
    onTap: _busy ? null : _run,
  );
}

/// The optional rewarded ad. Hidden for Premium and whenever no rewarded ad can be offered.
class _AdFreeHourRow extends ConsumerStatefulWidget {
  const _AdFreeHourRow();

  @override
  ConsumerState<_AdFreeHourRow> createState() => _AdFreeHourRowState();
}

class _AdFreeHourRowState extends ConsumerState<_AdFreeHourRow> {
  bool _busy = false;

  String _time(DateTime t) {
    final l = TimeOfDay.fromDateTime(t);
    return MaterialLocalizations.of(context).formatTimeOfDay(l);
  }

  Future<void> _start(RewardedAdManager rewarded) async {
    final policy = ref.read(adPolicyProvider);
    final minutes = policy.adFreeReward.inMinutes;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Take an ad-free hour?'),
        content: Text(
          'Watch one short video ad to the end and WazApp shows no ads for $minutes minutes. '
          'It is entirely optional and nothing in WazApp is locked behind it.\n\n'
          '${rewarded.remainingToday} of ${policy.rewardedPerDay} left today.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Watch ad')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final outcome = await rewarded.watchForAdFreeTime(context);
    if (!mounted) return;
    setState(() => _busy = false);
    final until = ref.read(adFrequencyManagerProvider).adFreeUntil;
    final msg = switch (outcome) {
      RewardedOutcome.granted =>
        until == null ? 'Enjoy your ad-free time!' : 'No ads until ${_time(until)}. Thank you!',
      RewardedOutcome.notCompleted => 'The ad was closed before the end, so no ad-free time was added.',
      RewardedOutcome.noFill => 'No ad is available right now. Please try again later.',
      RewardedOutcome.dailyLimit => "You've used today's ad-free hours. More are available tomorrow.",
      RewardedOutcome.duplicate || RewardedOutcome.unavailable => 'Not available right now.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adFrequencyProvider);
    final rewarded = ref.watch(rewardedAdManagerProvider);
    final availability = rewarded.availability;
    if (availability == RewardedAvailability.premium || availability == RewardedAvailability.unavailable) {
      return const SizedBox.shrink(); // the section omits this row in that case; this only covers a race
    }
    final policy = ref.watch(adPolicyProvider);
    final until = ref.watch(adFrequencyManagerProvider).adFreeUntil;
    final left = rewarded.remainingToday;
    final description = until != null
        ? 'Ad-free until ${_time(until)} · $left left today'
        : availability == RewardedAvailability.dailyLimit
        ? 'Available again tomorrow'
        : 'Watch one ad for an hour without ads · $left of ${policy.rewardedPerDay} left';
    return SettingsOptionTile(
      icon: Icons.timer_outlined,
      title: 'Take an ad-free hour',
      description: description,
      trailing: _busy
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(Icons.play_circle_outline, color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: _busy
          ? null
          : availability == RewardedAvailability.dailyLimit
          ? () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text("You've used today's ad-free hours. More are available tomorrow.")),
              )
          : () => _start(rewarded),
    );
  }
}

// -----------------------------------------------------------------------------
// Actions
// -----------------------------------------------------------------------------

Future<void> _rate(BuildContext context, WidgetRef ref) async {
  final opener = ref.read(urlOpenerProvider);
  final ok = await opener.open(AppLinks.playStoreApp) || await opener.open(AppLinks.playStoreWeb);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Could not open Google Play.')));
  }
}

Future<void> _restore(BuildContext context, WidgetRef ref) async {
  final r = await ref.read(premiumEntitlementProvider.notifier).restore();
  if (!context.mounted) return;
  final msg = switch (r) {
    RestoreOutcome.restored => 'Purchase restored. Ads are removed.',
    RestoreOutcome.nothingToRestore => 'No purchase was found for this Google account.',
    RestoreOutcome.unavailable => 'Purchases are not available in this version.',
    RestoreOutcome.failed => 'Could not reach Google Play. Please try again.',
  };
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

Future<void> _pickGrid(BuildContext context, WidgetRef ref, MediaGridSize current) async {
  final picked = await showModalBottomSheet<MediaGridSize>(
    useRootNavigator: true,
    context: context,
    builder: (ctx) => SafeArea(
      child: RadioGroup<MediaGridSize>(
        groupValue: current,
        onChanged: (v) => Navigator.pop(ctx, v),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text('Media grid size', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final s in MediaGridSize.values)
              RadioListTile<MediaGridSize>(value: s, title: Text(s.label), subtitle: Text(s.hint)),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    ),
  );
  if (picked != null) unawaited(ref.read(mediaGridSizeProvider.notifier).set(picked));
}
