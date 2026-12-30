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
import 'package:mihrab/features/qibla/presentation/pages/qibla_page.dart';
import 'package:mihrab/features/qibla/presentation/viewmodels/qibla_view_model.dart';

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
  Future<List<Placemark>> reverseGeocode(double a, double b) async => [];
}

void main() {
  final bearing = qiblaBearing(3.139, 101.6869)!;
  final degrees = RegExp(r'\d+\s*°');

  testWidgets('full page shows short states, a lit ring and no degrees', (
    tester,
  ) async {
    final heading = _Heading();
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
          home: QiblaPage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));

    Future<void> emit(double h, {double accuracy = 5}) async {
      for (var i = 0; i < 8; i++) {
        heading.controller.add(
          HeadingSample(trueHeading: h, accuracyDegrees: accuracy),
        );
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 300));
    }

    double glow() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CompassDialPainter>()
        .single
        .glow;

    void noDegrees() {
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        expect(degrees.hasMatch(t.data ?? ''), isFalse, reason: t.data);
      }
    }

    expect(find.text('North-up preview'), findsOneWidget);
    noDegrees();

    await emit(bearing + 30);
    // Phone is clockwise of Qibla, so turn left.
    expect(find.text('Turn left'), findsOneWidget);
    expect(glow(), 0);
    noDegrees();

    await emit(bearing - 30);
    expect(find.text('Turn right'), findsOneWidget);
    noDegrees();

    await emit(bearing);
    expect(find.text('Aligned'), findsOneWidget);
    expect(glow(), 1);
    noDegrees();

    await emit(bearing, accuracy: 40);
    expect(find.text('Calibrate compass'), findsOneWidget);
    expect(glow(), 0);
    noDegrees();

    heading.controller.addError(const HeadingException(HeadingFailure.invalid));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Heading unavailable'), findsOneWidget);
    expect(glow(), 0);
    noDegrees();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
