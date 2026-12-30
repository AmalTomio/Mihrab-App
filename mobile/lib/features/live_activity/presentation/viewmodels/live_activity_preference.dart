import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final liveActivityPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

// Whether the user wants the next-prayer Live Activity. On by default.
final liveActivitiesEnabledProvider =
    AsyncNotifierProvider<LiveActivitiesEnabledNotifier, bool>(
      LiveActivitiesEnabledNotifier.new,
      retry: (count, error) => null,
    );

class LiveActivitiesEnabledNotifier extends AsyncNotifier<bool> {
  static const storageKey = 'live_activities_enabled';

  @override
  Future<bool> build() async {
    final stored = await ref
        .watch(liveActivityPreferencesProvider)
        .getBool(storageKey);
    return stored ?? true;
  }

  Future<void> set(bool enabled) async {
    await ref
        .read(liveActivityPreferencesProvider)
        .setBool(storageKey, enabled);
    if (ref.mounted) state = AsyncData(enabled);
  }
}
