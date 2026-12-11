// lib/integrations/wapcentral/promo/promo_card.dart
//
// Promotion card for Home and the Promotions page. Renders nothing (zero height) unless WAPCentral
// returned a valid, signed campaign. Labelled with the campaign's sponsor label; the impression counts
// only when at least half the card is visible.
// Not for use in the Private Folder, viewer, editors, permission setup or next to destructive actions.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wap_promo_sdk/wap_promo_sdk.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import 'promo_controller.dart';

class PromoCard extends ConsumerStatefulWidget {
  const PromoCard({super.key, this.padding = EdgeInsets.zero, this.large = false});

  /// Applied only while a campaign is showing.
  final EdgeInsets padding;

  /// Promotions page: a bigger hero image above the text.
  final bool large;

  @override
  ConsumerState<PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends ConsumerState<PromoCard> {
  String? _countedFor;

  Future<void> _open(PromoPayload p) async {
    ref.read(promoControllerProvider.notifier).recordClick(p);
    final uri = PromoController.safeDestination(p);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(promoControllerProvider);
    if (p == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final image = Uri.tryParse(p.imageUrl ?? '');
    final hasImage = image != null && image.scheme == 'https';
    final sponsor = (p.sponsorLabel ?? '').isEmpty ? 'Promotion' : p.sponsorLabel!;
    final cta = (p.ctaText ?? '').isEmpty ? 'Open' : p.ctaText!;
    final radius = BorderRadius.circular(AppRadius.lg);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sponsor, style: AppTextStyles.labelSmall.copyWith(color: scheme.onSurfaceVariant)),
        Text(
          p.title!,
          style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
          maxLines: widget.large ? 2 : 1,
          overflow: TextOverflow.ellipsis,
        ),
        if ((p.description ?? '').isNotEmpty)
          Text(
            p.description!,
            style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
            maxLines: widget.large ? 4 : 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
    final ctaPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Text(cta, style: AppTextStyles.labelMedium.copyWith(color: scheme.onPrimary)),
    );

    // Home: campaigns with an animated banner (designed in WAPCentral) show it; the rest keep the
    // compact card. The Promotions page keeps its large hero layout.
    final spec = widget.large ? null : p.bannerSpec;
    if (spec != null) {
      return _tracked(
        p,
        WapAnimatedPromoBanner(
          key: const Key('promo_banner'),
          promo: p,
          spec: spec,
          margin: EdgeInsets.zero,
          onTap: () => _open(p),
        ),
      );
    }

    return _tracked(
      p,
      Material(
        color: AppColors.card(context),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            boxShadow: context.waz.softShadow,
          ),
          child: InkWell(
            onTap: () => _open(p),
            child: Semantics(
              button: true,
              label: [
                p.sponsorLabel ?? 'Promotion',
                p.title,
                p.description,
                p.ctaText,
              ].whereType<String>().where((e) => e.isNotEmpty).join('. '),
              child: ExcludeSemantics(
                child: widget.large
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasImage)
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.network(
                                image.toString(),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => ColoredBox(color: scheme.surfaceContainerHighest),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                text,
                                const SizedBox(height: AppSpacing.sm + 4),
                                ctaPill,
                              ],
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm + 4),
                        child: Row(
                          children: [
                            if (hasImage) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: Image.network(
                                  image.toString(),
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const SizedBox(width: 56),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 4),
                            ],
                            Expanded(child: text),
                            const SizedBox(width: AppSpacing.sm),
                            ctaPill,
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Applies the padding and counts the impression once at least half is visible.
  Widget _tracked(PromoPayload p, Widget child) {
    return Padding(
      padding: widget.padding,
      child: VisibilityDetector(
        key: ValueKey('promo_${p.campaignId}'),
        onVisibilityChanged: (info) {
          if (info.visibleFraction >= 0.5 && _countedFor != p.campaignId) {
            _countedFor = p.campaignId;
            ref.read(promoControllerProvider.notifier).recordImpression(p);
          }
        },
        child: child,
      ),
    );
  }
}
