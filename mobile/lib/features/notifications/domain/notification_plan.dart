import 'package:timezone/timezone.dart' as tz;

import '../../../core/l10n/language_view_model.dart';
import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_models.dart';
import '../../prayer/domain/prayer_schedule.dart';
import 'reminder_prefs.dart';
import 'reminder_strings.dart';

// iOS keeps at most 64 pending local notifications; stay below with headroom.
const maxPendingNotifications = 60;
const planHorizonDays = 7;

// The Friday reminder fires this long before Dhuhr.
const jumuahLeadMinutes = 30;

// The refresh-required reminder fires this many days before the cached
// timetable ends, at 10:00 local time of the timetable zone.
const refreshLeadDays = 2;
const refreshRequiredHour = 10;

// The Sahur reminder fires this long before Imsak (or Fajr when the
// timetable has no Imsak). Owner-approved value (14 Dec 2026).
const sahurLeadMinutes = 30;

enum ReminderKind {
  atTime,
  before,
  jumuah,
  refreshRequired,
  dailyRefresh,
  sahur,
  iftar,
}

// An official Ramadan day's Sahur end or Iftar. Only dates whose OFFICIAL
// Hijri month is Ramadan produce one; nothing is computed.
class FastingMoment {
  const FastingMoment({
    required this.date,
    required this.isSahur,
    required this.time,
    this.imsakIsOfficial = true,
  });

  final CalendarDate date;
  final bool isSahur;

  // When Sahur ends (Imsak or Fajr) or when Iftar (Maghrib) begins.
  final tz.TZDateTime time;
  final bool imsakIsOfficial;
}

// Sahur and Iftar moments for the next [days] days, from the cached official
// timetable. Days without an official Ramadan Hijri date are skipped.
List<FastingMoment> upcomingFastingMoments(
  PrayerSchedule schedule,
  DateTime from, {
  int days = planHorizonDays,
}) {
  final start = schedule.localDate(from);
  final result = <FastingMoment>[];
  for (var offset = 0; offset < days; offset++) {
    final date = start.addDays(offset);
    final day = schedule.dayFor(date);
    if (day == null || day.hijri?.month != 9) continue;
    result.add(
      FastingMoment(
        date: date,
        isSahur: true,
        time: schedule.instantOf(date, day.imsak ?? day.fajr),
        imsakIsOfficial: day.imsak != null,
      ),
    );
    result.add(
      FastingMoment(
        date: date,
        isSahur: false,
        time: schedule.instantOf(date, day.maghrib),
      ),
    );
  }
  return result;
}

// Marks a pending notification as one of Mihrab's reminders. Anything without
// a Mihrab payload belongs to someone else and is never cancelled by us.
bool isMihrabPayload(String? payload) => routeForPayload(payload) != null;

// Small stable hash (FNV-1a) so a changed title or body changes the payload.
String _textHash(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(36);
}

class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.kind,
    required this.time,
    required this.title,
    required this.body,
    required this.silent,
  });

  final int id;
  final ReminderKind kind;
  final tz.TZDateTime time;
  final String title;
  final String body;
  final bool silent;

  // Tapping a prayer or refresh reminder opens the Prayer screen.
  String get route => '/prayer';

  // Kept on the notification so a later reconcile can tell whether the
  // pending copy is still correct (same time and sound) without a database.
  // The text hash makes a language or wording change reschedule it too.
  String get payload =>
      '$route|${time.millisecondsSinceEpoch ~/ 1000}|${silent ? 1 : 0}'
      '|${_textHash('$title|$body')}';
}

// The route a tapped notification should open, or null for unknown payloads.
String? routeForPayload(String? payload) {
  final route = payload?.split('|').first;
  return route == '/prayer' ? route : null;
}

// A stable ID from the local date, the prayer and the kind. The same inputs
// always give the same ID, so a repeated plan never duplicates anything.
// The slot (0-12) leaves room for 5 prayers x (at-time, before) plus three
// single reminders per day; the result fits easily in a 32-bit integer.
int notificationId(CalendarDate date, ReminderKind kind, [Prayer? prayer]) {
  final dayKey =
      (date.year - 2020).clamp(0, 400) * 372 +
      (date.month - 1) * 31 +
      (date.day - 1);
  final slot = switch (kind) {
    ReminderKind.atTime => prayer!.index * 2,
    ReminderKind.before => prayer!.index * 2 + 1,
    ReminderKind.jumuah => 10,
    ReminderKind.refreshRequired => 11,
    ReminderKind.dailyRefresh => 12,
    ReminderKind.sahur => 13,
    ReminderKind.iftar => 14,
  };
  return dayKey * 16 + slot;
}

// Builds the exact list of notifications that should be pending right now.
// Pure and deterministic: no clock, no platform. When the cap is
// reached, refresh-required and daily refresh keep their slots and prayers,
// nearest first, fill the rest.
// Only future times of the selected timetable are ever planned.
List<PlannedNotification> buildNotificationPlan({
  required ReminderPrefs prefs,
  required List<PrayerMoment> moments,
  required tz.Location location,
  required DateTime now,
  CalendarDate? lastCoverageDate,
  List<FastingMoment> fastingMoments = const [],
  int horizonDays = planHorizonDays,
  int cap = maxPendingNotifications,
}) {
  final current = tz.TZDateTime.from(now, location);
  final today = CalendarDate(current.year, current.month, current.day);
  final horizonEnd = tz.TZDateTime(
    location,
    current.year,
    current.month,
    current.day + horizonDays,
  );

  // Notification text follows the app language at the time of planning.
  final strings = currentStrings;
  final prayerItems = <int, PlannedNotification>{};
  void addPrayer(PlannedNotification item) {
    if (item.time.isAfter(current)) prayerItems[item.id] = item;
  }

  for (final moment in moments) {
    if (!moment.time.isAfter(current) || !moment.time.isBefore(horizonEnd)) {
      continue;
    }
    final name = prayerName(moment.prayer);
    if (prefs.prayers.contains(moment.prayer)) {
      if (prefs.atTime) {
        addPrayer(
          PlannedNotification(
            id: notificationId(moment.date, ReminderKind.atTime, moment.prayer),
            kind: ReminderKind.atTime,
            time: moment.time,
            title: strings.notifAtTimeTitle(name),
            body: strings.notifAtTimeBody(name),
            silent: prefs.silent,
          ),
        );
      }
      // On Friday the Jumu'ah reminder may fire at the very same moment as the
      // plain "before Dhuhr" one; keep only the Jumu'ah one then.
      final jumuahCollides =
          prefs.jumuah &&
          moment.prayer == Prayer.dhuhr &&
          moment.date.weekday == DateTime.friday &&
          prefs.beforeMinutes == jumuahLeadMinutes;
      if (prefs.before && !jumuahCollides) {
        addPrayer(
          PlannedNotification(
            id: notificationId(moment.date, ReminderKind.before, moment.prayer),
            kind: ReminderKind.before,
            time: moment.time.subtract(Duration(minutes: prefs.beforeMinutes)),
            title: strings.notifBeforeTitle(name),
            body: strings.notifBeforeBody(name, prefs.beforeMinutes),
            silent: prefs.silent,
          ),
        );
      }
    }
    if (prefs.jumuah &&
        moment.prayer == Prayer.dhuhr &&
        moment.date.weekday == DateTime.friday) {
      addPrayer(
        PlannedNotification(
          id: notificationId(moment.date, ReminderKind.jumuah),
          kind: ReminderKind.jumuah,
          time: moment.time.subtract(
            const Duration(minutes: jumuahLeadMinutes),
          ),
          title: strings.notifJumuahTitle,
          body: strings.notifJumuahBody(jumuahLeadMinutes),
          silent: prefs.silent,
        ),
      );
    }
  }
  final selected = prayerItems.values.toList()..sort(_byTime);

  // Refresh-required: first 10:00 slot from (lastDate - 2 days) that is still
  // in the future and not after the last covered day.
  final refreshItems = <PlannedNotification>[];
  final last = lastCoverageDate;
  if (prefs.refreshRequired && last != null) {
    for (var offset = -refreshLeadDays; offset <= 0; offset++) {
      final date = last.addDays(offset);
      final time = tz.TZDateTime(
        location,
        date.year,
        date.month,
        date.day,
        refreshRequiredHour,
      );
      if (time.isAfter(current)) {
        refreshItems.add(
          PlannedNotification(
            id: notificationId(date, ReminderKind.refreshRequired),
            kind: ReminderKind.refreshRequired,
            time: time,
            title: strings.notifRefreshRequiredTitle,
            body: strings.notifRefreshRequiredBody,
            silent: prefs.silent,
          ),
        );
        break;
      }
    }
  }

  final dailyItems = <PlannedNotification>[];
  if (prefs.dailyRefresh) {
    for (var offset = 0; offset < horizonDays; offset++) {
      final date = today.addDays(offset);
      final time = tz.TZDateTime(
        location,
        date.year,
        date.month,
        date.day,
        prefs.dailyRefreshMinutes ~/ 60,
        prefs.dailyRefreshMinutes % 60,
      );
      if (!time.isAfter(current)) continue;
      dailyItems.add(
        PlannedNotification(
          id: notificationId(date, ReminderKind.dailyRefresh),
          kind: ReminderKind.dailyRefresh,
          time: time,
          title: strings.notifDailyRefreshTitle,
          body: strings.notifDailyRefreshBody,
          silent: prefs.silent,
        ),
      );
    }
  }

  // Ramadan reminders only exist for official Ramadan dates (the caller
  // passes none otherwise). They compete with prayers by time.
  final fastingItems = <PlannedNotification>[];
  for (final moment in fastingMoments) {
    if (moment.isSahur ? !prefs.sahur : !prefs.iftar) continue;
    final time = moment.isSahur
        ? moment.time.subtract(const Duration(minutes: sahurLeadMinutes))
        : moment.time;
    if (!time.isAfter(current) || !time.isBefore(horizonEnd)) continue;
    fastingItems.add(
      moment.isSahur
          ? PlannedNotification(
              id: notificationId(moment.date, ReminderKind.sahur),
              kind: ReminderKind.sahur,
              time: time,
              title: strings.notifSahurTitle,
              body: strings.notifSahurBody(
                moment.imsakIsOfficial
                    ? strings.prayerImsak
                    : strings.notifSahurFajrFallback,
                sahurLeadMinutes,
              ),
              silent: prefs.silent,
            )
          : PlannedNotification(
              id: notificationId(moment.date, ReminderKind.iftar),
              kind: ReminderKind.iftar,
              time: time,
              title: strings.notifIftarTitle,
              body: strings.notifIftarBody,
              silent: prefs.silent,
            ),
    );
  }
  fastingItems.sort(_byTime);

  // Reserve slots for refresh reminders first so prayers can never crowd them
  // out; prayers and Ramadan items then fill what is left, nearest first.
  final reserved = [...refreshItems, ...dailyItems];
  final kept = reserved.length > cap ? reserved.sublist(0, cap) : reserved;
  final room = cap - kept.length;
  // Prayers and Ramadan reminders compete equally: nearest in time wins, so
  // tonight's Sahur/Iftar is never dropped for a prayer days away.
  final rest = [...selected, ...fastingItems]..sort(_byTime);
  final fill = rest.length > room ? rest.sublist(0, room) : rest;
  return [...fill, ...kept]..sort(_byTime);
}

int _byTime(PlannedNotification a, PlannedNotification b) {
  final byTime = a.time.compareTo(b.time);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
