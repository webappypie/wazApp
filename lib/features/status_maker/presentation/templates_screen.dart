// lib/features/status_maker/presentation/templates_screen.dart
//
// Status templates gallery (design reference: "Status Templates"): category pills and a two-column grid
// of the real templates, each previewed with the same painter as the exported image.
// Tapping a template opens the Status Maker with it, or returns it to the maker that opened this screen.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';
import '../domain/status_templates.dart';
import 'status_maker_screen.dart' show TemplatePreview;

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key, this.pickMode = false});

  /// Opened from the Status Maker: return the chosen template id instead of opening a new maker.
  final bool pickMode;

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final categories = <String>[];
    for (final t in kStatusTemplates) {
      if (!categories.contains(t.category)) categories.add(t.category);
    }
    final shown = [
      for (final t in kStatusTemplates)
        if (_category == null || t.category == _category) t,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SegmentTabs<String?>(
                tabs: [const SegmentTab(null, 'All'), for (final c in categories) SegmentTab(c, c)],
                selected: _category,
                onChanged: (c) => setState(() => _category = c),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: AppSpacing.sm + 4,
                crossAxisSpacing: AppSpacing.sm + 4,
                childAspectRatio: 9 / 13,
              ),
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final t = shown[i];
                return Semantics(
                  button: true,
                  label: '${t.name} template, ${t.category}',
                  excludeSemantics: true,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        if (widget.pickMode) {
                          context.pop(t.id);
                        } else {
                          context.push(AppRoutes.statusMaker, extra: t.id);
                        }
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          boxShadow: context.waz.softShadow,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              child: TemplatePreview(template: t, text: sampleFor(t, StatusLanguage.english)),
                            ),
                            Positioned(
                              left: AppSpacing.sm,
                              bottom: AppSpacing.sm,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text(t.name, style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
