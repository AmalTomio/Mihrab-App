import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

// One row per downloaded annual timetable. zoneKey is '' for a national
// timetable (Singapore) because SQL treats NULLs as different in unique keys.
class TimetableRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get countryCode => text().withLength(min: 2, max: 2)();
  TextColumn get zoneKey => text()();
  IntColumn get year => integer()();
  TextColumn get timezone => text()();
  TextColumn get provider => text()();
  TextColumn get authority => text()();
  TextColumn get sourceUrl => text()();
  DateTimeColumn get fetchedAt => dateTime()();
  BoolColumn get complete => boolean()();
  BoolColumn get stale => boolean()();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {countryCode, zoneKey, year},
  ];
}

// One row per official day. Times are seconds after local midnight.
class TimetableDays extends Table {
  IntColumn get timetableId => integer().references(
    TimetableRecords,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get date => text()();
  IntColumn get fajr => integer()();
  IntColumn get sunrise => integer().nullable()();
  IntColumn get dhuhr => integer()();
  IntColumn get asr => integer()();
  IntColumn get maghrib => integer()();
  IntColumn get isha => integer()();
  IntColumn get imsak => integer().nullable()();
  IntColumn get dhuha => integer().nullable()();
  TextColumn get hijriDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {timetableId, date};
}

// ---- Worship journal (schema v2). All of it stays on this device. ----

// One row means "the user recorded this prayer as completed on this local
// date". No row means unrecorded, which is NOT the same as missed.
class PrayerCompletionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  // Local date in the timetable time zone, "YYYY-MM-DD".
  TextColumn get dateKey => text()();
  // Prayer enum name: fajr, dhuhr, asr, maghrib, isha.
  TextColumn get prayer => text()();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get timezone => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {dateKey, prayer},
  ];
}

// The Qada ledger is append-only. Owed and completed rows carry a positive
// quantity; a reversal row points at the row it cancels. The unique reversal
// link means one row can be reversed only once. NULLs do not collide.
class QadaPrayerTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayer => text()();
  // owed, completed or reversal.
  TextColumn get kind => text()();
  // Drift's documented check() pattern refers to its own column.
  // ignore: recursive_getters
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get timezone => text()();
  // Optional "YYYY-MM-DD" the owed prayer relates to.
  TextColumn get missedDate => text().nullable()();
  IntColumn get reversalOfId =>
      integer().nullable().unique().references(QadaPrayerTransactions, #id)();
}

// One row per Gregorian date the user recorded. No row means unrecorded.
class FastingRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dateKey => text().unique()();
  // completed, notFasted or exempted.
  TextColumn get status => text()();
  // Official Hijri date copied from the timetable when it had one.
  IntColumn get hijriYear => integer().nullable()();
  IntColumn get hijriMonth => integer().nullable()();
  IntColumn get hijriDay => integer().nullable()();
  // Who published that Hijri date, for example JAKIM.
  TextColumn get calendarSource => text().nullable()();
  TextColumn get timezone => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

// The single local database. Later modules add their tables to the list
// below and bump schemaVersion.
@DriftDatabase(
  tables: [
    TimetableRecords,
    TimetableDays,
    PrayerCompletionRecords,
    QadaPrayerTransactions,
    FastingRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  // Opens the real on-device SQLite file.
  AppDatabase.persistent() : super(driftDatabase(name: 'mihrab'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // One additive step per schema version. Never drop a table that holds
      // user data. v2 adds the worship journal tables only.
      if (from < 2) {
        await migrator.createTable(prayerCompletionRecords);
        await migrator.createTable(qadaPrayerTransactions);
        await migrator.createTable(fastingRecords);
      }
    },
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless this is switched on.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

// One shared database for the whole app, closed when the app scope ends.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.persistent();
  ref.onDispose(database.close);
  return database;
});
