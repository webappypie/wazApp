// lib/features/create/presentation/create_screen.dart
//
// Entry point for creating content. Only tools that really work are listed.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/media_tile.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/domain/library_models.dart';
import '../../status_maker/domain/status_templates.dart';
import '../../library/presentation/library_actions.dart';
import '../../library/presentation/library_providers.dart';
import '../../library/presentation/saved_screen.dart' show SavedThumb;

/// The Tools tab (design reference: "More Tools"). Only tools that really work are listed; each tile
/// opens the real feature.
class CreateScreen extends ConsumerWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final video = ref.watch(videoEncoderProvider).isSupported;
    final statuses = ref.watch(statusAccessServiceProvider).isSupported;
    Widget grid(List<Widget> tiles) => ToolGrid(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      children: tiles,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Tools'), titleSpacing: AppSpacing.md + 4),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const GroupLabel('Create'),
          grid([
            ToolTile(
              icon: Icons.auto_fix_high_rounded,
              label: 'Status Maker',
              hint: 'Text statuses in English or हिन्दी',
              onTap: () => context.push(AppRoutes.statusMaker),
            ),
            ToolTile(
              icon: Icons.dashboard_customize_rounded,
              label: 'Templates',
              hint: '${kStatusTemplates.length} status designs',
              onTap: () => context.push(AppRoutes.templates),
            ),
            ToolTile(
              icon: Icons.add_photo_alternate_rounded,
              label: 'Import Media',
              hint: 'From Photos or Files',
              onTap: () => showImportSheet(context, ref),
            ),
          ]),
          const GroupLabel('Edit'),
          grid([
            ToolTile(
              icon: Icons.photo_filter_rounded,
              label: 'Photo Editor',
              hint: 'Crop, adjust, filters, text and stickers',
              onTap: () => pickMediaToEdit(context, ref, MediaKind.image),
            ),
            if (video)
              ToolTile(
                icon: Icons.video_settings_rounded,
                label: 'Video Editor',
                hint: 'Trim, crop, mute, text and stickers',
                onTap: () => pickMediaToEdit(context, ref, MediaKind.video),
              ),
            if (video)
              ToolTile(
                icon: Icons.content_cut_rounded,
                label: 'Trim Video',
                hint: 'Cut a video to its best part',
                onTap: () => pickMediaToEdit(context, ref, MediaKind.video),
              ),
          ]),
          const GroupLabel('Organize'),
          grid([
            if (statuses)
              ToolTile(
                icon: Icons.download_for_offline_rounded,
                label: 'Save Statuses',
                hint: 'Browse WhatsApp statuses',
                onTap: () => context.go(AppRoutes.statuses),
              ),
            ToolTile(
              icon: Icons.lock_rounded,
              label: 'Private Folder',
              hint: 'Hide saved media',
              onTap: () => context.push(AppRoutes.private),
            ),
            ToolTile(
              icon: Icons.cleaning_services_rounded,
              label: 'Storage Cleaner',
              hint: 'Large files and duplicates',
              onTap: () => context.push(AppRoutes.storage),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.lg, AppSpacing.md + 4, 0),
            child: Text(
              'Every tool works on this device. Your originals are never changed; edits are saved as new copies.',
              style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets the user choose a photo or video from the library (or import one) and opens its editor.
Future<void> pickMediaToEdit(BuildContext context, WidgetRef ref, MediaKind kind) async {
  final id = await showModalBottomSheet<String>(
    useRootNavigator: true, // above the tab bar, not inside the tab
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _MediaPickerSheet(kind: kind),
  );
  if (id != null && context.mounted) {
    context.push(kind == MediaKind.video ? AppRoutes.videoEditor : AppRoutes.photoEditor, extra: id);
  }
}

class _MediaPickerSheet extends ConsumerWidget {
  const _MediaPickerSheet({required this.kind});
  final MediaKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(libraryItemsProvider);
    final media = (items.value ?? const <SavedMedia>[]).where((m) => m.mediaKind == kind).toList();
    final noun = kind == MediaKind.video ? 'video' : 'photo';
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(child: Text('Choose a $noun', style: AppTextStyles.titleMedium)),
                  TextButton.icon(
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Import'),
                    onPressed: () => showImportSheet(context, ref),
                  ),
                ],
              ),
            ),
            Expanded(
              child: media.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'No ${noun}s yet. Import one, or save a status first.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 110,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                      ),
                      itemCount: media.length,
                      itemBuilder: (context, i) {
                        final m = media[i];
                        return MediaTile(
                          semanticLabel: '$noun ${m.fileName}',
                          isVideo: m.isVideo,
                          duration: m.isVideo ? m.duration : null,
                          onTap: () => Navigator.pop(context, m.id),
                          child: SavedThumb(media: m),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
