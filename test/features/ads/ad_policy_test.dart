import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wap_ads_sdk/wap_ads.dart';
import 'package:wazapp/features/ads/application/ad_frequency_manager.dart';
import 'package:wazapp/features/ads/application/ad_placement_manager.dart';
import 'package:wazapp/features/ads/application/rewarded_ad_manager.dart';
import 'package:wazapp/features/ads/data/ad_counter_store.dart';
import 'package:wazapp/features/ads/domain/ad_policy.dart';
import 'package:wazapp/features/daily_discover/daily_discover/discover_ad_slot.dart';
import 'package:wazapp/features/premium/domain/premium_entitlement.dart';
import 'package:wazapp/features/premium/domain/premium_offer.dart';
import 'package:wazapp/integrations/wapcentral/ads/ad_slot.dart';
import 'package:wazapp/integrations/wapcentral/ads/ads_controller.dart';
import 'package:wazapp/integrations/wapcentral/ads/full_screen_ads.dart';

class _RewardDriver extends FullScreenDriver {
  bool on = true;
  final results = <RewardedAdResult>[];
  int calls = 0;

  @override
  bool formatOn(AdFormat f) => on;

  @override
  Future<RewardedAdResult> rewarded(BuildContext c, String placement) async {
    calls++;
    return results.removeAt(0);
  }
}

class _PremiumService implements PremiumEntitlementService {
  _PremiumService(this.adFree);
  final bool adFree;

  @override
  Future<PremiumEntitlement> verify() async => PremiumEntitlement(
    availability: PremiumAvailability.notConfigured,
    adFree: adFree,
    verifiedAt: DateTime(2026),
  );

  @override
  Future<RestoreOutcome> restore() async => RestoreOutcome.unavailable;
}

class _OnBackend implements AdsBackend {
  @override
  bool get isConfigured => true;
  @override
  bool get remoteEnabled => true;
  @override
  Future<void> initialize() async {}
  @override
  Future<void> refresh() async {}
}

RewardedAdResult _granted(String id) => RewardedAdResult.granted(provider: 'admob', requestId: id);
RewardedAdResult _skipped(String id) => RewardedAdResult.skipped(provider: 'admob', requestId: id);
RewardedAdResult _failed(String id) => RewardedAdResult.failed(
  provider: 'admob',
  requestId: id,
  error: const AdError(code: AdError.noFill, message: 'no fill'),
);

void main() {
  late DateTime now;
  late MemoryAdCounterStore store;

  AdFrequencyManager manager({AdPolicy policy = const AdPolicy()}) => AdFrequencyManager(
    policy: policy,
    store: store,
    clock: () => now,
    processStart: now.subtract(const Duration(hours: 1)),
  );

  setUp(() {
    now = DateTime(2026, 11, 8, 9);
    store = MemoryAdCounterStore();
  });

  group('AdPolicy', () {
    test('interstitials: default 2, hard maximum 3 per day; rewarded max 2', () {
      expect(const AdPolicy().interstitialPerDay, 2);
      expect(const AdPolicy(interstitialPerDay: 10).interstitialPerDay, 3);
      expect(const AdPolicy(interstitialPerDay: -1).interstitialPerDay, 0);
      expect(const AdPolicy(rewardedPerDay: 5).rewardedPerDay, 2);
      expect(AdPolicy.fromEnvironment().interstitialPerDay, 2);
    });

    test('placement keys used by const widgets match the central placement list', () {
      expect(AdPlacements.homeNative, WazAdPlacements.discoverFeedNative.key);
      expect(AdPlacements.savedBanner, WazAdPlacements.savedBanner.key);
      expect(DiscoverAdPlacements.homeFeed, WazAdPlacements.discoverFeedNative.key);
      expect(DiscoverAdPlacements.gallery, WazAdPlacements.discoverGalleryNative.key);
      expect(FullScreenPlacements.interstitialAfterSave, WazAdPlacements.interstitialAfterSave.key);
      expect(FullScreenPlacements.appOpenReturn, WazAdPlacements.appOpenReturn.key);
      expect(FullScreenPlacements.rewardedAdFree, WazAdPlacements.rewardedAdFree.key);
      expect(WazAdPlacements.all.map((p) => p.key).toSet(), hasLength(WazAdPlacements.all.length));
    });
  });

  group('AdFrequencyManager', () {
    test('nothing is allowed before the persisted counters are loaded', () async {
      final m = manager();
      expect(m.checkFullScreen(), FullScreenDecision.notLoaded);
      expect(m.checkRewarded(), RewardedDecision.notLoaded);
      await m.load();
      expect(m.checkFullScreen(), FullScreenDecision.allowed);
    });

    test('daily count survives an app restart', () async {
      final a = manager();
      await a.load();
      await a.recordFullScreen('a');
      now = now.add(const Duration(minutes: 10));
      await a.recordFullScreen('b');

      final restarted = manager(); // new process, same store
      await restarted.load();
      now = now.add(const Duration(minutes: 10));
      expect(restarted.snapshot.fullScreenToday, 2);
      expect(restarted.checkFullScreen(), FullScreenDecision.dailyLimit);
    });

    test('the count resets on the next local calendar day', () async {
      final m = manager();
      await m.load();
      await m.recordFullScreen('a');
      now = now.add(const Duration(minutes: 10));
      await m.recordFullScreen('b');
      expect(m.checkFullScreen(), FullScreenDecision.dailyLimit);
      now = DateTime(2026, 11, 9, 0, 1); // just after local midnight
      expect(m.snapshot.fullScreenToday, 0);
      expect(m.checkFullScreen(), FullScreenDecision.allowed);
    });

    test('moving the clock/time zone backwards never grants extra ads', () async {
      final m = manager();
      await m.load();
      await m.recordFullScreen('a');
      now = now.add(const Duration(minutes: 10));
      await m.recordFullScreen('b');
      now = DateTime(2026, 11, 7, 23); // the previous day
      expect(m.snapshot.fullScreenToday, 2);
      expect(m.checkFullScreen(), isNot(FullScreenDecision.allowed));
    });

    test('a duplicate impression id is counted once', () async {
      final m = manager(policy: const AdPolicy(interstitialPerDay: 3));
      await m.load();
      expect(await m.recordFullScreen('same'), isTrue);
      expect(await m.recordFullScreen('same'), isFalse);
      expect(m.snapshot.fullScreenToday, 1);
    });

    test('hard maximum of 3 per day even when configured higher', () async {
      final m = manager(policy: const AdPolicy(interstitialPerDay: 99, interstitialCooldown: Duration.zero));
      await m.load();
      for (var i = 0; i < 5; i++) {
        if (m.checkFullScreen() == FullScreenDecision.allowed) await m.recordFullScreen('i$i');
      }
      expect(m.snapshot.fullScreenToday, 3);
    });

    test('rewarded: 2 completed per day, duplicates ignored, ad-free window granted and persisted', () async {
      final m = manager();
      await m.load();
      expect(m.rewardedRemaining, 2);
      expect(await m.recordRewardCompleted('r1'), isTrue);
      expect(await m.recordRewardCompleted('r1'), isFalse, reason: 'duplicate callback');
      expect(m.rewardedRemaining, 1);
      expect(m.isAdFreeNow, isTrue);
      expect(m.adFreeUntil, now.add(const Duration(minutes: 60)));
      expect(m.checkFullScreen(), FullScreenDecision.adFree);
      expect(await m.recordRewardCompleted('r2'), isTrue);
      expect(m.adFreeUntil, now.add(const Duration(minutes: 120)), reason: 'windows stack');
      expect(await m.recordRewardCompleted('r3'), isFalse, reason: 'daily limit');
      expect(m.checkRewarded(), RewardedDecision.dailyLimit);

      final restarted = manager();
      await restarted.load();
      expect(restarted.rewardedRemaining, 0);
      expect(restarted.isAdFreeNow, isTrue);
      now = now.add(const Duration(minutes: 121));
      expect(restarted.isAdFreeNow, isFalse);
      now = DateTime(2026, 11, 9, 8);
      expect(restarted.rewardedRemaining, 2);
    });
  });

  group('RewardedAdManager', () {
    late _RewardDriver driver;
    late AdFrequencyManager freq;
    late bool? premium;
    late bool adsOn;
    late RewardedAdManager rewarded;
    late BuildContext ctx;

    setUp(() async {
      driver = _RewardDriver();
      freq = manager();
      await freq.load();
      premium = false;
      adsOn = true;
      rewarded = RewardedAdManager(frequency: freq, adsOn: () => adsOn, premium: () => premium, driver: driver);
    });

    Future<void> pumpCtx(WidgetTester tester) => tester.pumpWidget(
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );

    testWidgets('reward only after the network confirms completion', (tester) async {
      await pumpCtx(tester);
      driver.results.addAll([_failed('a'), _skipped('b'), _granted('c')]);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.noFill);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.notCompleted);
      expect(freq.rewardedRemaining, 2, reason: 'failed and skipped ads are not counted');
      expect(freq.isAdFreeNow, isFalse);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.granted);
      expect(freq.rewardedRemaining, 1);
      expect(freq.isAdFreeNow, isTrue);
    });

    testWidgets('a repeated callback for the same request is not granted twice', (tester) async {
      await pumpCtx(tester);
      driver.results.addAll([_granted('same'), _granted('same')]);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.granted);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.duplicate);
      expect(freq.rewardedRemaining, 1);
    });

    testWidgets('at the daily limit no ad is requested', (tester) async {
      await pumpCtx(tester);
      driver.results.addAll([_granted('1'), _granted('2')]);
      await rewarded.watchForAdFreeTime(ctx);
      await rewarded.watchForAdFreeTime(ctx);
      expect(rewarded.availability, RewardedAvailability.dailyLimit);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.dailyLimit);
      expect(driver.calls, 2);
    });

    testWidgets('never offered to Premium users, while verifying, or when ads/format are off', (tester) async {
      await pumpCtx(tester);
      premium = true;
      expect(rewarded.availability, RewardedAvailability.premium);
      expect(await rewarded.watchForAdFreeTime(ctx), RewardedOutcome.unavailable);
      premium = null;
      expect(rewarded.availability, RewardedAvailability.unavailable);
      premium = false;
      adsOn = false;
      expect(rewarded.availability, RewardedAvailability.unavailable);
      adsOn = true;
      driver.on = false;
      expect(rewarded.availability, RewardedAvailability.unavailable);
      expect(driver.calls, 0);
    });
  });

  group('ad eligibility', () {
    Future<ProviderContainer> container({required bool premium}) async {
      final c = ProviderContainer(
        overrides: [
          adsBackendProvider.overrideWithValue(_OnBackend()),
          premiumEntitlementServiceProvider.overrideWithValue(_PremiumService(premium)),
          adCounterStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(c.dispose);
      await c.read(adsControllerProvider.notifier).start();
      await c.read(premiumEntitlementProvider.future);
      await c.read(adFrequencyManagerProvider).load();
      return c;
    }

    test('free user: allowed', () async {
      final c = await container(premium: false);
      expect(c.read(adEligibilityProvider), AdEligibility.allowed);
    });

    test('verified Premium: no banner, native or full-screen ads', () async {
      final c = await container(premium: true);
      expect(c.read(adEligibilityProvider), AdEligibility.premium);
    });

    test('while the entitlement is still verifying nothing is requested', () async {
      final c = ProviderContainer(overrides: [adsBackendProvider.overrideWithValue(_OnBackend())]);
      addTearDown(c.dispose);
      await c.read(adsControllerProvider.notifier).start();
      expect(c.read(adEligibilityProvider), AdEligibility.verifyingEntitlement);
    });

    test('the unconfigured build never treats anyone as Premium', () async {
      final e = await const UnconfiguredPremiumEntitlementService().verify();
      expect(e.adFree, isFalse);
      expect(e.purchasesAvailable, isFalse);
    });
  });
}
