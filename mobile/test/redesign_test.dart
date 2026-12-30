import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show Offset, Scrollable, ScrollableState, Size;
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:hugeicons/styles/stroke_rounded.dart';
import 'package:mihrab/app/app.dart';

import 'support/app_test_overrides.dart';

import 'package:mihrab/features/health/presentation/widgets/backend_status_card.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/presentation/widgets/qibla_compass.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';

class _UnavailableLocation extends LocationViewModel {
  @override
  Future<PrayerLocationState> build() async => const PrayerLocationState();

  @override
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {}
}

class _SystemAppearance extends AppearanceViewModel {
  @override
  Future<AppearancePreference> build() async => AppearancePreference.system;
}

void main() {
  test(
    'Compass presentation only points when the supplied angles are finite',
    () {
      expect(const QiblaReading.unavailable().needleAngle, isNull);
      expect(
        const QiblaReading.available(
          bearing: double.nan,
          deviceHeading: 0,
        ).needleAngle,
        isNull,
      );
      expect(
        const QiblaReading.available(
          bearing: 130,
          deviceHeading: 40,
        ).needleAngle,
        closeTo(math.pi / 2, 0.0001),
      );
    },
  );

  testWidgets('Prayer starts without diagnostics or example times', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingCompletedOverride,
          locationViewModelProvider.overrideWith(_UnavailableLocation.new),
          appearanceViewModelProvider.overrideWith(_SystemAppearance.new),
        ],
        child: const MihrabApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Location unavailable'), findsOneWidget);
    expect(find.text('Fajr'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is HugeIcon &&
            identical(widget.icon, HugeIconsStrokeRounded.sunrise) &&
            widget.size == 20 &&
            widget.strokeWidth == 1.65,
      ),
      findsOneWidget,
    );
    expect(find.byType(BackendStatusCard), findsNothing);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Unavailable Qibla stays beside the location when scrolling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingCompletedOverride,
          locationViewModelProvider.overrideWith(_UnavailableLocation.new),
          appearanceViewModelProvider.overrideWith(_SystemAppearance.new),
        ],
        child: const MihrabApp(),
      ),
    );
    await tester.pumpAndSettle();

    final qibla = find.bySemanticsLabel('Qibla direction unavailable');
    final location = find.text('Location unavailable');
    expect(qibla, findsOneWidget);
    expect(find.text('No direction'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is HugeIcon &&
            identical(widget.icon, HugeIconsStrokeRounded.arrowUp02),
      ),
      findsNothing,
    );
    final initialCenter = tester.getCenter(qibla);
    expect(initialCenter.dx, greaterThan(tester.getCenter(location).dx));
    expect(
      initialCenter.dy,
      lessThan(tester.getTopLeft(find.text('Next prayer')).dy),
    );

    final additional = find.text('Additional prayer times');
    await tester.scrollUntilVisible(additional, 120);
    await tester.tap(additional);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -450));
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));
    expect(tester.getCenter(qibla), initialCenter);
    expect(find.text('Last third of the night').hitTestable(), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  // Make sure the app only has the two primary navigation tabs.
  testWidgets('Prayer, Nearby and Tracker are the only primary tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingCompletedOverride,
          locationViewModelProvider.overrideWith(_UnavailableLocation.new),
          appearanceViewModelProvider.overrideWith(_SystemAppearance.new),
        ],
        child: const MihrabApp(),
      ),
    );

    // Wait until the application finishes loading.
    await tester.pumpAndSettle();

    // Check that all three primary tabs are available.
    expect(find.text('Prayer'), findsWidgets);
    expect(find.text('Nearby'), findsWidgets);
    expect(find.text('Tracker'), findsOneWidget);

    // Make sure the obsolete Menu tab is no longer displayed.
    expect(find.text('Menu'), findsNothing);

    // Make sure the Nearby tab still opens correctly.
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();

    expect(find.text('Find mosques and surau near you'), findsOneWidget);

    // Make sure the user can return to the Prayer page.
    await tester.tap(find.text('Prayer').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('Next prayer'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  testWidgets('Nearby opens from the tab bar and keeps its state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingCompletedOverride,
          locationViewModelProvider.overrideWith(_UnavailableLocation.new),
          appearanceViewModelProvider.overrideWith(_SystemAppearance.new),
        ],
        child: const MihrabApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    // Nothing is searched until the user asks, after the location disclosure.
    expect(find.text('Find mosques and surau near you'), findsOneWidget);
    expect(find.text('Search nearby'), findsOneWidget);

    await tester.tap(find.text('Prayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    expect(find.text('Find mosques and surau near you'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
