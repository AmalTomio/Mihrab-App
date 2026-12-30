import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final onboardingPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final onboardingCompleteProvider =
    AsyncNotifierProvider<OnboardingViewModel, bool>(
      OnboardingViewModel.new,
      retry: (count, error) => null,
    );

// Whether first-launch onboarding was finished or skipped. Once true it
// never goes back to false, so onboarding is never shown again.
class OnboardingViewModel extends AsyncNotifier<bool> {
  static const storageKey = 'onboarding_complete';

  @override
  Future<bool> build() async {
    try {
      return await ref
              .watch(onboardingPreferencesProvider)
              .getBool(storageKey) ??
          false;
    } on Object {
      // If storage is broken, do not trap the user in onboarding.
      return true;
    }
  }

  Future<void> complete() async {
    state = const AsyncData(true);
    try {
      await ref.read(onboardingPreferencesProvider).setBool(storageKey, true);
    } on Object {
      // Worst case onboarding appears once more on the next launch.
    }
  }
}
