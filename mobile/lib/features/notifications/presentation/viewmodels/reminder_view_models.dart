import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../core/logging/logger_provider.dart';
import '../../../../core/time/clock.dart';
import '../../../prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import '../../data/notification_adapter.dart';
import '../../data/reminder_reconciler.dart';
import '../../domain/notification_plan.dart';
import '../../domain/reminder_prefs.dart';

final reminderPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final notificationAdapterProvider = Provider<NotificationAdapter>(
  (ref) => LocalNotificationsAdapter(),
);

final reminderPrefsViewModelProvider =
    AsyncNotifierProvider<ReminderPrefsViewModel, ReminderPrefs>(
      ReminderPrefsViewModel.new,
      retry: (count, error) => null,
    );

// Loads and saves the reminder choices. All defaults are "off".
class ReminderPrefsViewModel extends AsyncNotifier<ReminderPrefs> {
  static const _storageKey = 'reminder_prefs';

  @override
  Future<ReminderPrefs> build() async {
    try {
      return ReminderPrefs.fromJson(
        await ref.watch(reminderPreferencesProvider).getString(_storageKey),
      );
    } on Object {
      return const ReminderPrefs();
    }
  }

  // Apply a change, show it at once, then persist it.
  Future<void> edit(ReminderPrefs Function(ReminderPrefs) change) async {
    final next = change(await future);
    state = AsyncData(next);
    await ref
        .read(reminderPreferencesProvider)
        .setString(_storageKey, next.toJson());
  }
}

final notificationPermissionProvider =
    AsyncNotifierProvider<NotificationPermissionViewModel, bool>(
      NotificationPermissionViewModel.new,
      retry: (count, error) => null,
    );

// Whether iOS currently allows notifications. Never prompts by itself.
class NotificationPermissionViewModel extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      return await ref.watch(notificationAdapterProvider).permissionGranted();
    } on Object {
      return false;
    }
  }

  // Show the system prompt. The page explains why first.
  Future<bool> request() async {
    bool granted;
    try {
      granted = await ref.read(notificationAdapterProvider).requestPermission();
    } on Object {
      granted = false;
    }
    if (ref.mounted) state = AsyncData(granted);
    return granted;
  }
}

// True only when a reminder is switched on AND iOS lets us deliver it. Used for
// the "On/Off" summaries; it never asks for permission (unknown counts as on).
final remindersActiveProvider = Provider<bool>((ref) {
  final enabled =
      ref.watch(reminderPrefsViewModelProvider).value?.anyEnabled ?? false;
  return enabled && ref.watch(notificationPermissionProvider).value != false;
});

// Runs reconcile jobs one after another so two runs never overlap.
class ReminderRunner {
  Future<void> _last = Future<void>.value();
  bool initialized = false;

  Future<void> run(Future<void> Function() job) {
    final next = _last.then((_) => job());
    _last = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }
}

final reminderRunnerProvider = Provider<ReminderRunner>(
  (ref) => ReminderRunner(),
);

// Keeps pending notifications in step with settings, timetable, location,
// date and app resume. Watch it once from a screen that is always alive.
final reminderSyncProvider = Provider<void>((ref) {
  final prefs = ref.watch(reminderPrefsViewModelProvider).value;
  // A new app language rebuilds this provider, so pending reminders are
  // re-planned with translated text (the text hash changes their payload).
  final language = ref.watch(languageViewModelProvider);
  final permission = ref.watch(notificationPermissionProvider).value;
  final scheduleState = ref.watch(prayerScheduleViewModelProvider);
  final moments = ref.watch(upcomingPrayersProvider(planHorizonDays));
  final clock = ref.read(clockProvider);
  final adapter = ref.read(notificationAdapterProvider);
  final runner = ref.read(reminderRunnerProvider);
  final router = ref.read(appRouterProvider);
  final logger = ref.read(loggerProvider);

  // A new day or a resume rebuilds the 7-day window and re-checks permission.
  void refreshWindow() {
    ref.invalidate(upcomingPrayersProvider(planHorizonDays));
    ref.invalidate(notificationPermissionProvider);
  }

  final lifecycle = AppLifecycleListener(onResume: refreshWindow);
  ref.onDispose(lifecycle.dispose);

  final schedule = scheduleState.value?.schedule;
  // Wait until saved choices, permission and the cached timetable are known.
  if (prefs == null ||
      permission == null ||
      scheduleState.isLoading ||
      language.isLoading) {
    return;
  }

  Timer? midnight;
  if (prefs.anyEnabled && schedule != null) {
    final now = clock();
    final wait = schedule.endOfDay(schedule.localDate(now)).difference(now);
    midnight = Timer(wait + const Duration(seconds: 2), refreshWindow);
    ref.onDispose(midnight.cancel);
  }

  unawaited(
    runner.run(() async {
      try {
        // Read the time when the job runs, not when it was queued.
        final now = clock();
        if (!runner.initialized) {
          runner.initialized = true;
          await adapter.initialize((payload) {
            final route = routeForPayload(payload);
            if (route != null) router.go(route);
          });
          final launch = routeForPayload(await adapter.launchPayload());
          if (launch != null) router.go(launch);
        }
        await ReminderReconciler(adapter).reconcile(
          prefs: prefs,
          moments: moments,
          location: schedule?.location,
          now: now,
          lastCoverageDate: schedule?.lastDate,
          fastingMoments: schedule == null
              ? const []
              : upcomingFastingMoments(schedule, now),
          onError: (error, stack) =>
              logger.handle(error, stack, 'Scheduling one reminder failed'),
        );
      } on Object catch (error, stack) {
        // Never let a notification problem break the app.
        logger.handle(error, stack, 'Reminder sync failed');
      }
    }),
  );
});
