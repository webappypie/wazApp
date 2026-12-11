import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wap_promo_sdk/wap_promo_sdk.dart';
import 'package:wazapp/integrations/wapcentral/promo/promo_card.dart';
import 'package:wazapp/integrations/wapcentral/promo/promo_controller.dart';

PromoPayload _p({
  String? id = 'c1',
  String? title = 'Try Pikiva',
  String? url = 'https://example.com/app',
  bool enabled = true,
  String? banner,
  String? video,
}) =>
    PromoPayload(
      schemaVersion: 1,
      enabled: enabled,
      campaignId: id,
      title: title,
      description: 'Great app',
      ctaText: 'Get',
      storeUrl: url,
      banner: banner,
      video: video,
      cacheTtlSeconds: 60,
      signature: 'x',
    );

/// A valid v1 animated-banner design (no media, so no network images).
final String _bannerSpec = jsonEncode({
  'v': 1,
  'height': 120,
  'layout': 'media_right',
  'radius': 14,
  'background': {'style': 'gradient', 'from': '#1E1B4B', 'to': '#7C3AED', 'angle': 135},
  'media': <String>[],
  'colors': {
    'text': '#FFFFFF',
    'subtext': '#DDD6FE',
    'ctaBg': '#FACC15',
    'ctaText': '#1E1B4B',
    'badgeBg': '#F43F5E',
    'badgeText': '#FFFFFF',
  },
  'motion': {'media': 'none', 'text': 'none', 'cta': 'shine', 'ambient': 'drift', 'slideMs': 2000},
});

/// A valid v1 video-banner design (no poster, so no network images).
final String _videoSpec = jsonEncode({
  'v': 1,
  'videoUrl': 'https://cdn.example.com/promo.mp4',
  'height': 120,
  'radius': 12,
  'overlay': 'title_cta',
  'colors': {'text': '#FFFFFF', 'ctaBg': '#FACC15', 'ctaText': '#111827'},
});

class _FakePromo implements PromoBackend {
  _FakePromo({this.configured = true});
  final bool configured;
  final notifier = ValueNotifier<PromoPayload?>(null);
  final impressions = <String>[];
  final clicks = <String>[];
  bool inited = false;

  @override
  bool get isConfigured => configured;
  @override
  Future<void> initialize() async => inited = true;
  @override
  ValueListenable<PromoPayload?> get current => notifier;
  @override
  Future<void> refresh() async {}
  @override
  void recordImpression(String campaignId) => impressions.add(campaignId);
  @override
  void recordClick(String campaignId) => clicks.add(campaignId);
}

void main() {
  VisibilityDetectorController.instance.updateInterval = Duration.zero;

  group('campaign gate', () {
    test('valid campaign is showable', () => expect(PromoController.isShowable(_p()), isTrue));

    test('missing title / id / disabled / unsafe link are rejected', () {
      expect(PromoController.isShowable(null), isFalse);
      expect(PromoController.isShowable(_p(title: ' ')), isFalse);
      expect(PromoController.isShowable(_p(id: null)), isFalse);
      expect(PromoController.isShowable(_p(enabled: false)), isFalse);
      expect(PromoController.isShowable(_p(url: 'http://example.com')), isFalse);
      expect(PromoController.isShowable(_p(url: 'javascript:alert(1)')), isFalse);
      expect(PromoController.isShowable(_p(url: 'intent://x#Intent;end')), isFalse);
    });

    test('https and market://details are the only destinations', () {
      expect(PromoController.safeDestination(_p(url: 'market://details?id=a.b')), isNotNull);
      expect(PromoController.safeDestination(_p(url: 'market://search?q=a')), isNull);
    });
  });

  group('controller + card', () {
    testWidgets('no key => nothing starts, card has zero size', (tester) async {
      final b = _FakePromo(configured: false);
      final c = ProviderContainer(overrides: [promoBackendProvider.overrideWithValue(b)]);
      addTearDown(c.dispose);
      await c.read(promoControllerProvider.notifier).start();
      expect(b.inited, isFalse);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: Column(children: [PromoCard(), Text('x')]))),
      ));
      expect(tester.getSize(find.byType(PromoCard)), Size.zero);
    });

    testWidgets('server campaign renders, counts one impression, bad update hides it', (tester) async {
      final b = _FakePromo();
      final c = ProviderContainer(overrides: [promoBackendProvider.overrideWithValue(b)]);
      addTearDown(c.dispose);
      await c.read(promoControllerProvider.notifier).start();
      b.notifier.value = _p();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: PromoCard())),
      ));
      expect(find.text('Try Pikiva'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600)); // visibility detector debounce
      expect(b.impressions, ['c1']);
      b.notifier.value = _p(url: 'ftp://bad');
      await tester.pump();
      expect(find.text('Try Pikiva'), findsNothing);
    });

    testWidgets('a campaign with an animated banner shows it on Home and still counts impression and click',
        (tester) async {
      final b = _FakePromo();
      final c = ProviderContainer(overrides: [promoBackendProvider.overrideWithValue(b)]);
      addTearDown(c.dispose);
      await c.read(promoControllerProvider.notifier).start();
      b.notifier.value = _p(banner: _bannerSpec);
      Widget host({required bool large}) => UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              home: MediaQuery(
                // Reduced motion: the banner holds still.
                data: const MediaQueryData(size: Size(400, 800), disableAnimations: true),
                child: Scaffold(body: PromoCard(large: large)),
              ),
            ),
          );

      await tester.pumpWidget(host(large: false));
      await tester.pump(const Duration(milliseconds: 600)); // visibility detector debounce
      expect(find.byType(WapAnimatedPromoBanner), findsOneWidget);
      expect(find.text('Try Pikiva'), findsOneWidget);
      expect(b.impressions, ['c1']);

      await tester.tap(find.text('Try Pikiva'));
      await tester.pump();
      expect(b.clicks, ['c1']);

      // The Promotions page keeps its large hero layout.
      await tester.pumpWidget(host(large: true));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(WapAnimatedPromoBanner), findsNothing);
      expect(find.text('Try Pikiva'), findsOneWidget);
    });

    testWidgets('a campaign with a video banner shows it on Home and still counts impression and click',
        (tester) async {
      final b = _FakePromo();
      final c = ProviderContainer(overrides: [promoBackendProvider.overrideWithValue(b)]);
      addTearDown(c.dispose);
      await c.read(promoControllerProvider.notifier).start();
      b.notifier.value = _p(video: _videoSpec);
      Widget host({required bool large}) => UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              home: MediaQuery(
                // Reduced motion: the banner holds still.
                data: const MediaQueryData(size: Size(400, 800), disableAnimations: true),
                child: Scaffold(body: PromoCard(large: large)),
              ),
            ),
          );

      await tester.pumpWidget(host(large: false));
      await tester.pump(const Duration(milliseconds: 600)); // visibility detector debounce
      expect(find.byType(WapVideoPromoBanner), findsOneWidget);
      expect(find.text('Try Pikiva'), findsOneWidget);
      expect(b.impressions, ['c1']);

      await tester.tap(find.text('Try Pikiva'));
      await tester.pump();
      expect(b.clicks, ['c1']);

      // The Promotions page keeps its large hero layout.
      await tester.pumpWidget(host(large: true));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(WapVideoPromoBanner), findsNothing);
      expect(find.text('Try Pikiva'), findsOneWidget);
    });
  });
}
