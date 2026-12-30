import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

import '../prayer/prayer_test_support.dart';

// Test fixture only: a JAKIM-style timetable whose days carry official Hijri
// dates. Ramadan starts on [ramadanStart] and lasts [ramadanDays] (29 or 30);
// the days around it are Sha'ban (8) and Shawwal (10). The dates are invented
// for logic tests and are not a real calendar.
PrayerTimetable ramadanTimetable({
  TimetableRegion region = kualaLumpur,
  int year = 2027,
  CalendarDate? ramadanStart,
  int ramadanDays = 30,
  CalendarDate? from,
  CalendarDate? to,
  bool withImsak = true,
}) {
  final start = ramadanStart ?? CalendarDate(2027, 2, 18);
  final first = from ?? CalendarDate(year, 2, 1);
  final last = to ?? CalendarDate(year, 4, 15);
  final days = <PrayerDay>[];
  for (var d = first; !(d > last); d = d.addDays(1)) {
    final offset = _daysBetween(start, d);
    final HijriDate hijri;
    if (offset < 0) {
      hijri = HijriDate(1448, 8, (30 + offset + 1).clamp(1, 30));
    } else if (offset < ramadanDays) {
      hijri = HijriDate(1448, 9, offset + 1);
    } else {
      hijri = HijriDate(1448, 10, offset - ramadanDays + 1);
    }
    final base = fixtureDay(d);
    days.add(
      PrayerDay(
        date: d,
        imsak: withImsak ? base.imsak : null,
        fajr: base.fajr,
        sunrise: base.sunrise,
        dhuhr: base.dhuhr,
        asr: base.asr,
        maghrib: base.maghrib,
        isha: base.isha,
        hijri: hijri,
      ),
    );
  }
  return PrayerTimetable(
    countryCode: region.countryCode,
    zoneCode: region.zoneCode,
    timezone: region.timezone,
    year: year,
    provider: 'waktu_solat',
    authority: 'JAKIM',
    sourceUrl: 'https://example.test/source',
    fetchedAt: DateTime.utc(2026, 12, 13, 1),
    complete: false,
    stale: false,
    downloadedAt: DateTime.utc(2026, 12, 13, 1),
    days: days,
  );
}

int _daysBetween(CalendarDate a, CalendarDate b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
