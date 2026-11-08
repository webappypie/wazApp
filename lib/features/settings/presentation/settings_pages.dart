// lib/features/settings/presentation/settings_pages.dart
//
// Settings sub-pages: Permissions & Access (real state of every item with its fitting action),
// App Lock (Private Folder device authentication) and About & Privacy.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../../permissions/presentation/access_controller.dart';
import '../../permissions/presentation/widgets/access_card.dart';
import '../../private_folder/data/device_auth_service.dart';
import '../../private_folder/presentation/private_providers.dart';

/// Real state of every permission/access item, with the action that fits it. Re-read whenever the
/// app returns to the foreground (see WazApp.didChangeAppLifecycleState).
class AccessSettingsPage extends ConsumerWidget {
  const AccessSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(accessOverviewProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions & Access'),
        actions: [
          IconButton(
            tooltip: 'Check again',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(accessOverviewProvider.notifier).refresh(),
          ),
        ],
      ),
      body: overview.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(accessOverviewProvider),
            child: const Text('Could not read permission states. Retry'),
          ),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.sm),
              child: Text(
                'Each item shows what the system reports right now. Tap the button that fits to grant, fix or remove it.',
                style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
            for (final s in data.visible) AccessCard(snapshot: s, compact: true),
            const SizedBox(height: AppSpacing.sm),
            RowGroup(
              children: [
                RowItem(
                  icon: Icons.checklist_rtl,
                  title: 'Run guided setup again',
                  subtitle: 'Walk through WhatsApp, notifications and the Private Folder lock.',
                  onTap: () => context.push(AppRoutes.setup),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Private Folder device lock.
class AppLockPage extends ConsumerStatefulWidget {
  const AppLockPage({super.key});

  @override
  ConsumerState<AppLockPage> createState() => _AppLockPageState();
}

class _AppLockPageState extends ConsumerState<AppLockPage> {
  bool _busy = false;

  Future<void> _toggle(bool want) async {
    setState(() => _busy = true);
    final notifier = ref.read(privateLockSettingProvider.notifier);
    final r = want ? await notifier.enable() : await notifier.disable();
    if (!mounted) return;
    setState(() => _busy = false);
    final msg = switch (r) {
      ToggleResult.changed => want ? 'Private Folder lock is on' : 'Private Folder lock is off',
      ToggleResult.notConfirmed => 'Not changed. Authentication was not completed.',
      ToggleResult.deviceHasNoLock =>
        'Set up a screen lock (PIN, pattern, password or biometrics) in your phone settings first.',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = ref.watch(privateLockSettingProvider).value ?? false;
    final availability = ref.watch(deviceAuthAvailabilityProvider).value;
    final canUse = availability == AuthAvailability.available;
    return Scaffold(
      appBar: AppBar(title: const Text('App Lock')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          RowGroup(
            children: [
              RowItem(
                icon: Icons.fingerprint_rounded,
                title: 'Require device authentication',
                subtitle: canUse || enabled
                    ? 'Ask for your fingerprint, face, PIN, pattern or password to open the Private Folder, and lock '
                          'it again when you leave the app.'
                    : 'Your phone has no screen lock set up, so the Private Folder cannot be locked yet.',
                trailing: _busy
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : Switch(value: enabled, onChanged: !canUse && !enabled ? null : _toggle),
                onTap: _busy || (!canUse && !enabled) ? null : () => _toggle(!enabled),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            child: Text(
              'The Private Folder hides items from Saved and storage lists. Files are kept in private app storage, '
              'but they are not encrypted, and they are deleted if you uninstall WazApp or clear its data.',
              style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          RowGroup(
            children: [
              RowItem(
                icon: Icons.lock_rounded,
                title: 'Open Private Folder',
                onTap: () => context.push(AppRoutes.private),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget para(String title, String body) => Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.md, AppSpacing.md + 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('About & Privacy')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.md),
          const Center(child: WazLogo(size: 72)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'WazApp',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            'Save. Style. Share.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
          ),
          para(
            'Your media stays on this device',
            'WazApp never uploads your photos or videos and has no account or cloud backup. Files are only read from '
                'folders you choose or pick yourself.',
          ),
          para(
            'Saved items',
            'Saved items live in WazApp\'s private storage. They are removed if you uninstall the app or clear its '
                'data. Use "Save to gallery" or Share to keep a copy elsewhere.',
          ),
          para(
            'Service connection',
            'WazApp talks to wapcentral.webappypie.com to check that the service is running, to load ad settings and '
                'promotions, and (only if you allow notifications) to register this device for messages. Requests '
                'carry the app identifier, a push token and, like any web request, your IP address. No photos, '
                'videos, file names or personal data are sent. If the network is unavailable, every media feature '
                'keeps working offline.',
          ),
          para(
            'Independent app',
            'WazApp is an independent app. It is not affiliated with, endorsed by or sponsored by WhatsApp or Meta.',
          ),
          const SizedBox(height: AppSpacing.md),
          RowGroup(
            children: [
              RowItem(
                icon: Icons.description_outlined,
                title: 'Open-source licences',
                subtitle: 'Includes the fonts used by the editor and status maker.',
                onTap: () => showLicensePage(context: context, applicationName: 'WazApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
