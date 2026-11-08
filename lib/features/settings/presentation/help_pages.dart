// lib/features/settings/presentation/help_pages.dart
//
// Help & FAQs: a hub page and one page per topic (FAQs, How to use, Missing statuses, Troubleshooting).
// Every answer describes what WazApp really does today; nothing promises behaviour the app does not have.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';

enum HelpTopic {
  faq('FAQs', 'Common questions', Icons.quiz_outlined, ['questions', 'faq']),
  howTo('How to use WazApp', 'Save, edit, create and share', Icons.menu_book_outlined, ['guide', 'tutorial', 'start']),
  missingStatuses('Missing status help', 'Why a status may not appear yet', Icons.help_outline_rounded, [
    'missing',
    'not showing',
    'empty',
    'status',
  ]),
  troubleshooting('Troubleshooting', 'Fix access, playback and storage problems', Icons.build_circle_outlined, [
    'problem',
    'error',
    'not working',
    'fix',
  ]);

  const HelpTopic(this.title, this.summary, this.icon, this.keywords);
  final String title;
  final String summary;
  final IconData icon;
  final List<String> keywords;

  /// (heading, answer) pairs.
  List<(String, String)> get items => switch (this) {
    HelpTopic.faq => const [
      (
        'Does WazApp upload my photos or videos?',
        'No. Media is read only from the folders you choose and stays on this phone. WazApp has no account and no '
            'cloud backup.',
      ),
      (
        'Where are saved statuses kept?',
        "In WazApp's private storage, shown in the Saved tab. Use \"Save to gallery\" or Share to keep a copy "
            'elsewhere. Saved items are removed if you uninstall WazApp or clear its data.',
      ),
      (
        'Is the Private Folder encrypted?',
        'No. It hides items from Saved and storage lists and can ask for your device lock, but the files are not '
            'encrypted.',
      ),
      (
        'Why do I see ads?',
        'Ads keep WazApp free. Full-screen ads are limited to a few a day and never interrupt saving, editing or a '
            'playing video. You can take an optional ad-free hour from Settings > Premium.',
      ),
      (
        'Is WazApp made by WhatsApp?',
        'No. WazApp is an independent app, not affiliated with, endorsed by or sponsored by WhatsApp or Meta.',
      ),
    ],
    HelpTopic.howTo => const [
      (
        '1. Connect WhatsApp',
        'Open Settings > Permissions & Access and set up WhatsApp (and WhatsApp Business if you use it). You pick the '
            'status folder once in the system picker; WazApp only reads it.',
      ),
      (
        '2. View statuses in WhatsApp',
        "WhatsApp only stores a status on your phone after you have viewed it there. Then it appears on WazApp's "
            'Home and Statuses tabs.',
      ),
      (
        '3. Save',
        'Tap Save on a status, or select several in a list and save them together. Already-saved statuses are '
            'skipped automatically.',
      ),
      (
        '4. Edit and create',
        'Use Tools for the photo and video editors and the Status Maker, or pick a design from Daily Discover on '
            'Home.',
      ),
      ('5. Share', 'Share any saved item or design straight to WhatsApp or another app.'),
    ],
    HelpTopic.missingStatuses => const [
      (
        'View it in WhatsApp first',
        'WazApp can only show statuses WhatsApp has already downloaded to your phone, which happens when you view them '
            'in WhatsApp. Open WhatsApp, view the status, then come back and pull down to refresh.',
      ),
      ('Statuses expire', 'WhatsApp removes statuses after 24 hours. Save the ones you want to keep before then.'),
      (
        'Right app, right folder',
        'WhatsApp and WhatsApp Business use separate folders. Make sure the one you use is set up in Permissions & '
            'Access.',
      ),
      (
        'Access was removed',
        "If Android removed WazApp's folder access (for example after an update), Permissions & Access shows the item "
            'as needing attention. Tap it to grant access again.',
      ),
    ],
    HelpTopic.troubleshooting => const [
      (
        'No statuses at all',
        'Check Settings > Permissions & Access. Every item shows what Android reports right now and the button that '
            'fixes it.',
      ),
      (
        'A video does not play',
        'The file may still be downloading in WhatsApp, or it was removed. View it again in WhatsApp, then refresh.',
      ),
      (
        'Phone storage is full',
        'Open Settings > Storage & Management to see what WazApp stores, find duplicate saves and clear temporary '
            'files. Nothing is deleted without your confirmation.',
      ),
      (
        'Private Folder will not open',
        "It asks for your phone's screen lock. If you removed the screen lock, set one up again in your phone "
            'settings.',
      ),
      ('Something else', 'Close WazApp fully and open it again. Your saved items are kept.'),
    ],
  };
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key, required this.topic});

  final HelpTopic topic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
        children: [
          for (final (q, a) in topic.items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Card(
                margin: EdgeInsets.zero,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  initiallyExpanded: topic != HelpTopic.faq,
                  title: Text(q, style: AppTextStyles.titleSmall),
                  childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(a, style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant))],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          if (topic != HelpTopic.faq)
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.accessSettings),
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Open Permissions & Access'),
            ),
        ],
      ),
    );
  }
}

/// Help hub opened from Settings > Help & FAQs: one row per topic.
class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQs')),
      body: ListView(
        padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xl),
        children: [
          RowGroup(
            children: [
              for (final t in HelpTopic.values)
                RowItem(
                  icon: t.icon,
                  title: t.title,
                  subtitle: t.summary,
                  onTap: () => context.push(AppRoutes.help, extra: t),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
