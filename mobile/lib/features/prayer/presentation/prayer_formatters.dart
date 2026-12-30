import 'package:timezone/timezone.dart' as tz;

import '../../../core/l10n/language_view_model.dart';
import '../data/datasources/prayer_timetable_remote_data_source.dart';
import '../domain/calendar_date.dart';
import '../../notifications/domain/reminder_strings.dart';
import '../domain/prayer_models.dart';

// Small pure helpers that turn schedule values into display text.

extension PrayerLabels on Prayer {
  // Follows the app language (see prayerName).
  String get label => prayerName(this);
}

// Formats hours and minutes using the device's 12 or 24 hour preference.
String formatClock(int hour, int minute, {required bool use24Hour}) {
  final mm = minute.toString().padLeft(2, '0');
  if (use24Hour) return '${hour.toString().padLeft(2, '0')}:$mm';
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:$mm ${hour < 12 ? 'AM' : 'PM'}';
}

// Official times are seconds after local midnight; we show whole minutes.
String formatSinceMidnight(Duration value, {required bool use24Hour}) =>
    formatClock(value.inHours, value.inMinutes % 60, use24Hour: use24Hour);

String formatInstant(tz.TZDateTime value, {required bool use24Hour}) =>
    formatClock(value.hour, value.minute, use24Hour: use24Hour);

// "1:05:09". Negative values show 0:00:00. Part seconds round up, so the
// display never reaches zero before the prayer really begins.
String formatCountdown(Duration remaining) {
  final micros = remaining.inMicroseconds;
  final seconds = micros <= 0 ? 0 : (micros + 999999) ~/ 1000000;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

// Spoken version of the countdown that only changes once a minute.
String spokenCountdown(Duration remaining) {
  final strings = currentStrings;
  final minutes = remaining.isNegative ? 0 : remaining.inMinutes;
  if (minutes < 1) return strings.countdownLessThanMinute;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return [
    if (h > 0) strings.countdownHours(h),
    if (m > 0) strings.countdownMinutes(m),
  ].join(' ');
}

// Date text built by hand, so no locale data needs loading and the device
// time zone is never involved. The names follow the app language.
const _months = {
  AppLanguage.en: [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  AppLanguage.ms: [
    'Januari',
    'Februari',
    'Mac',
    'April',
    'Mei',
    'Jun',
    'Julai',
    'Ogos',
    'September',
    'Oktober',
    'November',
    'Disember',
  ],
};
const _shortMonths = {
  AppLanguage.en: [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ],
  AppLanguage.ms: [
    'Jan',
    'Feb',
    'Mac',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ogo',
    'Sep',
    'Okt',
    'Nov',
    'Dis',
  ],
};
// Monday first.
const weekdayNames = {
  AppLanguage.en: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  AppLanguage.ms: ['Isn', 'Sel', 'Rab', 'Kha', 'Jum', 'Sab', 'Ahd'],
};

String _month(CalendarDate date) =>
    _months[AppLanguage.current]![date.month - 1];

// "Mon, 14 Dec 2026"
String formatGregorian(CalendarDate date) =>
    '${weekdayNames[AppLanguage.current]![date.weekday - 1]}, ${date.day} '
    '${_shortMonths[AppLanguage.current]![date.month - 1]} ${date.year}';

// "14 Dec"
String formatShortDate(CalendarDate date) =>
    '${date.day} ${_shortMonths[AppLanguage.current]![date.month - 1]}';

// "December 2026"
String formatMonth(CalendarDate date) => '${_month(date)} ${date.year}';

// "14 December 2026"
String formatLongDate(CalendarDate date) =>
    '${date.day} ${_month(date)} ${date.year}';

String authorityLabel(String authority) {
  final strings = currentStrings;
  return switch (authority) {
    'JAKIM' => strings.authorityJakim,
    'MUIS' => strings.authorityMuis,
    _ => strings.authorityOther(authority),
  };
}

// Honest, plain explanations for a failed refresh.
String issueMessage(TimetableIssue issue) {
  final strings = currentStrings;
  return switch (issue) {
    TimetableIssue.notPublished => strings.issueNotPublished,
    TimetableIssue.offline => strings.issueOffline,
    TimetableIssue.unavailable => strings.issueUnavailable,
    TimetableIssue.invalid => strings.issueInvalid,
    TimetableIssue.storage => strings.issueStorage,
  };
}
