import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:drift/native.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/features/location/data/models/prayer_location.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/data/datasources/prayer_timetable_remote_data_source.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

// Test fixtures only. These are invented sample times for logic tests, not
// real prayer times, and nothing here calls a live API.

const kualaLumpur = TimetableRegion(
  countryCode: 'MY',
  zoneCode: 'WLY01',
  timezone: 'Asia/Kuala_Lumpur',
);
const selangor = TimetableRegion(
  countryCode: 'MY',
  zoneCode: 'SGR01',
  timezone: 'Asia/Kuala_Lumpur',
);
const singapore = TimetableRegion(
  countryCode: 'SG',
  zoneCode: null,
  timezone: 'Asia/Singapore',
);

AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

Duration hm(int hour, int minute, [int second = 0]) =>
    Duration(hours: hour, minutes: minute, seconds: second);

// One fixture day: Imsak 05:40, Fajr 05:50, Syuruk 07:00, Dhuhr 13:10,
// Asr 16:20, Maghrib 19:10, Isha 20:20. Dhuha is absent on purpose.
PrayerDay fixtureDay(CalendarDate date, {bool hijri = false}) => PrayerDay(
  date: date,
  imsak: hm(5, 40),
  fajr: hm(5, 50),
  sunrise: hm(7, 0),
  dhuhr: hm(13, 10),
  asr: hm(16, 20),
  maghrib: hm(19, 10),
  isha: hm(20, 20),
  hijri: hijri ? const HijriDate(1448, 6, 4) : null,
);

// Days from [from] to [to] inclusive (whole year when omitted).
PrayerTimetable fixtureTimetable(
  TimetableRegion region,
  int year, {
  CalendarDate? from,
  CalendarDate? to,
  DateTime? downloadedAt,
  bool withHijri = false,
  bool stale = false,
}) {
  final start = from ?? CalendarDate(year, 1, 1);
  final end = to ?? CalendarDate(year, 12, 31);
  final days = <PrayerDay>[];
  for (var d = start; !(d > end); d = d.addDays(1)) {
    days.add(fixtureDay(d, hijri: withHijri));
  }
  final isLeap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
  return PrayerTimetable(
    countryCode: region.countryCode,
    zoneCode: region.zoneCode,
    timezone: region.timezone,
    year: year,
    provider: region.countryCode == 'MY' ? 'waktu_solat' : 'muis_data_gov_sg',
    authority: region.countryCode == 'MY' ? 'JAKIM' : 'MUIS',
    sourceUrl: 'https://example.test/source',
    fetchedAt: DateTime.utc(2026, 12, 13, 1),
    complete: days.length == (isLeap ? 366 : 365),
    stale: stale,
    downloadedAt: downloadedAt ?? DateTime.utc(2026, 12, 13, 1),
    days: days,
  );
}

// A scripted stand-in for the backend. Responses are looked up by region and
// year; a missing key throws the given issue, and every call is recorded.
class FakeRemote extends PrayerTimetableRemoteDataSource {
  FakeRemote() : super(Dio());

  final Map<(TimetableRegion, int), PrayerTimetable> responses = {};
  final Map<(TimetableRegion, int), TimetableIssue> failures = {};
  TimetableIssue? failAll;
  final List<(TimetableRegion, int)> calls = [];

  @override
  Future<PrayerTimetable> fetchYear(
    TimetableRegion region,
    int year, {
    required DateTime downloadedAt,
    CancelToken? cancelToken,
  }) async {
    calls.add((region, year));
    // Yield once so concurrent callers can overlap.
    await Future<void>.delayed(Duration.zero);
    final issue = failAll ?? failures[(region, year)];
    if (issue != null) throw TimetableFetchException(issue);
    final response = responses[(region, year)];
    if (response == null) {
      throw const TimetableFetchException(TimetableIssue.notPublished);
    }
    return PrayerTimetable(
      countryCode: response.countryCode,
      zoneCode: response.zoneCode,
      timezone: response.timezone,
      year: response.year,
      provider: response.provider,
      authority: response.authority,
      sourceUrl: response.sourceUrl,
      fetchedAt: response.fetchedAt,
      complete: response.complete,
      stale: response.stale,
      downloadedAt: downloadedAt,
      days: response.days,
    );
  }
}

PrayerLocation locationFor(TimetableRegion region) => PrayerLocation.fromJson({
  'country_code': region.countryCode,
  'zone_code': region.zoneCode,
  'region': region.countryCode == 'SG'
      ? 'Singapore'
      : 'Wilayah Persekutuan Kuala Lumpur',
  'area_description': null,
  'timezone': region.timezone,
  'provider': region.countryCode == 'SG' ? 'muis_data_gov_sg' : 'waktu_solat',
});

// A location view model whose selection tests can change.
class FakeLocation extends LocationViewModel {
  FakeLocation(this.initial);

  final PrayerLocation? initial;

  @override
  Future<PrayerLocationState> build() async =>
      PrayerLocationState(selection: initial, isManual: true);

  @override
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {}

  void choose(PrayerLocation? selection) => state = AsyncData(
    PrayerLocationState(selection: selection, isManual: true),
  );
}
