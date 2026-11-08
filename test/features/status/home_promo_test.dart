import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wap_promo_sdk/wap_promo_sdk.dart';
import 'package:wazapp/app.dart';
import 'package:wazapp/integrations/wapcentral/promo/promo_card.dart';
import 'package:wazapp/integrations/wapcentral/promo/promo_controller.dart';

import '../../support/harness.dart';

class _Promo implements PromoBackend {
  _Promo(PromoPayload? p) : notifier = ValueNotifier(p);
  final ValueNotifier<PromoPayload?> notifier;

  @override
  bool get isConfigured => true;
  @override
  Future<void> initialize() async {}
  @override
  ValueListenable<PromoPayload?> get current => notifier;
  @override
  Future<void> refresh() async {}
  @override
  void recordImpression(String campaignId) {}
  @override
  void recordClick(String campaignId) {}
}

const _campaign = PromoPayload(
  schemaVersion: 1,
  enabled: true,
  campaignId: 'home-1',
  title: 'Try Pikiva photo editor',
  description: 'From the WazApp team',
  ctaText: 'Get',
  storeUrl: 'https://play.google.com/store/apps/details?id=example',
  cacheTtlSeconds: 60,
  signature: 'x',
);

Future<void> _pumpHome(WidgetTester tester, Harness h, _Promo promo) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [...h.overrides, promoBackendProvider.overrideWithValue(promo)],
      child: const WazApp(),
    ),
  );
  await h.settle(tester, 30);
}

void main() {
  VisibilityDetectorController.instance.updateInterval = Duration.zero;

  testWidgets('a live WAPCentral campaign shows on Home just above "Create Something Today"', (tester) async {
    final h = await Harness.create(tester, onboarded: true);
    await _pumpHome(tester, h, _Promo(_campaign));
    final title = find.text('Try Pikiva photo editor');
    final create = find.text('Create Something Today');
    expect(title, findsOneWidget);
    expect(create, findsOneWidget);
    expect(find.byType(PromoCard), findsOneWidget, reason: 'one promo placement on Home');
    final promoBottom = tester.getBottomLeft(find.byType(PromoCard)).dy;
    expect(promoBottom, lessThanOrEqualTo(tester.getTopLeft(create).dy));
    expect(tester.getTopLeft(create).dy - promoBottom, lessThan(80), reason: 'directly above, nothing in between');
    await h.dispose(tester);
  });

  testWidgets('no campaign (dashboard disabled): the slot takes no space', (tester) async {
    final h = await Harness.create(tester, onboarded: true);
    await _pumpHome(tester, h, _Promo(null));
    expect(tester.getSize(find.byType(PromoCard)).height, 0);
    expect(find.text('Create Something Today'), findsOneWidget);
    await h.dispose(tester);
  });
}
