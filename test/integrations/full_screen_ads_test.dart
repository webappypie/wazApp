import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wap_ads_sdk/wap_ads.dart';
import 'package:wazapp/features/ads/application/ad_frequency_manager.dart';
import 'package:wazapp/features/ads/data/ad_counter_store.dart';
import 'package:wazapp/features/ads/domain/ad_policy.dart';
import 'package:wazapp/integrations/wapcentral/ads/full_screen_ads.dart';

class _Driver extends FullScreenDriver {
  _Driver();
  bool on = true;
  bool fills = true;
  final shown = <String>[];

  @override
  bool formatOn(AdFormat f) => on;

  @override
  Future<bool> interstitial(BuildContext c, String placement) async {
    if (fills) shown.add('interstitial:$placement');
    return fills;
  }

  @override
  Future<bool> appOpen(BuildContext c, String placement) async {
    if (fills) shown.add('appOpen:$placement');
    return fills;
  }
}

void main() {
  late DateTime now;
  late bool eligible;
  late _Driver driver;
  late AdFrequencyManager freq;
  late FullScreenAds ads;
  late BuildContext ctx;

  Future<void> pumpCtx(WidgetTester tester) => tester.pumpWidget(
    Builder(
      builder: (c) {
        ctx = c;
        return const SizedBox();
      },
    ),
  );

  setUp(() async {
    now = DateTime(2026, 10, 25, 10);
    eligible = true;
    driver = _Driver();
    freq = AdFrequencyManager(
      policy: const AdPolicy(),
      store: MemoryAdCounterStore(),
      clock: () => now,
      processStart: now.subtract(const Duration(minutes: 10)),
    );
    await freq.load();
    ads = FullScreenAds(() => eligible, frequency: freq, clock: () => now, driver: driver);
  });

  testWidgets('interstitial only after every 3rd successful save batch', (tester) async {
    await pumpCtx(tester);
    expect(await ads.afterStatusSave(ctx, 1), isFalse);
    expect(await ads.afterStatusSave(ctx, 2), isFalse);
    expect(await ads.afterStatusSave(ctx, 1), isTrue);
    expect(driver.shown, ['interstitial:interstitial_after_save']);
    expect(freq.snapshot.fullScreenToday, 1);
  });

  testWidgets('nothing saved (failed/cancelled) never counts or shows', (tester) async {
    await pumpCtx(tester);
    for (var i = 0; i < 6; i++) {
      expect(await ads.afterStatusSave(ctx, 0), isFalse);
    }
    expect(driver.shown, isEmpty);
  });

  testWidgets('cooldown is enforced between full-screen ads', (tester) async {
    await pumpCtx(tester);
    for (var i = 0; i < 3; i++) {
      await ads.afterStatusSave(ctx, 1);
    }
    expect(driver.shown, hasLength(1));
    for (var i = 0; i < 3; i++) {
      await ads.afterStatusSave(ctx, 1); // 6th batch, but only seconds later
    }
    expect(driver.shown, hasLength(1));
    expect(ads.lastDecision, FullScreenDecision.cooldown);
    now = now.add(const Duration(minutes: 5));
    for (var i = 0; i < 3; i++) {
      await ads.afterStatusSave(ctx, 1);
    }
    expect(driver.shown, hasLength(2));
  });

  testWidgets('default daily cap of 2: the third opportunity of the day shows nothing', (tester) async {
    await pumpCtx(tester);
    for (var round = 0; round < 3; round++) {
      for (var i = 0; i < 3; i++) {
        await ads.afterStatusSave(ctx, 1);
      }
      now = now.add(const Duration(minutes: 10));
    }
    expect(driver.shown, hasLength(2));
    expect(ads.lastDecision, FullScreenDecision.dailyLimit);
  });

  testWidgets('no full-screen ad on app startup (grace period)', (tester) async {
    await pumpCtx(tester);
    final fresh = AdFrequencyManager(
      policy: const AdPolicy(),
      store: MemoryAdCounterStore(),
      clock: () => now,
      processStart: now,
    );
    await fresh.load();
    final early = FullScreenAds(() => true, frequency: fresh, clock: () => now, driver: driver);
    for (var i = 0; i < 3; i++) {
      await early.afterStatusSave(ctx, 1);
    }
    expect(driver.shown, isEmpty);
    expect(early.lastDecision, FullScreenDecision.startupGrace);
  });

  testWidgets('no full-screen ad right after permission setup', (tester) async {
    await pumpCtx(tester);
    await freq.markSetupCompleted();
    for (var i = 0; i < 3; i++) {
      await ads.afterStatusSave(ctx, 1);
    }
    expect(driver.shown, isEmpty);
    expect(ads.lastDecision, FullScreenDecision.afterSetup);
  });

  testWidgets('not eligible (ads off / Premium / ad-free window), format off or no fill: nothing shown or counted', (
    tester,
  ) async {
    await pumpCtx(tester);
    eligible = false;
    for (var i = 0; i < 3; i++) {
      expect(await ads.afterStatusSave(ctx, 1), isFalse);
    }
    eligible = true;
    driver.on = false;
    for (var i = 0; i < 3; i++) {
      expect(await ads.afterStatusSave(ctx, 1), isFalse);
    }
    driver
      ..on = true
      ..fills = false;
    for (var i = 0; i < 3; i++) {
      expect(await ads.afterStatusSave(ctx, 1), isFalse);
    }
    expect(driver.shown, isEmpty);
    expect(freq.snapshot.fullScreenToday, 0, reason: 'a failed or unfilled request is never counted');
  });

  testWidgets('app open: needs 10 min away, a main tab, at most once per 4 hours, shares the daily cap', (
    tester,
  ) async {
    await pumpCtx(tester);
    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 2)); // short trip: picker, WhatsApp, share sheet
    expect(await ads.onResumed(ctx, route: '/'), isFalse);

    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 11));
    expect(await ads.onResumed(ctx, route: '/private'), isFalse);
    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 11));
    expect(await ads.onResumed(ctx, route: '/photo-editor'), isFalse);
    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 11));
    expect(await ads.onResumed(ctx, route: '/', blocked: true), isFalse); // service notice showing

    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 11));
    expect(await ads.onResumed(ctx, route: '/saved'), isTrue);

    ads.onBackgrounded();
    now = now.add(const Duration(minutes: 30));
    expect(await ads.onResumed(ctx, route: '/'), isFalse); // within 4 hours
    ads.onBackgrounded();
    now = now.add(const Duration(hours: 4, minutes: 1));
    expect(await ads.onResumed(ctx, route: '/'), isTrue);
    expect(driver.shown.where((e) => e.startsWith('appOpen')), hasLength(2));

    // Daily budget (2) used up by the two app-open ads.
    ads.onBackgrounded();
    now = now.add(const Duration(hours: 4, minutes: 1));
    expect(await ads.onResumed(ctx, route: '/'), isFalse);
    expect(ads.lastDecision, FullScreenDecision.dailyLimit);
  });
}
