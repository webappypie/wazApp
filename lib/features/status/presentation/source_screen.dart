// lib/features/status/presentation/source_screen.dart
//
// Status gallery (design reference: "Contact Status - Gallery") for one WhatsApp source, optionally
// limited to one day group from the Statuses tab: a header with the newest thumbnail, All / Photos /
// Videos pill tabs with real counts, a grid with per-tile select checks, and a bottom bar with
// "Select All" + "Save (n)" or "Save All (n)". The two sources never share a screen state: everything
// here is keyed by [StatusApp].
//
// Statuses are grouped by day, not by contact, because the status folder carries no contact data
// (see status_grouping.dart).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/domain/app_preferences.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/error/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_components.dart';
import '../../../core/widgets/media_tile.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/domain/library_models.dart';
import '../../library/presentation/library_actions.dart';
import '../../permissions/domain/access_models.dart';
import '../../permissions/presentation/widgets/access_card.dart';
import '../domain/status_grouping.dart';
import '../domain/status_models.dart';
import 'status_providers.dart';
import 'widgets/missing_status_help.dart';

class SourceScreen extends ConsumerStatefulWidget {
  const SourceScreen({super.key, required this.app, this.day});

  final StatusApp app;

  /// Only show statuses that arrived on this day (a "Recent Updates" row); null shows all, by day.
  final DateTime? day;

  @override
  ConsumerState<SourceScreen> createState() => _SourceScreenState();
}

class _SourceScreenState extends ConsumerState<SourceScreen> with WidgetsBindingObserver {
  final Set<String> _selected = {};
  bool get _selecting => _selected.isNotEmpty;
  StatusApp get app => widget.app;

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

  /// Re-detect the app and re-check its folder when the user returns (from WhatsApp, Settings, ...).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _recheck();
  }

  void _recheck() {
    ref.invalidate(installedAppsProvider);
    ref.invalidate(statusAccessProvider(app));
    ref.invalidate(statusFolderStateProvider(app));
    ref.invalidate(statusListProvider(app));
  }

  /// Items within this screen's day scope (all items when [SourceScreen.day] is null), newest first.
  List<StatusItem> _scope(List<StatusItem> all) {
    final d = widget.day;
    final out = [
      for (final i in all)
        if (d == null || (i.modified.year == d.year && i.modified.month == d.month && i.modified.day == d.day)) i,
    ];
    out.sort((a, b) => b.modified.compareTo(a.modified));
    return out;
  }

  List<StatusItem> get _items => _scope(ref.read(statusListProvider(app)).value ?? const []);

  String get _title => widget.day == null ? app.label : dayLabel(widget.day!, DateTime.now());

  Future<void> _saveSelected() async {
    final items = _items.where((e) => _selected.contains(e.uri)).toList();
    setState(_selected.clear);
    await saveStatusesFlow(context, ref, items, onViewSaved: () => context.go(AppRoutes.saved));
  }

  Future<void> _openWhatsApp() async {
    final opened = await ref.read(statusAccessServiceProvider).openApp(app);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Could not open ${app.label}.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final installed = ref.watch(installedAppsProvider).value;
    final folder = ref.watch(statusFolderStateProvider(app));
    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: _selecting ? _selectionBar() : _bar(installed?[app] == true),
        body: installed != null && installed[app] != true
            ? _NotInstalled(app: app)
            : folder.when(
                loading: () => const SkeletonGridLoader(),
                error: (_, _) => ErrorState(message: 'Could not check folder access.', onRetry: _recheck),
                data: (state) =>
                    state == StatusFolderState.granted ? _body() : StatusAccessProblem(app: app, state: state),
              ),
      ),
    );
  }

  PreferredSizeWidget _bar(bool installed) {
    final list = ref.watch(statusListProvider(app)).value;
    final items = list == null ? const <StatusItem>[] : _scope(list);
    final n = items.length;
    final count = n == 1 ? '1 status' : '$n statuses';
    return AppBar(
      title: Row(
        children: [
          if (items.isNotEmpty) ...[
            RingAvatar(size: 40, ringWidth: 2, child: StatusThumb(item: items.first)),
            const SizedBox(width: AppSpacing.sm + 2),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                if (list != null)
                  Text(
                    widget.day == null ? count : '${app.label} · $count',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(tooltip: 'Check again', icon: const Icon(Icons.refresh), onPressed: _recheck),
        if (installed)
          IconButton(tooltip: 'Open ${app.label}', icon: const Icon(Icons.open_in_new), onPressed: _openWhatsApp),
      ],
    );
  }

  PreferredSizeWidget _selectionBar() => AppBar(
    leading: IconButton(
      tooltip: 'Cancel selection',
      icon: const Icon(Icons.close),
      onPressed: () => setState(_selected.clear),
    ),
    title: Text('${_selected.length} selected'),
    actions: [
      IconButton(
        tooltip: 'Select all',
        icon: const Icon(Icons.select_all),
        onPressed: () => setState(() => _selected.addAll(_visibleItems().map((e) => e.uri))),
      ),
      IconButton(tooltip: 'Save selected', icon: const Icon(Icons.download_rounded), onPressed: _saveSelected),
    ],
  );

  List<StatusItem> _visibleItems() {
    final kind = ref.read(statusKindFilterProvider);
    return [
      for (final i in _items)
        if (kind == null || i.kind == kind) i,
    ];
  }

  Widget _body() {
    final list = ref.watch(statusListProvider(app));
    final kind = ref.watch(statusKindFilterProvider);
    return list.when(
      loading: () => const SkeletonGridLoader(),
      error: (e, _) {
        final noAccess = e is MediaAccessError && e.failure == MediaFailure.noAccess;
        return ErrorState(
          message: e is AppError ? e.message : 'Could not load statuses.',
          onRetry: _recheck,
          retryLabel: noAccess ? 'Check access' : 'Retry',
        );
      },
      data: (all) {
        final items = _scope(all);
        final groups = groupStatusesByDay(items, DateTime.now(), kind: kind);
        final savedKeys = ref.watch(savedSourceKeysProvider).value ?? const <String>{};
        final photos = items.where((i) => i.kind == MediaKind.image).length;
        final videos = items.length - photos;
        final visible = [for (final g in groups) ...g.items];
        final unsaved = visible.where((i) => !savedKeys.contains(i.sourceKey)).toList();
        // One flat grid inside a single day; day sections when showing everything.
        final sectioned = widget.day == null;
        final scheme = Theme.of(context).colorScheme;
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(statusListProvider(app));
                  await ref.read(statusListProvider(app).future);
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _FilterRow(app: app, all: items.length, photos: photos, videos: videos),
                    ),
                    if (groups.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.xl,
                            AppSpacing.lg,
                            AppSpacing.md,
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.hourglass_empty, size: 48, color: scheme.outline),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                items.isEmpty
                                    ? 'No statuses available yet'
                                    : 'No ${kind == MediaKind.video ? 'videos' : 'photos'}',
                                style: AppTextStyles.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                items.isEmpty
                                    ? '${app.label} has not saved any status media to its folder right now.'
                                    : 'Try another filter.',
                                style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    for (final g in groups) ...[
                      if (sectioned)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.sm,
                            ),
                            child: SectionTitle(
                              g.label,
                              subtitle: g.items.length == 1 ? '1 status' : '${g.items.length} statuses',
                            ),
                          ),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(AppSpacing.md, sectioned ? 0 : AppSpacing.xs, AppSpacing.md, 0),
                        sliver: SliverGrid.builder(
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: ref.watch(mediaGridSizeProvider).maxTileExtent,
                            mainAxisSpacing: AppSpacing.sm,
                            crossAxisSpacing: AppSpacing.sm,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: g.items.length,
                          itemBuilder: (context, i) => _tile(g.items[i], savedKeys, visible),
                        ),
                      ),
                    ],
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: MissingStatusHelp(app: app, onCheckAgain: _recheck, onOpenApp: _openWhatsApp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (visible.isNotEmpty) _saveBar(visible, unsaved),
          ],
        );
      },
    );
  }

  /// Bottom bar: "Save All (n)" for everything not yet saved, or "Select All" + "Save (k)" while selecting.
  Widget _saveBar(List<StatusItem> visible, List<StatusItem> unsaved) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        child: _selecting
            ? Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52), shape: const StadiumBorder()),
                    onPressed: () => setState(() => _selected.addAll(visible.map((e) => e.uri))),
                    icon: const Icon(Icons.done_all, size: 18),
                    label: const Text('Select All'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: GradientButton(
                      label: 'Save (${_selected.length})',
                      icon: Icons.download_rounded,
                      onPressed: _saveSelected,
                    ),
                  ),
                ],
              )
            : GradientButton(
                label: unsaved.isEmpty ? 'All saved' : 'Save All (${unsaved.length})',
                icon: unsaved.isEmpty ? Icons.check_rounded : Icons.download_rounded,
                onPressed: unsaved.isEmpty
                    ? null
                    : () => saveStatusesFlow(context, ref, unsaved, onViewSaved: () => context.go(AppRoutes.saved)),
              ),
      ),
    );
  }

  Widget _tile(StatusItem item, Set<String> savedKeys, List<StatusItem> visible) {
    final isSaved = savedKeys.contains(item.sourceKey);
    void toggle() =>
        setState(() => _selected.contains(item.uri) ? _selected.remove(item.uri) : _selected.add(item.uri));
    return MediaTile(
      semanticLabel: '${item.kind.name} status, ${isSaved ? 'already saved' : 'not saved'}',
      isVideo: item.kind == MediaKind.video,
      selected: _selected.contains(item.uri),
      saved: isSaved,
      onToggleSelect: toggle,
      onTap: () {
        if (_selecting) {
          toggle();
        } else {
          context.push(AppRoutes.statusPreview, extra: StatusViewerArgs(visible, visible.indexOf(item)));
        }
      },
      onLongPress: toggle,
      child: StatusThumb(item: item),
    );
  }
}

class _FilterRow extends ConsumerWidget {
  const _FilterRow({required this.app, required this.all, required this.photos, required this.videos});
  final StatusApp app;
  final int all;
  final int photos;
  final int videos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(statusKindFilterProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: SegmentTabs<MediaKind?>(
          tabs: [
            SegmentTab(null, 'All ($all)'),
            SegmentTab(MediaKind.image, 'Photos ($photos)'),
            SegmentTab(MediaKind.video, 'Videos ($videos)'),
          ],
          selected: kind,
          onChanged: (v) => ref.read(statusKindFilterProvider.notifier).set(v),
        ),
      ),
    );
  }
}

/// Thumbnail of a status (cached, decoded natively).
class StatusThumb extends ConsumerWidget {
  const StatusThumb({super.key, required this.item});
  final StatusItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumb = ref.watch(statusThumbnailProvider(item));
    return thumb.when(
      data: (bytes) => bytes == null
          ? const Center(child: Icon(Icons.broken_image_outlined))
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined)),
            ),
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }
}

/// Folder-access problem, explained separately from "status not downloaded yet".
class StatusAccessProblem extends ConsumerWidget {
  const StatusAccessProblem({super.key, required this.app, required this.state});
  final StatusApp app;
  final StatusFolderState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = AccessItem.forStatusApp(app);
    final status = switch (state) {
      StatusFolderState.notConfigured => AccessStatus.notRequested,
      StatusFolderState.revoked => AccessStatus.revoked,
      StatusFolderState.folderMissing => AccessStatus.folderMissing,
      StatusFolderState.granted => AccessStatus.granted,
    };
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        Entrance(child: AccessCard(snapshot: AccessSnapshot(item, status))),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'This is about permission to read ${app.label}\'s status folder. It is separate from statuses that '
            '${app.label} has not downloaded yet.',
            style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _NotInstalled extends ConsumerWidget {
  const _NotInstalled({required this.app});
  final StatusApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmptyState(
    icon: Icons.apps_outlined,
    title: '${app.label} is not installed',
    body: 'Install ${app.label} to browse its statuses here.',
    action: FilledButton(onPressed: () => context.go(AppRoutes.home), child: const Text('Back to Home')),
  );
}

/// Hero accent of a source, shared by Home cards and this screen.
Gradient sourceGradient(BuildContext context, StatusApp app) =>
    app == StatusApp.business ? context.waz.heroGradientAlt : context.waz.heroGradient;
