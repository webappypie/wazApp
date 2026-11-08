// lib/integrations/wapcentral/notifications/notification_cards.dart
//
// Notification visuals (layout modelled on the FileZen notification centre):
//   * NotificationTypeStyle  label, icon and colour for each WAPCentral notification type
//   * NotificationTypeTag    small coloured pill ("UPDATE", "OFFER", ...)
//   * NotificationCard       fixed-height list card: one-line title, two-line preview, optional thumbnail,
//                            then type tag · time · "Open link". Every card is the same height whatever the
//                            message length (it grows only with the system text size), so the list is even.
//   * NotificationDetailScreen  the full notification: image (16:10, tap to zoom), type, time, title,
//                            selectable message and an explicit link button. Opening it marks it read.
// Only https images and links are shown or opened (NotificationsController.imageFor / linkFor).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wap_notifications_sdk/wap_notifications.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/waz_components.dart' show clockTime, relativeTime;
import 'notifications_controller.dart';

/// Visual identity of a notification type.
class NotificationTypeStyle {
  const NotificationTypeStyle(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static NotificationTypeStyle of(NotificationType t) => switch (t) {
        NotificationType.promotion => const NotificationTypeStyle('Offer', Icons.local_offer_rounded, Color(0xFFD84315)),
        NotificationType.update => const NotificationTypeStyle('Update', Icons.system_update_alt_rounded, Color(0xFF1565C0)),
        NotificationType.maintenance => const NotificationTypeStyle('Maintenance', Icons.build_rounded, Color(0xFFB45309)),
        NotificationType.important => const NotificationTypeStyle('Important', Icons.priority_high_rounded, Color(0xFFC62828)),
        NotificationType.announcement => const NotificationTypeStyle('Announcement', Icons.campaign_rounded, Color(0xFF6A1B9A)),
        NotificationType.system => const NotificationTypeStyle('System', Icons.info_rounded, Color(0xFF00796B)),
        _ => const NotificationTypeStyle('News', Icons.notifications_rounded, kBrandGreen),
      };

  /// Readable tint for text/icons on light or dark surfaces.
  Color on(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? Color.lerp(color, Colors.white, 0.35)! : color;
}

/// "8 Nov 2026, 7:30 PM".
String notificationDateTime(DateTime t) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${t.day} ${months[t.month - 1]} ${t.year}, ${clockTime(t)}';
}

/// "2h ago" for the last week, then the date.
String notificationAge(DateTime t, DateTime now) {
  if (now.difference(t).inDays >= 7) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${t.day} ${months[t.month - 1]}${t.year == now.year ? '' : ' ${t.year}'}';
  }
  return relativeTime(t, now);
}

class NotificationTypeTag extends StatelessWidget {
  const NotificationTypeTag({super.key, required this.type, this.large = false});
  final NotificationType type;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = NotificationTypeStyle.of(type);
    final fg = style.on(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 10 : 8, vertical: large ? 5 : 3),
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: dark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: large ? 15 : 12, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              style.label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (large ? AppTextStyles.labelMedium : AppTextStyles.labelSmall)
                  .copyWith(color: fg, fontWeight: FontWeight.w800, letterSpacing: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fixed-height list card.
class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.n, required this.onTap, this.onOpenLink, this.now});

  final WapNotification n;
  final VoidCallback onTap;

  /// Opens the notification's https link directly from the list (null when it has none).
  final VoidCallback? onOpenLink;

  /// Clock for the relative time (tests pin it).
  final DateTime? now;

  static const double baseHeight = 128;
  static const double _thumb = 60;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = NotificationTypeStyle.of(n.type);
    final accent = style.on(context);
    final title = n.title.trim().isEmpty ? 'WazApp' : n.title.trim();
    final preview = n.message.trim().replaceAll(RegExp(r'\s+'), ' ');
    final image = NotificationsController.imageFor(n);
    final created = n.createdAt?.toLocal();
    // Grows only with the system font size, so a long message never changes the card height.
    final height = baseHeight * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8);
    final unread = !n.isRead;

    return Semantics(
      button: true,
      label: '${unread ? 'Unread. ' : ''}${style.label}. $title. $preview'
          '${created == null ? '' : '. ${notificationAge(created, now ?? DateTime.now())}'}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Material(
          color: unread ? Color.alphaBlend(style.color.withValues(alpha: dark ? 0.14 : 0.06), AppColors.card(context)) : AppColors.card(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(
              color: unread ? style.color.withValues(alpha: 0.45) : scheme.outlineVariant.withValues(alpha: 0.6),
              width: unread ? 1.2 : 0.8,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Type colour strip: the category is visible at a glance, not by colour alone (tag below).
                Container(width: 4, color: unread ? style.color : style.color.withValues(alpha: 0.35)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: style.color.withValues(alpha: dark ? 0.24 : 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(style.icon, color: accent, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.titleSmall.copyWith(
                                              fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        if (unread) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            width: 9,
                                            height: 9,
                                            decoration: BoxDecoration(color: style.color, shape: BoxShape.circle),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (preview.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        preview,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (image != null) ...[
                                const SizedBox(width: 10),
                                _Thumb(url: image, size: _thumb),
                              ],
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Flexible(child: NotificationTypeTag(type: n.type)),
                            if (created != null) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.schedule_rounded, size: 12, color: scheme.outline),
                              const SizedBox(width: 3),
                              Text(
                                notificationAge(created, now ?? DateTime.now()),
                                maxLines: 1,
                                style: AppTextStyles.labelSmall.copyWith(color: scheme.outline, fontWeight: FontWeight.w500),
                              ),
                            ],
                            const Spacer(),
                            if (onOpenLink != null)
                              TextButton.icon(
                                onPressed: onOpenLink,
                                style: TextButton.styleFrom(
                                  foregroundColor: accent,
                                  visualDensity: VisualDensity.compact,
                                  minimumSize: const Size(0, 32),
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                label: const Text('Open', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              )
                            else
                              Icon(Icons.chevron_right_rounded, color: scheme.outline),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, required this.size});
  final Uri url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm + 2),
      child: Image.network(
        url.toString(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        excludeFromSemantics: true,
        loadingBuilder: (_, child, p) => p == null ? child : Container(width: size, height: size, color: fill),
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: fill,
          child: Icon(Icons.image_not_supported_outlined, size: 20, color: Theme.of(context).colorScheme.outline),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------------------------------------------------
// Single notification
// -------------------------------------------------------------------------------------------------------------

/// Opens [NotificationDetailScreen] above the tab bar.
Future<void> openNotificationDetail(BuildContext context, String id) => Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'notification_detail'),
        builder: (_) => NotificationDetailScreen(notificationId: id),
      ),
    );

class NotificationDetailScreen extends ConsumerStatefulWidget {
  const NotificationDetailScreen({super.key, required this.notificationId});
  final String notificationId;

  @override
  ConsumerState<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends ConsumerState<NotificationDetailScreen> {
  bool _marked = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsControllerProvider);
    final n = state.items.where((e) => e.id == widget.notificationId).firstOrNull;
    if (n != null && !n.isRead && !_marked) {
      _marked = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(notificationsControllerProvider.notifier).markRead(n.id),
      );
    }
    final link = n == null ? null : NotificationsController.linkFor(n);
    return Scaffold(
      appBar: AppBar(title: const Text('Notification')),
      body: n == null ? const _Missing() : _DetailBody(n: n),
      // The link action stays visible however long the message is.
      bottomNavigationBar: n == null || link == null ? null : _LinkBar(n: n, link: link),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_off_outlined, size: 52, color: scheme.outline),
            const SizedBox(height: AppSpacing.sm),
            Text('Notification not available', style: AppTextStyles.titleMedium),
            const SizedBox(height: 4),
            Text('It may have expired or been removed.',
                style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.n});
  final WapNotification n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = NotificationTypeStyle.of(n.type);
    final image = NotificationsController.imageFor(n);
    final created = n.createdAt?.toLocal();
    final title = n.title.trim();
    final message = n.message.trim();
    final urgent = n.priority != NotificationPriority.normal;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        // Header card: type icon on a tinted band, then tag/priority/time.
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [style.color.withValues(alpha: 0.16), style.color.withValues(alpha: 0.04)],
            ),
            border: Border.all(color: style.color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: style.color, borderRadius: BorderRadius.circular(16)),
                child: Icon(style.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        NotificationTypeTag(type: n.type, large: true),
                        if (urgent)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: kColorDestructive.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              n.priority == NotificationPriority.urgent ? 'URGENT' : 'HIGH PRIORITY',
                              style: AppTextStyles.labelMedium.copyWith(color: kColorDestructive, fontWeight: FontWeight.w800),
                            ),
                          ),
                      ],
                    ),
                    if (created != null) ...[
                      const SizedBox(height: 6),
                      Text(notificationDateTime(created),
                          style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (image != null) ...[
          const SizedBox(height: AppSpacing.md),
          _HeroImage(url: image),
        ],
        if (title.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md + 4),
          Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w800, height: 1.25)),
          ),
        ],
        if (message.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm + 4),
          SelectableText(message, style: AppTextStyles.bodyLarge.copyWith(height: 1.6, color: scheme.onSurface)),
        ],
      ],
    );
  }
}

/// Pinned bottom bar: the link's host and an Open button in the type colour.
class _LinkBar extends StatelessWidget {
  const _LinkBar({required this.n, required this.link});
  final WapNotification n;
  final Uri link;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Could not open this link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = NotificationTypeStyle.of(n.type);
    return Material(
      color: AppColors.card(context),
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm + 2, AppSpacing.md, AppSpacing.sm + 2),
          child: Row(
            children: [
              Icon(Icons.link_rounded, color: style.on(context)),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.host, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.titleSmall),
                    Text('Opens in your browser',
                        style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: style.color, minimumSize: const Size(0, 46)),
                onPressed: () => _open(context),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Open'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 16:10 frame so text never jumps while the image loads; loading, error + retry; tap to zoom.
class _HeroImage extends StatefulWidget {
  const _HeroImage({required this.url});
  final Uri url;

  @override
  State<_HeroImage> createState() => _HeroImageState();
}

class _HeroImageState extends State<_HeroImage> {
  int _attempt = 0;
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Material(
          color: fill,
          child: InkWell(
            onTap: _loaded ? () => _zoom(context) : null,
            child: Image.network(
              widget.url.toString(),
              key: ValueKey(_attempt),
              fit: BoxFit.cover,
              semanticLabel: 'Notification image',
              frameBuilder: (context, child, frame, sync) {
                if (frame != null && !_loaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _loaded = true);
                  });
                }
                return AnimatedOpacity(
                  opacity: sync || frame != null ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: child,
                );
              },
              loadingBuilder: (context, child, p) => p == null
                  ? child
                  : Stack(fit: StackFit.expand, children: [
                      const Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5))),
                      child,
                    ]),
              errorBuilder: (context, _, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.broken_image_outlined, size: 32),
                    const SizedBox(height: 4),
                    const Text("Image couldn't load"),
                    TextButton.icon(
                      onPressed: () {
                        NetworkImage(widget.url.toString()).evict();
                        setState(() {
                          _attempt++;
                          _loaded = false;
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _zoom(BuildContext context) => Navigator.of(context).push(
        PageRouteBuilder<void>(
          opaque: false,
          barrierColor: Colors.black,
          pageBuilder: (_, _, _) => Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              fit: StackFit.expand,
              children: [
                InteractiveViewer(
                  maxScale: 4,
                  child: Image.network(widget.url.toString(), fit: BoxFit.contain, semanticLabel: 'Notification image'),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      tooltip: 'Close',
                      color: Colors.white,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        ),
      );
}
