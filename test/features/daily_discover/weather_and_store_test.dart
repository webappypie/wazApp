// Weather provider parsing, caching within the provider's terms, rate limiting, offline fallback and quota
// errors; plus favourites/recent persistence.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wazapp/features/daily_discover/content_cache/content_store.dart';
import 'package:wazapp/features/daily_discover/nearby_events/events.dart';
import 'package:wazapp/features/daily_discover/weather/weather_models.dart';
import 'package:wazapp/features/daily_discover/weather/weather_repository.dart';

/// A trimmed real-shape WeatherAPI.com forecast.json response.
Map<String, dynamic> forecastJson({double temp = 31.2, int code = 1000, int isDay = 1, int updated = 1793000000}) => {
      'location': {'name': 'Pune', 'region': 'Maharashtra', 'country': 'India', 'lat': 18.53, 'lon': 73.87, 'localtime': '2026-11-08 9:00'},
      'current': {
        'last_updated_epoch': updated,
        'temp_c': temp,
        'feelslike_c': temp + 1.4,
        'humidity': 58,
        'is_day': isDay,
        'condition': {'text': 'Sunny ', 'code': code, 'icon': '//cdn.weatherapi.com/x.png'},
      },
      'forecast': {
        'forecastday': [
          for (var i = 0; i < 3; i++)
            {
              'date': '2026-11-${(8 + i).toString().padLeft(2, '0')}',
              'day': {
                'maxtemp_c': 32.0 + i,
                'mintemp_c': 18.4,
                'daily_chance_of_rain': 10 * i,
                'condition': {'text': 'Partly cloudy', 'code': 1003},
              },
            },
        ],
      },
    };

class Clock {
  DateTime now = DateTime(2026, 11, 8, 9);
  DateTime call() => now;
}

void main() {
  const pune = WeatherPlace(name: 'Pune', region: 'Maharashtra', lat: 18.520, lon: 73.856);

  group('WeatherAPI.com provider', () {
    test('parses the documented fields', () {
      final s = parseWeatherApiForecast(forecastJson());
      expect(s.place.name, 'Pune');
      expect(s.tempC, 31.2);
      expect(s.humidity, 58);
      expect(s.conditionText, 'Sunny');
      expect(s.chanceOfRainToday, 0);
      expect(s.forecast, hasLength(3));
      expect(s.forecast[2].chanceOfRain, 20);
      expect(s.lastUpdated, DateTime.fromMillisecondsSinceEpoch(1793000000 * 1000));
      expect(WeatherSnapshot.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>), s);
    });

    test('sends key, lat/lon and 3 days; maps quota/key errors without leaking the key', () async {
      late Uri seen;
      final ok = WeatherApiComProvider(
        apiKey: 'secret-key',
        client: MockClient((r) async {
          seen = r.url;
          return http.Response(jsonEncode(forecastJson()), 200);
        }),
      );
      await ok.fetch(pune);
      expect(seen.host, 'api.weatherapi.com');
      expect(seen.path, '/v1/forecast.json');
      expect(seen.queryParameters, containsPair('q', '18.520,73.856'));
      expect(seen.queryParameters, containsPair('days', '3'));

      final quota = WeatherApiComProvider(
        apiKey: 'secret-key',
        client: MockClient((_) async => http.Response('{"error":{"code":2007,"message":"API key has exceeded calls per month quota."}}', 403)),
      );
      await expectLater(
        quota.fetch(pune),
        throwsA(isA<WeatherException>()
            .having((e) => e.failure, 'failure', WeatherFailure.quotaOrKey)
            .having((e) => e.toString(), 'text', isNot(contains('secret-key')))),
      );

      final offline = WeatherApiComProvider(apiKey: 'k', client: MockClient((_) async => throw http.ClientException('no route')));
      await expectLater(offline.fetch(pune), throwsA(isA<WeatherException>().having((e) => e.failure, 'f', WeatherFailure.offline)));

      final notFound = WeatherApiComProvider(apiKey: 'k', client: MockClient((_) async => http.Response('{"error":{"code":1006}}', 400)));
      await expectLater(notFound.search('zzzz'), throwsA(isA<WeatherException>().having((e) => e.failure, 'f', WeatherFailure.notFound)));
    });

    test('no key → not configured, and no request is made', () async {
      var calls = 0;
      final p = WeatherApiComProvider(apiKey: '', client: MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }));
      expect(p.isConfigured, isFalse);
      await expectLater(p.fetch(pune), throwsA(isA<WeatherException>().having((e) => e.failure, 'f', WeatherFailure.notConfigured)));
      expect(calls, 0);
    });

    test('search parses the array response', () async {
      final p = WeatherApiComProvider(
        apiKey: 'k',
        client: MockClient((_) async => http.Response(
            jsonEncode([
              {'id': 1, 'name': 'Pune', 'region': 'Maharashtra', 'country': 'India', 'lat': 18.53, 'lon': 73.87, 'url': 'pune'},
            ]),
            200)),
      );
      final r = await p.search('pun');
      expect(r.single.label, 'Pune, Maharashtra');
      expect(await p.search('p'), isEmpty, reason: 'too short: no call');
    });
  });

  group('WeatherRepository', () {
    late Clock clock;
    late MemoryKeyValueStore store;
    late int calls;
    late http.Response Function() respond;

    WeatherRepository repo({int dailyCap = 24}) => WeatherRepository(
          provider: WeatherApiComProvider(
            apiKey: 'k',
            client: MockClient((_) async {
              calls++;
              return respond();
            }),
          ),
          cache: ContentCache(store),
          limiter: RateLimiter(store, minInterval: const Duration(minutes: 2), dailyCap: dailyCap),
          clock: clock.call,
        );

    setUp(() {
      clock = Clock();
      store = MemoryKeyValueStore();
      calls = 0;
      respond = () => http.Response(jsonEncode(forecastJson()), 200);
    });

    test('caches for 30 minutes, then refetches', () async {
      final r = repo();
      final a = await r.load(pune);
      expect(a.fromCache, isFalse);
      clock.now = clock.now.add(const Duration(minutes: 20));
      final b = await r.load(pune);
      expect(b.fromCache, isTrue);
      expect(calls, 1);
      clock.now = clock.now.add(const Duration(minutes: 15));
      expect((await r.load(pune)).fromCache, isFalse);
      expect(calls, 2);
    });

    test('Refresh is rate limited (2 min) and falls back to cached data with a notice', () async {
      final r = repo();
      await r.load(pune);
      final again = await r.load(pune, force: true);
      expect(calls, 1);
      expect(again.refreshError?.failure, WeatherFailure.rateLimited);
      clock.now = clock.now.add(const Duration(minutes: 3));
      expect((await r.load(pune, force: true)).fromCache, isFalse);
      expect(calls, 2);
    });

    test('daily cap per device', () async {
      final r = repo(dailyCap: 2);
      for (var i = 0; i < 4; i++) {
        clock.now = clock.now.add(const Duration(minutes: 31));
        await r.load(pune);
      }
      expect(calls, 2);
      clock.now = DateTime(2026, 11, 9, 8);
      await r.load(pune);
      expect(calls, 3, reason: 'budget resets the next day');
    });

    test('offline: cached data is shown as stale with the error; without cache the error surfaces', () async {
      final r = repo();
      respond = () => throw http.ClientException('offline');
      await expectLater(r.load(pune), throwsA(isA<WeatherException>()));

      respond = () => http.Response(jsonEncode(forecastJson()), 200);
      clock.now = clock.now.add(const Duration(minutes: 3));
      await r.load(pune);
      respond = () => throw http.ClientException('offline');
      clock.now = clock.now.add(const Duration(minutes: 45));
      final stale = await r.load(pune);
      expect(stale.fromCache, isTrue);
      expect(stale.refreshError?.failure, WeatherFailure.offline);
      expect(stale.isStale(clock.now), isTrue);
      expect(stale.currentUsable(clock.now), isTrue);
      clock.now = clock.now.add(const Duration(minutes: 30));
      final old = await r.load(pune);
      expect(old.currentUsable(clock.now), isFalse, reason: 'current conditions are never shown after 60 min');
      clock.now = clock.now.add(const Duration(hours: 24));
      await expectLater(r.load(pune), throwsA(isA<WeatherException>()), reason: 'cache older than 24 h is discarded');
    });

    test('malformed provider data never becomes fake weather', () async {
      final r = repo();
      respond = () => http.Response('{"location":{}}', 200);
      await expectLater(r.load(pune), throwsA(isA<Object>()));
    });
  });

  test('weather classification', () {
    expect(classifyWeather(1000, 30, true), WeatherKind.sunny);
    expect(classifyWeather(1000, 25, false), WeatherKind.clearNight);
    expect(classifyWeather(1189, 28, true), WeatherKind.rainy);
    expect(classifyWeather(1009, 25, true), WeatherKind.cloudy);
    expect(classifyWeather(1000, 38, true), WeatherKind.hot);
    expect(classifyWeather(1000, 9, true), WeatherKind.cold);
  });

  group('user collections', () {
    test('favourites toggle and persist; recent is newest-first, de-duplicated and capped', () async {
      final store = MemoryKeyValueStore();
      final c = UserCollections(store);
      const a = SavedDesignRef(SavedKind.wish, 'diwali#0', 'diwali_rangoli');
      const b = SavedDesignRef(SavedKind.quote, 'life#1', 'life_leaf');
      expect(await c.toggleFavourite(a), isTrue);
      expect(await UserCollections(store).isFavourite(a), isTrue);
      expect(await c.toggleFavourite(a), isFalse);
      await c.addRecent(a);
      await c.addRecent(b);
      await c.addRecent(a);
      expect(await c.recent(), [a, b]);
      for (var i = 0; i < 40; i++) {
        await c.addRecent(SavedDesignRef(SavedKind.quote, 'life#$i', 'life_leaf'));
      }
      expect((await c.recent()).length, UserCollections.maxRecent);
      expect(SavedDesignRef.parse('bogus'), isNull);
    });

    test('corrupt stored data is ignored, not fatal', () async {
      final store = MemoryKeyValueStore()..data['discover.favourites'] = '{not json';
      expect(await UserCollections(store).favourites(), isEmpty);
      store.data['discover.cache.x'] = 'garbage';
      expect(await ContentCache(store).read('x'), isNull);
      expect(store.data.containsKey('discover.cache.x'), isFalse);
    });
  });

  test('own event details become a status without inventing anything', () {
    final (h, m) = OwnEventDetails(title: ' Riya’s Birthday Party ', date: DateTime(2026, 11, 21), time: '7 PM', venue: 'Home')
        .toHeadingAndMessage(formatDate: (d) => '${d.day}/${d.month}');
    expect(h, 'Riya’s Birthday Party');
    expect(m, '21/11 · 7 PM\nHome');
    final (_, empty) = const OwnEventDetails(title: 'Meetup').toHeadingAndMessage(formatDate: (d) => '');
    expect(empty, isEmpty);
    expect(const NoEventsSource().isConfigured, isFalse);
  });
}
