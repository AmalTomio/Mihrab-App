import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/prayer/data/models/prayer_timetable_parser.dart';

import 'prayer_test_support.dart';

// A response shaped like backend AnnualTimetable (sample values only).
Map<String, Object?> body({
  String country = 'MY',
  String? zone = 'WLY01',
  String timezone = 'Asia/Kuala_Lumpur',
  int year = 2026,
  List<Map<String, Object?>>? days,
}) => {
  'country_code': country,
  'zone_code': zone,
  'timezone': timezone,
  'year': year,
  'provider': 'waktu_solat',
  'authority': 'JAKIM',
  'source_url': 'https://example.test/source',
  'fetched_at': '2026-12-13T01:00:00Z',
  'complete': false,
  'stale': false,
  'days': days ?? [day('2026-01-01'), day('2026-01-02')],
};

Map<String, Object?> day(
  String date, {
  Map<String, Object?> extra = const {},
}) => {
  'date': date,
  'fajr': '05:50:00',
  'sunrise': '07:00:00',
  'dhuhr': '13:10:00',
  'asr': '16:20:00',
  'maghrib': '19:10:00',
  'isha': '20:20:00',
  'imsak': null,
  'dhuha': null,
  'hijri_date': '1448-06-04',
  ...extra,
};

dynamic parse(Map<String, Object?> json) => PrayerTimetableParser.parse(
  json,
  expected: kualaLumpur,
  year: (json['year'] as int?) ?? 2026,
  downloadedAt: DateTime.utc(2026, 12, 14),
);

void main() {
  test('parses a valid response with official Hijri date', () {
    final timetable = parse(body());
    expect(timetable.days, hasLength(2));
    expect(timetable.days.first.hijri.label, '4 Jumada al-thani 1448 AH');
    expect(timetable.complete, isFalse);
  });

  test('rejects a different zone, year or country', () {
    expect(() => parse(body(zone: 'SGR01')), throwsFormatException);
    expect(
      () => PrayerTimetableParser.parse(
        body(year: 2027, days: [day('2027-01-01')]),
        expected: kualaLumpur,
        year: 2026,
        downloadedAt: DateTime.utc(2026),
      ),
      throwsFormatException,
    );
    expect(
      () => parse(body(country: 'SG', zone: null, timezone: 'Asia/Singapore')),
      throwsFormatException,
    );
  });

  test('rejects duplicate, out-of-order and out-of-year days', () {
    expect(
      () => parse(body(days: [day('2026-01-02'), day('2026-01-02')])),
      throwsFormatException,
    );
    expect(
      () => parse(body(days: [day('2026-01-02'), day('2026-01-01')])),
      throwsFormatException,
    );
    expect(() => parse(body(days: [day('2027-01-01')])), throwsFormatException);
    expect(() => parse(body(days: [day('2027-02-29')])), throwsFormatException);
  });

  test('rejects invalid or out-of-order times and empty timetables', () {
    expect(
      () => parse(
        body(
          days: [
            day('2026-01-01', extra: {'fajr': '25:00:00'}),
          ],
        ),
      ),
      throwsFormatException,
    );
    expect(
      () => parse(
        body(
          days: [
            day('2026-01-01', extra: {'asr': '12:00:00'}),
          ],
        ),
      ),
      throwsFormatException,
    );
    expect(() => parse(body(days: [])), throwsFormatException);
  });

  test('keeps official supplementary values exactly as published', () {
    final timetable = parse(
      body(
        days: [
          day('2026-01-01', extra: {'imsak': '05:40:00', 'dhuha': '07:30:00'}),
        ],
      ),
    );
    expect(timetable.days.single.imsak, hm(5, 40));
    expect(timetable.days.single.dhuha, hm(7, 30));
  });
}
