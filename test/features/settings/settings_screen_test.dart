import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wazapp/core/design/tokens.dart';
import 'package:wazapp/core/di/providers.dart';
import 'package:wazapp/features/settings/domain/app_preferences.dart';
import 'package:wazapp/features/settings/presentation/help_pages.dart';
import 'package:wazapp/features/settings/presentation/settings_screen.dart';

import '../../support/harness.dart';

Finder get _scroll => find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;

Future<void> _open(WidgetTester tester, Harness h) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [...h.overrides, exportTempDirProvider.overrideWithValue(Directory('${h.tmp.path}/export_tmp'))],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
            GoRoute(
              path: '/help',
              builder: (_, s) => s.extra is HelpTopic ? HelpPage(topic: s.extra! as HelpTopic) : const HelpCenterPage(),
            ),
            GoRoute(
              path: '/storage',
              builder: (_, _) => const Scaffold(body: Text('storage page')),
            ),
          ],
        ),
      ),
    ),
  );
  await h.settle(tester, 8);
}

/// Scrolls until [text] is on screen (it may appear more than once, e.g. a section and a row).
Future<void> _scrollTo(WidgetTester tester, Harness h, String text) async {
  for (var i = 0; i < 60 && find.text(text).hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(_scroll, const Offset(0, -150));
    await h.settle(tester, 2);
  }
  expect(find.text(text).hitTestable(), findsWidgets, reason: text);
}

/// Brings [text] towards the middle of the screen so a tap lands on it.
Future<void> _reveal(WidgetTester tester, Harness h, String text) async {
  await _scrollTo(tester, h, text);
  await tester.drag(_scroll, const Offset(0, -120));
  await h.settle(tester, 4);
  if (find.text(text).hitTestable().evaluate().isEmpty) await _scrollTo(tester, h, text);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('WappTidy layout: Premium banner on top, Appearance first, then the remaining sections', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    final banner = tester.getTopLeft(find.text('Go Premium')).dy;
    final appearance = tester.getTopLeft(find.text('Appearance')).dy;
    final theme = tester.getTopLeft(find.text('App theme')).dy;
    expect(banner, lessThan(appearance));
    expect(appearance, lessThan(theme));
    expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);
    await _scrollTo(tester, h, 'Remove Ads');
    expect(
      tester.getTopLeft(find.text('Remove Ads')).dy,
      lessThan(tester.getTopLeft(find.text('Permissions & Access')).dy),
      reason: 'Premium sits right below Appearance',
    );
    const sections = [
      'Premium',
      'Permissions',
      'Privacy & Security',
      'Notifications',
      'Storage',
      'Promotions',
      'Help & About',
    ];
    for (final s in sections) {
      await _scrollTo(tester, h, s);
    }
    expect(find.text('Promotional'), findsOneWidget, reason: 'promotions are set apart and labelled');
    await h.dispose(tester);
  });

  testWidgets('removed clutter and unimplemented options are not listed', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    for (var i = 0; i < 25; i++) {
      await tester.drag(_scroll, const Offset(0, -200));
      await h.settle(tester, 1);
    }
    for (final t in [
      "What's New",
      'App version',
      'Duplicate protection',
      'Local data management',
      'Manage saved media',
      'Language',
      'Haptic feedback',
    ]) {
      expect(find.text(t, skipOffstage: false), findsNothing, reason: t);
    }
    expect(find.byType(TextField), findsNothing, reason: 'no search box in the slim layout');
    await h.dispose(tester);
  });

  testWidgets('without ads available the optional rewarded offer is not shown', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    await _scrollTo(tester, h, 'Remove Ads');
    expect(find.text('Take an ad-free hour'), findsNothing);
    expect(find.text('Not available'), findsOneWidget, reason: 'real purchase state: no store product configured');
    expect(find.text('Restore purchases'), findsNothing, reason: 'nothing can be restored in this build');
    await h.dispose(tester);
  });

  testWidgets('media grid size is chosen and persisted', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    await _reveal(tester, h, 'Media grid size');
    await tester.tap(find.text('Media grid size').hitTestable().first);
    await h.settle(tester, 6);
    await tester.tap(find.text('Large'));
    await h.settle(tester, 6);
    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(mediaGridSizeProvider), MediaGridSize.large);
    expect((await SharedPreferences.getInstance()).getString(kMediaGridKey), 'large');
    await h.dispose(tester);
  });

  testWidgets('clearing temporary files asks first and never touches saved media', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    await _reveal(tester, h, 'Clear temporary files');
    await tester.tap(find.text('Clear temporary files').hitTestable().first);
    await h.settle(tester, 6);
    expect(find.textContaining('original media in WhatsApp or your gallery are never touched'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await h.settle(tester, 6);
    expect(find.byType(AlertDialog), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('Help & FAQs opens the help hub and its topics', (tester) async {
    final h = await Harness.create(tester);
    await _open(tester, h);
    await _reveal(tester, h, 'Help & FAQs');
    await tester.tap(find.text('Help & FAQs').hitTestable().first);
    await h.settle(tester, 8);
    expect(find.byType(HelpCenterPage), findsOneWidget);
    await tester.tap(find.text('Troubleshooting'));
    await h.settle(tester, 8);
    expect(find.byType(HelpPage), findsOneWidget);
    expect(find.text('No statuses at all'), findsOneWidget);
    await h.dispose(tester);
  });
}
