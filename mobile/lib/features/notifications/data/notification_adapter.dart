import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/notification_plan.dart';

// The small set of notification operations Mihrab needs. Tests use a fake;
// the real one wraps flutter_local_notifications.
abstract interface class NotificationAdapter {
  // Prepares the plugin. [onTap] receives the payload of a tapped notification.
  Future<void> initialize(void Function(String? payload) onTap);

  // Payload of the notification that launched the app, if any.
  Future<String?> launchPayload();

  // Current system permission. Never shows a prompt.
  Future<bool> permissionGranted();

  // Shows the system permission prompt. Call only after explaining why.
  Future<bool> requestPermission();

  // Pending notification IDs mapped to their payload.
  Future<Map<int, String?>> pending();

  Future<void> cancel(int id);

  // Schedules (or replaces, the ID is the key) one future notification.
  Future<void> schedule(PlannedNotification notification);
}

class LocalNotificationsAdapter implements NotificationAdapter {
  final _plugin = FlutterLocalNotificationsPlugin();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize(void Function(String? payload) onTap) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        iOS: DarwinInitializationSettings(
          // Permission is requested later, only after the user enables a reminder.
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp == true
        ? details?.notificationResponse?.payload
        : null;
  }

  @override
  Future<bool> permissionGranted() async {
    final options = await _ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<Map<int, String?>> pending() async {
    final requests = await _plugin.pendingNotificationRequests();
    return {for (final r in requests) r.id: r.payload};
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> schedule(PlannedNotification n) {
    return _plugin.zonedSchedule(
      id: n.id,
      scheduledDate: n.time,
      title: n.title,
      body: n.body,
      payload: n.payload,
      notificationDetails: NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: !n.silent,
        ),
      ),
      // Ignored on iOS; required by the API.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
