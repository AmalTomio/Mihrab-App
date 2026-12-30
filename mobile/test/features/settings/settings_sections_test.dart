import 'package:cupertino_ui/cupertino_ui.dart' show ListView;
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/router/app_router.dart';

import '../prayer/prayer_dashboard_test.dart' show december, kl, mount;

// Settings is a ListView, so rows far down are built only when scrolled to.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(
    finder,
    find.byType(ListView).first,
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
}

const _ios = TargetPlatformVariant({TargetPlatform.iOS});

void main() {
  testWidgets('Settings has the new sections and no Privacy section', (
    tester,
  ) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
    );
    h.container(tester).read(appRouterProvider).go('/settings');
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    await reveal(tester, find.text('Prayer & Alerts'));
    expect(find.text('Prayer & Alerts'), findsOneWidget);
    expect(find.text('Privacy'), findsNothing);

    await reveal(tester, find.text('Tools'));
    expect(find.text('Tools'), findsOneWidget);
    // The Prayer Tracker moved to its own footer tab.
    expect(find.text('Prayer Tracker'), findsNothing);
    expect(find.text('Qibla compass'), findsOneWidget);
    await reveal(tester, find.text('About'));
    expect(find.text('Data sources'), findsOneWidget);
    // Tests run in debug mode, so the Debug section exists here. Release
    // builds drop it through the kDebugMode check in the page.
    await reveal(tester, find.text('Debug'));
    expect(find.text('Debug'), findsOneWidget);
    expect(find.text('Developer'), findsNothing);
  }, variant: _ios);

  testWidgets('Tracker is a footer tab with the journal and no back button', (
    tester,
  ) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    // Summary card with segment progress, and the three segments.
    expect(find.text('0 of 5 prayed'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Qada'), findsOneWidget);
    expect(find.text('Fasting'), findsOneWidget);
    expect(find.text('Worship journal'), findsNothing);
    expect(find.bySemanticsLabel('Back'), findsNothing);

    // Its chosen segment survives a visit to another tab.
    await tester.tap(find.text('Qada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('Outstanding'), findsWidgets);
  }, variant: _ios);
}
