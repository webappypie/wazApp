// lib/features/daily_discover/daily_discover/discover_providers.dart
//
// Riverpod wiring for Daily Discover. Bundled content loads from assets once; network-backed parts
// (weather) are isolated behind their own providers so a failure there never affects the rest of Home.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/providers.dart';
import '../content_cache/content_store.dart';
import '../daily_quotes/daily_quotes.dart';
import '../festival_calendar/festival_calendar.dart';
import '../festival_wishes/wishes.dart';
import '../nearby_events/events.dart';
import '../status_templates/design_export_service.dart';
import '../status_templates/template_catalog.dart';
import '../weather/location_service.dart';
import '../weather/weather_models.dart';
import '../weather/weather_repository.dart';

/// "Now" for everything date-based (festival priority, daily rotation). Tests pin it.
final discoverClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Loads a bundled text asset (tests can override to read from disk).
final discoverAssetLoaderProvider = Provider<Future<String> Function(String path)>((ref) => rootBundle.loadString);

final festivalCalendarProvider = FutureProvider<FestivalCalendar>((ref) async {
  final load = ref.watch(discoverAssetLoaderProvider);
  return FestivalCalendar.parse(await load('assets/discover/festivals.json'));
});

final templateCatalogProvider = FutureProvider<TemplateCatalog>((ref) async {
  final load = ref.watch(discoverAssetLoaderProvider);
  return TemplateCatalog.parse(await load('assets/discover/templates.json'));
});

final wishLibraryProvider = FutureProvider<WishLibrary>((ref) async {
  final load = ref.watch(discoverAssetLoaderProvider);
  return WishLibrary.parse(await load('assets/discover/wishes.json'));
});

final quoteLibraryProvider = FutureProvider<QuoteLibrary>((ref) async {
  final load = ref.watch(discoverAssetLoaderProvider);
  return QuoteLibrary.parse(await load('assets/discover/quotes.json'));
});

final discoverStoreProvider = Provider<KeyValueStore>((ref) => const PrefsKeyValueStore());

final userCollectionsProvider = Provider<UserCollections>((ref) => UserCollections(ref.watch(discoverStoreProvider)));

final favouritesProvider = FutureProvider<List<SavedDesignRef>>((ref) => ref.watch(userCollectionsProvider).favourites());
final recentProvider = FutureProvider<List<SavedDesignRef>>((ref) => ref.watch(userCollectionsProvider).recent());

/// How many times Home has been opened today (advances the daily rotation one step per visit).
class HomeVisitCounter extends Notifier<int> {
  @override
  int build() => 0;

  Future<void> bump() async {
    final store = ref.read(discoverStoreProvider);
    final now = ref.read(discoverClockProvider)();
    final key = 'discover.visits.${now.year}-${now.month}-${now.day}';
    final n = int.tryParse(await store.getString(key) ?? '') ?? 0;
    await store.setString(key, '${n + 1}');
    if (ref.mounted) state = n;
  }
}

final homeVisitProvider = NotifierProvider<HomeVisitCounter, int>(HomeVisitCounter.new);

/// Prioritised festivals for "today" (recomputed when the clock provider changes).
final prioritizedFestivalsProvider = FutureProvider<List<FestivalOccurrence>>((ref) async {
  final cal = await ref.watch(festivalCalendarProvider.future);
  return cal.prioritized(ref.watch(discoverClockProvider)());
});

final upcomingFestivalsProvider = FutureProvider<List<FestivalOccurrence>>((ref) async {
  final cal = await ref.watch(festivalCalendarProvider.future);
  return cal.upcoming(ref.watch(discoverClockProvider)(), horizonDays: 400);
});

// --- Status export -------------------------------------------------------------------------------

final designExportServiceProvider = Provider<DesignExportService>(
  (ref) => DesignExportService(library: ref.watch(libraryServiceProvider), tempDir: ref.watch(exportTempDirProvider)),
);

// --- Weather ---------------------------------------------------------------------------------------

final weatherProviderProvider = Provider<WeatherProvider>(
  (ref) => WeatherApiComProvider(apiKey: WeatherApiComProvider.keyFromEnvironment),
);

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final store = ref.watch(discoverStoreProvider);
  return WeatherRepository(
    provider: ref.watch(weatherProviderProvider),
    cache: ContentCache(store),
    // Per device: at most one call per 2 minutes and 24 per day. With 30-minute caching a typical user
    // needs 2–4 calls a day, which keeps the shared 100k/month free quota usable.
    limiter: RateLimiter(store, minInterval: const Duration(minutes: 2), dailyCap: 24),
    clock: ref.watch(discoverClockProvider),
  );
});

final locationServiceProvider = Provider<LocationService>((ref) => const GeolocatorLocationService());

/// Placeholder name for a GPS position until the weather service names it.
const kMyLocationName = 'My location';

/// The place the user chose (manual city or approximate location). Null until they choose — the app
/// never guesses a location.
class WeatherPlaceNotifier extends AsyncNotifier<WeatherPlace?> {
  static const _key = 'discover.weather.place';

  @override
  Future<WeatherPlace?> build() async {
    final raw = await ref.watch(discoverStoreProvider).getString(_key);
    if (raw == null) return null;
    try {
      return WeatherPlace.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> choose(WeatherPlace place) async {
    await ref.read(discoverStoreProvider).setString(_key, jsonEncode(place.toJson()));
    state = AsyncData(place);
  }

  Future<void> clear() async {
    await ref.read(discoverStoreProvider).remove(_key);
    state = const AsyncData(null);
  }
}

final weatherPlaceProvider = AsyncNotifierProvider<WeatherPlaceNotifier, WeatherPlace?>(WeatherPlaceNotifier.new);

/// Weather for the chosen place. Null data = no place chosen yet.
class WeatherNotifier extends AsyncNotifier<WeatherResult?> {
  @override
  Future<WeatherResult?> build() async {
    final place = await ref.watch(weatherPlaceProvider.future);
    if (place == null) return null;
    final repo = ref.watch(weatherRepositoryProvider);
    if (!repo.isConfigured) throw const WeatherException(WeatherFailure.notConfigured);
    final result = await repo.load(place);
    // "Use my location" stores coordinates only; adopt the provider's place name (same coordinates).
    if (place.name == kMyLocationName) {
      final named = result.snapshot.place;
      Future.microtask(() => ref.read(weatherPlaceProvider.notifier).choose(
            WeatherPlace(name: named.name, region: named.region, country: named.country, lat: place.lat, lon: place.lon),
          ));
    }
    return result;
  }

  /// User-initiated refresh: keeps showing current data while loading.
  Future<void> refresh() async {
    final place = ref.read(weatherPlaceProvider).value;
    if (place == null) return;
    final repo = ref.read(weatherRepositoryProvider);
    state = await AsyncValue.guard(() => repo.load(place, force: true));
  }
}

final weatherProvider = AsyncNotifierProvider<WeatherNotifier, WeatherResult?>(WeatherNotifier.new);

/// Opens attribution / source links in the browser (tests record instead).
final discoverLinkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

// --- Events ------------------------------------------------------------------------------------------

final eventsSourceProvider = Provider<EventsSource>((ref) => const NoEventsSource());
