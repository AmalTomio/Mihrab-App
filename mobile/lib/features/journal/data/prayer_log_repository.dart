import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_models.dart';

// Daily prayer records. Only explicit user actions write here, and a missing
// row always means "unrecorded", never "missed".
class PrayerLogRepository {
  PrayerLogRepository(this._db, this._clock);

  final AppDatabase _db;
  final DateTime Function() _clock;

  // The prayers recorded as completed on [date], with their record time.
  Future<Map<Prayer, DateTime>> forDate(CalendarDate date) async {
    final rows = await (_db.select(
      _db.prayerCompletionRecords,
    )..where((r) => r.dateKey.equals(date.iso))).get();
    return {
      for (final row in rows)
        for (final p in Prayer.values)
          if (p.name == row.prayer) p: row.completedAt,
    };
  }

  // Record (or correct the time of) a completion. The unique (date, prayer)
  // key means repeating the action never creates a duplicate row.
  Future<void> markCompleted(
    CalendarDate date,
    Prayer prayer,
    String timezone, {
    DateTime? completedAt,
  }) async {
    final now = _clock().toUtc();
    final at = (completedAt ?? now).toUtc();
    await _db
        .into(_db.prayerCompletionRecords)
        .insert(
          PrayerCompletionRecordsCompanion.insert(
            dateKey: date.iso,
            prayer: prayer.name,
            completedAt: at,
            timezone: timezone,
            createdAt: now,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => PrayerCompletionRecordsCompanion(
              completedAt: Value(at),
              timezone: Value(timezone),
              updatedAt: Value(now),
            ),
            target: [
              _db.prayerCompletionRecords.dateKey,
              _db.prayerCompletionRecords.prayer,
            ],
          ),
        );
  }

  // Undo: the prayer goes back to unrecorded.
  Future<void> undo(CalendarDate date, Prayer prayer) async {
    await (_db.delete(_db.prayerCompletionRecords)..where(
          (r) => r.dateKey.equals(date.iso) & r.prayer.equals(prayer.name),
        ))
        .go();
  }

  // Recent dates that have at least one record, newest first, with how many
  // prayers were recorded. Dates with no records are simply absent.
  Future<List<(CalendarDate, int)>> recentDays({int limit = 14}) async {
    final count = _db.prayerCompletionRecords.id.count();
    final query = _db.selectOnly(_db.prayerCompletionRecords)
      ..addColumns([_db.prayerCompletionRecords.dateKey, count])
      ..groupBy([_db.prayerCompletionRecords.dateKey])
      ..orderBy([OrderingTerm.desc(_db.prayerCompletionRecords.dateKey)])
      ..limit(limit);
    final rows = await query.get();
    return [
      for (final row in rows)
        (
          CalendarDate.parse(row.read(_db.prayerCompletionRecords.dateKey)!),
          row.read(count)!,
        ),
    ];
  }
}
