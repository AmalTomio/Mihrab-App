import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/features/journal/domain/journal_models.dart';
import 'package:mihrab/features/journal/presentation/viewmodels/journal_view_models.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

import '../prayer/prayer_test_support.dart';

// markCompleted and undo are explicit and idempotent, so a stale screen can
// never remove a record by accident.
void main() {
  late AppDatabase db;
  late ProviderContainer container;
  var now = DateTime.utc(2027, 2, 20, 4);

  setUp(() {
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        journalTodayProvider.overrideWithValue(
          JournalDay(CalendarDate(2027, 2, 20), 'Asia/Kuala_Lumpur'),
        ),
      ],
    );
    container.listen(dailyJournalProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  DailyJournalViewModel model() =>
      container.read(dailyJournalProvider.notifier);
  Future<int> rows() async =>
      (await db.select(db.prayerCompletionRecords).get()).length;

  test('markCompleted twice keeps one record and its first time', () async {
    await model().markCompleted(Prayer.fajr);
    final first = (await db.select(db.prayerCompletionRecords).getSingle());
    now = now.add(const Duration(hours: 1));
    await model().markCompleted(Prayer.fajr);
    final again = (await db.select(db.prayerCompletionRecords).getSingle());
    expect(again.completedAt, first.completedAt);
    expect(
      (await container.read(dailyJournalProvider.future)).completed,
      hasLength(1),
    );
  });

  test('undo removes a record; undo on a not-done prayer is a no-op', () async {
    await model().undo(Prayer.asr);
    expect(await rows(), 0);
    await model().markCompleted(Prayer.asr);
    await model().markCompleted(Prayer.fajr);
    await model().undo(Prayer.asr);
    expect(await rows(), 1);
    final state = await container.read(dailyJournalProvider.future);
    expect(state.completed.keys, [Prayer.fajr]);
  });
}
