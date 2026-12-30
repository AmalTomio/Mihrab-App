import '../../../core/l10n/language_view_model.dart';
import 'calendar_date.dart';

// The five obligatory prayers, in the order they happen during a day.
enum Prayer { fajr, dhuhr, asr, maghrib, isha }

// Obligatory rakaat (units) of each prayer. Fixed religious values.
extension PrayerRakaat on Prayer {
  int get rakaat => switch (this) {
    Prayer.fajr => 2,
    Prayer.dhuhr => 4,
    Prayer.asr => 4,
    Prayer.maghrib => 3,
    Prayer.isha => 4,
  };
}

// Identifies which official timetable a location uses. Malaysia is split
// into zones; Singapore has one national timetable (zoneCode is null).
class TimetableRegion {
  const TimetableRegion({
    required this.countryCode,
    required this.zoneCode,
    required this.timezone,
  });

  final String countryCode;
  final String? zoneCode;
  final String timezone;

  @override
  bool operator ==(Object other) =>
      other is TimetableRegion &&
      other.countryCode == countryCode &&
      other.zoneCode == zoneCode &&
      other.timezone == timezone;

  @override
  int get hashCode => Object.hash(countryCode, zoneCode, timezone);
}

// An official Hijri date exactly as published. Mihrab never estimates one.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  factory HijriDate.parse(String text) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (match == null) throw FormatException('Invalid Hijri date', text);
    final value = HijriDate(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (value.year < 1 ||
        value.month < 1 ||
        value.month > 12 ||
        value.day < 1 ||
        value.day > 30) {
      throw FormatException('Invalid Hijri date', text);
    }
    return value;
  }

  // Month names and the year suffix follow the app language.
  String get label {
    final s = currentStrings;
    final name = [
      s.hijriMonth1,
      s.hijriMonth2,
      s.hijriMonth3,
      s.hijriMonth4,
      s.hijriMonth5,
      s.hijriMonth6,
      s.hijriMonth7,
      s.hijriMonth8,
      s.hijriMonth9,
      s.hijriMonth10,
      s.hijriMonth11,
      s.hijriMonth12,
    ][month - 1];
    return '$day $name $year ${s.hijriYearSuffix}';
  }
}

// One official day. Times are the duration since local midnight, which keeps
// them independent from any time zone until we build a real instant.
class PrayerDay {
  const PrayerDay({
    required this.date,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.sunrise,
    this.imsak,
    this.dhuha,
    this.hijri,
  });

  final CalendarDate date;
  final Duration fajr;
  final Duration? sunrise;
  final Duration dhuhr;
  final Duration asr;
  final Duration maghrib;
  final Duration isha;
  final Duration? imsak;
  final Duration? dhuha;
  final HijriDate? hijri;

  Duration timeOf(Prayer prayer) => switch (prayer) {
    Prayer.fajr => fajr,
    Prayer.dhuhr => dhuhr,
    Prayer.asr => asr,
    Prayer.maghrib => maghrib,
    Prayer.isha => isha,
  };
}

// A whole annual timetable for one region with its provenance.
class PrayerTimetable {
  PrayerTimetable({
    required this.countryCode,
    required this.zoneCode,
    required this.timezone,
    required this.year,
    required this.provider,
    required this.authority,
    required this.sourceUrl,
    required this.fetchedAt,
    required this.complete,
    required this.stale,
    required this.downloadedAt,
    required List<PrayerDay> days,
  }) : days = List.unmodifiable(days);

  final String countryCode;
  final String? zoneCode;
  final String timezone;
  final int year;
  final String provider;
  final String authority;
  final String sourceUrl;

  // When the backend fetched it from the official provider.
  final DateTime fetchedAt;
  final bool complete;
  final bool stale;

  // When this device downloaded it; drives the 24 hour freshness check.
  final DateTime downloadedAt;
  final List<PrayerDay> days;

  TimetableRegion get region => TimetableRegion(
    countryCode: countryCode,
    zoneCode: zoneCode,
    timezone: timezone,
  );
}
