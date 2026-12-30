import 'package:timezone/timezone.dart' as tz;

import 'calendar_date.dart';
import 'prayer_models.dart';
import 'prayer_schedule.dart';

// Everything the dashboard shows for one displayed day, computed in one pure
// place so the widgets stay simple and the rules are unit-tested.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.schedule,
    required this.date,
    required this.isToday,
    required this.day,
    required this.status,
    required this.lastThird,
    required this.hasPrevious,
    required this.hasNext,
    required this.nextBoundary,
  });

  final PrayerSchedule schedule;
  final CalendarDate date;
  final bool isToday;

  // Null when the official data has no record for [date].
  final PrayerDay? day;
  final PrayerStatus? status;
  final tz.TZDateTime? lastThird;
  final bool hasPrevious;
  final bool hasNext;
  final tz.TZDateTime nextBoundary;

  // Highlights apply only when the shown day is today.
  Prayer? get currentPrayer => isToday ? status?.current : null;
  Prayer? get nextPrayerOnToday =>
      isToday && status?.next?.date == date ? status?.next?.prayer : null;

  factory DashboardSnapshot.build({
    required PrayerSchedule schedule,
    required DateTime now,
    CalendarDate? selected,
  }) {
    final today = schedule.localDate(now);
    final date = selected ?? today;
    final previous = date.addDays(-1);
    final following = date.addDays(1);
    return DashboardSnapshot(
      schedule: schedule,
      date: date,
      isToday: date == today,
      day: schedule.dayFor(date),
      status: schedule.statusAt(now),
      lastThird: schedule.lastThirdOfNight(date),
      hasPrevious: schedule.dayFor(previous) != null,
      hasNext: schedule.dayFor(following) != null,
      nextBoundary: schedule.nextBoundary(now),
    );
  }
}
