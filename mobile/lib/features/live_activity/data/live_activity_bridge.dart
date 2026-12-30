import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// What this device can do with Live Activities.
class LiveActivityCapabilities {
  const LiveActivityCapabilities({
    required this.supported,
    required this.enabled,
    required this.scheduledStart,
  });

  static const unsupported = LiveActivityCapabilities(
    supported: false,
    enabled: false,
    scheduledStart: false,
  );

  final bool supported; // iOS 16.2+
  final bool enabled; // the user allows Live Activities for Mihrab
  final bool scheduledStart; // iOS 26+: the system can start it at a set time
}

// What the native side did with a schedule request.
enum LiveActivityResult {
  scheduled,
  started,
  unchanged,
  tooEarly,
  disabled,
  unsupported,
  expired;

  static LiveActivityResult parse(String? value) => switch (value) {
    'scheduled' => scheduled,
    'started' => started,
    'unchanged' => unchanged,
    'too_early' => tooEarly,
    'disabled' => disabled,
    'expired' => expired,
    _ => unsupported,
  };
}

// Thin wrapper around the native 'mihrab/live_activity' MethodChannel.
class LiveActivityBridge {
  LiveActivityBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('mihrab/live_activity');

  final MethodChannel _channel;

  Future<LiveActivityCapabilities> capabilities() async {
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'capabilities',
      );
      if (map == null) return LiveActivityCapabilities.unsupported;
      return LiveActivityCapabilities(
        supported: map['supported'] == true,
        enabled: map['enabled'] == true,
        scheduledStart: map['scheduled_start'] == true,
      );
    } on MissingPluginException {
      return LiveActivityCapabilities.unsupported; // not iOS / tests
    } on PlatformException {
      return LiveActivityCapabilities.unsupported;
    }
  }

  Future<LiveActivityResult> schedule({
    required String prayerKey,
    required String prayerName,
    required String locationLabel,
    required String alertTitle,
    required String staleLabel,
    required DateTime prayerTime,
  }) async {
    try {
      final result = await _channel.invokeMethod<String>('schedule', {
        'prayer_key': prayerKey,
        'prayer_name': prayerName,
        'location_label': locationLabel,
        'alert_title': alertTitle,
        'stale_label': staleLabel,
        'alert_body': locationLabel,
        'prayer_time_epoch_ms': prayerTime.millisecondsSinceEpoch,
      });
      return LiveActivityResult.parse(result);
    } on MissingPluginException {
      return LiveActivityResult.unsupported;
    } on PlatformException {
      return LiveActivityResult.unsupported;
    }
  }

  Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAll');
    } on MissingPluginException {
      // Nothing to cancel off iOS.
    } on PlatformException {
      // Ending is best effort.
    }
  }
}

final liveActivityBridgeProvider = Provider<LiveActivityBridge>(
  (ref) => LiveActivityBridge(),
);

// What this device can do right now. Re-read each time Settings opens, so a
// change made in iOS Settings shows up.
final liveActivityCapabilitiesProvider =
    FutureProvider.autoDispose<LiveActivityCapabilities>(
      (ref) => ref.watch(liveActivityBridgeProvider).capabilities(),
    );
