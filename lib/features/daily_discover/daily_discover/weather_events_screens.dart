// lib/features/daily_discover/daily_discover/weather_events_screens.dart
//
// Weather Status and Nearby Events screens. Both show only real data with its source and age; when data is
// unavailable they say so and offer something useful instead (city choice, seasonal ideas, own-event status).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/design_components.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/waz_components.dart';
import '../festival_calendar/festival_calendar.dart';
import '../festival_wishes/wishes.dart';
import '../nearby_events/events.dart';
import '../status_templates/design_preview.dart';
import '../status_templates/design_spec.dart';
import '../weather/location_service.dart';
import '../weather/weather_models.dart';
import '../weather/weather_repository.dart';
import 'design_editor_screen.dart';
import 'discover_navigation.dart';
import 'discover_providers.dart';

// ---------------------------------------------------------------------------------------------------
// Weather text and design choice (shared with the Home card)
// ---------------------------------------------------------------------------------------------------

String _deg(double c) => '${c.round()}°C';

BilingualText weatherHeading(WeatherSnapshot s, DateTime now) {
  final morning = now.hour >= 4 && now.hour < 12;
  final weekend = now.weekday == DateTime.saturday || now.weekday == DateTime.sunday;
  if (morning) return const BilingualText('Good Morning', 'सुप्रभात');
  if (weekend) return const BilingualText('Weekend Weather', 'वीकेंड का मौसम');
  return switch (s.kind) {
    WeatherKind.sunny => const BilingualText('Sunny Day', 'धूप भरा दिन'),
    WeatherKind.clearNight => const BilingualText('Clear Night', 'साफ़ रात'),
    WeatherKind.cloudy => const BilingualText('Cloudy Today', 'आज बादल छाए हैं'),
    WeatherKind.rainy => const BilingualText('Rainy Day', 'बारिश का दिन'),
    WeatherKind.cold => const BilingualText('Chilly Weather', 'ठंडा मौसम'),
    WeatherKind.hot => const BilingualText('Hot Day', 'गरम दिन'),
  };
}

/// The status message built strictly from the provider's data.
BilingualText weatherMessage(WeatherSnapshot s) {
  final today = s.forecast.isEmpty ? null : s.forecast.first;
  final rain = s.chanceOfRainToday;
  final en = [
    '${s.place.name} · ${_deg(s.tempC)} · ${s.conditionText}',
    'Humidity ${s.humidity}%${rain == null ? '' : ' · Rain chance $rain%'}',
    if (today != null) 'Today ${today.maxC.round()}° / ${today.minC.round()}°',
  ].join('\n');
  final hi = [
    '${s.place.name} · ${_deg(s.tempC)} · ${s.conditionText}',
    'नमी ${s.humidity}%${rain == null ? '' : ' · बारिश की संभावना $rain%'}',
    if (today != null) 'आज ${today.maxC.round()}° / ${today.minC.round()}°',
  ].join('\n');
  return BilingualText(en, hi);
}

/// Weather designs ordered so the ones matching the conditions come first.
List<DesignSpec> orderWeatherDesigns(List<DesignSpec> all, WeatherSnapshot s, DateTime now) {
  final preferred = <String>[
    if (now.hour >= 4 && now.hour < 12) 'weather_morning',
    if (now.weekday >= DateTime.saturday) 'weather_weekend',
    switch (s.kind) {
      WeatherKind.sunny => 'weather_sunny',
      WeatherKind.clearNight => 'weather_night',
      WeatherKind.cloudy => 'weather_cloudy',
      WeatherKind.rainy => 'weather_rainy',
      WeatherKind.cold => 'weather_cold',
      WeatherKind.hot => 'weather_hot',
    },
  ];
  int rank(DesignSpec d) {
    final i = preferred.indexOf(d.id);
    return i < 0 ? 100 : i;
  }

  return [...all]..sort((a, b) => rank(a).compareTo(rank(b)));
}

DesignEditorArgs weatherEditorArgs(WeatherResult r, List<DesignSpec> designs, String attribution, DateTime now) {
  final s = r.snapshot;
  return DesignEditorArgs(
    title: 'Weather Status',
    designs: orderWeatherDesigns(designs, s, now),
    heading: weatherHeading(s, now),
    messages: [EditorMessage(id: '', text: weatherMessage(s))],
    footer: '$attribution · updated ${formatClock(s.lastUpdated)}, ${formatDiscoverDate(s.lastUpdated, weekday: false)}',
  );
}

// ---------------------------------------------------------------------------------------------------
// Weather screen
// ---------------------------------------------------------------------------------------------------

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(weatherRepositoryProvider);
    final place = ref.watch(weatherPlaceProvider);
    final weather = ref.watch(weatherProvider);
    final provider = ref.watch(weatherProviderProvider);
    final now = ref.watch(discoverClockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Status'),
        actions: [
          if (repo.isConfigured && place.value != null)
            IconButton(
              tooltip: 'Refresh weather',
              onPressed: weather.isLoading ? null : () => ref.read(weatherProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: !repo.isConfigured
          ? const EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Live weather is not available',
              body: 'This version of WazApp is not connected to a weather service, so no weather is shown. '
                  'Festival wishes and quotes work as usual.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _PlaceCard(place: place.value),
                const SizedBox(height: AppSpacing.md),
                if (place.value != null)
                  weather.when(
                    skipLoadingOnRefresh: true,
                    loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
                    error: (e, _) => AppCard(
                      color: AppColors.card(context),
                      child: SizedBox(
                        height: 180,
                        child: ErrorState(
                          message: e is WeatherException ? e.message : 'Could not load the weather.',
                          onRetry: () => ref.invalidate(weatherProvider),
                        ),
                      ),
                    ),
                    data: (r) => r == null ? const SizedBox.shrink() : _WeatherDetails(result: r, now: now),
                  ),
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: () => ref.read(discoverLinkOpenerProvider)(provider.attributionUrl),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(provider.attribution),
                ),
              ],
            ),
    );
  }
}

class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({required this.place});
  final WeatherPlace? place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      color: AppColors.card(context),
      elevated: true,
      child: Row(
        children: [
          AccentIcon(icon: Icons.place_outlined, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place?.label ?? 'Choose your city', style: AppTextStyles.titleMedium),
                Text(
                  place == null ? 'Pick a city or use your approximate location.' : 'Weather for this place',
                  style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          TextButton(onPressed: () => showPlacePicker(context, ref), child: Text(place == null ? 'Choose' : 'Change')),
        ],
      ),
    );
  }
}

/// City picker: approximate location (asked only now), search (via the weather provider) or a quick list.
Future<void> showPlacePicker(BuildContext context, WidgetRef ref) async {
  final place = await showModalBottomSheet<WeatherPlace>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _PlacePickerSheet(),
  );
  if (place != null) await ref.read(weatherPlaceProvider.notifier).choose(place);
}

class _PlacePickerSheet extends ConsumerStatefulWidget {
  const _PlacePickerSheet();

  @override
  ConsumerState<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<_PlacePickerSheet> {
  final _query = TextEditingController();
  List<WeatherPlace>? _results;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.length < 2) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await ref.read(weatherRepositoryProvider).search(q);
      if (mounted) setState(() => _results = r);
    } on WeatherException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _useLocation() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final loc = ref.read(locationServiceProvider);
    final r = await loc.approximatePosition();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (r.outcome) {
      case LocationOutcome.ok:
        // The name is filled in from the weather response; until then show coordinates honestly.
        Navigator.pop(context, WeatherPlace(name: kMyLocationName, lat: r.lat!, lon: r.lon!));
      case LocationOutcome.denied:
        setState(() => _error = 'Location permission was not given. You can pick a city instead.');
      case LocationOutcome.deniedForever:
        setState(() => _error = 'Location is blocked for WazApp. Allow it in Settings, or pick a city.');
      case LocationOutcome.serviceOff:
        setState(() => _error = 'Location is turned off on this device. Pick a city instead.');
      case LocationOutcome.failed:
        setState(() => _error = 'Your location could not be found. Pick a city instead.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cities = [for (final c in kIndianCities) WeatherPlace(name: c.$1, region: c.$2, country: 'India', lat: c.$3, lon: c.$4)];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
          children: [
            Text('Choose a place', style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _busy ? null : _useLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Use my approximate location'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                labelText: 'Search a city',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(tooltip: 'Search', onPressed: _busy ? null : _search, icon: const Icon(Icons.search)),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: kColorWarning)),
              ),
            if (_results != null) ...[
              const SizedBox(height: AppSpacing.sm),
              if (_results!.isEmpty) const Text('No places found.'),
              for (final p in _results!)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(p.name),
                  subtitle: Text([p.region, p.country].where((s) => s.isNotEmpty).join(', ')),
                  onTap: () => Navigator.pop(context, p),
                ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text('Popular cities', style: AppTextStyles.labelLarge.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final c in cities) ActionChip(label: Text(c.name), onPressed: () => Navigator.pop(context, c))],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherDetails extends ConsumerWidget {
  const _WeatherDetails({required this.result, required this.now});
  final WeatherResult result;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final s = result.snapshot;
    final catalog = ref.watch(templateCatalogProvider).value;
    final attribution = ref.watch(weatherProviderProvider).attribution;
    final usable = result.currentUsable(now);
    final stale = result.isStale(now) || result.refreshError != null;
    final designs = catalog == null ? const <DesignSpec>[] : orderWeatherDesigns(catalog.forGroup('weather'), s, now);
    final args = weatherEditorArgs(result, designs, attribution, now);
    final content = DesignContent(heading: args.heading.en, message: args.messages.first.text.en, footer: args.footer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stale)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: StatusPill(
              icon: Icons.history,
              color: kColorWarning,
              label: result.refreshError != null
                  ? '${result.refreshError!.message} Showing data from ${formatClock(result.fetchedAt)}.'
                  : 'Last updated ${formatClock(result.fetchedAt)} — pull Refresh for newer data.',
            ),
          ),
        AppCard(
          color: AppColors.card(context),
          elevated: true,
          child: usable
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.place.label, style: AppTextStyles.titleMedium),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(_deg(s.tempC), style: AppTextStyles.displaySmall.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(s.conditionText, style: AppTextStyles.titleMedium)),
                      ],
                    ),
                    Text(
                      'Feels like ${_deg(s.feelsLikeC)} · Humidity ${s.humidity}%'
                      '${s.chanceOfRainToday == null ? '' : ' · Rain chance ${s.chanceOfRainToday}%'}',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('Observed ${formatClock(s.lastUpdated)} · fetched ${formatClock(result.fetchedAt)}',
                        style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                )
              : Text(
                  'Current conditions for ${s.place.label} are more than an hour old and are no longer shown. '
                  'Connect to the internet and tap Refresh.',
                  style: AppTextStyles.bodyMedium,
                ),
        ),
        if (s.forecast.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          const SectionTitle('Next days'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (final f in s.forecast)
                Expanded(
                  child: AppCard(
                    color: AppColors.card(context),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      children: [
                        Text(formatDiscoverDate(f.date).split(',').first, style: AppTextStyles.labelLarge),
                        Text('${f.maxC.round()}° / ${f.minC.round()}°', style: AppTextStyles.titleSmall),
                        Text(f.conditionText, maxLines: 2, textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
                        if (f.chanceOfRain != null) Text('Rain ${f.chanceOfRain}%', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (usable && designs.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle('Weather status designs', subtitle: 'Made from the live data above'),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: designs.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 4),
              itemBuilder: (context, i) => Semantics(
                button: true,
                label: '${designs[i].name} weather status',
                child: GestureDetector(
                  onTap: () => context.push(DiscoverRoutes.editor,
                      extra: DesignEditorArgs(
                        title: args.title,
                        designs: args.designs,
                        heading: args.heading,
                        messages: args.messages,
                        footer: args.footer,
                        initialDesignId: designs[i].id,
                      )),
                  child: ExcludeSemantics(child: DesignPreview(spec: designs[i], content: content, radius: 12)),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------
// Nearby events
// ---------------------------------------------------------------------------------------------------

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(eventsSourceProvider);
    final place = ref.watch(weatherPlaceProvider).value;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Events')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            color: AppColors.card(context),
            elevated: true,
            child: Row(
              children: [
                AccentIcon(icon: Icons.place_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(place?.label ?? 'No city chosen', style: AppTextStyles.titleMedium)),
                TextButton(onPressed: () => showPlacePicker(context, ref), child: Text(place == null ? 'Choose' : 'Change')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (source.isConfigured && place != null)
            _EventsList(source: source, city: place.name)
          else
            AppCard(
              color: AppColors.card(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No verified event listings yet', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'WazApp only lists events from licensed sources with real dates and venues. None of the free '
                    'sources we checked covers Indian cities reliably, so instead of guessing we show ideas below.',
                    style: AppTextStyles.bodyMedium.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle('Your own event', subtitle: 'Birthday party, puja, match, meetup — make a status for it'),
          const SizedBox(height: AppSpacing.sm),
          GradientButton(
            label: 'Create event status',
            icon: Icons.event_available_rounded,
            onPressed: () => showOwnEventSheet(context, ref),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle('Seasonal status ideas'),
          const SizedBox(height: AppSpacing.sm),
          const _SeasonalIdeas(),
        ],
      ),
    );
  }
}

class _EventsList extends ConsumerStatefulWidget {
  const _EventsList({required this.source, required this.city});
  final EventsSource source;
  final String city;

  @override
  ConsumerState<_EventsList> createState() => _EventsListState();
}

class _EventsListState extends ConsumerState<_EventsList> {
  late Future<List<DiscoverEvent>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.source.eventsNear(widget.city, from: ref.read(discoverClockProvider)());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DiscoverEvent>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return const Text('Events could not be loaded.');
        final events = snap.data ?? const [];
        if (events.isEmpty) return Text('No events found for ${widget.city} from ${widget.source.name}.');
        return Column(children: [for (final e in events) _EventTile(event: e)]);
      },
    );
  }
}

class _EventTile extends ConsumerWidget {
  const _EventTile({required this.event});
  final DiscoverEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final when = '${formatDiscoverDate(event.start)}${event.timeKnown ? ' · ${formatClock(event.start)}' : ''}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(event.name),
      subtitle: Text('${event.category.label} · $when\n${event.venue}, ${event.city}\nSource: ${event.sourceName}'),
      isThreeLine: true,
      trailing: event.url == null
          ? null
          : IconButton(
              tooltip: 'Open event page',
              onPressed: () => ref.read(discoverLinkOpenerProvider)(event.url!),
              icon: const Icon(Icons.open_in_new),
            ),
      onTap: () async {
        final catalog = await ref.read(templateCatalogProvider.future);
        if (!context.mounted) return;
        context.push(DiscoverRoutes.editor,
            extra: DesignEditorArgs(
              title: 'Event Status',
              designs: catalog.forGroup('event'),
              heading: BilingualText(event.name, event.name),
              messages: [
                EditorMessage(id: '', text: BilingualText('$when\n${event.venue}, ${event.city}', '$when\n${event.venue}, ${event.city}')),
              ],
              footer: 'Source: ${event.sourceName}',
            ));
      },
    );
  }
}

Future<void> showOwnEventSheet(BuildContext context, WidgetRef ref) async {
  final details = await showModalBottomSheet<OwnEventDetails>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _OwnEventSheet(),
  );
  if (details == null || !context.mounted) return;
  final catalog = await ref.read(templateCatalogProvider.future);
  if (!context.mounted) return;
  final (heading, message) = details.toHeadingAndMessage(formatDate: formatDiscoverDate);
  context.push(DiscoverRoutes.editor,
      extra: DesignEditorArgs(
        title: 'Event Status',
        designs: catalog.forGroup('event'),
        heading: BilingualText(heading, heading),
        messages: [EditorMessage(id: '', text: BilingualText(message, message))],
      ));
}

class _OwnEventSheet extends StatefulWidget {
  const _OwnEventSheet();

  @override
  State<_OwnEventSheet> createState() => _OwnEventSheetState();
}

class _OwnEventSheetState extends State<_OwnEventSheet> {
  final _title = TextEditingController();
  final _time = TextEditingController();
  final _venue = TextEditingController();
  final _note = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    for (final c in [_title, _time, _venue, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your event', style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Event name', border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 2),
                  initialDate: _date ?? now,
                );
                if (d != null) setState(() => _date = d);
              },
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(_date == null ? 'Add date (optional)' : formatDiscoverDate(_date!)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: _time, maxLength: 20, decoration: const InputDecoration(labelText: 'Time (optional)', border: OutlineInputBorder())),
            TextField(controller: _venue, maxLength: 60, decoration: const InputDecoration(labelText: 'Place (optional)', border: OutlineInputBorder())),
            TextField(controller: _note, maxLength: 80, decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder())),
            const SizedBox(height: AppSpacing.sm),
            GradientButton(
              label: 'Continue',
              onPressed: _title.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(
                        context,
                        OwnEventDetails(title: _title.text, date: _date, time: _time.text, venue: _venue.text, note: _note.text),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeasonalIdeas extends ConsumerWidget {
  const _SeasonalIdeas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingFestivalsProvider).value ?? const <FestivalOccurrence>[];
    final today = ref.watch(discoverClockProvider)();
    final weatherOn = ref.watch(weatherRepositoryProvider).isConfigured;
    final ideas = <Widget>[
      for (final o in upcoming.take(4))
        ActionChip(
          avatar: const Icon(Icons.celebration_outlined, size: 18),
          label: Text('${o.festival.nameEn} · ${countdownLabel(o, today)}'),
          onPressed: () => context.push('${DiscoverRoutes.festival}/${o.festival.id}'),
        ),
      ActionChip(
        avatar: const Icon(Icons.weekend_outlined, size: 18),
        label: const Text('Weekend wishes'),
        onPressed: () => context.push('${DiscoverRoutes.quotes}/weekend'),
      ),
      if (weatherOn)
        ActionChip(
          avatar: const Icon(Icons.wb_sunny_outlined, size: 18),
          label: const Text("Today's weather status"),
          onPressed: () => context.push(DiscoverRoutes.weather),
        ),
    ];
    return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: ideas);
  }
}
