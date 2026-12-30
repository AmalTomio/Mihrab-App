import '../../domain/calendar_date.dart';
import '../../domain/prayer_models.dart';

// Turns the backend calendar JSON into a validated PrayerTimetable.
// Anything unexpected throws FormatException: we reject bad data instead of
// showing a wrong prayer time.
abstract final class PrayerTimetableParser {
  static const _timezones = {'MY': 'Asia/Kuala_Lumpur', 'SG': 'Asia/Singapore'};
  static final _zonePattern = RegExp(r'^[A-Z]{3}[0-9]{2}$');
  static final _timePattern = RegExp(r'^(\d{2}):(\d{2}):(\d{2})$');

  // [expected] is what we asked for. A response about another zone or year is
  // rejected so we can never cache or show the wrong location's schedule.
  static PrayerTimetable parse(
    Map<String, Object?> json, {
    required TimetableRegion expected,
    required int year,
    required DateTime downloadedAt,
  }) {
    final country = _string(json, 'country_code');
    final zone = json['zone_code'];
    if (zone != null && (zone is! String || !_zonePattern.hasMatch(zone))) {
      throw const FormatException('Invalid zone_code');
    }
    final timezone = _string(json, 'timezone');
    if (country != expected.countryCode ||
        zone != expected.zoneCode ||
        timezone != expected.timezone ||
        _timezones[country] != timezone ||
        (country == 'MY') != (zone != null)) {
      throw const FormatException('Response is for a different timetable');
    }
    if (json['year'] != year) {
      throw const FormatException('Response is for a different year');
    }

    final rawDays = json['days'];
    if (rawDays is! List || rawDays.isEmpty) {
      throw const FormatException('Timetable has no days');
    }
    final days = <PrayerDay>[];
    CalendarDate? previous;
    for (final raw in rawDays) {
      if (raw is! Map<String, Object?>) {
        throw const FormatException('Invalid day');
      }
      final day = _parseDay(raw);
      if (day.date.year != year) {
        throw const FormatException('Day outside the timetable year');
      }
      // Strictly ascending also rejects duplicate dates.
      if (previous != null && !(day.date > previous)) {
        throw const FormatException('Duplicate or out-of-order dates');
      }
      previous = day.date;
      days.add(day);
    }

    return PrayerTimetable(
      countryCode: country,
      zoneCode: zone as String?,
      timezone: timezone,
      year: year,
      provider: _string(json, 'provider'),
      authority: _string(json, 'authority'),
      sourceUrl: _sourceUrl(json),
      fetchedAt: _instant(json, 'fetched_at'),
      complete: _bool(json, 'complete'),
      stale: _bool(json, 'stale'),
      downloadedAt: downloadedAt,
      days: days,
    );
  }

  static PrayerDay _parseDay(Map<String, Object?> json) {
    final date = CalendarDate.parse(_string(json, 'date'));
    final fajr = _time(json, 'fajr')!;
    final sunrise = _time(json, 'sunrise', required: false);
    final dhuhr = _time(json, 'dhuhr')!;
    final asr = _time(json, 'asr')!;
    final maghrib = _time(json, 'maghrib')!;
    final isha = _time(json, 'isha')!;
    final imsak = _time(json, 'imsak', required: false);
    final dhuha = _time(json, 'dhuha', required: false);

    // The obligatory times must be in their natural order within one day.
    final ordered = [fajr, ?sunrise, dhuhr, asr, maghrib, isha];
    for (var i = 1; i < ordered.length; i++) {
      if (ordered[i] <= ordered[i - 1]) {
        throw FormatException('Out-of-order times on ${date.iso}');
      }
    }
    if (imsak != null && imsak >= fajr) {
      throw FormatException('Imsak is not before Fajr on ${date.iso}');
    }
    if (dhuha != null &&
        ((sunrise != null && dhuha < sunrise) || dhuha >= dhuhr)) {
      throw FormatException('Dhuha is out of range on ${date.iso}');
    }
    final hijri = json['hijri_date'];
    if (hijri != null && hijri is! String) {
      throw const FormatException('Invalid hijri_date');
    }
    return PrayerDay(
      date: date,
      fajr: fajr,
      sunrise: sunrise,
      dhuhr: dhuhr,
      asr: asr,
      maghrib: maghrib,
      isha: isha,
      imsak: imsak,
      dhuha: dhuha,
      hijri: hijri == null ? null : HijriDate.parse(hijri as String),
    );
  }

  static String _string(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Invalid $key');
    }
    return value;
  }

  static bool _bool(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! bool) throw FormatException('Invalid $key');
    return value;
  }

  static String _sourceUrl(Map<String, Object?> json) {
    final value = _string(json, 'source_url');
    final uri = Uri.tryParse(value);
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
      throw const FormatException('Invalid source_url');
    }
    return value;
  }

  // fetched_at must carry an offset (Z or +08:00) so it means one instant.
  static DateTime _instant(Map<String, Object?> json, String key) {
    final value = _string(json, key);
    final hasOffset = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(value);
    final parsed = DateTime.tryParse(value);
    if (!hasOffset || parsed == null) throw FormatException('Invalid $key');
    return parsed.toUtc();
  }

  static Duration? _time(
    Map<String, Object?> json,
    String key, {
    bool required = true,
  }) {
    final value = json[key];
    if (value == null && !required) return null;
    if (value is! String) throw FormatException('Invalid $key');
    final match = _timePattern.firstMatch(value);
    if (match == null) throw FormatException('Invalid $key');
    final hours = int.parse(match[1]!);
    final minutes = int.parse(match[2]!);
    final seconds = int.parse(match[3]!);
    if (hours > 23 || minutes > 59 || seconds > 59) {
      throw FormatException('Invalid $key');
    }
    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }
}
