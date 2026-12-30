import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/prayer/presentation/widgets/qibla_compass.dart';
import 'package:mihrab/features/qibla/data/heading_source.dart';
import 'package:mihrab/features/qibla/data/qibla_location_source.dart';
import 'package:mihrab/features/qibla/domain/qibla_math.dart';
import 'package:mihrab/features/qibla/presentation/viewmodels/qibla_view_model.dart';
import 'package:mihrab/features/qibla/presentation/widgets/connected_qibla_compass.dart';

class _Heading implements HeadingSource {
  final controller = StreamController<HeadingSample>.broadcast();
  @override
  Stream<HeadingSample> watch() => controller.stream;
}

// Kuala Lumpur.
class _Platform implements LocationPlatform {
  @override
  Future<bool> isLocationEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationFix> getPosition() async => (
    latitude: 3.139,
    longitude: 101.6869,
    accuracyMeters: 20.0,
    isPrecise: true,
  );
  @override
  Future<List<Placemark>> reverseGeocode(double a, double b) =>
      throw StateError('Qibla must never reverse geocode');
}

void main() {
  late _Heading heading;

  Future<void> mountCompass(WidgetTester tester) async {
    heading = _Heading();
    addTearDown(heading.controller.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          qiblaLocationSourceProvider.overrideWithValue(
            QiblaLocationSource(_Platform()),
          ),
          headingSourceProvider.overrideWithValue(heading),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Center(child: ConnectedQiblaCompass()),
        ),
      ),
    );
    // The view model starts its sensor and location a moment after build.
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  QiblaNeedlePainter? painter(WidgetTester tester) {
    for (final p in tester.widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(QiblaCompass),
        matching: find.byType(CustomPaint),
      ),
    )) {
      if (p.painter is QiblaNeedlePainter) {
        return p.painter! as QiblaNeedlePainter;
      }
    }
    return null;
  }

  // The unwrapped angle the live needle is animating toward.
  double? target(WidgetTester tester) {
    final f = find.descendant(
      of: find.byType(QiblaCompass),
      matching: find.byType(TweenAnimationBuilder<double>),
    );
    // The ring fade wraps the dial; the needle builder is the nested second one.
    final builders = tester.widgetList<TweenAnimationBuilder<double>>(f);
    return builders.length < 2 ? null : builders.last.tween.end;
  }

  // 0 = gold ring, 1 = lit green ring (after the fade).
  double ring(WidgetTester tester) => tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(QiblaCompass),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((p) => p.painter)
      .whereType<CompassDialPainter>()
      .single
      .glow;

  Future<void> emit(
    WidgetTester tester,
    double degrees, {
    double accuracy = 5,
  }) async {
    // Enough samples to flush the smoothing window.
    for (var i = 0; i < 8; i++) {
      heading.controller.add(
        HeadingSample(trueHeading: degrees, accuracyDegrees: accuracy),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('no heading shows a labelled static north-up pointer', (
    tester,
  ) async {
    await mountCompass(tester);
    final bearing = qiblaBearing(3.139, 101.6869)!;
    expect(bearing, inInclusiveRange(285, 297));
    final p = painter(tester)!;
    expect(p.northUp, isTrue);
    expect(p.degrees, closeTo(bearing, 1e-6));
    expect(target(tester), isNull, reason: 'static pointer never animates');
    expect(find.text('Not live'), findsOneWidget);
    expect(find.textContaining('293'), findsNothing);
  });

  testWidgets('invalid heading drops back to north-up, never live', (
    tester,
  ) async {
    await mountCompass(tester);
    await emit(tester, 90);
    expect(painter(tester)!.northUp, isFalse);
    heading.controller.addError(const HeadingException(HeadingFailure.invalid));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(painter(tester)!.northUp, isTrue);
    expect(target(tester), isNull);
  });

  testWidgets('needle angle is bearing minus heading for 0, 90 and 270', (
    tester,
  ) async {
    await mountCompass(tester);
    final bearing = qiblaBearing(3.139, 101.6869)!;
    for (final degrees in [0.0, 90.0, 270.0]) {
      await emit(tester, degrees);
      expect(painter(tester)!.northUp, isFalse);
      final expected = normalizeDegrees(bearing - degrees);
      expect(
        normalizeDegrees(target(tester)!),
        closeTo(expected, 1e-6),
        reason: 'heading $degrees',
      );
      expect(painter(tester)!.degrees % 360, closeTo(expected, 1e-6));
    }
  });

  testWidgets('heading 359 to 1 turns the needle by the short arc', (
    tester,
  ) async {
    await mountCompass(tester);
    await emit(tester, 359);
    final before = target(tester)!;
    await emit(tester, 1);
    // Heading moved +2, so the needle moves -2 (not +358).
    expect(target(tester)! - before, closeTo(-2, 1e-6));
  });

  test('unwrapAngle follows the shortest arc across 0/360', () {
    expect(unwrapAngle(359, 1), closeTo(361, 1e-9));
    expect(unwrapAngle(1, 359), closeTo(-1, 1e-9));
    expect(unwrapAngle(361, 359), closeTo(359, 1e-9));
  });

  testWidgets('mini dial shows no degrees when live', (tester) async {
    await mountCompass(tester);
    await emit(tester, 90);
    // Live: no visible degrees or caption under the mini dial.
    expect(find.textContaining('293'), findsNothing);
    expect(find.text('Not live'), findsNothing);
  });

  group('alignment ring', () {
    final bearing = qiblaBearing(3.139, 101.6869)!;

    testWidgets('lights within 3, holds to 5, then goes dark (hysteresis)', (
      tester,
    ) async {
      await mountCompass(tester);
      await emit(tester, bearing + 8);
      expect(ring(tester), 0);
      expect(find.text('Aligned'), findsNothing);
      // 4 away is not enough to enter...
      await emit(tester, bearing + 4);
      expect(ring(tester), 0);
      await emit(tester, bearing + 2);
      expect(ring(tester), 1);
      expect(find.text('Aligned'), findsOneWidget);
      expect(find.bySemanticsLabel('Qibla aligned'), findsOneWidget);
      // ...but 4 away keeps it lit (no flicker)...
      await emit(tester, bearing + 4);
      expect(ring(tester), 1);
      // ...and beyond 5 turns it off.
      await emit(tester, bearing + 6);
      expect(ring(tester), 0);
      await emit(tester, bearing + 4);
      expect(ring(tester), 0);
    });

    testWidgets('low accuracy: no ring, calibrate text', (tester) async {
      await mountCompass(tester);
      await emit(tester, bearing, accuracy: 40);
      expect(ring(tester), 0);
      expect(find.text('Calibrate'), findsOneWidget);
    });

    testWidgets('invalid heading: no ring, north-up label', (tester) async {
      await mountCompass(tester);
      await emit(tester, bearing);
      expect(ring(tester), 1);
      heading.controller.addError(
        const HeadingException(HeadingFailure.invalid),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 300));
      expect(ring(tester), 0);
      expect(painter(tester)!.northUp, isTrue);
      expect(find.text('Not live'), findsOneWidget);
    });

    testWidgets('Reduce Motion lights the ring instantly', (tester) async {
      heading = _Heading();
      addTearDown(heading.controller.close);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: ProviderScope(
            overrides: [
              qiblaLocationSourceProvider.overrideWithValue(
                QiblaLocationSource(_Platform()),
              ),
              headingSourceProvider.overrideWithValue(heading),
            ],
            child: const CupertinoApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Center(child: ConnectedQiblaCompass()),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 10));
      for (var i = 0; i < 8; i++) {
        heading.controller.add(
          HeadingSample(trueHeading: bearing, accuracyDegrees: 5),
        );
        await tester.pump();
      }
      // One frame, no fade wait.
      expect(ring(tester), 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    test('359 vs 1 degrees counts as aligned across the 0/360 seam', () {
      final turn = shortestTurn(1, 359);
      expect(turn, closeTo(-2, 1e-9));
      expect(nextAligned(wasAligned: false, errorDegrees: turn), isTrue);
      const state = QiblaState(
        bearing: 359,
        heading: 1,
        headingStatus: QiblaHeadingStatus.live,
        accuracy: 5,
        aligned: true,
      );
      expect(state.guide, QiblaGuide.aligned);
      expect(
        state.copyWith(aligned: false).guide,
        QiblaGuide.turnLeft,
        reason: 'heading 1 is right of 359, so turn left',
      );
    });

    testWidgets('mini compass never shows degrees in any state', (
      tester,
    ) async {
      await mountCompass(tester);
      final degrees = RegExp(r'\d+\s*°');
      void check() {
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          expect(degrees.hasMatch(t.data ?? ''), isFalse, reason: t.data);
        }
      }

      check(); // north-up
      await emit(tester, bearing + 30);
      check(); // turning
      await emit(tester, bearing);
      check(); // aligned
      await emit(tester, bearing, accuracy: 40);
      check(); // calibrate
    });
  });

  testWidgets('mini compass and full screen read the same state', (
    tester,
  ) async {
    heading = _Heading();
    addTearDown(heading.controller.close);
    late QiblaReading mini, full;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          qiblaLocationSourceProvider.overrideWithValue(
            QiblaLocationSource(_Platform()),
          ),
          headingSourceProvider.overrideWithValue(heading),
        ],
        child: CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Column(
            children: [
              Consumer(
                builder: (_, ref, _) {
                  mini = readingFor(ref.watch(qiblaViewModelProvider));
                  return const SizedBox();
                },
              ),
              Consumer(
                builder: (_, ref, _) {
                  full = readingFor(ref.watch(qiblaViewModelProvider));
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    for (var i = 0; i < 8; i++) {
      heading.controller.add(
        const HeadingSample(trueHeading: 90, accuracyDegrees: 5),
      );
      await tester.pump();
    }
    expect(mini.deviceHeading, isNotNull);
    expect(mini.bearing, full.bearing);
    expect(mini.deviceHeading, full.deviceHeading);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
