import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/notifications/data/notification_adapter.dart';
import 'package:mihrab/features/notifications/domain/notification_plan.dart';
import 'package:mihrab/features/onboarding/presentation/viewmodels/onboarding_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CompletedOnboarding extends OnboardingViewModel {
  @override
  Future<bool> build() async => true;
}

// Tests that mount MihrabApp use this so they start on the Prayer tab.
final onboardingCompletedOverride = onboardingCompleteProvider.overrideWith(
  _CompletedOnboarding.new,
);

// In-memory SharedPreferencesAsync shared by the onboarding/settings tests.
class MemoryPrefs extends Fake implements SharedPreferencesAsync {
  MemoryPrefs([Map<String, Object>? initial]) : values = {...?initial};

  final Map<String, Object> values;

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<bool?> getBool(String key) async => values[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;
}

// Never touches the real notification plugin.
class FakeNotifications implements NotificationAdapter {
  bool granted = false;
  int permissionRequests = 0;

  @override
  Future<void> initialize(void Function(String? payload) onTap) async {}
  @override
  Future<String?> launchPayload() async => null;
  @override
  Future<bool> permissionGranted() async => granted;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<Map<int, String?>> pending() async => {};
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> schedule(PlannedNotification notification) async {}
}
