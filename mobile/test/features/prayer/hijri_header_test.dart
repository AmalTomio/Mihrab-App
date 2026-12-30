import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/location/data/models/prayer_location.dart';
import 'package:mihrab/features/location/presentation/location_labels.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/domain/hijri_format.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

PrayerLocation _zone({
  String zone = 'SGR01',
  String region = 'Selangor',
  String? area,
  String? locality,
}) => PrayerLocation.fromJson({
  'country_code': 'MY',
  'zone_code': zone,
  'region': region,
  'area_description': area,
  'timezone': 'Asia/Kuala_Lumpur',
  'provider': 'waktu_solat',
  'locality': locality,
});

void main() {
  tearDown(() => AppLanguage.current = AppLanguage.en);

  group('Hijri header formatting', () {
    test('romanized Malay months, AH in English and H in Malay', () {
      const date = HijriDate(1448, 7, 4);
      expect(formatHijriRomanized(date, suffix: 'AH'), '4 Rejab 1448 AH');
      expect(formatHijriRomanized(date, suffix: 'H'), '4 Rejab 1448 H');
    });

    test('Jawi uses Eastern Arabic digits and Arabic month names', () {
      expect(formatHijriJawi(const HijriDate(1448, 7, 4)), '٤ رجب ١٤٤٨ هـ');
      expect(
        formatHijriJawi(const HijriDate(1447, 12, 30)),
        '٣٠ ذو الحجة ١٤٤٧ هـ',
      );
    });

    test('all twelve months have both spellings', () {
      expect(hijriMonthsRomanized, hasLength(12));
      expect(hijriMonthsArabic, hasLength(12));
      expect(hijriMonthsRomanized[8], 'Ramadan');
      expect(hijriMonthsArabic[8], 'رمضان');
    });
  });

  group('rakaat', () {
    test('fixed counts for the five prayers', () {
      expect([for (final p in Prayer.values) p.rakaat], [2, 4, 4, 3, 4]);
    });

    test('labels in English and Malay', () {
      expect(currentStrings.prayerRakaat(2), '2 rakaat');
      AppLanguage.current = AppLanguage.ms;
      expect(currentStrings.prayerRakaat(3), '3 rakaat');
    });
  });

  group('header location labels', () {
    test('city and state come first', () {
      final state = PrayerLocationState(
        selection: _zone(locality: 'Petaling Jaya', area: 'Petaling'),
      );
      expect(state.headerTitle, 'Petaling Jaya, Selangor');
      expect(state.headerSubtitle, 'SGR01 · Auto');
    });

    test('district and state when there is no city', () {
      final state = PrayerLocationState(
        selection: _zone(area: 'Gombak'),
        isManual: true,
      );
      expect(state.headerTitle, 'Gombak, Selangor');
      expect(state.headerSubtitle, 'SGR01 · Manual');
    });

    test('state alone when there is no city or district', () {
      expect(
        PrayerLocationState(selection: _zone(zone: 'WLY01')).headerTitle,
        'Selangor',
      );
    });

    test('the state is not repeated inside the place name', () {
      final state = PrayerLocationState(
        selection: _zone(
          zone: 'WLY01',
          region: 'Wilayah Persekutuan Kuala Lumpur',
          area: 'Kuala Lumpur',
        ),
      );
      expect(state.headerTitle, 'Wilayah Persekutuan Kuala Lumpur');
    });

    test('Singapore is National and follows the language', () {
      final state = const PrayerLocationState(
        selection: PrayerLocation.singapore,
      );
      expect(state.headerTitle, 'Singapore');
      expect(state.headerSubtitle, 'National · Auto');
      AppLanguage.current = AppLanguage.ms;
      expect(state.headerSubtitle, 'Kebangsaan · Auto');
    });

    test('place names are trimmed and bounded', () {
      expect(_zone().withLocality('  ').locality, isNull);
      expect(_zone().withLocality('x' * 81).locality, isNull);
      expect(_zone().withLocality(' Shah Alam ').locality, 'Shah Alam');
    });
  });
}
