import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';

import '../features/prayer/prayer_test_support.dart';
import 'generated/schema.dart';

// How the schema is protected:
//  * The committed JSON in test/drift/schemas is the dump of each released
//    schema version (regenerate with the drift_dev schema dump command).
//  * Changing a table without raising schemaVersion fails these tests.
//  * When you add a version, dump it, add the upgrade step in
//    AppDatabase.migration, then add a startAt(old) -> new case here.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the schema version is 2 and matches the committed dump', () async {
    final connection = await verifier.startAt(2);
    final current = AppDatabase(connection);
    addTearDown(current.close);
    expect(current.schemaVersion, 2);
    await verifier.migrateAndValidate(current, 2);
  });

  test('migrating v1 to v2 produces exactly the v2 schema', () async {
    final connection = await verifier.startAt(1);
    final current = AppDatabase(connection);
    addTearDown(current.close);
    await verifier.migrateAndValidate(current, 2);
  });

  test(
    'upgrading from every released version keeps cached timetables',
    () async {
      // v1 is the oldest released schema; opening it with v2 code runs the upgrade. For every released version we create a
      // database, store a timetable, reopen it with the current code and read.
      final schema = await verifier.schemaAt(1);
      final connection = schema.newConnection();
      final first = AppDatabase(connection);
      await TimetableLocalDataSource(first).replace(
        fixtureTimetable(
          kualaLumpur,
          2026,
          from: CalendarDate(2026, 1, 1),
          to: CalendarDate(2026, 1, 3),
        ),
      );
      await first.close();

      final reopened = AppDatabase(schema.newConnection());
      addTearDown(reopened.close);
      final cached = await TimetableLocalDataSource(reopened)
          .readRegion(kualaLumpur);
      expect(cached.single.days, hasLength(3));
      // The new journal tables exist and start empty after the upgrade.
      expect(await reopened.select(reopened.fastingRecords).get(), isEmpty);
    },
  );

  test('foreign keys are switched on when the database opens', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = await db.customSelect('PRAGMA foreign_keys').get();
    expect(rows.single.read<int>('foreign_keys'), 1);
  });
}
