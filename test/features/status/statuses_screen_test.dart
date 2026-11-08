import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wazapp/features/status/domain/status_models.dart';
import 'package:wazapp/features/status/presentation/status_preview_screen.dart';
import 'package:wazapp/features/status/presentation/statuses_screen.dart';

import '../../support/fakes.dart';
import '../../support/harness.dart';

/// The Statuses tab: tabs only for installed apps, real day groups (never invented contacts),
/// and the viewer's save-to-favourites action.
void main() {
  Future<Harness> pump(WidgetTester tester, FakeStatusAccess access, void Function(Harness) seed) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = await Harness.create(tester, access: access);
    seed(h);
    await tester.pumpWidget(h.wrapRouter([
      GoRoute(path: '/', builder: (_, _) => const StatusesScreen()),
      GoRoute(
        path: '/source/:key',
        builder: (_, s) => Scaffold(body: Text('GALLERY ${s.pathParameters['key']} ${s.uri.queryParameters['day']}')),
      ),
    ]));
    await h.settle(tester);
    return h;
  }

  testWidgets('both apps installed: one tab each with its own count, and the lists never mix', (tester) async {
    final access = FakeStatusAccess(
      installed: {StatusApp.whatsapp: true, StatusApp.business: true},
      access: {StatusApp.whatsapp: true, StatusApp.business: true},
    );
    final h = await pump(tester, access, (h) {
      access.addStatus(h.sourceDir, 'wa.jpg');
      access.addStatus(h.sourceDir, 'b1.jpg', app: StatusApp.business);
      access.addStatus(h.sourceDir, 'b2.jpg', app: StatusApp.business);
    });
    expect(find.text('WhatsApp (1)'), findsOneWidget);
    expect(find.text('WA Business (2)'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r', 1 status, 1 not saved$')), findsOneWidget);
    await tester.tap(find.text('WA Business (2)'));
    await h.settle(tester);
    expect(find.bySemanticsLabel(RegExp(r', 2 statuses, 2 not saved$')), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('only one app installed: no tabs, just that app', (tester) async {
    final access = FakeStatusAccess(
      installed: {StatusApp.whatsapp: false, StatusApp.business: true},
      access: {StatusApp.business: true},
    );
    final h = await pump(tester, access, (h) => access.addStatus(h.sourceDir, 'b1.jpg', app: StatusApp.business));
    expect(find.textContaining('WhatsApp ('), findsNothing);
    expect(find.textContaining('WA Business ('), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r', 1 status, 1 not saved$')), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('rows are real day groups and open that day in the gallery', (tester) async {
    final access = FakeStatusAccess();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final h = await pump(tester, access, (h) {
      access.addStatus(h.sourceDir, 'a.jpg', modified: now);
      access.addStatus(h.sourceDir, 'b.jpg', modified: yesterday);
      access.addStatus(h.sourceDir, 'c.jpg', modified: yesterday);
    });
    expect(find.text('Recent Updates'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Today, 1 status, 1 not saved')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Yesterday, 2 statuses, 2 not saved')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Yesterday')));
    await h.settle(tester);
    final day = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    expect(find.text('GALLERY whatsapp $day'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('no folder access yet: explains it instead of showing an empty feed', (tester) async {
    final access = FakeStatusAccess(access: {StatusApp.whatsapp: false});
    final h = await pump(tester, access, (_) {});
    expect(find.textContaining('permission to read'), findsOneWidget);
    expect(find.text('Recent Updates'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('viewer: the heart saves the status and marks it as a favourite', (tester) async {
    final access = FakeStatusAccess();
    final h = await Harness.create(tester, access: access);
    final a = access.addStatus(h.sourceDir, 'a.jpg');
    final b = access.addStatus(h.sourceDir, 'b.jpg');
    await tester.pumpWidget(h.wrapRouter([
      GoRoute(path: '/', builder: (_, _) => StatusPreviewScreen(item: a, group: [a, b])),
      GoRoute(path: '/saved', builder: (_, _) => const Scaffold(body: Text('saved tab'))),
    ]));
    await h.settle(tester);
    expect(find.textContaining('1 of 2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Save to favourites'));
    await h.pumpUntil(tester, () => find.textContaining('favourites').evaluate().length > 1);
    final rows = await tester.runAsync(() => h.db.select(h.db.savedMediaTable).get());
    expect(rows, hasLength(1));
    expect(rows!.single.isFavourite, isTrue);
    await h.settle(tester);
    expect(find.bySemanticsLabel('In favourites'), findsOneWidget);
    expect(find.bySemanticsLabel('Already saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await h.dispose(tester);
  });

  testWidgets('pull-to-refresh also refreshes the tab count of the other app', (tester) async {
    final access = FakeStatusAccess(
      installed: {StatusApp.whatsapp: true, StatusApp.business: true},
      access: {StatusApp.whatsapp: true, StatusApp.business: true},
    );
    final h = await pump(tester, access, (h) => access.addStatus(h.sourceDir, 'wa.jpg'));
    expect(find.text('WA Business (0)'), findsOneWidget);
    access.addStatus(h.sourceDir, 'b1.jpg', app: StatusApp.business); // arrived while the WhatsApp tab is open
    // Trigger the same pull-to-refresh callback a drag would.
    tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show();
    await h.pumpUntil(tester, () => find.text('WA Business (1)').evaluate().isNotEmpty);
    expect(find.text('WA Business (1)'), findsOneWidget);
    await h.dispose(tester);
  });
}
