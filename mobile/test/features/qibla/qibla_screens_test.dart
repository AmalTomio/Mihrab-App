import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';

import '../../support/app_test_overrides.dart';

import 'package:mihrab/app/router/app_router.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';

class _NoLocation extends LocationViewModel {
  @override
  Future<PrayerLocationState> build() async => const PrayerLocationState();
  @override
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {}
}

class _System extends AppearanceViewModel {
  @override
  Future<AppearancePreference> build() async => AppearancePreference.system;
}

void main() {
  testWidgets(
    'Tapping the mini compass opens the full Qibla screen, and Reminders opens from Settings routes',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingCompletedOverride,
            locationViewModelProvider.overrideWith(_NoLocation.new),
            appearanceViewModelProvider.overrideWith(_System.new),
          ],
          child: const MihrabApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Qibla direction unavailable'));
      await tester.pumpAndSettle();
      // No location and no sensor here: honest text, no live arrow.
      expect(find.text('Direction unavailable'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MihrabApp)),
      );
      container.read(appRouterProvider).go('/settings/reminders');
      await tester.pumpAndSettle();
      expect(find.text('Prayer reminders'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
}
