import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/language_view_model.dart';
import '../../../location/presentation/location_labels.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../../prayer/presentation/prayer_formatters.dart';
import '../../../prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import '../../../../core/time/clock.dart';
import '../../data/live_activity_bridge.dart';
import 'live_activity_preference.dart';

// Live Activities are only eligible in the final hour before a prayer.
const liveActivityWindow = Duration(minutes: 60);

// How long until the final-hour window opens. Zero or negative means the
// prayer is already inside the window (60:00 left counts as inside).
Duration untilLiveActivityWindow(DateTime now, DateTime prayerTime) =>
    prayerTime.difference(now) - liveActivityWindow;

final liveActivityControllerProvider =
    NotifierProvider<LiveActivityController, void>(LiveActivityController.new);

// Keeps exactly one Live Activity in step with the next prayer. It starts
// when the app is active and is NOT a promise of background start: on iOS 26+
// the system can start it later by itself, older iOS needs the app open.
class LiveActivityController extends Notifier<void> {
  Timer? _windowTimer;
  String? _lastKey; // last request the native side accepted
  bool _cancelled = false; // cancelAll already sent for the current idle state
  bool _syncing = false;
  bool _again = false;

  @override
  void build() {
    ref.onDispose(() => _windowTimer?.cancel());
    // Any change to these inputs re-evaluates the activity.
    ref.listen(upcomingPrayersProvider(2), (_, _) => sync());
    ref.listen(liveActivitiesEnabledProvider, (_, _) => sync());
    // Loading finishing (even with no data) must also trigger a check.
    ref.listen(prayerScheduleViewModelProvider, (_, _) => sync());
    ref.listen(locationViewModelProvider, (_, _) => sync());
    // The activity text is fixed when it starts, so a new language ends it and
    // starts it again in that language.
    ref.listen(languageViewModelProvider, (previous, next) {
      if (previous?.value == null || previous?.value == next.value) return;
      _lastKey = null;
      unawaited(_restart());
    });
    Future.microtask(sync);
  }

  // Safe to call often (app resume, input changes). Calls never overlap.
  Future<void> sync() async {
    if (_syncing) {
      _again = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _again = false;
        await _syncOnce();
      } while (_again && ref.mounted);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncOnce() async {
    final enabled = ref.read(liveActivitiesEnabledProvider).value;
    // Wait until every input has loaded, so a slow start never cancels a good activity.
    if (enabled == null ||
        ref.read(locationViewModelProvider).value == null ||
        ref.read(prayerScheduleViewModelProvider).isLoading ||
        ref.read(prayerScheduleViewModelProvider).value == null) {
      return;
    }
    // Never pair a new location label with the previous location's times.
    final schedule = ref.read(prayerScheduleViewModelProvider).value?.schedule;
    if (schedule != null &&
        schedule.timetables.first.region != ref.read(selectedRegionProvider)) {
      return;
    }
    final bridge = ref.read(liveActivityBridgeProvider);
    final strings = currentStrings;
    _windowTimer?.cancel();

    final now = ref.read(clockProvider)();
    // Same "City, State" text as the Prayer header.
    final location = ref.read(locationViewModelProvider).value;
    final label = location?.selection == null ? null : location!.headerTitle;
    final next = ref
        .read(upcomingPrayersProvider(2))
        .where((moment) => moment.time.isAfter(now))
        .firstOrNull;
    // At launch the schedule can still be the state of the previous (or no)
    // region, or a first load still waiting for data. Acting on that would
    // cancel a good activity and start it again, so wait for a settled state.
    final scheduleState = ref.read(prayerScheduleViewModelProvider).value!;
    if (scheduleState.region != ref.read(selectedRegionProvider) ||
        (scheduleState.schedule == null && scheduleState.refreshing)) {
      return;
    }
    // The derived upcoming list can lag one notification behind a schedule
    // that just loaded; its own listener syncs again once it catches up.
    if (next == null &&
        scheduleState.schedule?.upcomingMoments(now, days: 1).isNotEmpty ==
            true) {
      return;
    }
    if (!enabled || label == null || next == null) {
      await _cancel(bridge);
      return;
    }

    final capabilities = await bridge.capabilities();
    if (!ref.mounted) return;
    if (!capabilities.supported || !capabilities.enabled) {
      _lastKey = null;
      return;
    }

    _cancelled = false;
    final key =
        '${next.prayer.name}|${next.time.millisecondsSinceEpoch}|$label';
    if (key == _lastKey) {
      _armAfterPrayer(now, next.time); // already requested: no duplicate call
      return;
    }
    final result = await bridge.schedule(
      prayerKey: next.prayer.name,
      prayerName: next.prayer.label,
      alertTitle: strings.liveAlertTitle(next.prayer.label),
      staleLabel: strings.liveStaleLabel(next.prayer.label),
      locationLabel: label,
      prayerTime: next.time,
    );
    if (!ref.mounted) return;
    switch (result) {
      case LiveActivityResult.scheduled ||
          LiveActivityResult.started ||
          LiveActivityResult.unchanged:
        _lastKey = key;
        _armAfterPrayer(now, next.time);
      case LiveActivityResult.tooEarly:
        // Older iOS: retry when the app is still open as the window opens.
        _lastKey = null;
        final wait = untilLiveActivityWindow(now, next.time);
        _windowTimer = Timer(wait, sync);
      default:
        _lastKey = null;
    }
  }

  // Sync again just after the prayer, so the next prayer (e.g. Isha, then
  // Fajr) is handled while the app stays open.
  void _armAfterPrayer(DateTime now, DateTime prayerTime) {
    _windowTimer = Timer(
      prayerTime.difference(now) + const Duration(seconds: 1),
      sync,
    );
  }

  // Ends the current activity so sync() can start it again with new text.
  Future<void> _restart() async {
    await ref.read(liveActivityBridgeProvider).cancelAll();
    if (ref.mounted) await sync();
  }

  Future<void> _cancel(LiveActivityBridge bridge) async {
    _lastKey = null;
    if (_cancelled) return;
    _cancelled = true;
    await bridge.cancelAll();
  }
}
