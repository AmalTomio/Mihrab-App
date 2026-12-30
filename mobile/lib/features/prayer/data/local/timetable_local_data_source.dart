import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/calendar_date.dart';
import '../../domain/prayer_models.dart';

// Reads and writes timetables in SQLite. The rest of the app never sees Drift.
class TimetableLocalDataSource {
  const TimetableLocalDataSource(this._db);

  final AppDatabase _db;

  static String _zoneKey(String? zone) => zone ?? '';

  Expression<bool> _regionFilter(TimetableRecords t, TimetableRegion region) =>
      t.countryCode.equals(region.countryCode) &
      t.zoneKey.equals(_zoneKey(region.zoneCode));

  // Every cached year for exactly this region, oldest first.
  Future<List<PrayerTimetable>> readRegion(TimetableRegion region) async {
    final records =
        await (_db.select(_db.timetableRecords)
              ..where((t) => _regionFilter(t, region))
              ..orderBy([(t) => OrderingTerm.asc(t.year)]))
            .get();
    final result = <PrayerTimetable>[];
    for (final record in records) {
      final rows = await (_db.select(
        _db.timetableDays,
      )..where((d) => d.timetableId.equals(record.id))).get();
      result.add(_toTimetable(record, rows));
    }
    return result;
  }

  // Only the download time of one year, used for the freshness check.
  Future<DateTime?> downloadedAt(TimetableRegion region, int year) async {
    final record =
        await (_db.select(_db.timetableRecords)
              ..where((t) => _regionFilter(t, region) & t.year.equals(year)))
            .getSingleOrNull();
    return record?.downloadedAt.toUtc();
  }

  // Replace a year atomically: the old copy stays if anything fails halfway.
  // Everything happens in one transaction, so readers see the old year or the
  // new year, never a half-written mix.
  Future<void> replace(PrayerTimetable timetable) {
    return _db.transaction(() async {
      final region = timetable.region;
      final old =
          await (_db.select(_db.timetableRecords)..where(
                (t) => _regionFilter(t, region) & t.year.equals(timetable.year),
              ))
              .get();
      final oldIds = [for (final record in old) record.id];
      // Days are removed explicitly, so we do not rely on foreign-key cascades.
      await (_db.delete(
        _db.timetableDays,
      )..where((d) => d.timetableId.isIn(oldIds))).go();
      await (_db.delete(
        _db.timetableRecords,
      )..where((t) => t.id.isIn(oldIds))).go();
      final id = await _db
          .into(_db.timetableRecords)
          .insert(
            TimetableRecordsCompanion.insert(
              countryCode: timetable.countryCode,
              zoneKey: _zoneKey(timetable.zoneCode),
              year: timetable.year,
              timezone: timetable.timezone,
              provider: timetable.provider,
              authority: timetable.authority,
              sourceUrl: timetable.sourceUrl,
              fetchedAt: timetable.fetchedAt,
              complete: timetable.complete,
              stale: timetable.stale,
              downloadedAt: timetable.downloadedAt,
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(_db.timetableDays, [
          for (final day in timetable.days)
            TimetableDaysCompanion.insert(
              timetableId: id,
              date: day.date.iso,
              fajr: day.fajr.inSeconds,
              sunrise: Value(day.sunrise?.inSeconds),
              dhuhr: day.dhuhr.inSeconds,
              asr: day.asr.inSeconds,
              maghrib: day.maghrib.inSeconds,
              isha: day.isha.inSeconds,
              imsak: Value(day.imsak?.inSeconds),
              dhuha: Value(day.dhuha?.inSeconds),
              hijriDate: Value(_hijriText(day.hijri)),
            ),
        ]);
      });
    });
  }

  // Keep the cache small: drop timetables older than [oldestYear].
  Future<void> pruneBefore(int oldestYear) async {
    await (_db.delete(
      _db.timetableRecords,
    )..where((t) => t.year.isSmallerThanValue(oldestYear))).go();
  }

  static String? _hijriText(HijriDate? hijri) => hijri == null
      ? null
      : '${hijri.year.toString().padLeft(4, '0')}-'
            '${hijri.month.toString().padLeft(2, '0')}-'
            '${hijri.day.toString().padLeft(2, '0')}';

  static Duration? _seconds(int? value) =>
      value == null ? null : Duration(seconds: value);

  PrayerTimetable _toTimetable(
    TimetableRecord record,
    List<TimetableDay> rows,
  ) {
    final days = [
      for (final row in rows)
        PrayerDay(
          date: CalendarDate.parse(row.date),
          fajr: Duration(seconds: row.fajr),
          sunrise: _seconds(row.sunrise),
          dhuhr: Duration(seconds: row.dhuhr),
          asr: Duration(seconds: row.asr),
          maghrib: Duration(seconds: row.maghrib),
          isha: Duration(seconds: row.isha),
          imsak: _seconds(row.imsak),
          dhuha: _seconds(row.dhuha),
          hijri: row.hijriDate == null ? null : HijriDate.parse(row.hijriDate!),
        ),
    ]..sort((a, b) => a.date.compareTo(b.date));
    return PrayerTimetable(
      countryCode: record.countryCode,
      zoneCode: record.zoneKey.isEmpty ? null : record.zoneKey,
      timezone: record.timezone,
      year: record.year,
      provider: record.provider,
      authority: record.authority,
      sourceUrl: record.sourceUrl,
      fetchedAt: record.fetchedAt.toUtc(),
      complete: record.complete,
      stale: record.stale,
      downloadedAt: record.downloadedAt.toUtc(),
      days: days,
    );
  }
}
