import '../../../core/l10n/language_view_model.dart';
import '../../prayer/domain/prayer_models.dart';

// Prayer name in the app language. Malay uses the common Malaysian forms
// (Subuh, Zohor, Asar, Maghrib, Isyak). Widgets that call this must watch
// Localizations.localeOf(context) so they rebuild when the language changes.
String prayerName(Prayer prayer) {
  final strings = currentStrings;
  return switch (prayer) {
    Prayer.fajr => strings.prayerFajr,
    Prayer.dhuhr => strings.prayerDhuhr,
    Prayer.asr => strings.prayerAsr,
    Prayer.maghrib => strings.prayerMaghrib,
    Prayer.isha => strings.prayerIsha,
  };
}
