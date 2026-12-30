import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final hapticsPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final hapticsViewModelProvider = AsyncNotifierProvider<HapticsViewModel, bool>(
  HapticsViewModel.new,
  retry: (count, error) => null,
);

// The "haptics enabled" preference. Haptics are on until the user turns them off.
class HapticsViewModel extends AsyncNotifier<bool> {
  static const _storageKey = 'haptics_enabled';

  @override
  Future<bool> build() async {
    try {
      return await ref.watch(hapticsPreferencesProvider).getBool(_storageKey) ??
          true;
    } on Object {
      return true;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await ref.read(hapticsPreferencesProvider).setBool(_storageKey, enabled);
    if (ref.mounted) state = AsyncData(enabled);
  }
}
