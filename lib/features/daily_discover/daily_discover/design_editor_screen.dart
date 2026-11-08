// lib/features/daily_discover/daily_discover/design_editor_screen.dart
//
// Preview and personalise a Daily Discover status: switch language (Hindi/English), cycle ready-made
// messages, edit greeting and message, add "From <name>", change the design, then Save (to the WazApp
// library) or Share (system share sheet → WhatsApp / WhatsApp Business). The PNG is rendered on the device.
// No ads are shown on this screen and nothing here triggers one (see AD_PLACEMENT_MAP.md).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/error/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../../library/presentation/library_actions.dart' show shareMedia;
import '../content_cache/content_store.dart';
import '../festival_wishes/wishes.dart';
import '../status_templates/design_preview.dart';
import '../status_templates/design_renderer.dart';
import '../status_templates/design_spec.dart';
import 'discover_providers.dart';

/// One selectable ready-made text.
class EditorMessage {
  const EditorMessage({required this.id, required this.text});

  /// Wish/quote id for favourites; empty for generated text (weather, events).
  final String id;
  final BilingualText text;
}

class DesignEditorArgs {
  const DesignEditorArgs({
    required this.title,
    required this.designs,
    required this.heading,
    required this.messages,
    this.initialDesignId,
    this.initialMessage = 0,
    this.lang = ContentLang.en,
    this.footer = '',
    this.savedKind,
    this.allowSignature = true,
  });

  final String title;

  /// Designs the user can switch between (first = default).
  final List<DesignSpec> designs;
  final BilingualText heading;
  final List<EditorMessage> messages;
  final String? initialDesignId;
  final int initialMessage;
  final ContentLang lang;

  /// Fixed small print (data attribution for weather, source for events). Not editable.
  final String footer;

  /// Set for wishes and quotes (enables favourites / recently viewed).
  final SavedKind? savedKind;
  final bool allowSignature;
}

class DesignEditorScreen extends ConsumerStatefulWidget {
  const DesignEditorScreen({super.key, required this.args});
  final DesignEditorArgs args;

  @override
  ConsumerState<DesignEditorScreen> createState() => _DesignEditorScreenState();
}

class _DesignEditorScreenState extends ConsumerState<DesignEditorScreen> {
  late DesignSpec _spec;
  late ContentLang _lang;
  late int _msg;
  late final TextEditingController _heading;
  late final TextEditingController _message;
  final _signature = TextEditingController();
  bool _busy = false;
  bool? _favourite;

  DesignEditorArgs get a => widget.args;

  @override
  void initState() {
    super.initState();
    _spec = a.designs.firstWhere((d) => d.id == a.initialDesignId, orElse: () => a.designs.first);
    _lang = a.lang;
    _msg = a.messages.isEmpty ? 0 : a.initialMessage.clamp(0, a.messages.length - 1);
    _heading = TextEditingController(text: a.heading.of(_lang));
    _message = TextEditingController(text: a.messages.isEmpty ? '' : a.messages[_msg].text.of(_lang));
    _heading.addListener(_changed);
    _message.addListener(_changed);
    _signature.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordView());
  }

  @override
  void dispose() {
    _heading.dispose();
    _message.dispose();
    _signature.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  SavedDesignRef? get _ref {
    if (a.savedKind == null || a.messages.isEmpty || a.messages[_msg].id.isEmpty) return null;
    return SavedDesignRef(a.savedKind!, a.messages[_msg].id, _spec.id);
  }

  Future<void> _recordView() async {
    final r = _ref;
    if (r == null) return;
    final col = ref.read(userCollectionsProvider);
    await col.addRecent(r);
    final fav = await col.isFavourite(r);
    ref.invalidate(recentProvider);
    if (mounted) setState(() => _favourite = fav);
  }

  bool _isPreset(String text, BilingualText? b) => b != null && (text.trim() == b.en || text.trim() == b.hi);

  void _setLang(ContentLang l) {
    setState(() {
      // Swap only texts the user has not edited.
      if (_isPreset(_heading.text, a.heading)) _heading.text = a.heading.of(l);
      if (a.messages.isNotEmpty && _isPreset(_message.text, a.messages[_msg].text)) _message.text = a.messages[_msg].text.of(l);
      _lang = l;
    });
  }

  void _nextMessage(int delta) {
    if (a.messages.length < 2) return;
    setState(() {
      _msg = (_msg + delta) % a.messages.length;
      if (_msg < 0) _msg += a.messages.length;
      _message.text = a.messages[_msg].text.of(_lang);
    });
    _recordView();
  }

  void _pickDesign(DesignSpec s) {
    setState(() => _spec = s);
    _recordView();
  }

  DesignContent get _content => DesignContent(
        heading: _heading.text,
        message: _message.text,
        signature: _signature.text.trim().isEmpty ? '' : '— ${_signature.text.trim()}',
        footer: a.footer,
      );

  Future<void> _toggleFavourite() async {
    final r = _ref;
    if (r == null) return;
    final on = await ref.read(userCollectionsProvider).toggleFavourite(r);
    ref.invalidate(favouritesProvider);
    if (!mounted) return;
    setState(() => _favourite = on);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(on ? 'Added to favourites' : 'Removed from favourites')));
  }

  Future<void> _save({required bool share}) async {
    if (_busy) return;
    if (_content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a greeting or message first.')));
      return;
    }
    setState(() => _busy = true);
    try {
      final saved = await ref.read(designExportServiceProvider).export(_spec, _content);
      if (!mounted) return;
      final router = GoRouter.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Saved to your library'),
          action: SnackBarAction(label: 'View', onPressed: () => router.go(AppRoutes.saved)),
          persist: false,
        ));
      if (share) await shareMedia(context, [saved]);
    } on AppError catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Could not save'),
          content: Text(e.message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _save(share: share);
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canFav = _ref != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (canFav)
            IconButton(
              tooltip: _favourite == true ? 'Remove from favourites' : 'Add to favourites',
              onPressed: _favourite == null ? null : _toggleFavourite,
              icon: Icon(_favourite == true ? Icons.favorite : Icons.favorite_border,
                  color: _favourite == true ? const Color(0xFFE53935) : null),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.48),
                      child: DesignPreview(spec: _spec, content: _content, radius: 18),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: SegmentTabs<ContentLang>(
                          padding: EdgeInsets.zero,
                          tabs: [for (final l in ContentLang.values) SegmentTab(l, l.label)],
                          selected: _lang,
                          onChanged: _setLang,
                        ),
                      ),
                      if (a.messages.length > 1) ...[
                        IconButton(tooltip: 'Previous message', onPressed: () => _nextMessage(-1), icon: const Icon(Icons.chevron_left)),
                        Text('${_msg + 1}/${a.messages.length}', style: AppTextStyles.labelMedium),
                        IconButton(tooltip: 'Next message', onPressed: () => _nextMessage(1), icon: const Icon(Icons.chevron_right)),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Design', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: a.designs.length,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        final d = a.designs[i];
                        final on = d.id == _spec.id;
                        return Semantics(
                          button: true,
                          selected: on,
                          label: '${d.name} design',
                          child: GestureDetector(
                            onTap: () => _pickDesign(d),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: on ? scheme.primary : Colors.transparent, width: 2.5),
                              ),
                              child: ExcludeSemantics(
                                child: DesignPreview(spec: d, content: DesignContent(heading: a.heading.of(_lang)), radius: 9),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _heading,
                    maxLength: kMaxHeadingChars,
                    decoration: const InputDecoration(labelText: 'Greeting / title', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _message,
                    maxLength: kMaxMessageChars,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Message', border: OutlineInputBorder()),
                  ),
                  if (a.allowSignature) ...[
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _signature,
                      maxLength: kMaxSignatureChars,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Your name (optional)',
                        hintText: 'Shown as “— Your name”',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  if (a.footer.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text('The image includes: ${a.footer}',
                          style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _save(share: false),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Save'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: GradientButton(
                      label: 'Share',
                      icon: Icons.share_rounded,
                      loading: _busy,
                      onPressed: _busy ? null : () => _save(share: true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
