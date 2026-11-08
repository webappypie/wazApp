// lib/features/status/presentation/statuses_screen.dart
//
// The Statuses tab (design reference: "Statuses - Contact List"). One pill tab per INSTALLED WhatsApp
// app, a ring row of the newest statuses, and "Recent Updates": one row per batch of statuses.
//
// CONTACT GROUPING: the design groups statuses by contact. WhatsApp's status folder holds only files
// named by a content hash, with no sender, EXIF or sidecar data; the sender lives only in WhatsApp's
// private database, which WazApp must not read (status_grouping.dart). Contact names would therefore
// be invented, so each row is a real day group ("Today · 5 statuses · 2m ago") instead.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/error/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_components.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/domain/library_models.dart';
import '../../library/presentation/library_actions.dart';
import '../domain/status_grouping.dart';
import '../domain/status_models.dart';
import 'source_screen.dart';
import 'status_providers.dart';
import 'widgets/missing_status_help.dart';

class StatusesScreen extends ConsumerStatefulWidget {
  const StatusesScreen({super.key});

  @override
  ConsumerState<StatusesScreen> createState() => _StatusesScreenState();
}

class _StatusesScreenState extends ConsumerState<StatusesScreen> with WidgetsBindingObserver {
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _recheck();
  }

  void _recheck() {
    ref.invalidate(installedAppsProvider);
    for (final app in StatusApp.values) {
      ref.invalidate(statusFolderStateProvider(app));
      ref.invalidate(statusListProvider(app));
    }
  }

  Future<void> _openApp(StatusApp app) async {
    final opened = await ref.read(statusAccessServiceProvider).openApp(app);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Could not open ${app.label}.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = ref.watch(statusAccessServiceProvider).isSupported;
    final sources = supported ? ref.watch(availableSourcesProvider) : const AsyncData(<StatusApp>[]);
    final apps = sources.value ?? const <StatusApp>[];
    final picked = ref.watch(selectedStatusAppProvider);
    final app = apps.contains(picked) ? picked : (apps.isEmpty ? null : apps.first);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statuses'),
        titleSpacing: AppSpacing.md + 4,
        actions: [
          if (app != null)
            PopupMenuButton<String>(
              tooltip: 'More options',
              onSelected: (v) {
                switch (v) {
                  case 'refresh':
                    _recheck();
                  case 'open':
                    _openApp(app);
                  case 'all':
                    context.push('${AppRoutes.source}/${app.key}');
                  case 'access':
                    context.push(AppRoutes.accessSettings);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'refresh', child: Text('Check again')),
                const PopupMenuItem(value: 'all', child: Text('View all statuses')),
                PopupMenuItem(value: 'open', child: Text('Open ${app.label}')),
                const PopupMenuItem(value: 'access', child: Text('Folder access')),
              ],
            ),
        ],
      ),
      body: !supported
          ? EmptyState(
              icon: Icons.photo_library_outlined,
              title: 'Statuses are not available here',
              body:
                  'On this device WazApp cannot look inside WhatsApp. Save a status to Photos from WhatsApp, then '
                  'import it to keep, edit and share it.',
              action: FilledButton.icon(
                onPressed: () => showImportSheet(context, ref),
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Import media'),
              ),
            )
          : sources.when(
              loading: () => const SkeletonListLoader(),
              error: (_, _) => ErrorState(
                message: 'Could not check which WhatsApp apps are installed.',
                onRetry: () => ref.invalidate(installedAppsProvider),
              ),
              data: (_) {
                if (app == null) {
                  return EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'No WhatsApp app found',
                    body: 'Install WhatsApp or WhatsApp Business and view some statuses there, then come back.',
                    action: OutlinedButton.icon(
                      onPressed: () => ref.invalidate(installedAppsProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Check again'),
                    ),
                  );
                }
                return Column(
                  children: [
                    if (apps.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SegmentTabs<StatusApp>(
                          expand: true,
                          tabs: [for (final a in apps) SegmentTab(a, _tabLabel(a))],
                          selected: app,
                          onChanged: (a) => ref.read(selectedStatusAppProvider.notifier).set(a),
                        ),
                      ),
                    Expanded(
                      child: _SourceBody(
                        key: ValueKey(app),
                        app: app,
                        onRecheck: _recheck,
                        onOpenApp: () => _openApp(app),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  String _tabLabel(StatusApp a) {
    final name = a == StatusApp.business ? 'WA Business' : 'WhatsApp';
    final count = ref.watch(statusFolderStateProvider(a)).value == StatusFolderState.granted
        ? ref.watch(statusListProvider(a)).value?.length
        : null;
    return count == null ? name : '$name ($count)';
  }
}

class _SourceBody extends ConsumerWidget {
  const _SourceBody({super.key, required this.app, required this.onRecheck, required this.onOpenApp});
  final StatusApp app;
  final VoidCallback onRecheck;
  final VoidCallback onOpenApp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folder = ref.watch(statusFolderStateProvider(app));
    return folder.when(
      loading: () => const SkeletonListLoader(),
      error: (_, _) => ErrorState(message: 'Could not check folder access.', onRetry: onRecheck),
      data: (state) {
        if (state != StatusFolderState.granted) return StatusAccessProblem(app: app, state: state);
        final list = ref.watch(statusListProvider(app));
        return list.when(
          loading: () => const SkeletonListLoader(),
          error: (e, _) =>
              ErrorState(message: e is AppError ? e.message : 'Could not load statuses.', onRetry: onRecheck),
          data: (items) => RefreshIndicator(
            onRefresh: () async {
              // Re-read every source so the other tab's count is fresh too, not only the visible list.
              for (final a in StatusApp.values) {
                ref.invalidate(statusFolderStateProvider(a));
                ref.invalidate(statusListProvider(a));
              }
              await ref.read(statusListProvider(app).future);
            },
            child: _List(app: app, items: items, onRecheck: onRecheck, onOpenApp: onOpenApp),
          ),
        );
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.app, required this.items, required this.onRecheck, required this.onOpenApp});
  final StatusApp app;
  final List<StatusItem> items;
  final VoidCallback onRecheck;
  final VoidCallback onOpenApp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final sorted = [...items]..sort((a, b) => b.modified.compareTo(a.modified));
    final groups = groupStatusesByDay(sorted, now);
    final saved = ref.watch(savedSourceKeysProvider).value ?? const <String>{};
    final recent = sorted.take(12).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
            child: Column(
              children: [
                Icon(Icons.hourglass_empty_rounded, size: 48, color: scheme.outline),
                const SizedBox(height: AppSpacing.md),
                Text('No statuses available yet', style: AppTextStyles.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Open ${app.label} and view some statuses; they appear here automatically.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else ...[
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: recent.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 4),
              itemBuilder: (context, i) {
                final item = recent[i];
                final isSaved = saved.contains(item.sourceKey);
                return Semantics(
                  button: true,
                  label:
                      '${item.kind == MediaKind.video ? 'Video' : 'Photo'} status, ${relativeTime(item.modified, now)}'
                      '${isSaved ? ', saved' : ''}',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => context.push(AppRoutes.statusPreview, extra: StatusViewerArgs(sorted, i)),
                    child: SizedBox(
                      width: 66,
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              RingAvatar(
                                size: 62,
                                seen: isSaved,
                                child: StatusThumb(item: item),
                              ),
                              if (item.kind == MediaKind.video)
                                const Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.black54,
                                    child: Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _short(item.modified, now),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
            child: SectionTitle('Recent Updates', subtitle: 'Grouped by the day they arrived'),
          ),
          RowGroup(
            children: [
              for (final g in groups)
                _GroupRow(
                  app: app,
                  group: g,
                  now: now,
                  savedCount: g.items.where((i) => saved.contains(i.sourceKey)).length,
                ),
            ],
          ),
        ],
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: MissingStatusHelp(app: app, onCheckAgain: onRecheck, onOpenApp: onOpenApp),
        ),
      ],
    );
  }

  static String _short(DateTime t, DateTime now) {
    final d = now.difference(t);
    if (d.inMinutes < 1) return 'Now';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.app, required this.group, required this.now, required this.savedCount});
  final StatusApp app;
  final StatusDayGroup group;
  final DateTime now;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = group.items.length;
    final newest = group.items.first;
    final unsaved = n - savedCount;
    final countLabel = n == 1 ? '1 status' : '$n statuses';
    final day =
        '${group.day.year}-${group.day.month.toString().padLeft(2, '0')}-${group.day.day.toString().padLeft(2, '0')}';
    return Semantics(
      button: true,
      label: '${group.label}, $countLabel, $unsaved not saved',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push('${AppRoutes.source}/${app.key}?day=$day'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          child: Row(
            children: [
              RingAvatar(
                size: 52,
                seen: unsaved == 0,
                child: StatusThumb(item: newest),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.label, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      '${unsaved > 0 ? '$unsaved new' : 'All saved'} · $countLabel · ${relativeTime(newest.modified, now)}',
                      style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
