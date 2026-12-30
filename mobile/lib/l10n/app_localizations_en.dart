// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabPrayer => 'Prayer';

  @override
  String get tabNearby => 'Nearby';

  @override
  String get tabTracker => 'Tracker';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLocation => 'Location';

  @override
  String get locationChoose => 'Choose';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageFooter => 'The whole app uses this language.';

  @override
  String get settingsTimeFormat => 'Time format';

  @override
  String get timeFormatSystem => 'System';

  @override
  String get timeFormat12 => '12-hour';

  @override
  String get timeFormat24 => '24-hour';

  @override
  String get timeFormatFooter => 'System follows your iPhone setting.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceFooter => 'System matches your iPhone appearance.';

  @override
  String get appearanceSaveFailed => 'Couldn’t save appearance. Try again.';

  @override
  String get appearanceLoadFailed =>
      'Couldn’t load appearance. Choose a setting to save it again.';

  @override
  String get settingsAlerts => 'Alerts and feedback';

  @override
  String get settingsReminders => 'Prayer reminders';

  @override
  String get stateOn => 'On';

  @override
  String get stateOff => 'Off';

  @override
  String get settingsLiveActivities => 'Live Activities';

  @override
  String get liveActivitiesFooter =>
      'Shows the next prayer on your Lock Screen during the final hour before it.';

  @override
  String get liveActivitiesUnsupported =>
      'Live Activities are not available on this device. They need iOS 16.2 or later.';

  @override
  String get liveActivitiesBlocked =>
      'Live Activities are turned off for Mihrab in iOS Settings. Allow them there, then return here.';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsAbout => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutSources => 'Data sources';

  @override
  String get aboutJakim =>
      'Malaysia: official JAKIM timetables, provided through Waktu Solat.';

  @override
  String get aboutMuis =>
      'Singapore: MUIS timetable via data.gov.sg, under the Singapore Open Data Licence.';

  @override
  String get aboutOsm =>
      'Nearby places: © OpenStreetMap contributors, available under the ODbL.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get welcomeTitle => 'Mihrab';

  @override
  String get welcomeTagline => 'Closer to every prayer.';

  @override
  String get welcomeBody =>
      'Prayer times, Qibla and your prayer tracker. No account needed.';

  @override
  String get welcomePrivacy =>
      'Your journal stays on this device. There are no analytics and no background location tracking.';

  @override
  String get onboardingLocationTitle => 'Your location';

  @override
  String get onboardingLocationBody =>
      'Mihrab reads your location only while the app is open, to find your prayer zone. You can also choose it yourself.';

  @override
  String get onboardingLocationAuto => 'Use automatic location (recommended)';

  @override
  String get onboardingLocationManual => 'Choose manually';

  @override
  String get onboardingLocationWorking => 'Checking location…';

  @override
  String onboardingLocationDone(String name) {
    return 'Prayer location: $name';
  }

  @override
  String get onboardingLocationDenied =>
      'Location access was not allowed, so no prayer location is set. Choose one manually to see prayer times.';

  @override
  String get onboardingLocationFailed =>
      'Mihrab could not confirm your location, so no prayer location is set. Choose one manually.';

  @override
  String get onboardingAppearanceTitle => 'Appearance';

  @override
  String get onboardingAppearanceBody =>
      'Choose how Mihrab looks. You can change this later in Settings.';

  @override
  String get notificationPermissionTitle => 'Allow notifications?';

  @override
  String get notificationPermissionBody =>
      'Mihrab needs notification permission to remind you about prayers. Only the reminders you switch on are sent, and they are scheduled on this device.';

  @override
  String get notificationPermissionNotNow => 'Not now';

  @override
  String get notificationPermissionContinue => 'Continue';

  @override
  String get dismiss => 'Dismiss';

  @override
  String onboardingStepSemantics(int current, int total, String name) {
    return 'Step $current of $total, $name';
  }

  @override
  String get stepWelcome => 'Welcome';

  @override
  String get stepLocation => 'Location';

  @override
  String get stepAppearance => 'Appearance';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingOpenSettings => 'Open Settings';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get commonToday => 'Today';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDone => 'Done';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonPreviousDay => 'Previous day';

  @override
  String get commonNextDay => 'Next day';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerSyuruk => 'Syuruk';

  @override
  String get prayerDhuha => 'Dhuha';

  @override
  String get prayerLoading => 'Loading schedule…';

  @override
  String get prayerChooseLocation => 'Choose a location';

  @override
  String get prayerChooseLocationAction => 'Choose location';

  @override
  String get prayerUnsupported => 'Timetable unavailable here';

  @override
  String get prayerScheduleUnavailable => 'Schedule unavailable';

  @override
  String get prayerTomorrow => 'Tomorrow';

  @override
  String get prayerNextUnavailable => 'Next prayer unavailable';

  @override
  String get prayerNoTimetableToday =>
      'No official timetable is saved for today.';

  @override
  String get prayerNextDayMissing =>
      'The next official day is not available yet.';

  @override
  String get prayerCountdown => 'Countdown';

  @override
  String get prayerCountdownUnavailable => 'unavailable';

  @override
  String get prayerNextHeading => 'Next prayer';

  @override
  String get prayerDailyHeading => 'Daily prayers';

  @override
  String get prayerAdditionalTimes => 'Additional prayer times';

  @override
  String get prayerOpenCalendar => 'Open calendar';

  @override
  String get prayerTagNext => 'Next';

  @override
  String get prayerTagNow => 'Now';

  @override
  String get prayerTimeUnavailable => 'Time unavailable';

  @override
  String prayerSemanticsNext(String prayer) {
    return '$prayer, next prayer';
  }

  @override
  String prayerSemanticsCurrent(String prayer) {
    return '$prayer, current prayer';
  }

  @override
  String get prayerNotProvided => 'Not provided';

  @override
  String get prayerNotProvidedSemantics =>
      'Not provided by the official timetable';

  @override
  String get prayerLastThird => 'Last third of the night';

  @override
  String get prayerUnavailable => 'Unavailable';

  @override
  String get prayerLastThirdSemantics =>
      'Unavailable, next day timetable missing';

  @override
  String get prayerCalculated => 'Calculated';

  @override
  String get prayerSupplementNote =>
      'Imsak is a precaution and does not mark the start of fasting. The last third is calculated from Maghrib to the next Fajr.';

  @override
  String prayerSourceSaved(String authority, String date) {
    return '$authority · saved $date';
  }

  @override
  String get prayerStale => 'The provider marked this copy as out of date.';

  @override
  String get prayerIncomplete =>
      'The official timetable is incomplete for this year.';

  @override
  String get prayerNoTimetableDate =>
      'No official timetable is saved for this date.';

  @override
  String prayerShowingSaved(String message) {
    return '$message Showing the saved timetable.';
  }

  @override
  String get authorityJakim => 'JAKIM official timetable';

  @override
  String get authorityMuis => 'MUIS official timetable';

  @override
  String authorityOther(String authority) {
    return '$authority timetable';
  }

  @override
  String get issueNotPublished =>
      'The official timetable for this year is not published yet.';

  @override
  String get issueOffline =>
      'You appear to be offline, so Mihrab could not check for updates.';

  @override
  String get issueUnavailable =>
      'The timetable service is temporarily unavailable.';

  @override
  String get issueInvalid =>
      'The timetable update could not be verified and was not used.';

  @override
  String get issueStorage => 'The timetable could not be saved on this device.';

  @override
  String get hijriYearSuffix => 'AH';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabiʻ al-awwal';

  @override
  String get hijriMonth4 => 'Rabiʻ al-thani';

  @override
  String get hijriMonth5 => 'Jumada al-awwal';

  @override
  String get hijriMonth6 => 'Jumada al-thani';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Shaʻban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qadah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarEmpty =>
      'No official timetable is saved for this location yet.';

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarDimmedNote =>
      'Dimmed days have no official timetable saved on this device.';

  @override
  String get calendarTodaySemantics => 'today';

  @override
  String get calendarNoTimetableSemantics => 'no official timetable';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String get qiblaDirectionUnavailable => 'Direction unavailable';

  @override
  String get qiblaAllowLocation => 'Allow location';

  @override
  String get qiblaGuideOnly =>
      'A guide only. Confirm the direction with your local mosque if in doubt.';

  @override
  String get qiblaAligned => 'Aligned';

  @override
  String get qiblaLocating => 'Finding your location…';

  @override
  String get qiblaPermissionDenied =>
      'Location is off for Mihrab, so Qibla cannot be calculated.';

  @override
  String get qiblaPermissionRestricted =>
      'Location is blocked. Enable it in iOS Settings > Privacy & Security > Location Services > Mihrab.';

  @override
  String get qiblaServicesDisabled =>
      'Location Services are turned off. Turn them on in iOS Settings.';

  @override
  String get qiblaPositionUnavailable =>
      'Qibla direction is undefined or your position is unavailable.';

  @override
  String get qiblaApproximate =>
      'Your location is approximate, so the direction may be slightly off.';

  @override
  String get qiblaNoCompass =>
      'No compass sensor available on this device, so there is no live arrow.';

  @override
  String get qiblaCompassNeedsLocation =>
      'Compass needs location access in iOS Settings.';

  @override
  String get qiblaCompassUnavailable => 'Qibla direction unavailable';

  @override
  String qiblaCompassCaption(String caption) {
    return 'Qibla $caption';
  }

  @override
  String get qiblaCompassAvailable => 'Qibla direction available';

  @override
  String get qiblaNoDirection => 'No direction';

  @override
  String get qiblaHeadingInvalid =>
      'True north is not available yet, so the live arrow is off. Wave your phone in a figure 8 and keep Location on.';

  @override
  String get qiblaOpenSettings => 'Open Settings';

  @override
  String get qiblaMiniNotLive => 'Not live';

  @override
  String get prayerLayoutGrid => 'Grid layout';

  @override
  String get prayerLayoutList => 'List layout';

  @override
  String get prayerRemindersTile => 'Reminders';

  @override
  String prayerRemindersSemantics(String state) {
    return 'Prayer reminders, $state';
  }

  @override
  String get nearbyLocating => 'Finding your location';

  @override
  String get nearbySearching => 'Searching for mosques and surau';

  @override
  String get nearbyEmptyTitle => 'No mosques or surau found';

  @override
  String get nearbyEmptyBody =>
      'We searched up to 25 km. OpenStreetMap coverage may be incomplete, so this does not mean none exist.';

  @override
  String get nearbySearchAgain => 'Search again';

  @override
  String get nearbyIdleTitle => 'Find mosques and surau near you';

  @override
  String get nearbyIdleBody =>
      'Your current coordinates are sent once to the Mihrab server and to OpenStreetMap Overpass to find places. Mihrab does not track you in the background.';

  @override
  String get nearbySearch => 'Search nearby';

  @override
  String get nearbyPermissionDeniedTitle => 'Location permission needed';

  @override
  String get nearbyPermissionDeniedBody =>
      'Allow location while using Mihrab to find mosques near you.';

  @override
  String get nearbyForeverTitle => 'Location access is off';

  @override
  String get nearbyForeverBody =>
      'Turn on Location for Mihrab in Settings, then try again.';

  @override
  String get nearbyServicesTitle => 'Location Services are off';

  @override
  String get nearbyServicesBody =>
      'Turn on Location Services in Settings, then try again.';

  @override
  String get nearbyTimeoutTitle => 'Could not get your location';

  @override
  String get nearbyTimeoutBody =>
      'The device took too long. Try again with a clearer view of the sky.';

  @override
  String get nearbyUnavailableTitle => 'Location unavailable';

  @override
  String get nearbyUnavailableBody =>
      'Your location could not be read. Try again.';

  @override
  String get nearbyOfflineTitle => 'Cannot reach Mihrab';

  @override
  String get nearbyOfflineBody => 'Check your connection and try again.';

  @override
  String get nearbyBusyTitle => 'Search temporarily unavailable';

  @override
  String get nearbyBusyBody =>
      'The map data service is busy. Wait a moment and retry.';

  @override
  String get nearbyInvalidTitle => 'Unexpected server answer';

  @override
  String get nearbyInvalidBody =>
      'The server sent data Mihrab cannot read. Try again later.';

  @override
  String nearbyCountOne(int count, String radius) {
    return '$count place within $radius';
  }

  @override
  String nearbyCountMany(int count, String radius) {
    return '$count places within $radius';
  }

  @override
  String get nearbyStraightLineNote =>
      'Distances are straight-line. Routing unavailable.';

  @override
  String get nearbyCapped => ' List is capped; more may exist.';

  @override
  String get nearbyApproximate =>
      'Approximate location is on, so results may be less accurate.';

  @override
  String nearbyAttributionSemantics(String text) {
    return '$text. Opens copyright page.';
  }

  @override
  String get nearbyMap => 'Map';

  @override
  String get nearbyList => 'List';

  @override
  String get nearbyDragResize => 'Drag to resize results';

  @override
  String get nearbyUnnamed => 'Unnamed mosque/surau';

  @override
  String nearbyStraightLine(String distance) {
    return '$distance straight-line';
  }

  @override
  String get nearbyDirections => 'Directions';

  @override
  String nearbyDirectionsTo(String name) {
    return 'Directions to $name';
  }

  @override
  String get nearbyOpenDirectionsIn => 'Open directions in';

  @override
  String get locationTitle => 'Prayer location';

  @override
  String get locationSelected => 'Selected location';

  @override
  String get locationAutomatic => 'Automatic location';

  @override
  String get locationAutomaticFooter =>
      'For Malaysia, Mihrab shares your coordinates with Waktu Solat to find your prayer zone.';

  @override
  String get locationUseAutomatic => 'Use automatic location';

  @override
  String get locationReplacesManual => 'Replaces your manual choice';

  @override
  String get locationChecking => 'Checking location…';

  @override
  String get locationRefresh => 'Refresh location';

  @override
  String get locationChooseManually => 'Choose manually';

  @override
  String get locationMalaysia => 'Malaysia';

  @override
  String get locationPrayerZones => 'Prayer zones';

  @override
  String get locationSingapore => 'Singapore';

  @override
  String get locationNational => 'National timetable';

  @override
  String get locationMalaysianZones => 'Malaysian prayer zones';

  @override
  String get locationLoadingZones => 'Loading prayer zones';

  @override
  String get locationZonesUnavailable => 'Prayer zones unavailable';

  @override
  String get locationCheckConnection => 'Check your connection and retry.';

  @override
  String get locationFindZone => 'Find a zone or area';

  @override
  String get locationNoMatch => 'No matching zones';

  @override
  String get locationMatching => 'Matching zones';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get locationLastKnown => 'Last known';

  @override
  String get locationManual => 'Manual';

  @override
  String get locationChoosePrompt => 'Choose location';

  @override
  String get locationTimetableUnavailableHere =>
      'Prayer timetable unavailable here';

  @override
  String get issuePermissionDenied =>
      'Location access is off. Tap Refresh location to allow it, or choose a prayer location below.';

  @override
  String get issuePermissionRestricted =>
      'Allow location in iOS Settings, or choose a prayer location below.';

  @override
  String get issueServicesDisabled =>
      'Location Services is off in iOS Settings.';

  @override
  String get issuePositionUnavailable =>
      'Mihrab couldn’t determine your location. Try again or choose it below.';

  @override
  String get issueAmbiguous =>
      'Mihrab couldn’t confirm your area. Turn on Precise Location or choose your prayer location below.';

  @override
  String get issueUnsupported =>
      'Official timetables are available for Malaysia and Singapore.';

  @override
  String get issueLocationOffline =>
      'Mihrab couldn’t contact the prayer zone service. Check your connection and try again.';

  @override
  String get issueProviderUnavailable =>
      'The prayer zone service is temporarily unavailable.';

  @override
  String get issueProviderInvalid =>
      'The prayer zone service returned an unusable result.';

  @override
  String get issueLocationStorage =>
      'Mihrab couldn’t access the saved prayer location. Try again.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersPermissionOff =>
      'Notifications are turned off for Mihrab, so no reminders will be sent. Open iOS Settings > Notifications > Mihrab and allow notifications.';

  @override
  String get remindersWhen => 'When';

  @override
  String get remindersWhenFooter =>
      'Applies to the prayers switched on above. Reminders are planned for the next 7 days from your cached official timetable.';

  @override
  String get remindersAtTime => 'At prayer time';

  @override
  String get remindersBefore => 'Before prayer';

  @override
  String get remindersMinutesBefore => 'Minutes before';

  @override
  String get remindersSound => 'Play sound';

  @override
  String get remindersFriday => 'Friday';

  @override
  String get remindersFridayFooter =>
      'Reminds you 30 minutes before Dhuhr on Fridays (Jumu\'ah).';

  @override
  String get remindersJumuah => 'Jumu\'ah reminder';

  @override
  String get remindersRamadan => 'Ramadan';

  @override
  String get remindersRamadanFooter =>
      'Only on days the official calendar marks as Ramadan. Sahur reminds you 30 minutes before Imsak (or Fajr when Imsak is not published); Iftar reminds you at Maghrib.';

  @override
  String get remindersSahur => 'Sahur reminder';

  @override
  String get remindersIftar => 'Iftar reminder';

  @override
  String get remindersKeepUpToDate => 'Keep times up to date';

  @override
  String get remindersKeepFooter =>
      'iOS cannot refresh Mihrab while it is closed. Opening the app downloads the latest official times and renews your reminders. These reminders invite you to open it. Delivery timing and sound are decided by iOS and are not guaranteed.';

  @override
  String get remindersDaily => 'Daily reminder to open Mihrab';

  @override
  String get remindersTime => 'Reminder time';

  @override
  String get remindersWarn => 'Warn before times run out';

  @override
  String notifAtTimeTitle(String prayer) {
    return '$prayer';
  }

  @override
  String notifAtTimeBody(String prayer) {
    return 'It is time for $prayer.';
  }

  @override
  String notifBeforeTitle(String prayer) {
    return '$prayer soon';
  }

  @override
  String notifBeforeBody(String prayer, int minutes) {
    return '$prayer is in $minutes minutes.';
  }

  @override
  String get notifJumuahTitle => 'Jumu\'ah';

  @override
  String notifJumuahBody(int minutes) {
    return 'Jumu\'ah prayer is coming up. Dhuhr is in $minutes minutes.';
  }

  @override
  String get notifRefreshRequiredTitle => 'Prayer times need a refresh';

  @override
  String get notifRefreshRequiredBody =>
      'Open Mihrab to download the latest official prayer times and renew your reminders.';

  @override
  String get notifSahurTitle => 'Sahur ends soon';

  @override
  String notifSahurBody(String label, int minutes) {
    return '$label is in $minutes minutes.';
  }

  @override
  String get notifSahurFajrFallback => 'Fajr (Imsak not provided)';

  @override
  String get notifIftarTitle => 'Iftar';

  @override
  String get notifIftarBody => 'It is time to break your fast (Maghrib).';

  @override
  String get notifDailyRefreshTitle => 'Mihrab';

  @override
  String get notifDailyRefreshBody =>
      'Open Mihrab to refresh prayer times and keep your reminders up to date.';

  @override
  String liveAlertTitle(String prayer) {
    return '$prayer in 1 hour';
  }

  @override
  String liveStaleLabel(String prayer) {
    return '$prayer time';
  }

  @override
  String get settingsDeveloper => 'Debug';

  @override
  String get journalTitle => 'Prayer Tracker';

  @override
  String get journalSegmentDaily => 'Daily';

  @override
  String get journalSegmentQada => 'Qada';

  @override
  String get journalSegmentFasting => 'Fasting';

  @override
  String get journalSegmentsLabel => 'Journal section';

  @override
  String get journalPrivacy => 'Private to this device. Nothing is uploaded.';

  @override
  String get journalDailyHeading => 'Prayers';

  @override
  String get journalDailyNote =>
      'Only prayers you mark are recorded. A prayer without a record is not counted as missed.';

  @override
  String get journalRecorded => 'Recorded';

  @override
  String get journalNotRecorded => 'Not recorded';

  @override
  String get journalMarkDone => 'Mark done';

  @override
  String get journalUndo => 'Undo';

  @override
  String get journalRecentHeading => 'Recent records';

  @override
  String get journalRecentEmpty => 'No records yet.';

  @override
  String journalRecentCount(int count) {
    return '$count of 5 recorded';
  }

  @override
  String get journalQadaHeading => 'Outstanding';

  @override
  String get journalQadaNote =>
      'Your own ledger. It is separate from daily records and nothing is added automatically.';

  @override
  String get journalQadaSelect => 'Choose a prayer, then a quantity.';

  @override
  String get journalQadaOwed => 'Add owed';

  @override
  String get journalQadaCompleted => 'Record made up';

  @override
  String get journalQadaQuantity => 'Quantity';

  @override
  String get journalQadaHistory => 'History';

  @override
  String get journalQadaHistoryEmpty => 'No entries yet.';

  @override
  String get journalQadaReverse => 'Reverse';

  @override
  String get journalQadaReversed => 'Reversed';

  @override
  String get journalQadaReversal => 'Reversal';

  @override
  String get journalQadaReverseTitle => 'Reverse this entry?';

  @override
  String get journalQadaReverseBody =>
      'A reversal row cancels this entry. It can only be done once and cannot be undone.';

  @override
  String get journalKindOwed => 'Owed';

  @override
  String get journalKindCompleted => 'Made up';

  @override
  String get journalQuantityDecrease => 'Decrease quantity';

  @override
  String get journalQuantityIncrease => 'Increase quantity';

  @override
  String journalOutstandingSemantics(String prayer, int count) {
    return '$prayer, $count outstanding';
  }

  @override
  String get journalErrNotFound => 'Entry not found.';

  @override
  String get journalErrReversalReverse => 'A reversal cannot be reversed.';

  @override
  String get journalErrAlreadyReversed => 'This entry was already reversed.';

  @override
  String get journalErrGeneric => 'Something went wrong. Please try again.';

  @override
  String journalErrQuantity(String max) {
    return 'Enter a quantity between 1 and $max.';
  }

  @override
  String get journalErrNegative =>
      'That would make the outstanding total negative.';

  @override
  String get journalFastingHeading => 'Fasting record';

  @override
  String get journalFastingNote =>
      'Choose what you did on this date. Mihrab does not decide whether a fast was required.';

  @override
  String get journalStatusUnrecorded => 'Not recorded';

  @override
  String get journalStatusCompleted => 'Fasted';

  @override
  String get journalStatusNotFasted => 'Did not fast';

  @override
  String get journalStatusExempted => 'Exempted';

  @override
  String get journalFastingHistory => 'Fasting history';

  @override
  String get journalFastingHistoryEmpty => 'No fasting records yet.';

  @override
  String journalHijriOfficial(String date, String source) {
    return 'Official Hijri date: $date ($source)';
  }

  @override
  String get journalHijriNone => 'No official Hijri date for this day.';

  @override
  String get journalRamadanNoTimetable =>
      'Choose a location to see official Hijri dates. You can still record fasting by date.';

  @override
  String get journalRamadanUnavailable =>
      'The official Hijri calendar is unavailable for this region, so Mihrab cannot tell when Ramadan starts. You can still record fasting by Gregorian date.';

  @override
  String get journalRamadanNone =>
      'The saved official timetable has no Ramadan dates.';

  @override
  String journalRamadanToday(int day, String date) {
    return 'Ramadan, day $day (official $date)';
  }

  @override
  String journalRamadanUpcoming(String first, String last, int count) {
    return 'Official Ramadan dates in your saved timetable: $first to $last ($count days).';
  }

  @override
  String get journalSahurImsak => 'Sahur ends (Imsak)';

  @override
  String get journalSahurFajr => 'Sahur ends (Fajr, Imsak not provided)';

  @override
  String get journalIftar => 'Iftar (Maghrib)';

  @override
  String get countdownLessThanMinute => 'less than a minute';

  @override
  String countdownHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String countdownMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String get hijriCalculatedMarker => 'Calculated';

  @override
  String hijriCalculatedSemantics(String date) {
    return '$date, calculated by AlAdhan (Umm al-Qura), may differ from the official date';
  }

  @override
  String hijriOfficialSemantics(String date) {
    return '$date, official';
  }

  @override
  String get calendarHijriNote =>
      'Small numbers are Hijri days. A leading ≈ means calculated by AlAdhan (Umm al-Qura), which may differ from the official date.';

  @override
  String get headerHijriUnavailable => 'Hijri date unavailable';

  @override
  String headerHijriUnavailableSource(String source) {
    return 'Hijri date unavailable ($source)';
  }

  @override
  String headerSavedChip(String date) {
    return 'Saved $date';
  }

  @override
  String get locationAuto => 'Auto';

  @override
  String get locationNationalShort => 'National';

  @override
  String prayerRakaat(int count) {
    return '$count rakaat';
  }

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsPrayerAlerts => 'Prayer & Alerts';

  @override
  String get settingsTools => 'Tools';

  @override
  String get settingsToolsQibla => 'Qibla compass';

  @override
  String get journalQadaTotal => 'Total outstanding';

  @override
  String get journalQadaTotalNone => 'Nothing outstanding';

  @override
  String journalQadaTotalSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prayers to make up',
      one: '1 prayer to make up',
    );
    return '$_temp0';
  }

  @override
  String get journalFastingToday => 'Fasting record';

  @override
  String get journalRamadanHeading => 'Ramadan';

  @override
  String get journalDailySummaryHint => 'Tap a prayer below to record it.';

  @override
  String get debugSystemStatus => 'System Status';

  @override
  String get debugBackend => 'Backend';

  @override
  String get debugDatabase => 'Database';

  @override
  String get debugOnline => 'Online';

  @override
  String get debugConnected => 'Connected';

  @override
  String get debugUnavailable => 'Unavailable';

  @override
  String get debugRefreshStatus => 'Refresh Status';

  @override
  String get debugRefreshing => 'Refreshing…';

  @override
  String get debugTryAgain => 'Try Again';

  @override
  String get debugCheckFailed => 'Unable to complete the backend check.';

  @override
  String get debugChecking => 'Checking backend status';

  @override
  String get qiblaTurnRight => 'Turn right';

  @override
  String get qiblaTurnLeft => 'Turn left';

  @override
  String get qiblaCalibrate => 'Calibrate compass';

  @override
  String get qiblaHeadingUnavailable => 'Heading unavailable';

  @override
  String get qiblaNorthUpPreview => 'North-up preview';

  @override
  String get qiblaMiniCalibrate => 'Calibrate';

  @override
  String get qiblaCompassAligned => 'Qibla aligned';

  @override
  String get qiblaAccuracyGood => 'Compass accuracy: good';

  @override
  String get qiblaAccuracyFair =>
      'Compass accuracy: fair. Wave your phone in a figure 8 to calibrate.';

  @override
  String get qiblaAccuracyPoor =>
      'Compass accuracy: low. Move away from metal, magnets and electronics, then wave your phone in a figure 8. Alignment is paused.';

  @override
  String journalDailyProgress(int count) {
    return '$count of 5 prayed';
  }

  @override
  String get journalStatusPrayed => 'Prayed';

  @override
  String get journalUndoTitle => 'Remove this record?';

  @override
  String journalUndoBody(String prayer) {
    return '$prayer will go back to not recorded.';
  }

  @override
  String get journalUndoConfirm => 'Remove record';

  @override
  String get journalMarkPrayedHint => 'Double tap to mark as prayed';

  @override
  String get journalUndoHint => 'Double tap to remove this record';

  @override
  String journalFastingSummary(int fasted, int notFasted, int exempted) {
    return 'Fasted $fasted · Did not fast $notFasted · Exempted $exempted';
  }

  @override
  String get journalQadaActionsHeading => 'Add or record';
}
