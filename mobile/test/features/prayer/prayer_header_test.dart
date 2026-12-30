import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';

import 'prayer_dashboard_test.dart' show december, kl, mount;
import 'prayer_test_support.dart';

const _ios = TargetPlatformVariant({TargetPlatform.iOS});

void main() {
  tearDown(() => AppLanguage.current = AppLanguage.en);

  testWidgets('Singapore shows National, MUIS and one unavailable Hijri line', (
    tester,
  ) async {
    await mount(
      tester,
      now: kl(2027, 2, 20, 10),
      region: singapore,
      cached: fixtureTimetable(
        singapore,
        2027,
        from: CalendarDate(2027, 2, 1),
        to: CalendarDate(2027, 3, 31),
      ),
    );
    expect(find.text('Singapore'), findsOneWidget);
    expect(find.text('National · Manual'), findsOneWidget);
    expect(find.text('Hijri date unavailable (MUIS)'), findsOneWidget);
    // Chips are gone from the header.
    expect(find.text('MUIS'), findsNothing);
    expect(find.textContaining('هـ'), findsNothing);
    // Gregorian date is gone from the header.
    expect(find.text('Sat, 20 Feb 2027'), findsNothing);
  }, variant: _ios);

  testWidgets('Malay header uses the H suffix and the same Jawi line', (
    tester,
  ) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
    );
    await h
        .container(tester)
        .read(languageViewModelProvider.notifier)
        .select(AppLanguage.ms);
    await tester.pumpAndSettle();
    expect(find.text('4 Jamadilakhir 1448 H'), findsOneWidget);
    expect(find.text('٤ جمادى الآخرة ١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('2 rakaat'), findsOneWidget);
    // The saved date moved to the source note at the page bottom.
    await tester.scrollUntilVisible(
      find.text('JAKIM · Disimpan 14 Dis'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('JAKIM · Disimpan 14 Dis'), findsOneWidget);
  }, variant: _ios);
}
