// Daily Discover rendering and UI: every template renders in Hindi and English, Home shows the
// festival-first feed for the pinned date, the editor saves a verified 1080x1920 PNG, Premium suppresses
// Discover ads, and weather never shows invented data.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wazapp/core/design/tokens.dart';
import 'package:wazapp/core/di/providers.dart';
import 'package:wazapp/features/daily_discover/content_cache/content_store.dart';
import 'package:wazapp/features/daily_discover/daily_discover/design_editor_screen.dart';
import 'package:wazapp/features/daily_discover/daily_discover/discover_ad_slot.dart';
import 'package:wazapp/features/daily_discover/daily_discover/discover_home.dart';
import 'package:wazapp/features/daily_discover/daily_discover/discover_navigation.dart';
import 'package:wazapp/features/daily_discover/daily_discover/discover_providers.dart';
import 'package:wazapp/features/daily_discover/festival_calendar/festival_calendar.dart';
import 'package:wazapp/features/daily_discover/festival_wishes/wishes.dart';
import 'package:wazapp/features/daily_discover/status_templates/design_renderer.dart';
import 'package:wazapp/features/daily_discover/status_templates/design_spec.dart';
import 'package:wazapp/features/daily_discover/status_templates/template_catalog.dart';
import 'package:wazapp/features/daily_discover/weather/weather_models.dart';
import 'package:wazapp/features/daily_discover/weather/weather_repository.dart';
import 'package:wazapp/features/ads/application/ad_placement_manager.dart';
import 'package:wazapp/features/premium/domain/premium_entitlement.dart';
import 'package:wazapp/features/premium/domain/premium_offer.dart';
import 'package:wazapp/integrations/wapcentral/ads/ads_controller.dart';
import 'package:wazapp/integrations/wapcentral/ads/ad_slot.dart';

import '../../support/fonts.dart';
import '../../support/harness.dart';
import 'weather_and_store_test.dart' show forecastJson;

/// A store-verified Remove Ads entitlement (no build can produce this yet; it proves the ad rule).
class _ActivePremium implements PremiumEntitlementService {
  const _ActivePremium();
  @override
  Future<PremiumEntitlement> verify() async =>
      PremiumEntitlement(availability: PremiumAvailability.notConfigured, adFree: true, verifiedAt: DateTime(2026));
  @override
  Future<RestoreOutcome> restore() async => RestoreOutcome.unavailable;
}

/// Ads switched on (as if WAPCentral enabled them), so only the Premium rule can hide a slot.
class _AdsOn extends AdsController {
  @override
  bool build() => true;
}

final diwaliMorning = DateTime(2026, 11, 8, 9, 30);

List<Override> discoverOverrides({
  DateTime? now,
  KeyValueStore? store,
  WeatherProvider? weather,
  bool premium = false,
  List<Uri>? opened,
}) =>
    [
      discoverClockProvider.overrideWithValue(() => now ?? diwaliMorning),
      discoverAssetLoaderProvider.overrideWithValue((path) async => File(path).readAsStringSync()),
      discoverStoreProvider.overrideWithValue(store ?? MemoryKeyValueStore()),
      weatherProviderProvider.overrideWithValue(weather ?? WeatherApiComProvider(apiKey: '')),
      discoverLinkOpenerProvider.overrideWithValue((u) async {
        opened?.add(u);
        return true;
      }),
      if (premium) ...[
        premiumEntitlementServiceProvider.overrideWithValue(const _ActivePremium()),
        adsControllerProvider.overrideWith(_AdsOn.new),
      ],
    ];

Widget discoverHost(Harness h, List<Override> extra, {String initial = '/'}) => ProviderScope(
      retry: (_, _) => null,
      overrides: [...h.overrides, exportTempDirProvider.overrideWithValue(Directory('${h.tmp.path}/export_tmp')), ...extra],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: GoRouter(initialLocation: initial, routes: [
          GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SingleChildScrollView(child: DailyDiscoverFeed()))),
          GoRoute(path: '/saved', builder: (_, _) => const Scaffold(body: Text('saved tab'))),
          ...discoverRoutes,
        ]),
      ),
    );

Future<void> settleIo(WidgetTester tester, Harness h, Finder until) => h.pumpUntil(tester, () => until.evaluate().isNotEmpty);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledFonts);

  test('every template renders in English and Hindi, at preview and export size', () async {
    final catalog = TemplateCatalog.parse(File('assets/discover/templates.json').readAsStringSync());
    const en = DesignContent(
      heading: 'Happy Diwali',
      message: 'May the glow of a thousand diyas fill your home with joy, health and prosperity.',
      signature: '— Priya',
      footer: 'Powered by WeatherAPI.com · updated 9:30 AM',
    );
    const hi = DesignContent(heading: 'शुभ दीपावली', message: 'हज़ारों दीयों की रौशनी आपके घर को खुशियों, सेहत और समृद्धि से भर दे।', signature: '— प्रिया');
    for (final s in catalog.all) {
      for (final c in [en, hi]) {
        final img = await renderDesignImage(s, c, size: const ui.Size(270, 480));
        expect((img.width, img.height), (270, 480), reason: s.id);
        img.dispose();
      }
    }
    // One per layout at full export size, including the longest allowed message.
    final long = DesignContent(heading: 'H' * kMaxHeadingChars, message: 'word ' * (kMaxMessageChars ~/ 5));
    for (final layout in DesignLayout.values) {
      final s = catalog.all.firstWhere((x) => x.layout == layout);
      final img = await renderDesignImage(s, long);
      expect((img.width, img.height), (1080, 1920));
      img.dispose();
    }
  });

  testWidgets('Home on Diwali 2026: festival hero first, wishes rail, daily dose; no weather card without a key',
      (tester) async {
    final h = await Harness.create(tester);
    await tester.pumpWidget(discoverHost(h, discoverOverrides()));
    await settleIo(tester, h, find.text("Today's festival"));

    expect(find.text("Today's festival"), findsOneWidget);
    expect(find.text('Diwali'), findsWidgets);
    expect(find.text('दीपावली'), findsOneWidget);
    expect(find.text('Festival Wishes'), findsOneWidget);
    expect(find.text('Your Daily Dose'), findsOneWidget);
    expect(find.textContaining('Good Morning ·'), findsOneWidget, reason: 'morning → Good Morning dose');
    expect(find.text('Weather Today'), findsNothing, reason: 'no weather service in this build: section omitted');
    expect(find.text('Nearby Events'), findsOneWidget);
    expect(find.textContaining('No verified listings'), findsOneWidget);
    expect(find.text('Daily Quotes & Motivation'), findsOneWidget);
    expect(find.text('Status Ideas This Week'), findsOneWidget);
    // The Home feed ad slot is present (it only takes space once a real ad loads).
    expect(find.byType(AdSlot, skipOffstage: false), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('afterHero content sits between the festival hero and Festival Wishes', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final h = await Harness.create(tester);
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [...h.overrides, ...discoverOverrides()],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: SingleChildScrollView(child: DailyDiscoverFeed(afterHero: Text('Create Something Today'))),
        ),
      ),
    ));
    await settleIo(tester, h, find.text('Festival Wishes'));
    final hero = tester.getTopLeft(find.text("Today's festival")).dy;
    final tools = tester.getTopLeft(find.text('Create Something Today')).dy;
    final wishes = tester.getTopLeft(find.text('Festival Wishes')).dy;
    expect(hero < tools && tools < wishes, isTrue, reason: 'hero $hero, tools $tools, wishes $wishes');
    await h.dispose(tester);
  });

  testWidgets('day after Diwali the hero moves on to the next prioritised festival', (tester) async {
    final h = await Harness.create(tester);
    await tester.pumpWidget(discoverHost(h, discoverOverrides(now: DateTime(2026, 11, 9, 15))));
    await settleIo(tester, h, find.textContaining('Coming up'));
    expect(find.text('Chhath Puja'), findsWidgets);
    expect(find.textContaining('In 6 days'), findsWidgets);
    await h.dispose(tester);
  });

  testWidgets('Premium users see no Discover ads; others get the slot', (tester) async {
    final h = await Harness.create(tester);
    Future<void> scrollToGalleryAd() async {
      await settleIo(tester, h, find.text('Wishes'));
      for (var i = 0; i < 30 && find.byType(DiscoverAdSlot, skipOffstage: false).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
        await h.settle(tester, 2);
      }
    }

    // Premium, Home feed and gallery: ads are on, but the verified entitlement leaves every slot empty.
    await tester.pumpWidget(discoverHost(h, discoverOverrides(premium: true)));
    await settleIo(tester, h, find.text("Today's festival"));
    expect(find.byType(DiscoverAdSlot, skipOffstage: false), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(DiscoverAdSlot, skipOffstage: false)));
    expect(container.read(adEligibilityProvider), AdEligibility.premium);
    expect(tester.getSize(find.byType(AdSlot, skipOffstage: false)).height, 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(discoverHost(h, discoverOverrides(premium: true), initial: '${DiscoverRoutes.festival}/diwali'));
    await scrollToGalleryAd();
    expect(find.byType(DiscoverAdSlot, skipOffstage: false), findsOneWidget);
    expect(tester.getSize(find.byType(AdSlot, skipOffstage: false)).height, 0);

    // Not premium: exactly one gallery ad slot, after the fourth design.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(discoverHost(h, discoverOverrides(), initial: '${DiscoverRoutes.festival}/diwali'));
    await scrollToGalleryAd();
    expect(find.byType(AdSlot, skipOffstage: false), findsOneWidget);
    expect(tester.widget<AdSlot>(find.byType(AdSlot, skipOffstage: false)).placementKey, DiscoverAdPlacements.gallery);
    await h.dispose(tester);
  });

  testWidgets('festival screen: dates, bilingual wishes, gallery; the editor saves a verified PNG and favourites',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final h = await Harness.create(tester, realProbe: true);
    final store = MemoryKeyValueStore();
    await tester.pumpWidget(discoverHost(h, discoverOverrides(store: store), initial: '${DiscoverRoutes.festival}/diwali'));
    await settleIo(tester, h, find.text('Wishes'));
    expect(find.textContaining('Sun, 8 Nov 2026 · Today'), findsOneWidget);
    expect(find.textContaining('thousand diyas'), findsOneWidget);
    await tester.tap(find.text('हिन्दी'));
    await tester.pump();
    expect(find.textContaining('हज़ारों दीयों'), findsOneWidget);

    await tester.tap(find.textContaining('हज़ारों दीयों'));
    await settleIo(tester, h, find.byType(DesignEditorScreen));
    await tester.pump(const Duration(seconds: 1)); // finish the page transition
    final editor = tester.state<State>(find.byType(DesignEditorScreen));
    expect(editor.mounted, isTrue);
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields[0].controller!.text, 'शुभ दीपावली', reason: 'opened in Hindi');
    expect(fields[1].controller!.text, contains('हज़ारों दीयों'));

    await tester.enterText(find.byType(TextField).at(2), 'Priya');
    await tester.pump();
    bool favReady() =>
        find.widgetWithIcon(IconButton, Icons.favorite_border).evaluate().any((e) => (e.widget as IconButton).onPressed != null);
    await h.pumpUntil(tester, favReady);
    expect(favReady(), isTrue);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.favorite_border));
    await h.pumpUntil(tester, () => find.byTooltip('Remove from favourites').evaluate().isNotEmpty);
    final favs = jsonDecode(store.data['discover.favourites']!) as List;
    expect(favs.single, startsWith('wish|diwali#0|'));
    expect(jsonDecode(store.data['discover.recent']!) as List, isNotEmpty);

    await tester.tap(find.text('Save'));
    await h.pumpUntil(tester, () => find.text('Saved to your library').evaluate().isNotEmpty);
    final rows = (await tester.runAsync(() => h.db.select(h.db.savedMediaTable).get()))!;
    expect(rows, hasLength(1));
    expect((rows.single.width, rows.single.height), (1080, 1920));
    expect(rows.single.sourceType, 'created');
    expect(File(rows.single.path).readAsBytesSync().sublist(1, 4), [0x50, 0x4E, 0x47]);
    await tester.pump(const Duration(seconds: 5));
    await h.dispose(tester);
  });

  testWidgets('editor refuses to save an empty status', (tester) async {
    final h = await Harness.create(tester);
    final catalog = TemplateCatalog.parse(File('assets/discover/templates.json').readAsStringSync());
    await tester.pumpWidget(discoverHost(h, discoverOverrides()));
    await settleIo(tester, h, find.text("Today's festival"));
    GoRouter.of(tester.element(find.byType(DailyDiscoverFeed))).push(DiscoverRoutes.editor,
        extra: DesignEditorArgs(
          title: 'Event Status',
          designs: catalog.forGroup('event'),
          heading: const BilingualText('', ''),
          messages: const [],
        ));
    await settleIo(tester, h, find.byType(DesignEditorScreen));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Add a greeting or message first.'), findsWidgets);
    expect(await tester.runAsync(() => h.db.select(h.db.savedMediaTable).get()), isEmpty);
    await h.dispose(tester);
  });

  testWidgets('weather: real data with place, time and attribution; status text comes only from that data',
      (tester) async {
    final h = await Harness.create(tester);
    final store = MemoryKeyValueStore();
    await store.setString(
        'discover.weather.place', jsonEncode(const WeatherPlace(name: 'Pune', region: 'Maharashtra', lat: 18.52, lon: 73.856).toJson()));
    final weather = WeatherApiComProvider(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
          jsonEncode(forecastJson(updated: DateTime(2026, 11, 8, 9, 15).millisecondsSinceEpoch ~/ 1000)), 200)),
    );
    final opened = <Uri>[];
    await tester.pumpWidget(discoverHost(h, discoverOverrides(store: store, weather: weather, opened: opened),
        initial: DiscoverRoutes.weather));
    await settleIo(tester, h, find.text('31°C'));
    expect(find.text('Pune, Maharashtra'), findsWidgets);
    expect(find.textContaining('Humidity 58%'), findsOneWidget);
    expect(find.textContaining('Observed 9:15 AM'), findsOneWidget);
    expect(find.text('Powered by WeatherAPI.com'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Powered by WeatherAPI.com'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Powered by WeatherAPI.com'));
    expect(opened.single.host, 'www.weatherapi.com');
    await h.dispose(tester);
  });

  testWidgets('weather without a key says so instead of showing anything', (tester) async {
    final h = await Harness.create(tester);
    await tester.pumpWidget(discoverHost(h, discoverOverrides(), initial: DiscoverRoutes.weather));
    await settleIo(tester, h, find.text('Live weather is not available'));
    expect(find.textContaining('°C'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('events: no fake feed — honest notice, own-event creator and seasonal ideas', (tester) async {
    final h = await Harness.create(tester);
    await tester.pumpWidget(discoverHost(h, discoverOverrides(), initial: DiscoverRoutes.events));
    await settleIo(tester, h, find.text('No verified event listings yet'));
    expect(find.text('Create event status'), findsOneWidget);
    await h.pumpUntil(tester, () => find.textContaining('Govardhan Puja').evaluate().isNotEmpty);
    expect(find.textContaining('Govardhan Puja · In 2 days'), findsOneWidget);
    await h.dispose(tester);
  });

  test('festival calendar parse rejects a lunar date filed under the wrong year', () {
    const bad = '{"reviewedOn":"2026-01-01","coverageYears":[2026],"festivals":[{"id":"x","en":"X","hi":"एक",'
        '"greetEn":"X","greetHi":"एक","rule":"lunar","dates":{"2026":"2027-01-01"}}]}';
    expect(() => FestivalCalendar.parse(bad), throwsFormatException);
  });
}
