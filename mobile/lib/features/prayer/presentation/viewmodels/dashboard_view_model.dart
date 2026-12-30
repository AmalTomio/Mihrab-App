import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../data/datasources/prayer_timetable_remote_data_source.dart';
import '../../domain/calendar_date.dart';
import '../../domain/dashboard_snapshot.dart';
import 'prayer_schedule_view_model.dart';

// The date the user navigated to. Null means "follow today".
final selectedDateProvider =
    NotifierProvider<SelectedDateNotifier, CalendarDate?>(
      SelectedDateNotifier.new,
    );

class SelectedDateNotifier extends Notifier<CalendarDate?> {
  @override
  CalendarDate? build() {
    // A new location starts again on today.
    ref.watch(selectedRegionProvider);
    return null;
  }

  void select(CalendarDate? date) => state = date;
}

enum DashboardStatus {
  // No location chosen yet.
  noLocation,
  // The detected country has no official timetable in Mihrab.
  unsupported,
  loading,
  // A location exists but there is no usable cached timetable.
  unavailable,
  ready,
}

class DashboardState {
  const DashboardState({
    required this.status,
    this.snapshot,
    this.issue,
    this.refreshing = false,
  });

  final DashboardStatus status;
  final DashboardSnapshot? snapshot;

  // The last refresh failure; may accompany cached data (shown as a note).
  final TimetableIssue? issue;
  final bool refreshing;
}

final dashboardViewModelProvider =
    NotifierProvider<DashboardViewModel, DashboardState>(
      DashboardViewModel.new,
    );

// Builds what the dashboard shows and rebuilds itself only when something
// changes: the next prayer time, local midnight, new data or app resume.
// It does NOT tick every second; the countdown widget does that alone.
class DashboardViewModel extends Notifier<DashboardState> {
  @override
  DashboardState build() {
    final location = ref.watch(locationViewModelProvider).value;
    final region = ref.watch(selectedRegionProvider);
    final async = ref.watch(prayerScheduleViewModelProvider);
    final selected = ref.watch(selectedDateProvider);
    final clock = ref.watch(clockProvider);

    if (region == null) {
      final unsupported = location?.issue == PrayerLocationIssue.unsupported;
      if (location == null || location.isLocating) {
        return const DashboardState(status: DashboardStatus.loading);
      }
      return DashboardState(
        status: unsupported
            ? DashboardStatus.unsupported
            : DashboardStatus.noLocation,
      );
    }
    final data = async.value;
    if (data == null) {
      return const DashboardState(status: DashboardStatus.loading);
    }
    final schedule = data.schedule;
    if (schedule == null) {
      return DashboardState(
        status: data.refreshing
            ? DashboardStatus.loading
            : DashboardStatus.unavailable,
        issue: data.issue,
        refreshing: data.refreshing,
      );
    }

    final now = clock();
    final snapshot = DashboardSnapshot.build(
      schedule: schedule,
      now: now,
      selected: selected,
    );
    // Wake up at the next boundary (a prayer time or local midnight).
    final wait = snapshot.nextBoundary.difference(now);
    final timer = Timer(
      wait > const Duration(milliseconds: 50)
          ? wait
          : const Duration(milliseconds: 50),
      () {
        if (ref.mounted) ref.invalidateSelf();
      },
    );
    ref.onDispose(timer.cancel);

    return DashboardState(
      status: DashboardStatus.ready,
      snapshot: snapshot,
      issue: data.issue,
      refreshing: data.refreshing,
    );
  }

  // Recompute after the clock, time zone or date may have changed.
  void recompute() => ref.invalidateSelf();

  // App returned to the foreground: recompute and refresh if 24h old.
  void onResume() {
    ref.invalidateSelf();
    unawaited(
      ref.read(prayerScheduleViewModelProvider.notifier).refreshIfDue(),
    );
  }

  void goToPreviousDay() => _shift(-1);
  void goToNextDay() => _shift(1);

  void goToToday() => ref.read(selectedDateProvider.notifier).select(null);

  void selectDate(CalendarDate date) {
    final snapshot = state.snapshot;
    final today = snapshot?.schedule.localDate(ref.read(clockProvider)());
    ref.read(selectedDateProvider.notifier).select(date == today ? null : date);
  }

  void _shift(int days) {
    final snapshot = state.snapshot;
    if (snapshot == null) return;
    final target = snapshot.date.addDays(days);
    // Only move within official cached days.
    if (snapshot.schedule.dayFor(target) == null) return;
    selectDate(target);
  }
}
