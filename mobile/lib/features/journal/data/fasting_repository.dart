import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_models.dart';
import '../domain/journal_models.dart';

// Fasting records by Gregorian date. No row means unrecorded.
class FastingRepository {
  FastingRepository(this._db, this._clock);

  final AppDatabase _db;
  final DateTime Function() _clock;

  // Save or correct the status of one date. The official Hijri date and its
  // source are stored only when the caller has them; nothing is computed.
  Future<void> setStatus(
    CalendarDate date,
    FastingStatus status,
    String timezone, {
    HijriDate? hijri,
    String? calendarSource,
  }) async {
    final now = _clock().toUtc();
    await _db
        .into(_db.fastingRecords)
        .insert(
          FastingRecordsCompanion.insert(
            dateKey: date.iso,
            status: status.name,
            hijriYear: Value(hijri?.year),
            hijriMonth: Value(hijri?.month),
            hijriDay: Value(hijri?.day),
            calendarSource: Value(calendarSource),
            timezone: timezone,
            createdAt: now,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => FastingRecordsCompanion(
              status: Value(status.name),
              hijriYear: Value(hijri?.year),
              hijriMonth: Value(hijri?.month),
              hijriDay: Value(hijri?.day),
              calendarSource: Value(calendarSource),
              timezone: Value(timezone),
              updatedAt: Value(now),
            ),
            target: [_db.fastingRecords.dateKey],
          ),
        );
  }

  // Back to unrecorded.
  Future<void> clear(CalendarDate date) async {
    await (_db.delete(
      _db.fastingRecords,
    )..where((r) => r.dateKey.equals(date.iso))).go();
  }

  // All recorded dates, newest first.
  Future<List<FastingEntry>> history() async {
    final rows = await (_db.select(
      _db.fastingRecords,
    )..orderBy([(r) => OrderingTerm.desc(r.dateKey)])).get();
    return [
      for (final r in rows)
        FastingEntry(
          date: CalendarDate.parse(r.dateKey),
          status: FastingStatus.values.firstWhere((s) => s.name == r.status),
          timezone: r.timezone,
          updatedAt: r.updatedAt.toUtc(),
          hijri: r.hijriYear == null
              ? null
              : HijriDate(r.hijriYear!, r.hijriMonth!, r.hijriDay!),
          calendarSource: r.calendarSource,
        ),
    ];
  }
}
