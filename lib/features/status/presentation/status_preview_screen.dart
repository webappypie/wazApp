// lib/features/status/presentation/status_preview_screen.dart
//
// Full-screen status viewer (design reference: "Status Viewer (Photo / Video)"). Swipes through the
// statuses of the group it was opened from; a top bar with the source and time, a vertical action rail
// (play/pause for videos, share, favourite, save) and a thumbnail strip of the group.
// Images use a large native thumbnail; videos stream the SAF document. Nothing is saved unless the
// user taps Save or the heart (which saves and marks it as a favourite).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/tokens.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/domain/library_models.dart';
import '../../library/presentation/library_actions.dart';
import '../domain/status_grouping.dart';
import '../domain/status_models.dart';
import 'source_screen.dart' show StatusThumb;
import 'status_providers.dart';

/// Route argument: the statuses to swipe through and the one to start at.
class StatusViewerArgs {
  const StatusViewerArgs(this.items, this.index);
  final List<StatusItem> items;
  final int index;
}

class StatusPreviewScreen extends ConsumerStatefulWidget {
  const StatusPreviewScreen({super.key, required this.item, this.group});

  final StatusItem item;

  /// The statuses around [item] (same source); defaults to just [item].
  final List<StatusItem>? group;

  @override
  ConsumerState<StatusPreviewScreen> createState() => _StatusPreviewScreenState();
}

class _StatusPreviewScreenState extends ConsumerState<StatusPreviewScreen> {
  late final List<StatusItem> _items = (widget.group == null || widget.group!.isEmpty) ? [widget.item] : widget.group!;
  late int _index = _items.indexOf(widget.item).clamp(0, _items.length - 1);
  late final PageController _pages = PageController(initialPage: _index);
  final ScrollController _strip = ScrollController();

  VideoPlayerController? _video;
  bool _videoFailed = false;
  bool _busy = false;
  int _videoToken = 0;

  StatusItem get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _loadVideoFor(_index);
  }

  Future<void> _loadVideoFor(int index) async {
    final token = ++_videoToken;
    final old = _video;
    setState(() {
      _video = null;
      _videoFailed = false;
    });
    await old?.dispose();
    final item = _items[index];
    if (item.kind != MediaKind.video) return;
    final c = VideoPlayerController.contentUri(Uri.parse(item.uri));
    try {
      await c.initialize();
      await c.setLooping(true);
      if (!mounted || token != _videoToken) {
        await c.dispose();
        return;
      }
      setState(() => _video = c);
      await c.play();
    } catch (_) {
      await c.dispose();
      if (mounted && token == _videoToken) setState(() => _videoFailed = true);
    }
  }

  void _onPage(int i) {
    setState(() => _index = i);
    _loadVideoFor(i);
    if (_strip.hasClients) {
      final target = (i * 56.0 - 120).clamp(0.0, _strip.position.maxScrollExtent);
      _strip.animateTo(target, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _videoToken++;
    _video?.dispose();
    _pages.dispose();
    _strip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _current;
    final saved = ref.watch(savedSourceKeysProvider).value?.contains(item.sourceKey) ?? false;
    final favourite = ref.watch(favouriteSourceKeysProvider).value?.contains(item.sourceKey) ?? false;
    final now = DateTime.now();
    final video = _video;
    final isVideo = item.kind == MediaKind.video;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: _items.length,
            onPageChanged: _onPage,
            itemBuilder: (context, i) => i == _index ? _content(_items[i]) : _ImagePage(item: _items[i]),
          ),
          // Top bar
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xB3000000), Color(0x00000000)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
                  child: Row(
                    children: [
                      const BackButton(color: Colors.white),
                      RingAvatar(
                        size: 40,
                        ringWidth: 2,
                        seen: saved,
                        child: StatusThumb(item: item),
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.app.label,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${dayLabel(item.modified, now)}, ${clockTime(item.modified)}'
                              '${_items.length > 1 ? '  ·  ${_index + 1} of ${_items.length}' : ''}',
                              style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Action rail
          Positioned(
            right: AppSpacing.sm + 4,
            bottom: (_items.length > 1 ? 96 : 24) + MediaQuery.paddingOf(context).bottom,
            child: Column(
              children: [
                if (isVideo && video != null)
                  _RailButton(
                    icon: video.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    label: video.value.isPlaying ? 'Pause' : 'Play',
                    onTap: () => setState(() => video.value.isPlaying ? video.pause() : video.play()),
                  ),
                _RailButton(
                  icon: Icons.reply_rounded,
                  mirror: true,
                  label: 'Share',
                  onTap: _busy ? null : () => _run(() => shareStatusFlow(context, ref, item)),
                ),
                _RailButton(
                  icon: favourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  label: favourite ? 'In favourites' : 'Save to favourites',
                  color: favourite ? const Color(0xFFFF4D6D) : null,
                  onTap: _busy || favourite ? null : () => _run(() => favouriteStatusFlow(context, ref, item)),
                ),
                _RailButton(
                  icon: saved ? Icons.check_rounded : Icons.download_rounded,
                  label: saved ? 'Already saved' : 'Save',
                  filled: true,
                  onTap: saved || _busy
                      ? null
                      : () => _run(() async {
                          // No interstitial here: the preview may be playing a video.
                          await saveStatusesFlow(
                            context,
                            ref,
                            [item],
                            onViewSaved: () => context.go(AppRoutes.saved),
                            allowInterstitial: false,
                          );
                        }),
                ),
              ],
            ),
          ),
          // Thumbnail strip of the group
          if (_items.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 72,
                  child: ListView.separated(
                    controller: _strip,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    itemCount: _items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final on = i == _index;
                      return Semantics(
                        button: true,
                        selected: on,
                        label: 'Status ${i + 1} of ${_items.length}',
                        excludeSemantics: true,
                        child: GestureDetector(
                          onTap: () => _pages.jumpToPage(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(color: on ? kBrandAccent : Colors.white24, width: on ? 2.5 : 1),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: StatusThumb(item: _items[i]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(StatusItem item) {
    if (item.kind == MediaKind.video) {
      if (_videoFailed) {
        return const Center(
          child: Text('This video cannot be played.', style: TextStyle(color: Colors.white)),
        );
      }
      final c = _video;
      if (c == null) return const Center(child: CircularProgressIndicator());
      return Center(
        child: GestureDetector(
          onTap: () => setState(() => c.value.isPlaying ? c.pause() : c.play()),
          child: AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
        ),
      );
    }
    return _ImagePage(item: item);
  }
}

class _ImagePage extends ConsumerWidget {
  const _ImagePage({required this.item});
  final StatusItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (item.kind == MediaKind.video) {
      // Neighbouring video pages show their poster frame until they become current.
      return Center(
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: StatusThumb(item: item),
        ),
      );
    }
    final bytes = ref.watch(_largeImageProvider(item));
    const failed = Center(
      child: Text('This image cannot be shown.', style: TextStyle(color: Colors.white)),
    );
    return bytes.when(
      data: (b) => b == null
          ? failed
          : InteractiveViewer(
              child: Center(
                child: Image.memory(
                  b,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 48, color: Colors.white),
                ),
              ),
            ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => failed,
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.color,
    this.mirror = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final Color? color;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    Widget glyph = Icon(icon, color: color ?? Colors.white, size: 26);
    if (mirror) glyph = Transform.flip(flipX: true, child: glyph);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm + 4),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: Material(
            color: filled ? kBrandGreen : Colors.black.withValues(alpha: 0.38),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(dimension: 52, child: Center(child: glyph)),
            ),
          ),
        ),
      ),
    );
  }
}

final _largeImageProvider = FutureProvider.autoDispose.family((ref, StatusItem item) {
  return ref.watch(mediaToolsProvider).thumbnail(item.uri, item.kind, size: 1600);
});
