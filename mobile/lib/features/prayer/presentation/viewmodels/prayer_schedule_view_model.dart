import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../data/datasources/prayer_timetable_remote_data_source.dart';
import '../../data/repositories/prayer_timetable_repository.dart';
import '../../domain/prayer_models.dart';
import '../../domain/prayer_schedule.dart';

// The timetable the selected location needs. Equal regions do not notify, so
// a repeated location refresh does not reload the schedule.
final selectedRegionProvider = Provider<TimetableRegion?>((ref) {
  return ref.watch(
    locationViewModelProvider.select((value) {
      final selection = value.value?.selection;
      if (selection == null) return null;
      return TimetableRegion(
        countryCode: selection.countryCode,
        zoneCode: selection.zoneCode,
        timezone: selection.timezone,
      );
    }),
  );
});

class ScheduleState {
  const ScheduleState({
    this.schedule,
    this.issue,
    this.refreshing = false,
    this.region,
  });

  // The region this state was loaded for (null: no location selected).
  final TimetableRegion? region;

  // Cached official data for the selected region only.
  final PrayerSchedule? schedule;

  // Why the last refresh failed, if it did.
  final TimetableIssue? issue;
  final bool refreshing;
}

final prayerScheduleViewModelProvider =
    AsyncNotifierProvider<PrayerScheduleViewModel, ScheduleState>(
      PrayerScheduleViewModel.new,
      retry: (count, error) => null,
    );

// Shows cached data immediately, then refreshes it in the background.
class PrayerScheduleViewModel extends AsyncNotifier<ScheduleState> {
  // Ignore answers that belong to a location the user already left.
  int _generation = 0;

  @override
  Future<ScheduleState> build() async {
    final region = ref.watch(selectedRegionProvider);
    final generation = ++_generation;
    if (region == null) return const ScheduleState();
    final repository = ref.read(prayerTimetableRepositoryProvider);
    final cached = await repository.readCached(region);
    unawaited(_refresh(region, generation, force: false));
    return ScheduleState(
      schedule: cached.isEmpty ? null : PrayerSchedule(cached),
      refreshing: true,
      region: region,
    );
  }

  // Called when the app returns to the foreground.
  Future<void> refreshIfDue({bool force = false}) async {
    await future;
    final region = ref.read(selectedRegionProvider);
    if (!ref.mounted || region == null) return;
    await _refresh(region, _generation, force: force);
  }

  Future<void> _refresh(
    TimetableRegion region,
    int generation, {
    required bool force,
  }) async {
    // The first state must be published before a refresh can replace it.
    await future;
    if (!ref.mounted || generation != _generation) return;
    final repository = ref.read(prayerTimetableRepositoryProvider);
    final result = await repository.refresh(region, force: force);
    if (!ref.mounted || generation != _generation) return;
    final cached = await repository.readCached(region);
    if (!ref.mounted || generation != _generation) return;
    state = AsyncData(
      ScheduleState(
        schedule: cached.isEmpty ? null : PrayerSchedule(cached),
        issue: result.issue,
        region: region,
      ),
    );
  }
}

// The upcoming obligatory prayer instants (next 7 local days by default) of
// the selected timetable. Local notifications and Live Activities should read
// this instead of the schedule class. It is empty when no official data exists.
final upcomingPrayersProvider = Provider.family<List<PrayerMoment>, int>((
  ref,
  days,
) {
  final schedule = ref.watch(prayerScheduleViewModelProvider).value?.schedule;
  if (schedule == null) return const [];
  return schedule.upcomingMoments(ref.watch(clockProvider)(), days: days);
});
