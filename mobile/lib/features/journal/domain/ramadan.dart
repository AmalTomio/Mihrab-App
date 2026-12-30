import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_models.dart';
import '../../prayer/domain/prayer_schedule.dart';

// Hijri month number of Ramadan.
const ramadanMonth = 9;

// Whether the cached timetable can say anything about Ramadan.
enum RamadanSupport {
  // No timetable is cached (no location or no data).
  noTimetable,
  // The timetable has no official Hijri dates (for example Singapore/MUIS).
  hijriUnavailable,
  // Official Hijri dates exist; Ramadan days are the ones the authority marks.
  available,
}

// Sahur end and Iftar for one day. Both come straight from the timetable.
class SahurIftar {
  const SahurIftar({
    required this.sahurEnds,
    required this.imsakIsOfficial,
    required this.iftar,
  });

  // Imsak when the authority publishes it, otherwise Fajr.
  final Duration sahurEnds;
  final bool imsakIsOfficial;
  final Duration iftar;

  factory SahurIftar.fromDay(PrayerDay day) => SahurIftar(
    sahurEnds: day.imsak ?? day.fajr,
    imsakIsOfficial: day.imsak != null,
    iftar: day.maghrib,
  );
}

class RamadanInfo {
  const RamadanInfo({
    required this.support,
    this.dates = const [],
    this.todayHijri,
    this.today,
  });

  final RamadanSupport support;

  // Every cached date the authority itself marks as Ramadan, oldest first.
  // The length is whatever the official data says (29 or 30), never computed.
  final List<CalendarDate> dates;

  // Today's official Hijri date, when published.
  final HijriDate? todayHijri;
  final PrayerDay? today;

  bool get todayIsRamadan => todayHijri?.month == ramadanMonth;

  // Show the seasonal section when Ramadan is today or inside the cache.
  bool get showSeason => dates.isNotEmpty;

  SahurIftar? get todayTimes =>
      todayIsRamadan && today != null ? SahurIftar.fromDay(today!) : null;
}

// Reads Ramadan only from official Hijri dates in the cached timetable.
RamadanInfo ramadanInfo(PrayerSchedule? schedule, CalendarDate today) {
  if (schedule == null) {
    return const RamadanInfo(support: RamadanSupport.noTimetable);
  }
  final dates = <CalendarDate>[];
  var anyHijri = false;
  for (final timetable in schedule.timetables) {
    for (final day in timetable.days) {
      final hijri = day.hijri;
      if (hijri == null) continue;
      anyHijri = true;
      if (hijri.month == ramadanMonth) dates.add(day.date);
    }
  }
  if (!anyHijri) {
    return const RamadanInfo(support: RamadanSupport.hijriUnavailable);
  }
  dates.sort();
  final day = schedule.dayFor(today);
  return RamadanInfo(
    support: RamadanSupport.available,
    dates: dates,
    todayHijri: day?.hijri,
    today: day,
  );
}
