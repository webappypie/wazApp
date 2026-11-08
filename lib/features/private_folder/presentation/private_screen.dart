// lib/features/private_folder/presentation/private_screen.dart
//
// The Private Folder (design reference: "Private Folder - Lock" and "Private Folder - Media").
// Honest about what it is: a hidden, optionally device-locked area of WazApp's private storage -
// NOT encrypted. The lock uses the phone's own authentication (fingerprint, face, PIN, pattern or
// password); WazApp keeps no separate PIN, so there is nothing to forget or to recover.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/domain/app_preferences.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/media_tile.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/domain/library_models.dart';
import '../../library/presentation/library_actions.dart';
import '../../library/presentation/library_providers.dart';
import '../../library/presentation/saved_screen.dart' show SavedThumb, ViewerArgs;
import 'private_providers.dart';

class PrivateScreen extends ConsumerStatefulWidget {
  const PrivateScreen({super.key});

  @override
  ConsumerState<PrivateScreen> createState() => _PrivateScreenState();
}

class _PrivateScreenState extends ConsumerState<PrivateScreen> {
  final Set<String> _selected = {};
  bool _unlocking = false;
  String? _message;
  bool _protectionUnavailable = false;
  bool _autoPrompted = false;

  /// Chosen tab; null until the user picks one (then Photos, or Videos when there are only videos).
  MediaKind? _picked;

  bool get _selecting => _selected.isNotEmpty;

  Future<void> _unlock() async {
    if (_unlocking) return;
    setState(() {
      _unlocking = true;
      _message = null;
    });
    final r = await ref.read(privateSessionProvider.notifier).unlock();
    if (!mounted) return;
    setState(() {
      _unlocking = false;
      _protectionUnavailable = r == UnlockResult.protectionUnavailable;
      if (r == UnlockResult.cancelled) _message = 'Not unlocked. Try again when you are ready.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(privateSessionProvider);
    if (access == PrivateAccess.locked) {
      if (!_autoPrompted) {
        _autoPrompted = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _unlock();
        });
      }
      _selected.clear();
      return _lockedScaffold();
    }
    return _unlockedScaffold();
  }

  Widget _lockedScaffold() {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Private Folder')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(gradient: context.waz.brandGradient, shape: BoxShape.circle),
                child: const Icon(Icons.lock_rounded, size: 44, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Private Folder is locked', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Use your fingerprint, face, PIN, pattern or password to open it.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _message!,
                  style: AppTextStyles.bodyMedium.copyWith(color: scheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                button: true,
                label: 'Unlock',
                excludeSemantics: true,
                child: Material(
                  color: scheme.primary.withValues(alpha: 0.12),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _unlocking ? null : _unlock,
                    child: SizedBox.square(
                      dimension: 80,
                      child: _unlocking
                          ? const Padding(padding: EdgeInsets.all(26), child: CircularProgressIndicator(strokeWidth: 3))
                          : Icon(Icons.fingerprint_rounded, size: 52, color: scheme.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                icon: const Icon(Icons.lock_open),
                label: const Text('Unlock'),
                onPressed: _unlocking ? null : _unlock,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unlockedScaffold() {
    final items = ref.watch(privateItemsProvider);
    final lockEnabled = ref.watch(privateLockSettingProvider).value ?? false;
    final all = items.value ?? const <SavedMedia>[];
    final photos = all.where((m) => m.mediaKind == MediaKind.image).length;
    final videos = all.length - photos;
    final kind = _picked ?? (photos == 0 && videos > 0 ? MediaKind.video : MediaKind.image);
    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: _selecting ? _selectionBar(all, kind) : _normalBar(lockEnabled),
        floatingActionButton: _selecting
            ? null
            : FloatingActionButton(
                tooltip: 'Add from Saved',
                onPressed: () => _addFromSaved(context),
                child: const Icon(Icons.add_rounded, size: 30),
              ),
        body: Column(
          children: [
            _InfoBanner(
              lockEnabled: lockEnabled,
              protectionUnavailable: _protectionUnavailable,
              onOpenSettings: () => context.push(AppRoutes.appLock),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SegmentTabs<MediaKind>(
                  tabs: [
                    SegmentTab(MediaKind.image, 'Photos ($photos)'),
                    SegmentTab(MediaKind.video, 'Videos ($videos)'),
                  ],
                  selected: kind,
                  onChanged: (k) => setState(() => _picked = k),
                ),
              ),
            ),
            Expanded(
              child: items.when(
                loading: () => const SkeletonGridLoader(),
                error: (e, _) => ErrorState(
                  message: 'Could not load the Private Folder.',
                  onRetry: () => ref.invalidate(privateItemsProvider),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return EmptyState(
                      icon: Icons.enhanced_encryption_outlined,
                      title: 'Nothing here yet',
                      body:
                          'Tap + to move photos or videos from Saved. They will be hidden from Saved and from the '
                          'Storage Manager lists.',
                      action: OutlinedButton(
                        onPressed: () => _addFromSaved(context),
                        child: const Text('Add from Saved'),
                      ),
                    );
                  }
                  final shown = [
                    for (final m in list)
                      if (m.mediaKind == kind) m,
                  ];
                  if (shown.isEmpty) {
                    return EmptyState(
                      icon: kind == MediaKind.video ? Icons.videocam_off_outlined : Icons.image_not_supported_outlined,
                      title: kind == MediaKind.video ? 'No private videos' : 'No private photos',
                      body: 'Switch tabs, or tap + to add some from Saved.',
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 96),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: ref.watch(mediaGridSizeProvider).maxTileExtent,
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (context, i) => _tile(shown, i),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addFromSaved(BuildContext context) async {
    final ids = await showModalBottomSheet<List<String>>(
      useRootNavigator: true, // above the tab bar, not inside the tab
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddFromSavedSheet(),
    );
    if (ids == null || ids.isEmpty || !context.mounted) return;
    await moveToPrivateFlow(context, ref, ids);
  }

  PreferredSizeWidget _normalBar(bool lockEnabled) => AppBar(
    title: const Text('Private Folder'),
    actions: [
      IconButton(
        tooltip: lockEnabled ? 'Lock now' : 'Lock settings',
        icon: Icon(lockEnabled ? Icons.lock : Icons.lock_open_outlined),
        onPressed: lockEnabled
            ? () => ref.read(privateSessionProvider.notifier).lock()
            : () => context.push(AppRoutes.appLock),
      ),
    ],
  );

  PreferredSizeWidget _selectionBar(List<SavedMedia> all, MediaKind kind) {
    final chosen = all.where((m) => _selected.contains(m.id)).toList();
    final canExport = ref.read(statusAccessServiceProvider).isSupported;
    return AppBar(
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
          onPressed: () => setState(() => _selected.addAll(all.where((m) => m.mediaKind == kind).map((m) => m.id))),
        ),
        IconButton(
          tooltip: 'Move back to Saved',
          icon: const Icon(Icons.lock_open),
          onPressed: () async {
            final r = await restoreFromPrivateFlow(context, ref, _selected.toList());
            if (r != null && mounted) setState(_selected.clear);
          },
        ),
        PopupMenuButton<String>(
          tooltip: 'More actions',
          onSelected: (v) async {
            if (v == 'share') {
              await shareMedia(context, chosen);
            } else if (v == 'gallery') {
              await exportFlow(context, ref, chosen);
            } else if (v == 'delete') {
              final r = await deleteFlow(context, ref, _selected.toList());
              if (r != null && mounted) setState(_selected.clear);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'share', child: Text('Share…')),
            if (canExport) const PopupMenuItem(value: 'gallery', child: Text('Save a copy to gallery')),
            const PopupMenuItem(value: 'delete', child: Text('Delete…')),
          ],
        ),
      ],
    );
  }

  Widget _tile(List<SavedMedia> items, int i) {
    final m = items[i];
    return MediaTile(
      semanticLabel: 'private ${m.kind} ${m.fileName}',
      isVideo: m.isVideo,
      duration: m.isVideo ? m.duration : null,
      selectionMode: _selecting,
      selected: _selected.contains(m.id),
      onTap: () {
        if (_selecting) {
          setState(() => _selected.contains(m.id) ? _selected.remove(m.id) : _selected.add(m.id));
        } else {
          context.push(
            AppRoutes.viewer,
            extra: ViewerArgs(ids: [for (final x in items) x.id], index: i),
          );
        }
      },
      onLongPress: () => setState(() => _selected.add(m.id)),
      child: SavedThumb(media: m),
    );
  }
}

/// Multi-select sheet over the normal library; returns the ids to move into the Private Folder.
class _AddFromSavedSheet extends ConsumerStatefulWidget {
  const _AddFromSavedSheet();

  @override
  ConsumerState<_AddFromSavedSheet> createState() => _AddFromSavedSheetState();
}

class _AddFromSavedSheetState extends ConsumerState<_AddFromSavedSheet> {
  final Set<String> _picked = {};

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(libraryItemsProvider).value ?? const <SavedMedia>[];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text('Move to Private Folder', style: AppTextStyles.titleMedium),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Your Saved library is empty. Save a status or import media first.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 110,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final m = items[i];
                        final on = _picked.contains(m.id);
                        return MediaTile(
                          semanticLabel: '${m.kind} ${m.fileName}',
                          isVideo: m.isVideo,
                          duration: m.isVideo ? m.duration : null,
                          selectionMode: true,
                          selected: on,
                          onTap: () => setState(() => on ? _picked.remove(m.id) : _picked.add(m.id)),
                          child: SavedThumb(media: m),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: GradientButton(
                label: _picked.isEmpty ? 'Select items to move' : 'Move ${_picked.length} to Private Folder',
                icon: Icons.lock_rounded,
                onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked.toList()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Always-visible, plain-language statement of what the Private Folder does and does not do.
class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.lockEnabled, required this.protectionUnavailable, required this.onOpenSettings});
  final bool lockEnabled;
  final bool protectionUnavailable;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String headline;
    final String body;
    final bool warn;
    if (protectionUnavailable) {
      headline = 'Not protected right now';
      body =
          'The device lock is switched on in WazApp, but this phone has no screen lock set up, so nothing '
          'can ask you to authenticate. Set a PIN, pattern or password in your phone settings.';
      warn = true;
    } else if (lockEnabled) {
      headline = 'Locked with your device authentication';
      body =
          'Hidden from Saved and storage lists. Files are stored privately on this phone but are not encrypted, '
          'and they are deleted if you uninstall WazApp.';
      warn = false;
    } else {
      headline = 'Hidden, but not locked';
      body =
          'Anyone who opens WazApp can see these items. Turn on App Lock to require your fingerprint, face, PIN, '
          'pattern or password. Files are not encrypted and are deleted if you uninstall WazApp.';
      warn = true;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 0),
      child: Container(
        decoration: BoxDecoration(
          color: warn ? scheme.errorContainer.withValues(alpha: 0.45) : scheme.primaryContainer.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm + 4, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
        child: Row(
          children: [
            Icon(warn ? Icons.info_outline : Icons.lock, color: warn ? scheme.error : scheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(headline, style: AppTextStyles.labelLarge),
                  Text(body, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            if (!lockEnabled || protectionUnavailable)
              TextButton(onPressed: onOpenSettings, child: const Text('Settings')),
          ],
        ),
      ),
    );
  }
}
