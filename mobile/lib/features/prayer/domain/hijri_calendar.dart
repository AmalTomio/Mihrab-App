import 'calendar_date.dart';
import 'prayer_models.dart';

// One month of CALCULATED Hijri dates (AlAdhan, Umm al-Qura) from our backend.
// These are never official and must never drive a religious decision.
class HijriCalendarMonth {
  const HijriCalendarMonth({
    required this.year,
    required this.month,
    required this.days,
  });

  final int year;
  final int month;
  final Map<CalendarDate, HijriDate> days;

  // Strictly validate the backend JSON; anything unexpected throws
  // FormatException and the caller treats the month as unavailable.
  factory HijriCalendarMonth.parse(
    Map<String, Object?> json, {
    required int year,
    required int month,
  }) {
    // The backend must say plainly that this is calculated, not official.
    if (json['source'] != 'aladhan' ||
        json['method'] != 'UAQ' ||
        json['official'] != false ||
        json['year'] != year ||
        json['month'] != month) {
      throw const FormatException('Unexpected Hijri calendar response');
    }
    final raw = json['days'];
    if (raw is! List) throw const FormatException('Missing days');
    final days = <CalendarDate, HijriDate>{};
    for (final item in raw) {
      if (item is! Map) throw const FormatException('Bad day');
      final date = item['date'];
      final day = item['hijri_day'];
      final hMonth = item['hijri_month'];
      final hYear = item['hijri_year'];
      if (date is! String || day is! int || hMonth is! int || hYear is! int) {
        throw const FormatException('Bad day fields');
      }
      final gregorian = CalendarDate.parse(date);
      if (gregorian.year != year || gregorian.month != month) {
        throw const FormatException('Day outside the month');
      }
      if (hYear < 1 || hMonth < 1 || hMonth > 12 || day < 1 || day > 30) {
        throw const FormatException('Invalid Hijri date');
      }
      if (days.containsKey(gregorian)) throw const FormatException('Duplicate');
      days[gregorian] = HijriDate(hYear, hMonth, day);
    }
    if (days.length != CalendarDate(year, month, 1).daysInMonth) {
      throw const FormatException('Incomplete month');
    }
    return HijriCalendarMonth(year: year, month: month, days: days);
  }

  // Compact form for the offline cache; read back through [parse].
  Map<String, Object?> toJson() => {
    'source': 'aladhan',
    'method': 'UAQ',
    'official': false,
    'year': year,
    'month': month,
    'days': [
      for (final e in days.entries)
        {
          'date': e.key.iso,
          'hijri_day': e.value.day,
          'hijri_month': e.value.month,
          'hijri_year': e.value.year,
        },
    ],
  };
}
