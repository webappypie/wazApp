// ignore_for_file: prefer_initializing_formals
// lib/features/ads/application/ad_frequency_manager.dart
//
// Central ad frequency rules. Screens never keep their own counters; they ask this manager.
//
//   full-screen   interstitial + app-open share one budget: AdPolicy.interstitialPerDay (default 2, hard max 3)
//                 per LOCAL calendar day, a cooldown between impressions, nothing during the startup grace or
//                 right after permission setup, nothing while an ad-free window is active.
//   rewarded      at most AdPolicy.rewardedPerDay (max 2) COMPLETED ads per local day. Failed loads, skips and
//                 cancels are never counted. Each reward id is honoured once (duplicate SDK callbacks ignored).
//
// Day boundary: counts reset when the local date moves forward. If the date moves backwards (clock or time
// zone changed westwards) the counts are kept, so changing the clock never grants extra ads.
// State is persisted after every change (AdCounterStore), so limits survive restarts.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ad_counter_store.dart';
import '../domain/ad_policy.dart';

enum FullScreenDecision { allowed, notLoaded, startupGrace, afterSetup, adFree, dailyLimit, cooldown }

enum RewardedDecision { allowed, notLoaded, dailyLimit }

/// Local calendar day as `yyyy-mm-dd` (sorts correctly as a string).
String localDayKey(DateTime t) {
  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${l.year.toString().padLeft(4, '0')}-${two(l.month)}-${two(l.day)}';
}

@immutable
class AdFrequencySnapshot {
  const AdFrequencySnapshot({
    this.loaded = false,
    this.day,
    this.fullScreenToday = 0,
    this.rewardedToday = 0,
    this.lastFullScreenAt,
    this.adFreeUntil,
    this.setupCompletedAt,
    this.countedIds = const [],
  });

  final bool loaded;
  final String? day;
  final int fullScreenToday;
  final int rewardedToday;
  final DateTime? lastFullScreenAt;
  final DateTime? adFreeUntil;
  final DateTime? setupCompletedAt;

  /// Recently counted impression/reward ids (bounded), used to ignore duplicate callbacks.
  final List<String> countedIds;

  AdFrequencySnapshot copyWith({
    bool? loaded,
    String? day,
    int? fullScreenToday,
    int? rewardedToday,
    DateTime? lastFullScreenAt,
    DateTime? adFreeUntil,
    DateTime? setupCompletedAt,
    List<String>? countedIds,
  }) => AdFrequencySnapshot(
    loaded: loaded ?? this.loaded,
    day: day ?? this.day,
    fullScreenToday: fullScreenToday ?? this.fullScreenToday,
    rewardedToday: rewardedToday ?? this.rewardedToday,
    lastFullScreenAt: lastFullScreenAt ?? this.lastFullScreenAt,
    adFreeUntil: adFreeUntil ?? this.adFreeUntil,
    setupCompletedAt: setupCompletedAt ?? this.setupCompletedAt,
    countedIds: countedIds ?? this.countedIds,
  );

  Map<String, Object?> toJson() => {
    'day': day,
    'fullScreen': fullScreenToday,
    'rewarded': rewardedToday,
    'lastFullScreen': lastFullScreenAt?.millisecondsSinceEpoch,
    'adFreeUntil': adFreeUntil?.millisecondsSinceEpoch,
    'setupDone': setupCompletedAt?.millisecondsSinceEpoch,
    'ids': countedIds,
  };

  static AdFrequencySnapshot fromJson(Map<String, Object?> j) {
    DateTime? time(Object? v) => v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;
    int count(Object? v) => v is int && v >= 0 ? v : 0;
    return AdFrequencySnapshot(
      loaded: true,
      day: j['day'] is String ? j['day'] as String : null,
      fullScreenToday: count(j['fullScreen']),
      rewardedToday: count(j['rewarded']),
      lastFullScreenAt: time(j['lastFullScreen']),
      adFreeUntil: time(j['adFreeUntil']),
      setupCompletedAt: time(j['setupDone']),
      countedIds: [for (final v in (j['ids'] is List ? j['ids'] as List : const [])) ?(v is String ? v : null)],
    );
  }
}

class AdFrequencyManager {
  AdFrequencyManager({
    required this.policy,
    required AdCounterStore store,
    DateTime Function()? clock,
    DateTime? processStart,
  }) : _store = store,
       _now = clock ?? DateTime.now {
    _processStart = processStart ?? _now();
  }

  final AdPolicy policy;
  final AdCounterStore _store;
  final DateTime Function() _now;
  late final DateTime _processStart;

  static const _maxIds = 24;

  AdFrequencySnapshot _s = const AdFrequencySnapshot();
  Future<void>? _loading;

  /// Called after every change (for UI).
  void Function(AdFrequencySnapshot snapshot)? onChanged;

  /// Current state, rolled over to today's local date.
  AdFrequencySnapshot get snapshot => _rolled();

  bool get loaded => _s.loaded;

  /// Loads persisted counters once. Until it completes no full-screen or rewarded ad is allowed.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final raw = await _store.read();
    final restored = raw == null ? const AdFrequencySnapshot(loaded: true) : AdFrequencySnapshot.fromJson(raw);
    // Anything recorded in memory before the load finished wins over the stored copy.
    _s = _s.loaded ? _s : restored;
    _emit();
  }

  AdFrequencySnapshot _rolled() {
    if (!_s.loaded) return _s;
    final today = localDayKey(_now());
    final day = _s.day;
    if (day == null || today.compareTo(day) > 0) {
      // A new local day: daily counts start again. Cooldown and ad-free window are time-based and carry over.
      _s = _s.copyWith(day: today, fullScreenToday: 0, rewardedToday: 0);
    }
    // today < day: the clock or time zone went backwards. Keep the counts (never grant extra ads).
    return _s;
  }

  // ---------------------------------------------------------------------------
  // Ad-free window (rewarded)
  // ---------------------------------------------------------------------------

  /// End of the current ad-free window, or null if none is active.
  DateTime? get adFreeUntil {
    final until = _s.adFreeUntil;
    if (until == null) return null;
    final now = _now();
    if (!until.isAfter(now)) return null;
    // Clock moved backwards: never more than the most that could legitimately have been earned.
    final cap = now.add(policy.adFreeReward * policy.rewardedPerDay);
    return until.isAfter(cap) ? cap : until;
  }

  bool get isAdFreeNow => adFreeUntil != null;

  // ---------------------------------------------------------------------------
  // Full-screen
  // ---------------------------------------------------------------------------

  int get fullScreenRemaining {
    final s = _rolled();
    final left = policy.interstitialPerDay - s.fullScreenToday;
    return left < 0 ? 0 : left;
  }

  FullScreenDecision checkFullScreen() {
    if (!_s.loaded) return FullScreenDecision.notLoaded;
    final now = _now();
    final s = _rolled();
    if (now.difference(_processStart) < policy.startupGrace) return FullScreenDecision.startupGrace;
    final setup = s.setupCompletedAt;
    if (setup != null && now.difference(setup) < policy.afterSetupGrace && !now.isBefore(setup)) {
      return FullScreenDecision.afterSetup;
    }
    if (isAdFreeNow) return FullScreenDecision.adFree;
    if (s.fullScreenToday >= policy.interstitialPerDay) return FullScreenDecision.dailyLimit;
    final last = s.lastFullScreenAt;
    if (last != null) {
      final elapsed = now.difference(last);
      // A negative gap means the clock went backwards: treat it as "just shown".
      if (elapsed.isNegative || elapsed < policy.interstitialCooldown) return FullScreenDecision.cooldown;
    }
    return FullScreenDecision.allowed;
  }

  /// Counts one full-screen impression. Returns false (and counts nothing) if [impressionId] was already counted.
  Future<bool> recordFullScreen(String impressionId) async {
    final s = _rolled();
    if (s.countedIds.contains(impressionId)) return false;
    _s = s.copyWith(
      fullScreenToday: s.fullScreenToday + 1,
      lastFullScreenAt: _now(),
      countedIds: _withId(s.countedIds, impressionId),
    );
    await _persist();
    return true;
  }

  /// A user-initiated full-screen ad (rewarded) restarts the cooldown so an interstitial never follows it,
  /// without using the interstitial budget.
  Future<void> noteUserInitiatedFullScreen() async {
    _s = _rolled().copyWith(lastFullScreenAt: _now());
    await _persist();
  }

  /// Permission setup just finished: hold full-screen ads for [AdPolicy.afterSetupGrace].
  Future<void> markSetupCompleted() async {
    if (!_s.loaded) await load();
    _s = _rolled().copyWith(setupCompletedAt: _now());
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Rewarded
  // ---------------------------------------------------------------------------

  int get rewardedRemaining {
    final s = _rolled();
    final left = policy.rewardedPerDay - s.rewardedToday;
    return left < 0 ? 0 : left;
  }

  RewardedDecision checkRewarded() {
    if (!_s.loaded) return RewardedDecision.notLoaded;
    return rewardedRemaining > 0 ? RewardedDecision.allowed : RewardedDecision.dailyLimit;
  }

  /// Records a rewarded ad the network confirmed as COMPLETED and grants the ad-free time.
  /// Returns false if [rewardId] was already honoured or the daily allowance is used up; nothing is granted then.
  Future<bool> recordRewardCompleted(String rewardId) async {
    final s = _rolled();
    if (s.countedIds.contains(rewardId) || rewardedRemaining <= 0) return false;
    final now = _now();
    final base = adFreeUntil ?? now;
    _s = s.copyWith(
      rewardedToday: s.rewardedToday + 1,
      adFreeUntil: base.add(policy.adFreeReward),
      lastFullScreenAt: now,
      countedIds: _withId(s.countedIds, rewardId),
    );
    await _persist();
    return true;
  }

  List<String> _withId(List<String> ids, String id) {
    final next = [...ids, id];
    return next.length > _maxIds ? next.sublist(next.length - _maxIds) : next;
  }

  Future<void> _persist() async {
    _emit();
    await _store.write(_s.toJson());
  }

  void _emit() => onChanged?.call(_rolled());
}

// -----------------------------------------------------------------------------
// Riverpod
// -----------------------------------------------------------------------------

final adPolicyProvider = Provider<AdPolicy>((ref) => AdPolicy.fromEnvironment());

final adCounterStoreProvider = Provider<AdCounterStore>((ref) => const SharedPrefsAdCounterStore());

/// The single frequency manager. Created (and loaded) right after the first frame by WazApp, so the startup
/// grace is measured from launch.
final adFrequencyManagerProvider = Provider<AdFrequencyManager>((ref) {
  final m = AdFrequencyManager(policy: ref.watch(adPolicyProvider), store: ref.watch(adCounterStoreProvider));
  unawaited(m.load());
  return m;
});

/// Reactive view of the counters (remaining allowance, ad-free window) for the UI and ad eligibility.
class AdFrequencyController extends Notifier<AdFrequencySnapshot> {
  Timer? _expiry;

  @override
  AdFrequencySnapshot build() {
    final m = ref.watch(adFrequencyManagerProvider);
    m.onChanged = (s) {
      if (ref.mounted) {
        state = s;
        _scheduleExpiry(m);
      }
    };
    ref.onDispose(() {
      _expiry?.cancel();
      m.onChanged = null;
    });
    _scheduleExpiry(m);
    return m.snapshot;
  }

  /// Re-evaluates when the ad-free window ends, so ads come back without a restart.
  void _scheduleExpiry(AdFrequencyManager m) {
    _expiry?.cancel();
    final until = m.adFreeUntil;
    if (until == null) return;
    final wait = until.difference(DateTime.now()) + const Duration(seconds: 1);
    _expiry = Timer(wait.isNegative ? Duration.zero : wait, () {
      if (ref.mounted) state = m.snapshot.copyWith();
    });
  }
}

final adFrequencyProvider = NotifierProvider<AdFrequencyController, AdFrequencySnapshot>(AdFrequencyController.new);

/// True while a rewarded ad-free window is active.
final adFreeWindowProvider = Provider<bool>((ref) {
  ref.watch(adFrequencyProvider);
  return ref.read(adFrequencyManagerProvider).isAdFreeNow;
});
