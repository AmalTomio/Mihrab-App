import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/clock.dart';

import 'calendar_date.dart';
import 'prayer_models.dart';

// A prayer at an exact instant.
class PrayerMoment {
  const PrayerMoment(this.prayer, this.time, this.date);

  final Prayer prayer;
  final tz.TZDateTime time;

  // The timetable day this prayer belongs to.
  final CalendarDate date;
}

// Where "now" sits in the day: the prayer in progress and the one coming up.
class PrayerStatus {
  const PrayerStatus({
    required this.today,
    required this.current,
    required this.next,
  });

  final CalendarDate today;

  // Null before Fajr and between sunrise and Dhuhr (when sunrise is known).
  final Prayer? current;

  // Null when no later official Fajr is available (end of cached data).
  final PrayerMoment? next;
}

// Looks up official days across one or more annual timetables of ONE region
// and answers questions about them. This class is pure Dart so it can be
// tested without Flutter, a database or a network.
class PrayerSchedule {
  PrayerSchedule(Iterable<PrayerTimetable> timetables)
    : timetables = List.unmodifiable(timetables),
      location = _locationFor(timetables.first.timezone) {
    for (final timetable in this.timetables) {
      assert(
        timetable.region == this.timetables.first.region,
        'A schedule must not mix regions',
      );
      for (final day in timetable.days) {
        _days[day.date] = day;
      }
    }
  }

  final List<PrayerTimetable> timetables;

  // Makes sure the time zone database is loaded before we look a zone up.
  static tz.Location _locationFor(String name) {
    ensureTimeZonesInitialized();
    return tz.getLocation(name);
  }

  // The selected timetable's own time zone, never the device's.
  final tz.Location location;
  final Map<CalendarDate, PrayerDay> _days = {};

  TimetableRegion get region => timetables.first.region;

  PrayerDay? dayFor(CalendarDate date) => _days[date];

  CalendarDate? get firstDate =>
      _days.keys.isEmpty ? null : _days.keys.reduce((a, b) => a < b ? a : b);
  CalendarDate? get lastDate =>
      _days.keys.isEmpty ? null : _days.keys.reduce((a, b) => a > b ? a : b);

  // The timetable that provided a day (used for provenance in the UI).
  PrayerTimetable? timetableFor(CalendarDate date) {
    for (final timetable in timetables) {
      if (timetable.year == date.year) return timetable;
    }
    return null;
  }

  CalendarDate localDate(DateTime instant) {
    final local = tz.TZDateTime.from(instant, location);
    return CalendarDate(local.year, local.month, local.day);
  }

  tz.TZDateTime _at(CalendarDate date, Duration sinceMidnight) => tz.TZDateTime(
    location,
    date.year,
    date.month,
    date.day,
    sinceMidnight.inHours,
    sinceMidnight.inMinutes % 60,
    sinceMidnight.inSeconds % 60,
  );

  tz.TZDateTime instantOf(CalendarDate date, Duration sinceMidnight) =>
      _at(date, sinceMidnight);

  // Midnight that starts the day after [date], in the timetable time zone.
  tz.TZDateTime endOfDay(CalendarDate date) {
    final next = date.addDays(1);
    return tz.TZDateTime(location, next.year, next.month, next.day);
  }

  // Finds the current and next prayer. After Isha it rolls to the next
  // available Fajr; when that day is not cached there is no next prayer.
  PrayerStatus? statusAt(DateTime instant) {
    final now = tz.TZDateTime.from(instant, location);
    final today = localDate(instant);
    final day = dayFor(today);
    if (day == null) return null;

    Prayer? current;
    PrayerMoment? next;
    for (final prayer in Prayer.values) {
      final time = _at(today, day.timeOf(prayer));
      if (time.isAfter(now)) {
        next = PrayerMoment(prayer, time, today);
        break;
      }
      current = prayer;
    }
    // Fajr time ends at sunrise, so no prayer is "current" after that until
    // Dhuhr. Only applies when the official timetable publishes sunrise.
    final sunrise = day.sunrise;
    if (current == Prayer.fajr &&
        sunrise != null &&
        !now.isBefore(_at(today, sunrise))) {
      current = null;
    }
    if (next == null) {
      final tomorrow = today.addDays(1);
      final tomorrowDay = dayFor(tomorrow);
      if (tomorrowDay != null) {
        next = PrayerMoment(
          Prayer.fajr,
          _at(tomorrow, tomorrowDay.fajr),
          tomorrow,
        );
      }
    }
    return PrayerStatus(today: today, current: current, next: next);
  }

  // The next moment the dashboard must recompute: the next prayer or local
  // midnight, whichever is first. Midnight changes the displayed day.
  tz.TZDateTime nextBoundary(DateTime instant) {
    final status = statusAt(instant);
    final midnight = endOfDay(localDate(instant));
    final next = status?.next?.time;
    return next != null && next.isBefore(midnight) ? next : midnight;
  }

  // Calculated, not official: the final third of the night between that
  // day's Maghrib and the following day's Fajr. Null when the next day's
  // official data is missing, because we never guess it.
  tz.TZDateTime? lastThirdOfNight(CalendarDate date) {
    final day = dayFor(date);
    final following = dayFor(date.addDays(1));
    if (day == null || following == null) return null;
    final start = _at(date, day.maghrib);
    final end = _at(date.addDays(1), following.fajr);
    final night = end.difference(start);
    if (night <= Duration.zero) return null;
    return start.add(night * 2 ~/ 3);
  }

  // Every obligatory prayer after [from], for the next [days] local days.
  // Notifications and Live Activities use this list; it only contains
  // official cached days, so a gap in the data simply ends the list.
  List<PrayerMoment> upcomingMoments(DateTime from, {int days = 7}) {
    final start = localDate(from);
    final instant = tz.TZDateTime.from(from, location);
    final result = <PrayerMoment>[];
    for (var offset = 0; offset < days; offset++) {
      final date = start.addDays(offset);
      final day = dayFor(date);
      if (day == null) continue;
      for (final prayer in Prayer.values) {
        final time = _at(date, day.timeOf(prayer));
        if (time.isAfter(instant)) result.add(PrayerMoment(prayer, time, date));
      }
    }
    return result;
  }
}
