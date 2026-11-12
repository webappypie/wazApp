// ignore_for_file: prefer_initializing_formals
// lib/integrations/wapcentral/ads/ads_config_service.dart
//
// WAPCentral ads config with an on-device cache and WazApp's local fallback units (admob_ad_units.dart).
//
// Selection, per launch / refresh:
//   1. WAPCentral `/api/platform/v1/ads/config` answers with a valid config  -> use it (cache it on disk).
//      A format that is enabled but has no usable AdMob unit is filled from the local units; nothing else changes.
//   2. WAPCentral fails (offline, timeout, HTTP error, invalid body)          -> last valid WAPCentral config cached
//      on this device, with the same per-format fill.
//   3. No usable cache                                                        -> local fallback units only.
// WAPCentral's switches always win: ads disabled (kill switch) or a format disabled is never re-enabled locally,
// including when it comes from the cache. Non-release builds never request production units.
//
// Recovery: a refresh that succeeds switches straight back to WAPCentral. Refreshes run on app resume
// (AdsController.refreshIfStale) and on a timer: every 15 minutes while WAPCentral is the source, every 2 minutes
// while a cache or local fallback is in use. A failed refresh keeps the config already in use.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
// wap_ads_sdk does not export its config service, and offers no other hook to adjust the config its ad managers
// read. WazApp subclasses it instead of changing the shared SDK (same approach as FileZen).
// ignore: implementation_imports
import 'package:wap_ads_sdk/src/config/wap_ads_config_service.dart';
import 'package:wap_ads_sdk/wap_ads.dart';

import 'admob_ad_units.dart';

/// Where the active ads config came from.
enum AdConfigSource {
  /// Fresh from WAPCentral.
  wapCentral,

  /// WAPCentral unavailable or invalid; the last valid WAPCentral config saved on this device.
  cache,

  /// WAPCentral unavailable or invalid and nothing usable cached: local fallback units only.
  local,
}

/// Where one format's AdMob unit came from.
enum AdUnitSource {
  /// WAPCentral's unit (fresh or cached).
  wapCentral,

  /// [AdMobAdUnits] filled a missing or unusable unit.
  localFallback,

  /// WAPCentral switched the format, or all ads, off. Never overridden.
  disabled,

  /// No WAPCentral unit and no local unit: the format does not serve.
  unavailable,
}

/// The config handed to wap_ads_sdk, with how each format was resolved.
class ResolvedAdConfig {
  const ResolvedAdConfig({required this.config, required this.source, required this.units});

  final EffectiveAdConfig config;
  final AdConfigSource source;
  final Map<AdFormat, AdUnitSource> units;

  List<AdFormat> get localFormats => [
        for (final e in units.entries)
          if (e.value == AdUnitSource.localFallback) e.key,
      ];

  /// One line for logs: source, version, mode and per-format unit source. Unit IDs are logged by the provider.
  String describe() => 'source=${source.name} v${config.version} enabled=${config.enabled} '
      'testMode=${config.testMode} ${units.entries.map((e) => '${e.key.name}:${e.value.name}').join(' ')}';
}

/// WAPCentral answered, but its ads config cannot be used.
class InvalidAdConfigException implements Exception {
  const InvalidAdConfigException(this.reason);
  final String reason;

  @override
  String toString() => 'InvalidAdConfigException: $reason';
}

/// Merges WAPCentral's config with the local fallback units. Pure; unit-tested.
abstract final class AdConfigResolver {
  static const _admob = 'admob';

  /// Checks a config WAPCentral returned (or the cache held); null when usable, else the reason.
  static String? validate(EffectiveAdConfig config, {required String expectedAppId}) {
    final raw = config.rawJson;
    if (raw['success'] == false) return 'success=false';
    final data = raw['data'] is Map ? raw['data'] as Map : raw;
    if (data['enabled'] is! bool) return 'missing "enabled"';
    if (data.containsKey('formats') && data['formats'] is! Map) return '"formats" is not an object';
    final appId = data['appId'];
    if (appId is String && appId.isNotEmpty && expectedAppId.isNotEmpty && appId != expectedAppId) {
      return 'config is for another app';
    }
    return null;
  }

  /// [base] is WAPCentral's (or the cached) config, or null when neither is available.
  static ResolvedAdConfig resolve({
    required EffectiveAdConfig? base,
    required AdConfigSource source,
    required String appId,
    required bool releaseBuild,
  }) {
    if (base == null) return _localOnly(appId: appId, releaseBuild: releaseBuild);

    final production = releaseBuild && !base.testMode;
    final formats = <AdFormat, EffectiveFormatConfig>{
      for (final e in base.formats.entries) e.key: releaseBuild ? _withoutBadAdMobTiers(e.value) : _withTestUnits(e.value),
    };
    final units = <AdFormat, AdUnitSource>{};

    if (!base.enabled) {
      for (final f in AdMobAdUnits.fallbackFormats) {
        units[f] = AdUnitSource.disabled;
      }
      return ResolvedAdConfig(config: _copy(base, formats: formats), source: source, units: units);
    }

    for (final f in AdMobAdUnits.fallbackFormats) {
      final remote = base.formats[f];
      if (remote != null && !remote.enabled) {
        units[f] = AdUnitSource.disabled;
        continue;
      }
      if (remote != null && remote.mediationChain.any(_isUsableAdMobTier)) {
        units[f] = AdUnitSource.wapCentral;
        continue;
      }
      final unit = AdMobAdUnits.unitFor(f, production: production);
      if (unit == null) {
        units[f] = AdUnitSource.unavailable;
        continue;
      }
      formats[f] = _fallbackFormat(f, unit, remote);
      units[f] = AdUnitSource.localFallback;
    }

    final local = [
      for (final e in units.entries)
        if (e.value == AdUnitSource.localFallback) e.key.apiValue,
    ];
    return ResolvedAdConfig(
      config: _copy(
        base,
        formats: formats,
        version: local.isEmpty ? base.version : '${base.version}+local:${local.join(',')}',
        testMode: !production,
      ),
      source: source,
      units: units,
    );
  }

  static ResolvedAdConfig _localOnly({required String appId, required bool releaseBuild}) {
    final formats = <AdFormat, EffectiveFormatConfig>{};
    final units = <AdFormat, AdUnitSource>{};
    for (final f in AdMobAdUnits.fallbackFormats) {
      final unit = AdMobAdUnits.unitFor(f, production: releaseBuild);
      if (unit == null) {
        units[f] = AdUnitSource.unavailable;
        continue;
      }
      formats[f] = _fallbackFormat(f, unit, null);
      units[f] = AdUnitSource.localFallback;
    }
    return ResolvedAdConfig(
      config: EffectiveAdConfig(
        appId: appId,
        enabled: formats.isNotEmpty,
        testMode: !releaseBuild,
        version: localVersion,
        safety: const SafetyConfig(maxAdRating: 'PG', blockedCategories: []),
        formats: formats,
        placements: const {},
        disclaimer: 'WazApp local fallback ad units (WAPCentral unavailable)',
        timestamp: DateTime.now().toIso8601String(),
      ),
      source: AdConfigSource.local,
      units: units,
    );
  }

  /// Version of a config built only from local units.
  static const localVersion = 'local_fallback';

  static bool _isUsableAdMobTier(MediationTier t) => t.networkId == _admob && AdMobAdUnits.isAdUnitId(t.adUnitId);

  /// [remote] is WAPCentral's entry for the format when it exists without a usable AdMob unit: pacing and
  /// non-AdMob tiers are kept.
  static EffectiveFormatConfig _fallbackFormat(AdFormat format, String unit, EffectiveFormatConfig? remote) {
    final others = remote?.mediationChain.where((t) => t.networkId != _admob) ?? const <MediationTier>[];
    return EffectiveFormatConfig(
      enabled: true,
      format: format,
      refreshIntervalSeconds: remote?.refreshIntervalSeconds ?? AdMobAdUnits.fallbackBannerRefreshSeconds,
      frequency: remote?.frequency ?? AdMobAdUnits.fallbackFrequency[format] ?? const FormatFrequency(),
      mediationChain: [MediationTier(networkId: _admob, priority: 0, adUnitId: unit), ...others],
      customAdFallback: remote?.customAdFallback,
    );
  }

  /// Drops AdMob tiers whose unit is empty or malformed, so a bad unit can never be requested.
  static EffectiveFormatConfig _withoutBadAdMobTiers(EffectiveFormatConfig c) => _rebuild(c, [
        for (final t in c.mediationChain)
          if (t.networkId != _admob || AdMobAdUnits.isAdUnitId(t.adUnitId)) t,
      ]);

  /// Replaces each AdMob unit with Google's sample unit for the format (non-release builds).
  static EffectiveFormatConfig _withTestUnits(EffectiveFormatConfig c) {
    final testUnit = AdMobAdUnits.unitFor(c.format, production: false);
    return _rebuild(c, [
      for (final t in c.mediationChain)
        if (t.networkId != _admob)
          t
        else if (testUnit != null)
          MediationTier(networkId: t.networkId, priority: t.priority, adUnitId: testUnit, timeoutMs: t.timeoutMs),
    ]);
  }

  static EffectiveFormatConfig _rebuild(EffectiveFormatConfig c, List<MediationTier> chain) => EffectiveFormatConfig(
        enabled: c.enabled,
        format: c.format,
        refreshIntervalSeconds: c.refreshIntervalSeconds,
        frequency: c.frequency,
        mediationChain: chain,
        customAdFallback: c.customAdFallback,
      );

  static EffectiveAdConfig _copy(
    EffectiveAdConfig base, {
    required Map<AdFormat, EffectiveFormatConfig> formats,
    String? version,
    bool? testMode,
  }) =>
      EffectiveAdConfig(
        appId: base.appId,
        enabled: base.enabled,
        testMode: testMode ?? base.testMode,
        version: version ?? base.version,
        safety: base.safety,
        formats: formats,
        placements: base.placements,
        disclaimer: base.disclaimer,
        timestamp: base.timestamp,
        rawJson: base.rawJson,
      );
}

/// wap_ads_sdk config service with WazApp's cache and local fallback. Given to the SDK at startup, so every SDK
/// ad manager (banner, native, interstitial, rewarded, app open) reads the resolved config.
class WazAppAdsConfigService extends WapAdsConfigService {
  WazAppAdsConfigService({
    required super.options,
    required Future<File> Function() cacheFile,
    this.releaseBuild = kReleaseMode,
    Future<EffectiveAdConfig> Function()? remoteFetch,
    this.fetchTimeout = const Duration(seconds: 6),
    this.healthyRefresh = const Duration(minutes: 15),
    this.fallbackRefresh = const Duration(minutes: 2),
  })  : _cacheFile = cacheFile,
        _remoteFetch = remoteFetch;

  static const _tag = '[AdsConfig]';

  final Future<File> Function() _cacheFile;
  final bool releaseBuild;
  final Future<EffectiveAdConfig> Function()? _remoteFetch;
  final Duration fetchTimeout;
  final Duration healthyRefresh;
  final Duration fallbackRefresh;

  ResolvedAdConfig? _resolved;
  Timer? _timer;
  Future<EffectiveAdConfig>? _inFlight;
  bool _disposed = false;

  /// How the active config was resolved; null before [initialize].
  ResolvedAdConfig? get resolved => _resolved;

  @override
  Future<EffectiveAdConfig> initialize() async {
    try {
      await _fetchAndApply();
    } catch (e) {
      final cached = await _readCache();
      _apply(AdConfigResolver.resolve(
        base: cached,
        source: cached != null ? AdConfigSource.cache : AdConfigSource.local,
        appId: options.appId,
        releaseBuild: releaseBuild,
      ));
      _reportFallback(e);
    }
    _schedule();
    return _resolved!.config;
  }

  /// Refreshes from WAPCentral. On failure the config in use stays active and the error is rethrown for the
  /// caller to log. Overlapping calls (resume + timer) share one request.
  @override
  Future<EffectiveAdConfig> fetchRemoteConfig() => _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<EffectiveAdConfig> _refresh() async {
    try {
      return await _fetchAndApply();
    } catch (e) {
      // The SDK's own fetch stores whatever it parsed; put ours back.
      final current = _resolved;
      if (current != null) setManualConfig(current.config);
      debugPrint('$_tag refresh failed (${_reason(e)}); keeping source=${current?.source.name}');
      rethrow;
    } finally {
      _schedule();
    }
  }

  Future<EffectiveAdConfig> _fetchAndApply() async {
    final request = _remoteFetch?.call() ?? super.fetchRemoteConfig();
    final EffectiveAdConfig remote;
    try {
      remote = await request.timeout(fetchTimeout);
    } on TimeoutException {
      // The SDK stores whatever its (slower) request returns later. A late valid answer is applied properly
      // (that is a recovery); anything else puts the config already in use back.
      unawaited(request.then(_applyRemote).then((_) => _schedule(), onError: (_) {
        final current = _resolved;
        if (current != null) setManualConfig(current.config);
      }));
      rethrow;
    }
    return _applyRemote(remote);
  }

  Future<EffectiveAdConfig> _applyRemote(EffectiveAdConfig remote) async {
    final problem = AdConfigResolver.validate(remote, expectedAppId: options.appId);
    if (problem != null) throw InvalidAdConfigException(problem);
    _apply(AdConfigResolver.resolve(
      base: remote,
      source: AdConfigSource.wapCentral,
      appId: options.appId,
      releaseBuild: releaseBuild,
    ));
    await _writeCache(remote);
    return _resolved!.config;
  }

  void _schedule() {
    if (_disposed || !options.autoRefreshConfig) return;
    _timer?.cancel();
    final every = _resolved?.source == AdConfigSource.wapCentral ? healthyRefresh : fallbackRefresh;
    _timer = Timer(every, () => fetchRemoteConfig().catchError((_) => _resolved!.config));
  }

  void _apply(ResolvedAdConfig resolved) {
    _resolved = resolved;
    setManualConfig(resolved.config);
    debugPrint('$_tag ${resolved.describe()}');
  }

  static String _reason(Object e) => e is InvalidAdConfigException
      ? e.reason
      : e is TimeoutException
          ? 'timeout'
          : e.runtimeType.toString();

  void _reportFallback(Object error) {
    final reason = _reason(error);
    debugPrint('$_tag WAPCentral ads config unavailable ($reason); using ${_resolved?.source.name}');
    AdTelemetryDispatcher.dispatch(AdEvent(
      type: AdEventType.fallback,
      appId: options.appId,
      requestId: 'req_fallback_${DateTime.now().millisecondsSinceEpoch}',
      metadata: {'reason': 'WAPCentral ads config unavailable ($reason)', 'source': _resolved?.source.name},
    ));
  }

  /// Saves WAPCentral's own config (never the resolved one, so local units never pass as WAPCentral's).
  Future<void> _writeCache(EffectiveAdConfig remote) async {
    try {
      final file = await _cacheFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(remote.toJson()), flush: true);
    } catch (e) {
      debugPrint('$_tag could not cache config (${e.runtimeType})');
    }
  }

  Future<EffectiveAdConfig?> _readCache() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, dynamic>) return null;
      final config = EffectiveAdConfig.fromJson(json);
      return AdConfigResolver.validate(config, expectedAppId: options.appId) == null ? config : null;
    } catch (e) {
      debugPrint('$_tag ignoring unreadable cache (${e.runtimeType})');
      return null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
