import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

// The languages Mihrab ships. English is the default (not the device language).
enum AppLanguage {
  en('English'),
  ms('Bahasa Melayu');

  const AppLanguage(this.nativeName);

  // Always shown in its own language so people can find it.
  final String nativeName;

  Locale get locale => Locale(name);

  // The language the app is showing right now. The language view model keeps
  // it up to date so plain string maps (reminders, journal, Live Activity) can
  // switch language without a BuildContext. Widgets must still watch
  // Localizations.localeOf(context) so they rebuild when it changes.
  static AppLanguage current = AppLanguage.en;
}

// Strings in the language the app shows right now, for code without a
// BuildContext (notifications, Live Activity, labels built in view models).
AppLocalizations get currentStrings =>
    lookupAppLocalizations(AppLanguage.current.locale);

// Short way to read the translations inside a widget.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

final languagePreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final languageViewModelProvider =
    AsyncNotifierProvider<LanguageViewModel, AppLanguage>(
      LanguageViewModel.new,
      retry: (count, error) => null,
    );

// Saved language choice. English until the user picks Bahasa Melayu.
class LanguageViewModel extends AsyncNotifier<AppLanguage> {
  static const _storageKey = 'language';

  @override
  Future<AppLanguage> build() async {
    var language = AppLanguage.en;
    try {
      final stored = await ref
          .watch(languagePreferencesProvider)
          .getString(_storageKey);
      language = AppLanguage.values.firstWhere(
        (choice) => choice.name == stored,
        orElse: () => AppLanguage.en,
      );
    } on Object {
      // Storage problems fall back to English.
    }
    AppLanguage.current = language;
    return language;
  }

  // Applies the language at once, then saves it.
  Future<void> select(AppLanguage language) async {
    AppLanguage.current = language;
    state = AsyncData(language);
    try {
      await ref
          .read(languagePreferencesProvider)
          .setString(_storageKey, language.name);
    } on Object {
      // The choice still applies for this session.
    }
  }
}
