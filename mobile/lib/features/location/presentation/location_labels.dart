import '../../../core/l10n/language_view_model.dart';
import 'viewmodels/location_view_model.dart';

// Screens that show these labels watch Localizations.localeOf(context), so
// they rebuild (and re-read the language) when it changes.
extension PrayerLocationLabels on PrayerLocationState {
  String get name =>
      selection?.region ??
      (issue == PrayerLocationIssue.unsupported ? device?.countryName : null) ??
      currentStrings.locationUnavailable;

  String get detail {
    final strings = currentStrings;
    final selected = selection;
    if (selected == null) {
      if (isLocating) return strings.locationChecking;
      return issue == PrayerLocationIssue.unsupported
          ? strings.locationTimetableUnavailableHere
          : strings.locationChoosePrompt;
    }
    final zone = selected.zoneCode ?? strings.locationNational;
    if (isLastConfirmed) return '$zone · ${strings.locationLastKnown}';
    if (isManual) return '$zone · ${strings.locationManual}';
    return zone;
  }
}

// Header text for the Prayer page: "City, State" and "ZONE · Auto".
extension PrayerLocationHeaderLabels on PrayerLocationState {
  // Order: device city, device district, backend district, then the state.
  // (The zone code is always shown in the subtitle.)
  String get headerTitle {
    final selected = selection;
    if (selected == null) return name;
    final place =
        selected.locality ?? selected.district ?? selected.areaDescription;
    return place == null ? selected.region : joinPlace(place, selected.region);
  }

  // "SGR01 · Auto", "WLY01 · Manual" or "National · Auto".
  String get headerSubtitle {
    final selected = selection;
    if (selected == null) return detail;
    final strings = currentStrings;
    final zone = selected.zoneCode ?? strings.locationNationalShort;
    final mode = isManual ? strings.locationManual : strings.locationAuto;
    return isLastConfirmed && !isManual
        ? '$zone · $mode · ${strings.locationLastKnown}'
        : '$zone · $mode';
  }
}

// "Petaling Jaya, Selangor". The state is left out when the place name
// already contains it (or the other way round), to avoid "KL, KL".
String joinPlace(String place, String state) {
  final a = place.toLowerCase(), b = state.toLowerCase();
  if (b.contains(a)) return state;
  if (a.contains(b)) return place;
  return '$place, $state';
}

extension PrayerLocationIssueLabels on PrayerLocationIssue {
  String get message {
    final strings = currentStrings;
    return switch (this) {
      PrayerLocationIssue.permissionDenied => strings.issuePermissionDenied,
      PrayerLocationIssue.permissionRestricted =>
        strings.issuePermissionRestricted,
      PrayerLocationIssue.servicesDisabled => strings.issueServicesDisabled,
      PrayerLocationIssue.positionUnavailable =>
        strings.issuePositionUnavailable,
      PrayerLocationIssue.ambiguous => strings.issueAmbiguous,
      PrayerLocationIssue.unsupported => strings.issueUnsupported,
      PrayerLocationIssue.offline => strings.issueLocationOffline,
      PrayerLocationIssue.providerUnavailable =>
        strings.issueProviderUnavailable,
      PrayerLocationIssue.providerInvalid => strings.issueProviderInvalid,
      PrayerLocationIssue.storage => strings.issueLocationStorage,
    };
  }
}
