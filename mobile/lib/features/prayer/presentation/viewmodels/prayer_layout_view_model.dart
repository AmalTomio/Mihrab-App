import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// How the five daily prayers are shown on the Prayer page.
enum PrayerLayout { grid, list }

final prayerLayoutPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final prayerLayoutViewModelProvider =
    AsyncNotifierProvider<PrayerLayoutViewModel, PrayerLayout>(
      PrayerLayoutViewModel.new,
      retry: (count, error) => null,
    );

// Stores the layout choice on this device. Grid is the default.
class PrayerLayoutViewModel extends AsyncNotifier<PrayerLayout> {
  static const _storageKey = 'prayer_layout';

  // Set once the user taps a layout, so a late stored value cannot overwrite it.
  bool _chosen = false;

  @override
  Future<PrayerLayout> build() async {
    _chosen = false;
    try {
      final stored = await ref
          .watch(prayerLayoutPreferencesProvider)
          .getString(_storageKey);
      if (_chosen) return state.value ?? PrayerLayout.grid;
      return PrayerLayout.values.firstWhere(
        (choice) => choice.name == stored,
        orElse: () => PrayerLayout.grid,
      );
    } on Object {
      return PrayerLayout.grid;
    }
  }

  Future<void> select(PrayerLayout choice) async {
    _chosen = true;
    state = AsyncData(choice);
    try {
      await ref
          .read(prayerLayoutPreferencesProvider)
          .setString(_storageKey, choice.name);
    } on Object {
      // The choice still applies for this session.
    }
  }
}
