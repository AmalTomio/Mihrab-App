import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/database/app_database.dart';
import '../../../../core/time/clock.dart';
import '../../domain/prayer_models.dart';
import '../datasources/prayer_timetable_remote_data_source.dart';
import '../local/timetable_local_data_source.dart';

final prayerTimetableRepositoryProvider = Provider<PrayerTimetableRepository>(
  (ref) => PrayerTimetableRepository(
    local: TimetableLocalDataSource(ref.watch(appDatabaseProvider)),
    remote: ref.watch(prayerTimetableRemoteDataSourceProvider),
    clock: ref.watch(clockProvider),
  ),
);

// What happened when we tried to refresh. Only the current year's problem is
// reported, because next year is optional.
class TimetableRefreshResult {
  const TimetableRefreshResult({this.issue, this.updated = false});

  final TimetableIssue? issue;
  final bool updated;
}

// Coordinates the cache and the network. It never replaces a good cached
// year with a failed download.
class PrayerTimetableRepository {
  PrayerTimetableRepository({
    required this._local,
    required this._remote,
    required this._clock,
    this.freshFor = const Duration(hours: 24),
  }) {
    ensureTimeZonesInitialized();
  }

  final TimetableLocalDataSource _local;
  final PrayerTimetableRemoteDataSource _remote;
  final Clock _clock;
  final Duration freshFor;
  final Map<TimetableRegion, Future<TimetableRefreshResult>> _running = {};

  // Cached years for exactly this region. Another region is never returned.
  Future<List<PrayerTimetable>> readCached(TimetableRegion region) =>
      _local.readRegion(region);

  // Download what is missing or older than 24 hours. In December, also try
  // next year; a 404 there only means "not published yet".
  Future<TimetableRefreshResult> refresh(
    TimetableRegion region, {
    bool force = false,
  }) {
    // Two refreshes for one region at once would waste requests.
    // The callback needs a block body: Map.remove returns the very future
    // being completed, and whenComplete would wait on it forever.
    return _running[region] ??= _refresh(region, force).whenComplete(() {
      _running.remove(region);
    });
  }

  Future<TimetableRefreshResult> _refresh(
    TimetableRegion region,
    bool force,
  ) async {
    final now = _clock();
    final local = tz.TZDateTime.from(now, tz.getLocation(region.timezone));
    final years = [local.year, if (local.month == 12) local.year + 1];

    TimetableIssue? issue;
    var updated = false;
    for (final year in years) {
      final isCurrent = year == local.year;
      final cachedAt = await _local.downloadedAt(region, year);
      final isFresh =
          cachedAt != null && now.difference(cachedAt) < freshFor && !force;
      if (isFresh) continue;
      try {
        final timetable = await _remote.fetchYear(
          region,
          year,
          downloadedAt: now.toUtc(),
        );
        await _local.replace(timetable);
        updated = true;
      } on TimetableFetchException catch (error) {
        if (isCurrent) issue = error.issue;
      } on Exception {
        // The database could not save it; the previous copy is untouched.
        if (isCurrent) issue = TimetableIssue.storage;
      }
    }
    await _local.pruneBefore(local.year - 1);
    return TimetableRefreshResult(issue: issue, updated: updated);
  }
}
