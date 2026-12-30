import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// How clock times are shown. System follows the iPhone 12/24-hour setting.
enum TimeFormatPreference { system, hour12, hour24 }

final timeFormatPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final timeFormatViewModelProvider =
    AsyncNotifierProvider<TimeFormatViewModel, TimeFormatPreference>(
      TimeFormatViewModel.new,
      retry: (count, error) => null,
    );

class TimeFormatViewModel extends AsyncNotifier<TimeFormatPreference> {
  static const _storageKey = 'time_format';

  @override
  Future<TimeFormatPreference> build() async {
    try {
      final stored = await ref
          .watch(timeFormatPreferencesProvider)
          .getString(_storageKey);
      return TimeFormatPreference.values.firstWhere(
        (choice) => choice.name == stored,
        orElse: () => TimeFormatPreference.system,
      );
    } on Object {
      return TimeFormatPreference.system;
    }
  }

  Future<void> select(TimeFormatPreference choice) async {
    state = AsyncData(choice);
    try {
      await ref
          .read(timeFormatPreferencesProvider)
          .setString(_storageKey, choice.name);
    } on Object {
      // The choice still applies for this session.
    }
  }
}
