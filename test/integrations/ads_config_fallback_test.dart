import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wap_ads_sdk/wap_ads.dart';
import 'package:wazapp/integrations/wapcentral/ads/admob_ad_units.dart';
import 'package:wazapp/integrations/wapcentral/ads/ads_config_service.dart';
import 'package:wazapp/integrations/wapcentral/wap_platform.dart';

const _appId = WapPlatform.appId;

/// Production units as the live WAPCentral `/ads/config` served them on 2026-11-12 (version ce980066e31c7149).
const _live = {
  'banner': 'ca-app-pub-4918750794442822/5243027238',
  'native': 'ca-app-pub-4918750794442822/7299052775',
  'interstitial': 'ca-app-pub-4918750794442822/8480272506',
  'rewarded': 'ca-app-pub-4918750794442822/7167190836',
  'app_open': 'ca-app-pub-4918750794442822/1367447120',
};

/// Units a dashboard edit could switch to (same publisher).
const _edited = {
  'banner': 'ca-app-pub-4918750794442822/1000000001',
  'native': 'ca-app-pub-4918750794442822/1000000002',
  'interstitial': 'ca-app-pub-4918750794442822/1000000003',
  'rewarded': 'ca-app-pub-4918750794442822/1000000004',
  'app_open': 'ca-app-pub-4918750794442822/1000000005',
};

const _formats = [AdFormat.banner, AdFormat.native, AdFormat.interstitial, AdFormat.rewarded, AdFormat.appOpen];

Map<String, dynamic> remoteJson({
  bool enabled = true,
  bool testMode = false,
  String version = 'v_remote',
  String appId = _appId,
  Map<String, String> units = _live,
  Set<String> omit = const {},
  Set<String> disabled = const {},
}) {
  Map<String, dynamic> format(String key, String unit) => {
        'enabled': !disabled.contains(key),
        'format': key,
        'refreshIntervalSeconds': 60,
        'frequency': {'minIntervalSeconds': 45, 'cooldownSeconds': 45, 'sessionCap': 4, 'dailyCap': 12},
        'mediationChain': [
          {'networkId': 'admob', 'priority': 2, 'adUnitId': unit, 'timeoutMs': 5000},
          {'networkId': 'custom_ads', 'priority': 6, 'adUnitId': 'custom_inhouse', 'timeoutMs': 5000},
        ],
      };
  return {
    'success': true,
    'appId': appId,
    'service': 'ads',
    'data': {
      'appId': appId,
      'enabled': enabled,
      'testMode': testMode,
      'version': version,
      'formats': {
        for (final e in units.entries)
          if (!omit.contains(e.key)) e.key: format(e.key, e.value),
        'rewarded_interstitial': {'enabled': false, 'format': 'rewarded_interstitial', 'mediationChain': []},
      },
      'placements': {},
    },
  };
}

EffectiveAdConfig remote({
  bool enabled = true,
  bool testMode = false,
  String version = 'v_remote',
  Map<String, String> units = _live,
  Set<String> omit = const {},
  Set<String> disabled = const {},
}) =>
    EffectiveAdConfig.fromJson(remoteJson(
        enabled: enabled, testMode: testMode, version: version, units: units, omit: omit, disabled: disabled));

String? admobUnit(EffectiveAdConfig c, AdFormat f) {
  final chain = c.formats[f]?.mediationChain ?? const <MediationTier>[];
  for (final t in chain) {
    if (t.networkId == 'admob') return t.adUnitId;
  }
  return null;
}

void main() {
  group('local units', () {
    test('production fallbacks belong to WazApp\'s publisher and are well-formed unit IDs', () {
      for (final f in AdMobAdUnits.fallbackFormats) {
        final unit = AdMobAdUnits.unitFor(f, production: true)!;
        expect(unit, startsWith('${AdMobAdUnits.publisherId}/'));
        expect(AdMobAdUnits.isAdUnitId(unit), isTrue, reason: unit);
        expect(unit, isNot(contains('~')), reason: 'an ad unit, not the App ID');
      }
      // Each placement has its own unit.
      expect(AdMobAdUnits.production.values.where((u) => u.isNotEmpty).toSet(), hasLength(5));
    });

    test('production fallbacks equal what WAPCentral serves today', () {
      final c = remote();
      for (final f in _formats) {
        expect(AdMobAdUnits.production[f], admobUnit(c, f), reason: f.name);
      }
    });

    test('test units are Google sample units only', () {
      for (final u in AdMobAdUnits.test.values) {
        expect(u, startsWith('ca-app-pub-3940256099942544/'));
      }
    });

    test('App ID is WazApp\'s, and is not a unit ID', () {
      expect(AdMobAdUnits.appId, 'ca-app-pub-4918750794442822~8675091503');
      expect(AdMobAdUnits.isAdUnitId(AdMobAdUnits.appId), isFalse);
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      final ids = RegExp(r'ca-app-pub-\d+~\d+').allMatches(gradle).map((m) => m.group(0)).toSet();
      expect(ids, {AdMobAdUnits.appId}, reason: 'one App ID, ours, for every build type');
    });

    test('unit ID validation', () {
      expect(AdMobAdUnits.isAdUnitId('ca-app-pub-4918750794442822/5243027238'), isTrue);
      for (final bad in ['', ' ', 'custom_inhouse', ' ca-app-pub-4918750794442822/5243027238',
          'ca-app-pub-4918750794442822~8675091503', 'ca-app-pub-1/2', 'ca-app-pub-4918750794442822/']) {
        expect(AdMobAdUnits.isAdUnitId(bad), isFalse, reason: bad);
      }
    });
  });

  group('resolver', () {
    ResolvedAdConfig resolve(EffectiveAdConfig? base, {bool release = true, AdConfigSource? source}) =>
        AdConfigResolver.resolve(
          base: base,
          source: source ?? (base == null ? AdConfigSource.local : AdConfigSource.wapCentral),
          appId: _appId,
          releaseBuild: release,
        );

    test('release + WAPCentral: WAPCentral units used, nothing local', () {
      final r = resolve(remote(units: _edited));
      for (final f in _formats) {
        expect(r.units[f], AdUnitSource.wapCentral);
        expect(admobUnit(r.config, f), _edited[f.apiValue]);
      }
      expect(r.config.testMode, isFalse);
      expect(r.config.version, 'v_remote');
    });

    test('release + nothing available: local production units for every format', () {
      final r = resolve(null);
      expect(r.source, AdConfigSource.local);
      expect(r.config.enabled, isTrue);
      expect(r.config.version, AdConfigResolver.localVersion);
      for (final f in _formats) {
        expect(r.units[f], AdUnitSource.localFallback);
        expect(admobUnit(r.config, f), AdMobAdUnits.production[f]);
        expect(r.config.formats[f]!.frequency.dailyCap, AdMobAdUnits.fallbackFrequency[f]!.dailyCap);
      }
    });

    test('debug: never production units, remote or local', () {
      for (final r in [resolve(null, release: false), resolve(remote(), release: false)]) {
        for (final f in _formats) {
          expect(admobUnit(r.config, f), AdMobAdUnits.test[f], reason: f.name);
        }
        expect(r.config.testMode, isTrue);
      }
    });

    test('release + WAPCentral testing mode: local fill uses test units', () {
      final r = resolve(remote(testMode: true, omit: {'native'}));
      expect(admobUnit(r.config, AdFormat.native), AdMobAdUnits.test[AdFormat.native]);
    });

    test('only the format with a missing or malformed unit falls back', () {
      final r = resolve(remote(omit: {'native'}, units: {..._edited, 'banner': 'bad-unit'}));
      expect(r.units[AdFormat.native], AdUnitSource.localFallback);
      expect(r.units[AdFormat.banner], AdUnitSource.localFallback);
      expect(admobUnit(r.config, AdFormat.banner), AdMobAdUnits.production[AdFormat.banner]);
      expect(r.units[AdFormat.interstitial], AdUnitSource.wapCentral);
      expect(admobUnit(r.config, AdFormat.interstitial), _edited['interstitial']);
      expect(r.config.version, contains('+local:'));
      // WAPCentral's pacing and house tier kept for the filled banner.
      expect(r.config.formats[AdFormat.banner]!.frequency.dailyCap, 12);
      expect(r.config.formats[AdFormat.banner]!.mediationChain.map((t) => t.networkId), ['admob', 'custom_ads']);
    });

    test('kill switch and disabled formats are never re-enabled locally', () {
      final off = resolve(remote(enabled: false), source: AdConfigSource.cache);
      expect(off.config.enabled, isFalse);
      expect(off.units.values.toSet(), {AdUnitSource.disabled});

      final r = resolve(remote(disabled: {'interstitial'}));
      expect(r.units[AdFormat.interstitial], AdUnitSource.disabled);
      expect(r.config.isFormatEnabled(AdFormat.interstitial), isFalse);
    });

    test('validation rejects unusable responses', () {
      EffectiveAdConfig parse(Map<String, dynamic> j) => EffectiveAdConfig.fromJson(j);
      expect(AdConfigResolver.validate(remote(), expectedAppId: _appId), isNull);
      expect(AdConfigResolver.validate(parse({'success': false}), expectedAppId: _appId), isNotNull);
      expect(AdConfigResolver.validate(parse({'data': {'formats': {}}}), expectedAppId: _appId), contains('enabled'));
      expect(
        AdConfigResolver.validate(parse(remoteJson(appId: 'app_other')), expectedAppId: _appId),
        contains('another app'),
      );
    });
  });

  group('config service', () {
    late Directory dir;
    late File cache;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('wazapp_ads_');
      cache = File('${dir.path}/wapcentral/ads_config.json');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    WazAppAdsConfigService make(Future<EffectiveAdConfig> Function() fetch, {bool release = true}) =>
        WazAppAdsConfigService(
          options: const WapAdsOptions(appId: _appId, appKey: 'k', autoRefreshConfig: false),
          cacheFile: () async => cache,
          releaseBuild: release,
          remoteFetch: fetch,
          fetchTimeout: const Duration(milliseconds: 50),
        );

    test('success: WAPCentral config is used and cached on disk', () async {
      final s = make(() async => remote(units: _edited, version: 'v9'));
      final c = await s.initialize();
      expect(s.resolved!.source, AdConfigSource.wapCentral);
      expect(admobUnit(c, AdFormat.banner), _edited['banner']);
      expect(cache.existsSync(), isTrue);
      expect(jsonDecode(cache.readAsStringSync())['version'], 'v9');
      expect(s.currentConfig, same(c));
    });

    test('offline with no cache: local fallback, no crash', () async {
      final s = make(() async => throw const SocketException('offline'));
      final c = await s.initialize();
      expect(s.resolved!.source, AdConfigSource.local);
      expect(admobUnit(c, AdFormat.interstitial), AdMobAdUnits.production[AdFormat.interstitial]);
    });

    test('timeout: stale but valid cached WAPCentral config is preferred over local units', () async {
      await make(() async => remote(units: _edited, version: 'cached')).initialize();
      final s = make(() => Completer<EffectiveAdConfig>().future); // never answers
      final c = await s.initialize();
      expect(s.resolved!.source, AdConfigSource.cache);
      expect(c.version, 'cached');
      expect(admobUnit(c, AdFormat.native), _edited['native']);
    });

    test('invalid response: falls back and does not overwrite the cache', () async {
      await make(() async => remote(version: 'good')).initialize();
      final s = make(() async => EffectiveAdConfig.fromJson({'success': false}));
      await s.initialize();
      expect(s.resolved!.source, AdConfigSource.cache);
      expect(jsonDecode(cache.readAsStringSync())['version'], 'good');
    });

    test('corrupt cache is ignored, local units used', () async {
      cache.parent.createSync(recursive: true);
      cache.writeAsStringSync('{not json');
      final s = make(() async => throw TimeoutException('t'));
      await s.initialize();
      expect(s.resolved!.source, AdConfigSource.local);
    });

    test('recovery: a successful refresh switches back to WAPCentral; a failed one keeps the current config',
        () async {
      var online = false;
      final s = make(() async => online ? remote(units: _edited, version: 'back') : throw const SocketException('x'));
      await s.initialize();
      expect(s.resolved!.source, AdConfigSource.local);

      await expectLater(s.fetchRemoteConfig(), throwsA(isA<SocketException>()));
      expect(s.resolved!.source, AdConfigSource.local);
      expect(s.currentConfig!.version, AdConfigResolver.localVersion);

      online = true;
      await s.fetchRemoteConfig();
      expect(s.resolved!.source, AdConfigSource.wapCentral);
      expect(admobUnit(s.currentConfig!, AdFormat.banner), _edited['banner']);
    });

    test('late answer after a timeout is applied as a recovery', () async {
      final late = Completer<EffectiveAdConfig>();
      final s = make(() => late.future);
      await s.initialize();
      expect(s.resolved!.source, AdConfigSource.local);
      late.complete(remote(version: 'late'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(s.resolved!.source, AdConfigSource.wapCentral);
      expect(s.currentConfig!.version, 'late');
    });

    test('debug build never caches or serves production units from the fallback', () async {
      final s = make(() async => throw const SocketException('x'), release: false);
      final c = await s.initialize();
      for (final f in _formats) {
        expect(admobUnit(c, f), AdMobAdUnits.test[f]);
      }
    });
  });
}
