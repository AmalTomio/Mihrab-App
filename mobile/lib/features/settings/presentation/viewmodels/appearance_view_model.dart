import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppearancePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppearancePreference(this.label);

  final String label;
}

final appearancePreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final appearanceViewModelProvider =
    AsyncNotifierProvider<AppearanceViewModel, AppearancePreference>(
      AppearanceViewModel.new,
      retry: (count, error) => null,
    );

// Load the saved choice once and share it between the app and Settings.
class AppearanceViewModel extends AsyncNotifier<AppearancePreference> {
  static const _storageKey = 'appearance';
  Future<void> _lastWrite = Future<void>.value();

  @override
  Future<AppearancePreference> build() async {
    final stored = await ref
        .watch(appearancePreferencesProvider)
        .getString(_storageKey);
    return AppearancePreference.values.firstWhere(
      (choice) => choice.name == stored,
      orElse: () => AppearancePreference.system,
    );
  }

  Future<void> select(AppearancePreference choice) {
    final preferences = ref.read(appearancePreferencesProvider);
    // Write choices in order, even if Settings closes and reopens mid-save.
    final write = _lastWrite.then((_) async {
      await preferences.setString(_storageKey, choice.name);
      if (ref.mounted) state = AsyncData(choice);
    });
    _lastWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }
}
