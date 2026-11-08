// lib/features/settings/presentation/widgets/settings_components.dart
//
// Building blocks of the Settings screen (pattern adapted from WappTidy's grouped settings: section header with
// icon, one rounded card per section, hairline dividers; restyled in WazApp's green/teal system).
//
//   SettingsEntry          one searchable option: title + keywords + a builder for its real row
//   SettingsSectionData    a titled group of entries
//   SettingsSection        renders a section (header + RowGroup card)
//   SettingsOptionTile     a navigation/action row (icon tile, title, description, chevron or trailing)
//   SettingsSwitchTile     a row whose trailing control is a real Switch bound to a stored preference
//   StatusPill             small state chip, only ever fed by real application state

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/waz_components.dart';

typedef SettingsRowBuilder = Widget Function(BuildContext context, WidgetRef ref);

class SettingsEntry {
  const SettingsEntry({required this.id, required this.title, this.keywords = const [], required this.build});

  final String id;
  final String title;

  /// Extra words that should find this entry in search (synonyms, the section's subject).
  final List<String> keywords;
  final SettingsRowBuilder build;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [title, ...keywords].join(' ').toLowerCase();
    return q.split(RegExp(r'\s+')).every(haystack.contains);
  }
}

class SettingsSectionData {
  const SettingsSectionData({
    required this.id,
    required this.title,
    required this.icon,
    required this.entries,
    this.footer,
    this.promotional = false,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<SettingsEntry> entries;

  /// Short note under the card (e.g. why something is unavailable).
  final String? footer;

  /// Promotions are drawn apart from ordinary settings and labelled as such.
  final bool promotional;

  SettingsSectionData filtered(String query) => SettingsSectionData(
    id: id,
    title: title,
    icon: icon,
    entries: [
      for (final e in entries)
        if (e.matches(query) || title.toLowerCase().contains(query.trim().toLowerCase())) e,
    ],
    footer: query.trim().isEmpty ? footer : null,
    promotional: promotional,
  );
}

class SettingsSection extends ConsumerWidget {
  const SettingsSection({super.key, required this.data});

  final SettingsSectionData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final rows = [for (final e in data.entries) KeyedSubtree(key: ValueKey(e.id), child: e.build(context, ref))];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              Icon(data.icon, size: 18, color: data.promotional ? kPremiumGold : scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    data.title,
                    style: AppTextStyles.titleSmall.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (data.promotional) const StatusPill(label: 'Promotional', tone: StatusTone.neutral),
            ],
          ),
        ),
        if (data.promotional)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg + 2),
                border: Border.all(color: kPremiumGold.withValues(alpha: 0.55), width: 1.2),
              ),
              child: RowGroup(margin: EdgeInsets.zero, children: rows),
            ),
          )
        else
          RowGroup(children: rows),
        if (data.footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.sm, AppSpacing.md + 4, 0),
            child: Text(data.footer!, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
          ),
      ],
    );
  }
}

class SettingsOptionTile extends StatelessWidget {
  const SettingsOptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.onTap,
    this.trailing,
    this.status,
    this.iconColor,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? description;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// A state chip shown before the chevron. Only pass real state.
  final StatusPill? status;
  final Color? iconColor;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget? trail = trailing;
    if (trail == null && status != null) {
      trail = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          status!,
          if (onTap != null) ...[const SizedBox(width: 4), Icon(Icons.chevron_right, color: scheme.onSurfaceVariant)],
        ],
      );
    }
    return RowItem(
      icon: icon,
      iconColor: destructive ? scheme.error : iconColor,
      title: title,
      subtitle: description,
      trailing: trail,
      onTap: onTap,
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    required this.value,
    required this.onChanged,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String? description;
  final bool value;

  /// null disables the switch.
  final ValueChanged<bool>? onChanged;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return RowItem(
      icon: icon,
      title: title,
      subtitle: description,
      showChevron: false,
      trailing: busy
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
          : Switch(value: value, onChanged: onChanged),
      onTap: onChanged == null || busy ? null : () => onChanged!(!value),
    );
  }
}

enum StatusTone { good, warning, neutral }

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.tone = StatusTone.neutral});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusTone.good => (scheme.primary.withValues(alpha: 0.12), scheme.primary),
      StatusTone.warning => (kColorWarning.withValues(alpha: 0.15), kColorWarning),
      StatusTone.neutral => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    // Narrow phones and large text: the pill never squeezes the row's title; long labels are ellipsised.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 104),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSmall.copyWith(color: fg),
        ),
      ),
    );
  }
}
