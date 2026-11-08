// lib/features/status/presentation/home_screen.dart
//
// Home (design reference: "Home - Both WhatsApp" / "Home - Single WhatsApp"): a green brand header,
// one source card per INSTALLED WhatsApp app, the Daily Discover feed, the tool grid and the Premium banner.
// Detection (is the app installed?) and access (may WazApp read its status folder?) are separate
// states, each shown honestly:
//   only WhatsApp installed          -> one full-width card
//   only WhatsApp Business installed -> one full-width card
//   both installed                   -> two cards side by side, kept apart
//   neither installed                -> an explanatory empty state, no placeholder cards
// iOS cannot read WhatsApp's storage, so it gets Photos/Files import only (never a fake feed).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ads/application/ad_placement_manager.dart';
import '../../ads/presentation/ad_placements.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_components.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../../../integrations/wapcentral/notifications/notifications_ui.dart';
import '../../../integrations/wapcentral/promo/promo_card.dart';
import '../../create/presentation/create_screen.dart' show pickMediaToEdit;
import '../../daily_discover/daily_discover/discover_home.dart';
import '../../library/domain/library_models.dart';
import '../../library/presentation/library_actions.dart';
import '../../permissions/domain/access_models.dart';
import '../../permissions/presentation/widgets/access_card.dart';
import '../domain/status_models.dart';
import 'status_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Apps get installed/removed and folder grants change while WazApp is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _recheck();
  }

  void _recheck() {
    ref.invalidate(installedAppsProvider);
    for (final app in StatusApp.values) {
      ref.invalidate(statusAccessProvider(app));
      ref.invalidate(statusFolderStateProvider(app));
      ref.invalidate(statusListProvider(app));
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = ref.watch(statusAccessServiceProvider).isSupported;
    // Light status-bar icons over the green header in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () async => _recheck(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              Stack(
                children: [
                  const _HeroBackground(),
                  Column(
                    children: [
                      const _Header(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: supported ? const _Sources() : const Entrance(child: _ImportOnlyCard()),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Daily Discover: festival wishes, daily quotes, weather and events (lib/features/daily_discover).
              // "Create Something Today" sits right below today's festival card, above Festival Wishes.
              // The WAPCentral-managed promotion sits just above it; it takes no space unless WAPCentral returns a
              // live, signed campaign (enabled in the WAPCentral dashboard).
              const DailyDiscoverFeed(
                afterHero: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PromoCard(padding: EdgeInsets.only(bottom: AppSpacing.lg)),
                      SectionTitle('Create Something Today'),
                      SizedBox(height: AppSpacing.sm),
                      _ToolGrid(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Premium users (store-verified) are not invited to buy what they already have.
              if (!ref.watch(isPremiumAdFreeProvider))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Entrance(
                    index: 3,
                    child: PremiumBanner(
                      title: 'Go Premium',
                      subtitle: 'Remove ads · coming soon',
                      onTap: () => context.push(AppRoutes.premium),
                    ),
                  ),
                ),
              // The home_native ad sits inside the Daily Discover feed (see DailyDiscoverFeed). The banner is the last
              // thing in the scroll, below all content: it never covers the tab bar and nothing jumps when it loads.
              const BannerAdPlacement(
                placement: WazAdPlacements.homeBanner,
                padding: EdgeInsets.only(top: AppSpacing.lg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green brand band behind the header and the top half of the source cards.
class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      height: top + 150,
      decoration: BoxDecoration(
        gradient: context.waz.splashGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl + 4)),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.md + 4, top + AppSpacing.md, AppSpacing.xs, AppSpacing.md + 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'WazApp',
                    style: AppTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  'Save. Style. Share.',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          NotificationBellButton(color: Colors.white, onPressed: () => context.push(AppRoutes.notifications)),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Source cards for the installed apps.
class _Sources extends ConsumerWidget {
  const _Sources();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(availableSourcesProvider);
    return sources.when(
      loading: () => const _CardSkeleton(),
      error: (_, _) => AppCard(
        color: AppColors.card(context),
        child: SizedBox(
          height: 200,
          child: ErrorState(
            message: 'Could not check which WhatsApp apps are installed.',
            onRetry: () => ref.invalidate(installedAppsProvider),
          ),
        ),
      ),
      data: (apps) {
        if (apps.isEmpty) return const Entrance(child: _NoWhatsAppCard());
        if (apps.length == 1) return Entrance(child: SourceCard(app: apps.first, wide: true));
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < apps.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Entrance(
                    index: i,
                    child: SourceCard(app: apps[i]),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// White card for one installed WhatsApp app: badge, name and the real status count / access state.
/// Tapping opens that source in the Statuses tab, or starts the folder setup when it is not connected.
class SourceCard extends ConsumerWidget {
  const SourceCard({super.key, required this.app, this.wide = false});
  final StatusApp app;

  /// Single installed app: one full-width card.
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final folder = ref.watch(statusFolderStateProvider(app));
    final state = folder.value;
    final granted = state == StatusFolderState.granted;
    final list = granted ? ref.watch(statusListProvider(app)) : null;
    final count = list?.value?.length;
    final isBusiness = app == StatusApp.business;

    // Long form for screen readers; short form on the card.
    final (String semantic, String short, bool problem) = switch (state) {
      null => ('Checking...', 'Checking…', false),
      StatusFolderState.granted when list!.hasError => ('Could not read statuses', 'Could not read', true),
      StatusFolderState.granted when count == null => ('Loading statuses...', 'Loading…', false),
      StatusFolderState.granted => (
        count == 1 ? '1 status available' : '$count statuses available',
        count == 1 ? '1 Status' : '$count Statuses',
        false,
      ),
      StatusFolderState.notConfigured => ('Allow access to see its statuses', 'Tap to allow access', false),
      StatusFolderState.revoked => ('Access to its folder was lost', 'Access lost · tap to fix', true),
      StatusFolderState.folderMissing => ('Its status folder was not found', 'Folder not found', true),
    };

    Future<void> onTap() async {
      if (state == null) return;
      if (granted) {
        ref.read(selectedStatusAppProvider.notifier).set(app);
        context.go(AppRoutes.statuses);
        return;
      }
      await runAccessAction(context, ref, AccessItem.forStatusApp(app));
      ref.invalidate(statusFolderStateProvider(app));
      ref.invalidate(statusListProvider(app));
    }

    final label = isBusiness ? (wide ? app.label : 'WA Business') : app.label;
    final title = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800),
    );
    final sub = Text(
      short,
      maxLines: 2,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      style: AppTextStyles.bodySmall.copyWith(
        color: problem ? kColorWarning : (granted ? scheme.onSurfaceVariant : scheme.primary),
        fontWeight: granted ? FontWeight.w500 : FontWeight.w700,
      ),
    );

    return AppCard(
      color: AppColors.card(context),
      elevated: true,
      radius: AppRadius.lg + 2,
      semanticLabel: '${app.label}, $semantic',
      onTap: state == null ? null : onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: wide
          ? Row(
              children: [
                SourceBadge(business: isBusiness, size: 52),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 2), sub],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SourceBadge(business: isBusiness, size: 52),
                const SizedBox(height: AppSpacing.sm),
                title,
                const SizedBox(height: 2),
                sub,
              ],
            ),
    );
  }
}

/// The six Home tools (design: Status Maker, Photo Editor, Video Editor, Private Folder, Storage Cleaner,
/// More Tools). Each opens the real feature.
class _ToolGrid extends ConsumerWidget {
  const _ToolGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final video = ref.watch(videoEncoderProvider).isSupported;
    final tools = <Widget>[
      ToolTile(
        icon: Icons.auto_fix_high_rounded,
        label: 'Status Maker',
        onTap: () => context.push(AppRoutes.statusMaker),
      ),
      ToolTile(
        icon: Icons.photo_filter_rounded,
        label: 'Photo Editor',
        onTap: () => pickMediaToEdit(context, ref, MediaKind.image),
      ),
      if (video)
        ToolTile(
          icon: Icons.video_settings_rounded,
          label: 'Video Editor',
          onTap: () => pickMediaToEdit(context, ref, MediaKind.video),
        )
      else
        ToolTile(
          icon: Icons.add_photo_alternate_outlined,
          label: 'Import Media',
          onTap: () => showImportSheet(context, ref),
        ),
      ToolTile(icon: Icons.lock_rounded, label: 'Private Folder', onTap: () => context.push(AppRoutes.private)),
      ToolTile(
        icon: Icons.cleaning_services_rounded,
        label: 'Storage Cleaner',
        onTap: () => context.push(AppRoutes.storage),
      ),
      ToolTile(icon: Icons.grid_view_rounded, label: 'More Tools', onTap: () => context.go(AppRoutes.tools)),
    ];
    return ToolGrid(children: tools);
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.card(context).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.lg + 2),
      ),
      alignment: Alignment.center,
      child: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
    );
  }
}

/// Neither supported app is installed: say so plainly. No placeholder source cards.
class _NoWhatsAppCard extends ConsumerWidget {
  const _NoWhatsAppCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      color: AppColors.card(context),
      elevated: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(Icons.chat_bubble_outline_rounded, size: 44, color: scheme.outline),
          const SizedBox(height: AppSpacing.sm),
          Text('No WhatsApp app found', style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'WazApp did not detect WhatsApp or WhatsApp Business on this device, so there are no statuses to show. '
            'Install one of them and come back, or import photos and videos to edit and share.',
            style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: () => showImportSheet(context, ref),
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: const Text('Import from device'),
              ),
              OutlinedButton.icon(
                onPressed: () => ref.invalidate(installedAppsProvider),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Check again'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// iOS / platforms without status access.
class _ImportOnlyCard extends ConsumerWidget {
  const _ImportOnlyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      color: AppColors.card(context),
      elevated: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(icon: Icons.photo_library_outlined, size: 48),
          const SizedBox(height: AppSpacing.md),
          Text('Bring in your media', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'On this device WazApp cannot look inside WhatsApp. Save a status to Photos from WhatsApp, then import '
            'it here to keep, edit and share it.',
            style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: () => importFlow(context, ref, ImportSource.photos),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Import from Photos'),
              ),
              OutlinedButton(
                onPressed: () => importFlow(context, ref, ImportSource.files),
                child: const Text('Import from Files'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
