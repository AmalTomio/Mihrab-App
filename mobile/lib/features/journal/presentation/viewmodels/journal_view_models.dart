import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../core/time/clock.dart';
import '../../../prayer/domain/calendar_date.dart';
import '../../../prayer/domain/prayer_models.dart';
import '../../../prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import '../../data/fasting_repository.dart';
import '../../data/prayer_log_repository.dart';
import '../../data/qada_repository.dart';
import '../../domain/journal_models.dart';
import '../../domain/ramadan.dart';

// Repositories. Widgets talk to view models; only these touch the database.
final prayerLogRepositoryProvider = Provider<PrayerLogRepository>(
  (ref) => PrayerLogRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
final qadaRepositoryProvider = Provider<QadaRepository>(
  (ref) =>
      QadaRepository(ref.watch(appDatabaseProvider), ref.watch(clockProvider)),
);
final fastingRepositoryProvider = Provider<FastingRepository>(
  (ref) => FastingRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

// "Today" in the timetable time zone, or in the device zone when no
// timetable is cached. Re-evaluated each time the journal opens.
final journalTodayProvider = Provider.autoDispose<JournalDay>((ref) {
  final schedule = ref.watch(prayerScheduleViewModelProvider).value?.schedule;
  final now = ref.watch(clockProvider)();
  if (schedule != null) {
    return JournalDay(schedule.localDate(now), schedule.location.name);
  }
  final local = now.toLocal();
  return JournalDay(
    CalendarDate(local.year, local.month, local.day),
    _deviceZoneName(local),
  );
});

// An IANA name for the device zone, stored as journal metadata. Dart only
// gives abbreviations such as "+08", so match the offset against the IANA
// database. Falls back to Asia/Kuala_Lumpur (the app's home market) when
// nothing matches; this is only a label, the date itself uses the local clock.
String _deviceZoneName(DateTime local) {
  const fallback = 'Asia/Kuala_Lumpur';
  ensureTimeZonesInitialized();
  final instant = local.millisecondsSinceEpoch;
  final offset = local.timeZoneOffset;
  bool matches(tz.Location l) => l.timeZone(instant).offset == offset;
  if (matches(tz.getLocation(fallback))) return fallback;
  final names = tz.timeZoneDatabase.locations.keys.toList()..sort();
  for (final name in names) {
    if (name.contains('/') && matches(tz.timeZoneDatabase.locations[name]!)) {
      return name;
    }
  }
  return fallback;
}

// The date being browsed in Daily and Fasting. Null means today.
final journalDateProvider =
    NotifierProvider.autoDispose<JournalDateNotifier, CalendarDate?>(
      JournalDateNotifier.new,
    );

class JournalDateNotifier extends Notifier<CalendarDate?> {
  @override
  CalendarDate? build() => null;

  void select(CalendarDate? date) => state = date;
}

// The shown date, never later than today (the future cannot be recorded).
final shownJournalDateProvider = Provider.autoDispose<CalendarDate>((ref) {
  final today = ref.watch(journalTodayProvider).date;
  final picked = ref.watch(journalDateProvider);
  return picked == null || picked > today ? today : picked;
});

// What the cached official timetable says about Ramadan.
final ramadanProvider = Provider.autoDispose<RamadanInfo>((ref) {
  final schedule = ref.watch(prayerScheduleViewModelProvider).value?.schedule;
  return ramadanInfo(schedule, ref.watch(journalTodayProvider).date);
});

// The official Hijri date of a day and who published it; null when the cached
// timetable has none (never estimated).
class OfficialHijri {
  const OfficialHijri(this.hijri, this.source);

  final HijriDate hijri;
  final String source;
}

final officialHijriProvider = Provider.autoDispose
    .family<OfficialHijri?, CalendarDate>((ref, date) {
      final schedule = ref
          .watch(prayerScheduleViewModelProvider)
          .value
          ?.schedule;
      final hijri = schedule?.dayFor(date)?.hijri;
      if (hijri == null) return null;
      return OfficialHijri(
        hijri,
        schedule!.timetableFor(date)?.authority ?? '',
      );
    });

// ---- Daily prayers ----

class DailyState {
  const DailyState({required this.completed, required this.recent});

  // Prayers recorded as completed on the shown date, with record time.
  final Map<Prayer, DateTime> completed;
  final List<(CalendarDate, int)> recent;
}

final dailyJournalProvider =
    AsyncNotifierProvider.autoDispose<DailyJournalViewModel, DailyState>(
      DailyJournalViewModel.new,
    );

class DailyJournalViewModel extends AsyncNotifier<DailyState> {
  @override
  Future<DailyState> build() {
    final date = ref.watch(shownJournalDateProvider);
    return _load(date);
  }

  Future<DailyState> _load(CalendarDate date) async {
    final repo = ref.read(prayerLogRepositoryProvider);
    return DailyState(
      completed: await repo.forDate(date),
      recent: await repo.recentDays(),
    );
  }

  // Explicit user action: record the prayer. No-op if it is already recorded.
  Future<void> markCompleted(Prayer prayer) async {
    final date = ref.read(shownJournalDateProvider);
    if ((await future).completed.containsKey(prayer)) return;
    await ref
        .read(prayerLogRepositoryProvider)
        .markCompleted(date, prayer, ref.read(journalTodayProvider).timezone);
    if (ref.mounted) state = AsyncData(await _load(date));
  }

  // Explicit user action (after confirmation): remove a record. No-op if none.
  Future<void> undo(Prayer prayer) async {
    final date = ref.read(shownJournalDateProvider);
    if (!(await future).completed.containsKey(prayer)) return;
    await ref.read(prayerLogRepositoryProvider).undo(date, prayer);
    if (ref.mounted) state = AsyncData(await _load(date));
  }
}

// ---- Qada ----

class QadaState {
  const QadaState({required this.outstanding, required this.history});

  final Map<Prayer, int> outstanding;
  final List<QadaEntry> history;
}

final qadaProvider =
    AsyncNotifierProvider.autoDispose<QadaViewModel, QadaState>(
      QadaViewModel.new,
    );

class QadaViewModel extends AsyncNotifier<QadaState> {
  @override
  Future<QadaState> build() => _load();

  Future<QadaState> _load() async {
    final repo = ref.read(qadaRepositoryProvider);
    return QadaState(
      outstanding: await repo.outstanding(),
      history: await repo.history(),
    );
  }

  // Each action returns an error message to show, or null on success.
  Future<String?> addOwed(Prayer prayer, int quantity) =>
      _run((repo, zone) => repo.addOwed(prayer, quantity, zone));

  Future<String?> recordCompleted(Prayer prayer, int quantity) =>
      _run((repo, zone) => repo.recordCompleted(prayer, quantity, zone));

  Future<String?> reverse(int entryId) =>
      _run((repo, zone) => repo.reverse(entryId, zone));

  Future<String?> _run(
    Future<void> Function(QadaRepository repo, String zone) action,
  ) async {
    try {
      await action(
        ref.read(qadaRepositoryProvider),
        ref.read(journalTodayProvider).timezone,
      );
    } on JournalException catch (error) {
      return error.message;
    } catch (_) {
      // Database or other failures must never crash the screen.
      return currentStrings.journalErrGeneric;
    }
    if (ref.mounted) state = AsyncData(await _load());
    return null;
  }
}

// ---- Fasting ----

final fastingProvider =
    AsyncNotifierProvider.autoDispose<FastingViewModel, List<FastingEntry>>(
      FastingViewModel.new,
    );

class FastingViewModel extends AsyncNotifier<List<FastingEntry>> {
  @override
  Future<List<FastingEntry>> build() =>
      ref.read(fastingRepositoryProvider).history();

  // Save a status for [date]; null clears it back to unrecorded. The Hijri
  // date is copied only if the cached official timetable has one.
  Future<void> setStatus(CalendarDate date, FastingStatus? status) async {
    final repo = ref.read(fastingRepositoryProvider);
    if (status == null) {
      await repo.clear(date);
    } else {
      final schedule = ref
          .read(prayerScheduleViewModelProvider)
          .value
          ?.schedule;
      final hijri = schedule?.dayFor(date)?.hijri;
      await repo.setStatus(
        date,
        status,
        ref.read(journalTodayProvider).timezone,
        hijri: hijri,
        calendarSource: hijri == null
            ? null
            : schedule?.timetableFor(date)?.authority,
      );
    }
    if (ref.mounted) state = AsyncData(await repo.history());
  }
}
