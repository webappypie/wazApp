// lib/features/daily_discover/weather/weather_repository.dart
//
// Weather data source (replaceable) + caching/rate limiting.
//
// Provider: WeatherAPI.com Free plan (verified 2026-11-08: free for commercial use, 100,000 calls/month,
// 3-day forecast, search included; the data must be credited to WeatherAPI.com; current conditions may be
// cached up to 60 minutes and forecasts up to 24 hours). The key is injected at build time with
// --dart-define=WEATHERAPI_KEY=... and is never committed. Without a key the feature says "not set up" —
// no weather is ever invented.

import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import '../content_cache/content_store.dart';
import 'weather_models.dart';

enum WeatherFailure { notConfigured, offline, quotaOrKey, notFound, rateLimited, unknown }

class WeatherException implements Exception {
  const WeatherException(this.failure, [this.detail]);
  final WeatherFailure failure;
  final String? detail;

  String get message => switch (failure) {
        WeatherFailure.notConfigured => 'Weather is not set up in this build.',
        WeatherFailure.offline => 'No internet connection.',
        WeatherFailure.quotaOrKey => 'The weather service is unavailable right now. Please try later.',
        WeatherFailure.notFound => 'That place was not found.',
        WeatherFailure.rateLimited => 'Updated a moment ago. Try again in a little while.',
        WeatherFailure.unknown => 'Could not load the weather.',
      };

  @override
  String toString() => 'WeatherException($failure${detail == null ? '' : ': $detail'})';
}

abstract class WeatherProvider {
  bool get isConfigured;

  /// Credit shown wherever the data appears (terms requirement).
  String get attribution;
  Uri get attributionUrl;

  Future<WeatherSnapshot> fetch(WeatherPlace place);
  Future<List<WeatherPlace>> search(String query);
}

class WeatherApiComProvider implements WeatherProvider {
  WeatherApiComProvider({required this.apiKey, http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  static const keyFromEnvironment = String.fromEnvironment('WEATHERAPI_KEY');

  final String apiKey;
  final http.Client _client;
  final Duration timeout;

  @override
  bool get isConfigured => apiKey.isNotEmpty;

  @override
  String get attribution => 'Powered by WeatherAPI.com';

  @override
  Uri get attributionUrl => Uri.parse('https://www.weatherapi.com/');

  Future<Object?> _get(String path, Map<String, String> params) async {
    if (!isConfigured) throw const WeatherException(WeatherFailure.notConfigured);
    final uri = Uri.https('api.weatherapi.com', '/v1/$path', {'key': apiKey, ...params});
    http.Response res;
    try {
      res = await _client.get(uri).timeout(timeout);
    } on SocketException {
      throw const WeatherException(WeatherFailure.offline);
    } on TimeoutException {
      throw const WeatherException(WeatherFailure.offline, 'timeout');
    } on http.ClientException catch (e) {
      throw WeatherException(WeatherFailure.offline, e.message);
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw WeatherException(WeatherFailure.unknown, 'HTTP ${res.statusCode}');
    }
    if (res.statusCode == 200) return body;
    // Never log the URL: it carries the key.
    final code = body is Map ? ((body['error'] as Map?)?['code'] as int?) : null;
    if (code == 1006) throw const WeatherException(WeatherFailure.notFound);
    if (res.statusCode == 401 || res.statusCode == 403 || code == 2006 || code == 2007 || code == 2008) {
      throw WeatherException(WeatherFailure.quotaOrKey, 'code $code');
    }
    throw WeatherException(WeatherFailure.unknown, 'HTTP ${res.statusCode} code $code');
  }

  @override
  Future<WeatherSnapshot> fetch(WeatherPlace place) async {
    final j = await _get('forecast.json', {'q': place.query, 'days': '3', 'aqi': 'no', 'alerts': 'no'}) as Map<String, dynamic>;
    return parseWeatherApiForecast(j, fallbackPlace: place);
  }

  @override
  Future<List<WeatherPlace>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final list = await _get('search.json', {'q': q}) as List;
    return [
      for (final e in list)
        WeatherPlace(
          name: (e as Map)['name'] as String,
          region: e['region'] as String? ?? '',
          country: e['country'] as String? ?? '',
          lat: (e['lat'] as num).toDouble(),
          lon: (e['lon'] as num).toDouble(),
        ),
    ];
  }
}

/// Parses a WeatherAPI.com `forecast.json` body. Throws [FormatException] on missing fields.
WeatherSnapshot parseWeatherApiForecast(Map<String, dynamic> j, {WeatherPlace? fallbackPlace}) {
  final loc = j['location'] as Map<String, dynamic>;
  final cur = j['current'] as Map<String, dynamic>;
  final cond = cur['condition'] as Map<String, dynamic>;
  final days = ((j['forecast'] as Map<String, dynamic>?)?['forecastday'] as List?) ?? const [];
  final place = WeatherPlace(
    name: loc['name'] as String,
    region: loc['region'] as String? ?? '',
    country: loc['country'] as String? ?? '',
    lat: (loc['lat'] as num?)?.toDouble() ?? fallbackPlace?.lat ?? 0,
    lon: (loc['lon'] as num?)?.toDouble() ?? fallbackPlace?.lon ?? 0,
  );
  return WeatherSnapshot(
    place: place,
    tempC: (cur['temp_c'] as num).toDouble(),
    feelsLikeC: (cur['feelslike_c'] as num? ?? cur['temp_c'] as num).toDouble(),
    humidity: (cur['humidity'] as num).toInt(),
    conditionText: (cond['text'] as String).trim(),
    conditionCode: (cond['code'] as num).toInt(),
    isDay: (cur['is_day'] as num? ?? 1) == 1,
    lastUpdated: DateTime.fromMillisecondsSinceEpoch((cur['last_updated_epoch'] as num).toInt() * 1000),
    forecast: [
      for (final d in days)
        () {
          final day = (d as Map<String, dynamic>)['day'] as Map<String, dynamic>;
          final c = day['condition'] as Map<String, dynamic>;
          return DailyForecast(
            date: DateTime.parse(d['date'] as String),
            maxC: (day['maxtemp_c'] as num).toDouble(),
            minC: (day['mintemp_c'] as num).toDouble(),
            conditionText: (c['text'] as String).trim(),
            conditionCode: (c['code'] as num).toInt(),
            chanceOfRain: (day['daily_chance_of_rain'] as num?)?.toInt(),
          );
        }(),
    ],
  );
}

/// What the UI gets: real data plus how old it is.
class WeatherResult {
  const WeatherResult({required this.snapshot, required this.fetchedAt, required this.fromCache, this.refreshError});

  final WeatherSnapshot snapshot;
  final DateTime fetchedAt;
  final bool fromCache;

  /// Set when a refresh failed and cached data is shown instead.
  final WeatherException? refreshError;

  /// Older than the freshness window: shown with a clear "last updated" warning.
  bool isStale(DateTime now) => now.difference(fetchedAt) > WeatherRepository.freshFor;

  /// Current conditions may only be shown for [WeatherRepository.currentMaxAge] (provider caching terms).
  bool currentUsable(DateTime now) => now.difference(fetchedAt) <= WeatherRepository.currentMaxAge;
}

class WeatherRepository {
  WeatherRepository({required this.provider, required this.cache, required this.limiter, DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final WeatherProvider provider;
  final ContentCache cache;
  final RateLimiter limiter;
  final DateTime Function() _now;

  /// Reuse cached data without a call for this long.
  static const freshFor = Duration(minutes: 30);

  /// WeatherAPI terms: current conditions cached at most 60 minutes, forecasts 24 hours.
  static const currentMaxAge = Duration(minutes: 60);
  static const forecastMaxAge = Duration(hours: 24);

  bool get isConfigured => provider.isConfigured;

  /// Cached data younger than 24 h for [place], if any.
  Future<WeatherResult?> cached(WeatherPlace place) async {
    final e = await cache.read(place.cacheKey);
    if (e == null || e.age(_now()) > forecastMaxAge) return null;
    try {
      return WeatherResult(
        snapshot: WeatherSnapshot.fromJson(e.data! as Map<String, dynamic>),
        fetchedAt: e.fetchedAt,
        fromCache: true,
      );
    } on Object {
      await cache.remove(place.cacheKey);
      return null;
    }
  }

  /// Returns fresh cache when available; otherwise calls the provider (within the rate limit).
  /// [force] skips the freshness check (user pressed Refresh) but not the rate limit.
  /// On failure, falls back to cache (marked with [WeatherResult.refreshError]); throws only when there is
  /// nothing to show.
  Future<WeatherResult> load(WeatherPlace place, {bool force = false}) async {
    if (!provider.isConfigured) throw const WeatherException(WeatherFailure.notConfigured);
    final now = _now();
    final old = await cached(place);
    if (!force && old != null && !old.isStale(now)) return old;
    if (!await limiter.tryAcquire('weather', now)) {
      if (old != null) {
        return WeatherResult(snapshot: old.snapshot, fetchedAt: old.fetchedAt, fromCache: true,
            refreshError: const WeatherException(WeatherFailure.rateLimited));
      }
      throw const WeatherException(WeatherFailure.rateLimited);
    }
    try {
      final snap = await provider.fetch(place);
      // Cache under the requested place so the next lookup hits even if the provider renames it.
      await cache.write(place.cacheKey, snap.toJson(), now);
      return WeatherResult(snapshot: snap, fetchedAt: now, fromCache: false);
    } on WeatherException catch (e) {
      if (old != null) return WeatherResult(snapshot: old.snapshot, fetchedAt: old.fetchedAt, fromCache: true, refreshError: e);
      rethrow;
    } on FormatException catch (e) {
      final err = WeatherException(WeatherFailure.unknown, e.message);
      if (old != null) return WeatherResult(snapshot: old.snapshot, fetchedAt: old.fetchedAt, fromCache: true, refreshError: err);
      throw err;
    }
  }

  Future<List<WeatherPlace>> search(String query) => provider.search(query);
}
