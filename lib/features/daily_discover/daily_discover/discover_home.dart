// lib/features/daily_discover/daily_discover/discover_home.dart
//
// Daily Discover on Home, below the WhatsApp source cards. Order and weight:
//   2 Today's festival / occasion   — large image-led hero (strongest)
//     [Create Something Today      — Home's quick tools, passed in as afterHero]
//   3 Festival Wishes               — horizontal carousel of real designs
//   4 Your Daily Dose               — one featured quote for the time of day, rotating by date and visit
//   5 Weather Today                 — compact live card (hidden when the build has no weather service)
//   6 Nearby Events                 — compact, honest card (no fake feed)
//     [Ad A: home_native — clearly separate from editorial content, not above a primary action]
//   7 Daily Quotes & Motivation     — category chips
//   8 Good Morning / Good Night     — two compact cards
//   9 Status Ideas This Week        — chips from the calendar (no invented "trending" numbers)
// Each section loads independently; a failure in one (e.g. weather offline) never hides the others.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/design_components.dart';
import '../daily_quotes/daily_quotes.dart';
import '../festival_calendar/festival_calendar.dart';
import '../festival_wishes/wishes.dart';
import '../status_templates/design_preview.dart';
import '../status_templates/design_spec.dart';
import '../weather/weather_repository.dart';
import 'discover_ad_slot.dart';
import 'discover_navigation.dart';
import 'discover_providers.dart';
import 'discover_screens.dart' show shortestOf;

class DailyDiscoverFeed extends ConsumerStatefulWidget {
  const DailyDiscoverFeed({super.key, this.afterHero});

  /// Shown directly below today's festival card, above Festival Wishes (Home puts its
  /// "Create Something Today" tools here).
  final Widget? afterHero;

  @override
  ConsumerState<DailyDiscoverFeed> createState() => _DailyDiscoverFeedState();
}

class _DailyDiscoverFeedState extends ConsumerState<DailyDiscoverFeed> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeVisitProvider.notifier).bump());
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.lg);
    const pad = EdgeInsets.symmetric(horizontal: AppSpacing.md);
    final afterHero = widget.afterHero;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: pad,
          child: Entrance(index: 1, child: TodayOccasionHero()),
        ),
        gap,
        if (afterHero != null) ...[afterHero, gap],
        const Entrance(index: 2, child: FestivalWishesRail()),
        gap,
        const Padding(
          padding: pad,
          child: Entrance(index: 3, child: DailyDoseCard()),
        ),
        gap,
        const Padding(padding: pad, child: WeatherTodayCard()),
        const Padding(padding: pad, child: NearbyEventsCard()),
        const DiscoverAdSlot(
          placementKey: DiscoverAdPlacements.homeFeed,
          padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, 0),
        ),
        gap,
        const QuoteCategoriesRow(),
        gap,
        const Padding(padding: pad, child: MorningNightRow()),
        gap,
        const StatusIdeasRow(),
      ],
    );
  }
}

/// The open-able content behind the hero: today's festival, the next one, or an evergreen occasion.
FestivalOccurrence? _heroOccurrence(List<FestivalOccurrence> prioritized) =>
    prioritized.isEmpty ? null : prioritized.first;

class TodayOccasionHero extends ConsumerWidget {
  const TodayOccasionHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pri = ref.watch(prioritizedFestivalsProvider);
    final cal = ref.watch(festivalCalendarProvider).value;
    final catalog = ref.watch(templateCatalogProvider).value;
    final wishes = ref.watch(wishLibraryProvider).value;
    final today = ref.watch(discoverClockProvider)();
    if (pri.hasError || ref.watch(templateCatalogProvider).hasError) return const SizedBox.shrink();
    if (cal == null || catalog == null || wishes == null || !pri.hasValue) {
      return const _Skeleton(height: 220);
    }
    final occ = _heroOccurrence(pri.value!);
    final Festival f = occ?.festival ?? cal.byId('birthday')!;
    final designs = catalog.forGroup(f.id);
    if (designs.isEmpty) return const SizedBox.shrink();
    // Rotate the hero design daily so the top of Home looks fresh each day.
    final spec = dailyPick(designs, today, salt: f.id);
    final isToday = occ != null && occ.isOn(today);
    final eyebrow = occ == null
        ? 'Wish someone today'
        : isToday
        ? (occ.festival.days > 1 ? 'Happening now' : "Today's festival")
        : 'Coming up · ${countdownLabel(occ, today)}';
    final w = wishes.forFestival(f.id);
    final content = DesignContent(heading: f.greetEn, message: shortestOf([for (final x in w) x.text], ContentLang.en));

    return Semantics(
      container: true,
      label: '$eyebrow: ${f.nameEn}',
      child: AppCard(
        color: AppColors.card(context),
        elevated: true,
        padding: EdgeInsets.zero,
        onTap: () => context.push('${DiscoverRoutes.festival}/${f.id}'),
        child: SizedBox(
          height: 220,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: ExcludeSemantics(
                  child: DesignPreview(spec: spec, content: content, radius: 14),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, AppSpacing.md, AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusPill(
                        label: eyebrow,
                        color: isToday ? const Color(0xFFD84315) : Theme.of(context).colorScheme.primary,
                        icon: isToday ? Icons.auto_awesome : Icons.event_outlined,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // The name block takes what is left above the button and shrinks (never overflows) when a
                      // long festival name wraps to two lines.
                      Expanded(
                        child: ClipRect(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Text(
                                  f.nameEn,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              Text(
                                f.nameHi,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(fontFamily: 'Hind'),
                              ),
                              if (occ != null)
                                Text(
                                  formatDiscoverDate(occ.start),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FilledButton.icon(
                        onPressed: () => context.push(
                          DiscoverRoutes.editor,
                          extra: festivalEditorArgs(f, w, designs, designId: spec.id),
                        ),
                        icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                        label: const Text('Create status'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.subtitle, this.action, this.onAction});
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.xs, AppSpacing.sm),
    child: SectionTitle(
      title,
      subtitle: subtitle,
      trailing: action == null
          ? null
          : TextButton(
              onPressed: onAction,
              // Deep brand green on the page surface keeps WCAG AA contrast (primary is 4.37:1 there).
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).brightness == Brightness.light ? kBrandDeepTeal : null,
              ),
              child: Text(action!),
            ),
    ),
  );
}

class FestivalWishesRail extends ConsumerWidget {
  const FestivalWishesRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pri = ref.watch(prioritizedFestivalsProvider).value;
    final cal = ref.watch(festivalCalendarProvider).value;
    final catalog = ref.watch(templateCatalogProvider).value;
    final wishes = ref.watch(wishLibraryProvider).value;
    if (pri == null || cal == null || catalog == null || wishes == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: _Skeleton(height: 230),
      );
    }
    // Up to four prioritised festivals, then evergreen occasions to fill the rail.
    final festivals = <Festival>[for (final o in pri.take(4)) o.festival, ...cal.evergreen];
    final cards = <(Festival, DesignSpec)>[
      for (final f in festivals)
        for (final d in catalog.forGroup(f.id).take(festivals.indexOf(f) == 0 ? 4 : 2)) (f, d),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          'Festival Wishes',
          subtitle: 'Ready-to-share designs in Hindi & English',
          action: 'All festivals',
          onAction: () => context.push(DiscoverRoutes.festivals),
        ),
        SizedBox(
          height: 214,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 4),
            itemBuilder: (context, i) {
              final (f, d) = cards[i];
              final w = wishes.forFestival(f.id);
              return Semantics(
                button: true,
                label: '${f.nameEn} wish, ${d.name} design',
                child: GestureDetector(
                  onTap: () => context.push(
                    DiscoverRoutes.editor,
                    extra: festivalEditorArgs(f, w, catalog.forGroup(f.id), designId: d.id),
                  ),
                  child: SizedBox(
                    width: 108,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: DesignPreview(
                            spec: d,
                            content: DesignContent(
                              heading: f.greetEn,
                              message: shortestOf([for (final x in w) x.text], ContentLang.en),
                            ),
                            radius: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(f.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.labelMedium),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class DailyDoseCard extends ConsumerWidget {
  const DailyDoseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quoteLibraryProvider).value;
    final catalog = ref.watch(templateCatalogProvider).value;
    final now = ref.watch(discoverClockProvider)();
    final visit = ref.watch(homeVisitProvider);
    if (quotes == null || catalog == null) return const _Skeleton(height: 150);
    final cat = quotes.byId(timelyCategory(now)) ?? quotes.categories.first;
    final q = dailyPick(cat.items, now, salt: cat.id, visit: visit);
    final designs = catalog.forGroup(cat.id);
    if (designs.isEmpty) return const SizedBox.shrink();
    final spec = dailyPick(designs, now, salt: 'dose', visit: visit);
    final scheme = Theme.of(context).colorScheme;
    void open() => context.push(
      DiscoverRoutes.editor,
      extra: quoteEditorArgs(cat, designs, designId: spec.id, quoteIndex: cat.items.indexOf(q)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Your Daily Dose', subtitle: '${cat.name.en} · ${formatDiscoverDate(now)}'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          color: AppColors.card(context),
          padding: const EdgeInsets.all(AppSpacing.sm),
          onTap: open,
          semanticLabel: '${q.text.en}. ${q.text.hi}. Create status.',
          child: Row(
            children: [
              SizedBox(
                width: 76,
                child: ExcludeSemantics(
                  child: DesignPreview(
                    spec: spec,
                    content: DesignContent(heading: cat.name.en, message: q.text.en),
                    radius: 10,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.text.en, style: AppTextStyles.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      q.text.hi,
                      style: AppTextStyles.bodyMedium.copyWith(fontFamily: 'Hind', color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ],
    );
  }
}

class WeatherTodayCard extends ConsumerWidget {
  const WeatherTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No weather service in this build: the section is omitted rather than shown empty.
    if (!ref.watch(weatherRepositoryProvider).isConfigured) return const SizedBox.shrink();
    final place = ref.watch(weatherPlaceProvider);
    final weather = ref.watch(weatherProvider);
    final now = ref.watch(discoverClockProvider)();
    final scheme = Theme.of(context).colorScheme;
    final attribution = ref.watch(weatherProviderProvider).attribution;

    final (String title, String body) = switch ((place.value, weather)) {
      (null, _) => ('Weather Today', 'Choose your city to make live weather statuses.'),
      (_, AsyncData(value: final r?)) when r.currentUsable(now) => (
        '${r.snapshot.tempC.round()}°C · ${r.snapshot.conditionText}',
        '${r.snapshot.place.label} · updated ${formatClock(r.snapshot.lastUpdated)}'
            '${r.isStale(now) || r.refreshError != null ? ' (not current)' : ''}',
      ),
      (_, AsyncData(value: final _?)) => ('Weather Today', 'Last data is over an hour old. Tap to refresh.'),
      (_, AsyncError(:final error)) => (
        'Weather Today',
        error is WeatherException ? error.message : 'Weather unavailable.',
      ),
      _ => ('Weather Today', 'Loading live weather…'),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
      child: AppCard(
        color: AppColors.card(context),
        onTap: () => context.push(DiscoverRoutes.weather),
        semanticLabel: '$title. $body',
        child: Row(
          children: [
            AccentIcon(icon: Icons.wb_sunny_outlined, color: const Color(0xFFF57C00)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleMedium),
                  Text(body, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                  Text(attribution, style: AppTextStyles.labelSmall.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class NearbyEventsCard extends ConsumerWidget {
  const NearbyEventsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(eventsSourceProvider);
    final scheme = Theme.of(context).colorScheme;
    final body = source.isConfigured
        ? 'Verified events from ${source.name}'
        : 'No verified listings for Indian cities yet · make a status for your own event';
    return AppCard(
      color: AppColors.card(context),
      onTap: () => context.push(DiscoverRoutes.events),
      semanticLabel: 'Nearby Events. $body',
      child: Row(
        children: [
          AccentIcon(icon: Icons.event_outlined, color: const Color(0xFF7B1FA2)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nearby Events', style: AppTextStyles.titleMedium),
                Text(body, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class QuoteCategoriesRow extends ConsumerWidget {
  const QuoteCategoriesRow({super.key});

  static const _icons = {
    'motivation': Icons.bolt_rounded,
    'love_friendship': Icons.favorite_rounded,
    'life': Icons.spa_rounded,
    'attitude': Icons.whatshot_rounded,
    'funny': Icons.emoji_emotions_rounded,
    'positive': Icons.wb_twilight_rounded,
    'weekend': Icons.weekend_rounded,
    'special_day': Icons.card_giftcard_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quoteLibraryProvider).value;
    if (quotes == null) return const SizedBox.shrink();
    final cats = [
      for (final c in quotes.categories)
        if (_icons.containsKey(c.id)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          'Daily Quotes & Motivation',
          action: 'My Wishes',
          onAction: () => context.push(DiscoverRoutes.myWishes),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) => ActionChip(
              avatar: Icon(_icons[cats[i].id], size: 18),
              label: Text(cats[i].name.en),
              onPressed: () => context.push('${DiscoverRoutes.quotes}/${cats[i].id}'),
            ),
          ),
        ),
      ],
    );
  }
}

class MorningNightRow extends ConsumerWidget {
  const MorningNightRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(templateCatalogProvider).value;
    final quotes = ref.watch(quoteLibraryProvider).value;
    final now = ref.watch(discoverClockProvider)();
    if (catalog == null || quotes == null) return const SizedBox.shrink();
    Widget tile(String id, String label) {
      final c = quotes.byId(id);
      final designs = catalog.forGroup(id);
      if (c == null || designs.isEmpty) return const SizedBox.shrink();
      final spec = dailyPick(designs, now, salt: id);
      final q = dailyPick(c.items, now, salt: id);
      // A full (uncropped) 9:16 preview beside the title, so the status text is always readable.
      return Expanded(
        child: AppCard(
          color: AppColors.card(context),
          padding: const EdgeInsets.all(AppSpacing.sm),
          semanticLabel: '$label wishes',
          onTap: () => context.push('${DiscoverRoutes.quotes}/$id'),
          child: Row(
            children: [
              SizedBox(
                width: 62,
                child: ExcludeSemantics(
                  child: DesignPreview(
                    spec: spec,
                    content: DesignContent(heading: c.name.en, message: q.text.en),
                    radius: 8,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppTextStyles.titleSmall),
                      Text(c.name.hi, style: AppTextStyles.bodySmall.copyWith(fontFamily: 'Hind')),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Good Morning & Good Night'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            tile('good_morning', 'Good Morning'),
            const SizedBox(width: AppSpacing.sm + 4),
            tile('good_night', 'Good Night'),
          ],
        ),
      ],
    );
  }
}

class StatusIdeasRow extends ConsumerWidget {
  const StatusIdeasRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingFestivalsProvider).value ?? const <FestivalOccurrence>[];
    final today = ref.watch(discoverClockProvider)();
    final week = [
      for (final o in upcoming)
        if (o.daysFrom(today) <= 10) o,
    ];
    final ideas = <(IconData, String, String)>[
      for (final o in week.take(4))
        (
          Icons.celebration_outlined,
          '${o.festival.nameEn} · ${countdownLabel(o, today)}',
          '${DiscoverRoutes.festival}/${o.festival.id}',
        ),
      (Icons.cake_outlined, 'Birthday wishes', '${DiscoverRoutes.festival}/birthday'),
      (Icons.favorite_outline, 'Anniversary wishes', '${DiscoverRoutes.festival}/anniversary'),
      if (today.weekday >= DateTime.friday)
        (Icons.weekend_outlined, 'Weekend wishes', '${DiscoverRoutes.quotes}/weekend'),
      (Icons.card_giftcard_outlined, 'Congratulations & best wishes', '${DiscoverRoutes.quotes}/special_day'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader('Status Ideas This Week', subtitle: 'From the festival calendar and everyday occasions'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (icon, label, route) in ideas)
                ActionChip(avatar: Icon(icon, size: 18), label: Text(label), onPressed: () => context.push(route)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
  );
}
