// lib/features/daily_discover/daily_discover/discover_screens.dart
//
// Festival calendar, festival detail (wishes + design gallery), quote category and My Wishes screens.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/design_components.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../content_cache/content_store.dart';
import '../daily_quotes/daily_quotes.dart';
import '../festival_calendar/festival_calendar.dart';
import '../festival_wishes/wishes.dart';
import '../status_templates/design_preview.dart';
import '../status_templates/design_spec.dart';
import 'discover_ad_slot.dart';
import 'discover_navigation.dart';
import 'discover_providers.dart';

/// Shortest text of a list, used for gallery thumbnails so previews stay legible.
String shortestOf(List<BilingualText> texts, ContentLang l) {
  if (texts.isEmpty) return '';
  return texts.map((t) => t.of(l)).reduce((a, b) => a.length <= b.length ? a : b);
}

// ---------------------------------------------------------------------------------------------------
// Festival calendar
// ---------------------------------------------------------------------------------------------------

class FestivalsScreen extends ConsumerWidget {
  const FestivalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cal = ref.watch(festivalCalendarProvider);
    final upcoming = ref.watch(upcomingFestivalsProvider);
    final today = ref.watch(discoverClockProvider)();
    return Scaffold(
      appBar: AppBar(title: const Text('Festivals & Occasions')),
      body: switch ((cal, upcoming)) {
        (AsyncData(value: final c), AsyncData(value: final list)) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const SectionTitle('Any day', subtitle: 'Wishes you can send whenever the moment comes'),
              const SizedBox(height: AppSpacing.sm),
              for (final f in c.evergreen) _FestivalRow(festival: f, trailing: 'Any day'),
              const SizedBox(height: AppSpacing.lg),
              const SectionTitle('Upcoming', subtitle: 'Dates from the reviewed festival calendar'),
              const SizedBox(height: AppSpacing.sm),
              for (final o in list)
                _FestivalRow(
                  festival: o.festival,
                  trailing: countdownLabel(o, today),
                  subtitle: '${formatDiscoverDate(o.start)}${o.tentative ? ' · may shift a day (moon sighting)' : ''}',
                ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Calendar reviewed ${formatDiscoverDate(c.reviewedOn, weekday: false)} for ${c.coverageYears.join(' & ')}. '
                'Festivals that follow the lunar calendar appear once their date for a year has been reviewed.',
                style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        (AsyncError(), _) || (_, AsyncError()) =>
          ErrorState(message: 'The festival calendar could not be loaded.', onRetry: () => ref.invalidate(festivalCalendarProvider)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _FestivalRow extends StatelessWidget {
  const _FestivalRow({required this.festival, required this.trailing, this.subtitle});
  final Festival festival;
  final String trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${festival.nameEn} · ${festival.nameHi}', style: AppTextStyles.titleSmall),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: StatusPill(label: trailing, color: trailing == 'Today' ? scheme.primary : scheme.secondary),
      onTap: () => context.push('${DiscoverRoutes.festival}/${festival.id}'),
    );
  }
}

// ---------------------------------------------------------------------------------------------------
// Festival detail
// ---------------------------------------------------------------------------------------------------

class FestivalScreen extends ConsumerStatefulWidget {
  const FestivalScreen({super.key, required this.festivalId});
  final String festivalId;

  @override
  ConsumerState<FestivalScreen> createState() => _FestivalScreenState();
}

class _FestivalScreenState extends ConsumerState<FestivalScreen> {
  ContentLang _lang = ContentLang.en;

  @override
  Widget build(BuildContext context) {
    final cal = ref.watch(festivalCalendarProvider).value;
    final lib = ref.watch(wishLibraryProvider).value;
    final catalog = ref.watch(templateCatalogProvider).value;
    final failed = ref.watch(festivalCalendarProvider).hasError ||
        ref.watch(wishLibraryProvider).hasError ||
        ref.watch(templateCatalogProvider).hasError;
    if (failed) {
      return Scaffold(appBar: AppBar(), body: const ErrorState(message: 'This festival could not be loaded.'));
    }
    if (cal == null || lib == null || catalog == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final f = cal.byId(widget.festivalId);
    if (f == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyState(title: 'Not found', body: 'This occasion is no longer available.'));
    }
    final wishes = lib.forFestival(f.id);
    final designs = catalog.forGroup(f.id);
    final today = ref.watch(discoverClockProvider)();
    final occ = cal.upcoming(today, horizonDays: 400).where((o) => o.festival.id == f.id).firstOrNull;
    final thumb = DesignContent(
      heading: _lang == ContentLang.en ? f.greetEn : f.greetHi,
      message: shortestOf([for (final w in wishes) w.text], _lang),
    );

    void open({String? designId, int wish = 0}) => context.push(DiscoverRoutes.editor,
        extra: festivalEditorArgs(f, wishes, designs, designId: designId, wishIndex: wish, lang: _lang));

    final scheme = Theme.of(context).colorScheme;
    final dateLine = f.isEvergreen
        ? 'Send any day'
        : occ == null
            ? 'Next date not yet reviewed'
            : '${formatDiscoverDate(occ.start)} · ${countdownLabel(occ, today)}';

    Widget card(int i) => Semantics(
          button: true,
          label: '${designs[i].name} design. Opens the editor.',
          child: GestureDetector(
            onTap: () => open(designId: designs[i].id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: DesignPreview(spec: designs[i], content: thumb, radius: 12)),
                const SizedBox(height: 4),
                Text(designs[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.labelMedium),
              ],
            ),
          ),
        );

    const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 180,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.sm + 4,
      childAspectRatio: 9 / 18.6,
    );
    final first = designs.length < DiscoverAdPlacements.galleryAfter ? designs.length : DiscoverAdPlacements.galleryAfter;

    return Scaffold(
      appBar: AppBar(title: Text(f.nameEn)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            sliver: SliverList.list(children: [
              AppCard(
                color: AppColors.card(context),
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.nameHi, style: AppTextStyles.titleLarge.copyWith(fontFamily: 'Hind')),
                    const SizedBox(height: 2),
                    Text(dateLine, style: AppTextStyles.bodyMedium.copyWith(color: scheme.primary, fontWeight: FontWeight.w700)),
                    if (occ?.tentative ?? false)
                      Text('Islamic dates may shift by a day depending on moon sighting.',
                          style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                    if (f.region != null)
                      Text('Celebrated mainly in ${f.region}', style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                    if (f.note != null) Text(f.note!, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentTabs<ContentLang>(
                padding: EdgeInsets.zero,
                tabs: [for (final l in ContentLang.values) SegmentTab(l, l.label)],
                selected: _lang,
                onChanged: (l) => setState(() => _lang = l),
              ),
              const SizedBox(height: AppSpacing.md),
              SectionTitle('Wishes', subtitle: '${wishes.length} ready-made messages'),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < wishes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    color: AppColors.card(context),
                    onTap: () => open(wish: i),
                    semanticLabel: '${wishes[i].text.of(_lang)}. Create status.',
                    child: Row(
                      children: [
                        Expanded(child: Text(wishes[i].text.of(_lang), style: AppTextStyles.bodyMedium)),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(Icons.edit_note_rounded, color: scheme.primary),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              SectionTitle('Designs', subtitle: '${designs.length} designs for ${f.nameEn}'),
              const SizedBox(height: AppSpacing.sm),
            ]),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverGrid.builder(gridDelegate: gridDelegate, itemCount: first, itemBuilder: (_, i) => card(i)),
          ),
          // Placement B: one native ad after the first four organic designs (only when more follow), full width, framed and
          // labelled "Sponsored · Advertisement", so it can never be mistaken for a template. Hidden for Premium and during an
          // ad-free window; zero height on no-fill.
          if (designs.length > first)
            const SliverToBoxAdapter(
              child: DiscoverAdSlot(
                placementKey: DiscoverAdPlacements.gallery,
                padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              ),
            ),
          if (designs.length > first)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              sliver: SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemCount: designs.length - first,
                itemBuilder: (_, i) => card(first + i),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------
// Quote category
// ---------------------------------------------------------------------------------------------------

class QuoteCategoryScreen extends ConsumerStatefulWidget {
  const QuoteCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  ConsumerState<QuoteCategoryScreen> createState() => _QuoteCategoryScreenState();
}

class _QuoteCategoryScreenState extends ConsumerState<QuoteCategoryScreen> {
  ContentLang _lang = ContentLang.en;

  @override
  Widget build(BuildContext context) {
    final quotes = ref.watch(quoteLibraryProvider).value;
    final catalog = ref.watch(templateCatalogProvider).value;
    if (quotes == null || catalog == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final c = quotes.byId(widget.categoryId);
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyState(title: 'Not found', body: 'This category is no longer available.'));
    }
    final designs = catalog.forGroup(c.id);
    final today = ref.watch(discoverClockProvider)();
    // Today's order: the featured quote first, so the screen also changes daily.
    final ordered = dailyOrder(c.items, today, salt: c.id);
    return Scaffold(
      appBar: AppBar(title: Text(c.name.en)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SegmentTabs<ContentLang>(
            padding: EdgeInsets.zero,
            tabs: [for (final l in ContentLang.values) SegmentTab(l, l.label)],
            selected: _lang,
            onChanged: (l) => setState(() => _lang = l),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < ordered.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
              child: _QuoteTile(
                quote: ordered[i],
                design: designs[i % designs.length],
                heading: c.name.of(_lang),
                lang: _lang,
                onTap: () => context.push(DiscoverRoutes.editor,
                    extra: quoteEditorArgs(c, designs,
                        designId: designs[i % designs.length].id, quoteIndex: c.items.indexOf(ordered[i]), lang: _lang)),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({required this.quote, required this.design, required this.heading, required this.lang, required this.onTap});
  final Quote quote;
  final DesignSpec design;
  final String heading;
  final ContentLang lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.card(context),
      onTap: onTap,
      semanticLabel: '${quote.text.of(lang)}. Create status.',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: ExcludeSemantics(
              child: DesignPreview(spec: design, content: DesignContent(heading: heading, message: quote.text.of(lang)), radius: 8),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(quote.text.of(lang), style: AppTextStyles.bodyMedium)),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------
// My Wishes: favourites and recently viewed
// ---------------------------------------------------------------------------------------------------

class MyWishesScreen extends ConsumerStatefulWidget {
  const MyWishesScreen({super.key});

  @override
  ConsumerState<MyWishesScreen> createState() => _MyWishesScreenState();
}

enum _MyTab { favourites, recent }

class _MyWishesScreenState extends ConsumerState<MyWishesScreen> {
  _MyTab _tab = _MyTab.favourites;

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(_tab == _MyTab.favourites ? favouritesProvider : recentProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishes'),
        actions: [
          if (_tab == _MyTab.recent && (list.value?.isNotEmpty ?? false))
            TextButton(
              onPressed: () async {
                await ref.read(userCollectionsProvider).clearRecent();
                ref.invalidate(recentProvider);
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SegmentTabs<_MyTab>(
              padding: EdgeInsets.zero,
              expand: true,
              tabs: const [SegmentTab(_MyTab.favourites, 'Favourites'), SegmentTab(_MyTab.recent, 'Recently viewed')],
              selected: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),
          Expanded(
            child: list.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const ErrorState(message: 'Could not load your saved wishes.'),
              data: (items) => items.isEmpty
                  ? EmptyState(
                      icon: _tab == _MyTab.favourites ? Icons.favorite_border : Icons.history,
                      title: _tab == _MyTab.favourites ? 'No favourites yet' : 'Nothing viewed yet',
                      body: _tab == _MyTab.favourites
                          ? 'Tap the heart in the editor to keep a wish and its design here.'
                          : 'Wishes and quotes you open appear here.',
                    )
                  : _SavedGrid(items: items),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedGrid extends ConsumerWidget {
  const _SavedGrid({required this.items});
  final List<SavedDesignRef> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(templateCatalogProvider).value;
    final wishes = ref.watch(wishLibraryProvider).value;
    final quotes = ref.watch(quoteLibraryProvider).value;
    final cal = ref.watch(festivalCalendarProvider).value;
    if (catalog == null || wishes == null || quotes == null || cal == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final resolved = <(SavedDesignRef, DesignSpec, DesignContent)>[];
    for (final r in items) {
      final spec = catalog.byId(r.templateId);
      if (spec == null) continue;
      if (r.kind == SavedKind.wish) {
        final w = wishes.byId(r.contentId);
        final f = w == null ? null : cal.byId(w.festivalId);
        if (w != null && f != null) resolved.add((r, spec, DesignContent(heading: f.greetEn, message: w.text.en)));
      } else {
        final q = quotes.quoteById(r.contentId);
        final c = q == null ? null : quotes.byId(q.categoryId);
        if (q != null && c != null) resolved.add((r, spec, DesignContent(heading: c.name.en, message: q.text.en)));
      }
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: AppSpacing.sm + 4,
        crossAxisSpacing: AppSpacing.sm + 4,
        childAspectRatio: 9 / 16,
      ),
      itemCount: resolved.length,
      itemBuilder: (context, i) {
        final (r, spec, content) = resolved[i];
        return Semantics(
          button: true,
          label: '${content.heading}: ${content.message}',
          child: GestureDetector(
            onTap: () => openSavedRef(context, ref, r),
            child: ExcludeSemantics(child: DesignPreview(spec: spec, content: content, radius: 10)),
          ),
        );
      },
    );
  }
}
