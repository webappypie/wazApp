import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wazapp/features/settings/presentation/settings_screen.dart';
import 'package:wazapp/app.dart';
import 'package:wazapp/core/di/providers.dart';
import 'package:wazapp/features/settings/presentation/settings_pages.dart';

import '../../support/harness.dart';

void main() {
  Widget app(Harness h) => ProviderScope(
        retry: (_, _) => null,
        overrides: h.overrides,
        child: const WazApp(),
      );

  testWidgets('first launch: splash -> onboarding -> home, flag stored only after finishing', (tester) async {
    final h = await Harness.create(tester, onboarded: false);
    await tester.pumpWidget(app(h));
    await h.settle(tester);

    expect(find.text('Save WhatsApp\nStatuses Easily'), findsOneWidget);
    expect(h.onboarding.completed, isFalse);
    // No permission is requested during onboarding.
    expect(find.textContaining('Allow'), findsNothing);

    await tester.tap(find.text('Next'));
    await h.settle(tester);
    expect(find.text('Edit & Customize\nYour Media'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await h.settle(tester);
    expect(find.text('Keep Your\nMedia Private'), findsOneWidget);
    // Honest about the lock: device authentication, never an app PIN or encryption claim.
    expect(find.textContaining('fingerprint, face or screen lock'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await h.settle(tester);

    // The intro leads to the guided permission setup; it counts as done only once that is finished.
    expect(find.text('Set Up Access'), findsOneWidget);
    expect(h.onboarding.completed, isFalse);
    await tester.tap(find.text('Continue'));
    await h.settle(tester);

    expect(h.onboarding.completed, isTrue);
    expect(find.byType(NavigationBar), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('Skip jumps to the permission setup, whose Skip finishes onboarding', (tester) async {
    final h = await Harness.create(tester, onboarded: false);
    await tester.pumpWidget(app(h));
    await h.settle(tester);
    await tester.tap(find.text('Skip'));
    await h.settle(tester);
    expect(find.text('Set Up Access'), findsOneWidget);
    expect(h.onboarding.completed, isFalse);
    await tester.tap(find.text('Skip for now'));
    await h.settle(tester);
    expect(h.onboarding.completed, isTrue);
    expect(find.byType(NavigationBar), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('returning user goes straight to the home shell with four real tabs and a Settings header button', (tester) async {
    final h = await Harness.create(tester, onboarded: true);
    await tester.pumpWidget(app(h));
    await h.settle(tester);

    expect(find.text('Get Started'), findsNothing);
    for (final label in ['Home', 'Statuses', 'Saved', 'Tools']) {
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)), findsOneWidget);
    }
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')), findsNothing);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Saved')));
    await h.settle(tester);
    expect(find.text('Nothing saved yet'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Settings'));
    await h.settle(tester);
    expect(find.text('Go Premium'), findsOneWidget, reason: 'Premium banner on top of Settings');
    expect(find.text('Appearance'), findsOneWidget);
    await tester.pageBack();
    await h.settle(tester, 30);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Tools')));
    await h.settle(tester);
    expect(find.text('Status Maker'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('theme choice in Settings changes the app theme mode', (tester) async {
    final h = await Harness.create(tester, onboarded: true);
    await tester.pumpWidget(app(h));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Settings'));
    await h.settle(tester);

    final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    expect(container.read(themeModeProvider), ThemeMode.system);
    await tester.scrollUntilVisible(find.text('Dark'), 200, scrollable: _settingsScroll);
    expect(
      tester.widget<SegmentedButton<ThemeMode>>(find.byType(SegmentedButton<ThemeMode>)).selected,
      {ThemeMode.system},
    );
    await tester.ensureVisible(find.byType(SegmentedButton<ThemeMode>));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Dark'));
    await h.settle(tester);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    await h.dispose(tester);
  });

  testWidgets('settings states the privacy position and independence disclaimer truthfully', (tester) async {
    final h = await Harness.create(tester, onboarded: true);
    await tester.pumpWidget(app(h));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Settings'));
    await h.settle(tester);
    await tester.scrollUntilVisible(find.textContaining('not affiliated with'), 200, scrollable: _settingsScroll);
    expect(find.textContaining('not affiliated with'), findsOneWidget, reason: 'disclaimer on the Settings screen');
    await tester.scrollUntilVisible(find.text('About WazApp'), -200, scrollable: _settingsScroll);
    await tester.tap(find.text('About WazApp'));
    await h.settle(tester);
    final scroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.textContaining('never uploads your photos or videos'), 200, scrollable: scroll);
    expect(find.textContaining('never uploads your photos or videos'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('No photos, videos, file names or personal data are sent'), 200, scrollable: scroll);
    expect(find.textContaining('wapcentral.webappypie.com'), findsOneWidget, reason: 'the network use is disclosed');
    final aboutPage = find.byType(AboutPage);
    final disclaimer = find.descendant(of: aboutPage, matching: find.textContaining('not affiliated with'));
    await tester.scrollUntilVisible(disclaimer, 200, scrollable: scroll);
    expect(disclaimer, findsOneWidget);
    // Any mention of encryption must be a denial ("not encrypted"); never a claim.
    expect(find.textContaining(RegExp(r'(?<!not )(encrypted|encryption|AES)')), findsNothing);
    await h.dispose(tester);
  });
}

final _settingsScroll = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
