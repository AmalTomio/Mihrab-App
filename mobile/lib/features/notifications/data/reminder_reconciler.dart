import 'package:timezone/timezone.dart' as tz;

import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_schedule.dart';
import '../domain/notification_plan.dart';
import '../domain/reminder_prefs.dart';
import 'notification_adapter.dart';

// Makes the pending notifications match the plan: cancel stale ones, schedule
// missing or changed ones, leave correct ones alone.
class ReminderReconciler {
  ReminderReconciler(this._adapter);

  final NotificationAdapter _adapter;

  // Returns the plan that is now pending (empty when nothing may be scheduled).
  Future<List<PlannedNotification>> reconcile({
    required ReminderPrefs prefs,
    required List<PrayerMoment> moments,
    required tz.Location? location,
    required DateTime now,
    CalendarDate? lastCoverageDate,
    List<FastingMoment> fastingMoments = const [],
    void Function(Object error, StackTrace stack)? onError,
  }) async {
    final pending = await _adapter.pending();

    // No opt-in, no permission or no official data: nothing may be pending.
    final allowed =
        prefs.anyEnabled &&
        location != null &&
        await _adapter.permissionGranted();
    final plan = allowed
        ? buildNotificationPlan(
            prefs: prefs,
            moments: moments,
            location: location,
            now: now,
            lastCoverageDate: lastCoverageDate,
            fastingMoments: fastingMoments,
          )
        : const <PlannedNotification>[];

    final wanted = {for (final n in plan) n.id};
    // Only Mihrab's own reminders are cancelled; other pending notifications
    // (from other features) are left alone.
    for (final entry in pending.entries) {
      if (!wanted.contains(entry.key) && isMihrabPayload(entry.value)) {
        await _adapter.cancel(entry.key);
      }
    }
    for (final n in plan) {
      // The payload holds time and sound, so a changed setting reschedules.
      if (pending.containsKey(n.id) && pending[n.id] == n.payload) continue;
      // One failing item (for example a time that just passed) must not stop
      // the rest from being scheduled.
      try {
        await _adapter.schedule(n);
      } on Object catch (error, stack) {
        onError?.call(error, stack);
      }
    }
    return plan;
  }
}
