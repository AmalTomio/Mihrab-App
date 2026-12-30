import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @tabPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get tabPrayer;

  /// No description provided for @tabNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get tabNearby;

  /// No description provided for @tabTracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tabTracker;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// No description provided for @locationChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get locationChoose;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageFooter.
  ///
  /// In en, this message translates to:
  /// **'The whole app uses this language.'**
  String get languageFooter;

  /// No description provided for @settingsTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settingsTimeFormat;

  /// No description provided for @timeFormatSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get timeFormatSystem;

  /// No description provided for @timeFormat12.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get timeFormat12;

  /// No description provided for @timeFormat24.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get timeFormat24;

  /// No description provided for @timeFormatFooter.
  ///
  /// In en, this message translates to:
  /// **'System follows your iPhone setting.'**
  String get timeFormatFooter;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceFooter.
  ///
  /// In en, this message translates to:
  /// **'System matches your iPhone appearance.'**
  String get appearanceFooter;

  /// No description provided for @appearanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save appearance. Try again.'**
  String get appearanceSaveFailed;

  /// No description provided for @appearanceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load appearance. Choose a setting to save it again.'**
  String get appearanceLoadFailed;

  /// No description provided for @settingsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts and feedback'**
  String get settingsAlerts;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders'**
  String get settingsReminders;

  /// No description provided for @stateOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get stateOn;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stateOff;

  /// No description provided for @settingsLiveActivities.
  ///
  /// In en, this message translates to:
  /// **'Live Activities'**
  String get settingsLiveActivities;

  /// No description provided for @liveActivitiesFooter.
  ///
  /// In en, this message translates to:
  /// **'Shows the next prayer on your Lock Screen during the final hour before it.'**
  String get liveActivitiesFooter;

  /// No description provided for @liveActivitiesUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Live Activities are not available on this device. They need iOS 16.2 or later.'**
  String get liveActivitiesUnsupported;

  /// No description provided for @liveActivitiesBlocked.
  ///
  /// In en, this message translates to:
  /// **'Live Activities are turned off for Mihrab in iOS Settings. Allow them there, then return here.'**
  String get liveActivitiesBlocked;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get settingsHaptics;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get aboutSources;

  /// No description provided for @aboutJakim.
  ///
  /// In en, this message translates to:
  /// **'Malaysia: official JAKIM timetables, provided through Waktu Solat.'**
  String get aboutJakim;

  /// No description provided for @aboutMuis.
  ///
  /// In en, this message translates to:
  /// **'Singapore: MUIS timetable via data.gov.sg, under the Singapore Open Data Licence.'**
  String get aboutMuis;

  /// No description provided for @aboutOsm.
  ///
  /// In en, this message translates to:
  /// **'Nearby places: © OpenStreetMap contributors, available under the ODbL.'**
  String get aboutOsm;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mihrab'**
  String get welcomeTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Closer to every prayer.'**
  String get welcomeTagline;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer times, Qibla and your prayer tracker. No account needed.'**
  String get welcomeBody;

  /// No description provided for @welcomePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your journal stays on this device. There are no analytics and no background location tracking.'**
  String get welcomePrivacy;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Mihrab reads your location only while the app is open, to find your prayer zone. You can also choose it yourself.'**
  String get onboardingLocationBody;

  /// No description provided for @onboardingLocationAuto.
  ///
  /// In en, this message translates to:
  /// **'Use automatic location (recommended)'**
  String get onboardingLocationAuto;

  /// No description provided for @onboardingLocationManual.
  ///
  /// In en, this message translates to:
  /// **'Choose manually'**
  String get onboardingLocationManual;

  /// No description provided for @onboardingLocationWorking.
  ///
  /// In en, this message translates to:
  /// **'Checking location…'**
  String get onboardingLocationWorking;

  /// No description provided for @onboardingLocationDone.
  ///
  /// In en, this message translates to:
  /// **'Prayer location: {name}'**
  String onboardingLocationDone(String name);

  /// No description provided for @onboardingLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access was not allowed, so no prayer location is set. Choose one manually to see prayer times.'**
  String get onboardingLocationDenied;

  /// No description provided for @onboardingLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Mihrab could not confirm your location, so no prayer location is set. Choose one manually.'**
  String get onboardingLocationFailed;

  /// No description provided for @onboardingAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get onboardingAppearanceTitle;

  /// No description provided for @onboardingAppearanceBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how Mihrab looks. You can change this later in Settings.'**
  String get onboardingAppearanceBody;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Mihrab needs notification permission to remind you about prayers. Only the reminders you switch on are sent, and they are scheduled on this device.'**
  String get notificationPermissionBody;

  /// No description provided for @notificationPermissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationPermissionNotNow;

  /// No description provided for @notificationPermissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get notificationPermissionContinue;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @onboardingStepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}, {name}'**
  String onboardingStepSemantics(int current, int total, String name);

  /// No description provided for @stepWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get stepWelcome;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stepLocation;

  /// No description provided for @stepAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get stepAppearance;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get onboardingOpenSettings;

  /// No description provided for @onboardingNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get commonPreviousDay;

  /// No description provided for @commonNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get commonNextDay;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @prayerImsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get prayerImsak;

  /// No description provided for @prayerSyuruk.
  ///
  /// In en, this message translates to:
  /// **'Syuruk'**
  String get prayerSyuruk;

  /// No description provided for @prayerDhuha.
  ///
  /// In en, this message translates to:
  /// **'Dhuha'**
  String get prayerDhuha;

  /// No description provided for @prayerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading schedule…'**
  String get prayerLoading;

  /// No description provided for @prayerChooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose a location'**
  String get prayerChooseLocation;

  /// No description provided for @prayerChooseLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get prayerChooseLocationAction;

  /// No description provided for @prayerUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Timetable unavailable here'**
  String get prayerUnsupported;

  /// No description provided for @prayerScheduleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Schedule unavailable'**
  String get prayerScheduleUnavailable;

  /// No description provided for @prayerTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get prayerTomorrow;

  /// No description provided for @prayerNextUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Next prayer unavailable'**
  String get prayerNextUnavailable;

  /// No description provided for @prayerNoTimetableToday.
  ///
  /// In en, this message translates to:
  /// **'No official timetable is saved for today.'**
  String get prayerNoTimetableToday;

  /// No description provided for @prayerNextDayMissing.
  ///
  /// In en, this message translates to:
  /// **'The next official day is not available yet.'**
  String get prayerNextDayMissing;

  /// No description provided for @prayerCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get prayerCountdown;

  /// No description provided for @prayerCountdownUnavailable.
  ///
  /// In en, this message translates to:
  /// **'unavailable'**
  String get prayerCountdownUnavailable;

  /// No description provided for @prayerNextHeading.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get prayerNextHeading;

  /// No description provided for @prayerDailyHeading.
  ///
  /// In en, this message translates to:
  /// **'Daily prayers'**
  String get prayerDailyHeading;

  /// No description provided for @prayerAdditionalTimes.
  ///
  /// In en, this message translates to:
  /// **'Additional prayer times'**
  String get prayerAdditionalTimes;

  /// No description provided for @prayerOpenCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get prayerOpenCalendar;

  /// No description provided for @prayerTagNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get prayerTagNext;

  /// No description provided for @prayerTagNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get prayerTagNow;

  /// No description provided for @prayerTimeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Time unavailable'**
  String get prayerTimeUnavailable;

  /// No description provided for @prayerSemanticsNext.
  ///
  /// In en, this message translates to:
  /// **'{prayer}, next prayer'**
  String prayerSemanticsNext(String prayer);

  /// No description provided for @prayerSemanticsCurrent.
  ///
  /// In en, this message translates to:
  /// **'{prayer}, current prayer'**
  String prayerSemanticsCurrent(String prayer);

  /// No description provided for @prayerNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get prayerNotProvided;

  /// No description provided for @prayerNotProvidedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Not provided by the official timetable'**
  String get prayerNotProvidedSemantics;

  /// No description provided for @prayerLastThird.
  ///
  /// In en, this message translates to:
  /// **'Last third of the night'**
  String get prayerLastThird;

  /// No description provided for @prayerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get prayerUnavailable;

  /// No description provided for @prayerLastThirdSemantics.
  ///
  /// In en, this message translates to:
  /// **'Unavailable, next day timetable missing'**
  String get prayerLastThirdSemantics;

  /// No description provided for @prayerCalculated.
  ///
  /// In en, this message translates to:
  /// **'Calculated'**
  String get prayerCalculated;

  /// No description provided for @prayerSupplementNote.
  ///
  /// In en, this message translates to:
  /// **'Imsak is a precaution and does not mark the start of fasting. The last third is calculated from Maghrib to the next Fajr.'**
  String get prayerSupplementNote;

  /// No description provided for @prayerSourceSaved.
  ///
  /// In en, this message translates to:
  /// **'{authority} · saved {date}'**
  String prayerSourceSaved(String authority, String date);

  /// No description provided for @prayerStale.
  ///
  /// In en, this message translates to:
  /// **'The provider marked this copy as out of date.'**
  String get prayerStale;

  /// No description provided for @prayerIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The official timetable is incomplete for this year.'**
  String get prayerIncomplete;

  /// No description provided for @prayerNoTimetableDate.
  ///
  /// In en, this message translates to:
  /// **'No official timetable is saved for this date.'**
  String get prayerNoTimetableDate;

  /// No description provided for @prayerShowingSaved.
  ///
  /// In en, this message translates to:
  /// **'{message} Showing the saved timetable.'**
  String prayerShowingSaved(String message);

  /// No description provided for @authorityJakim.
  ///
  /// In en, this message translates to:
  /// **'JAKIM official timetable'**
  String get authorityJakim;

  /// No description provided for @authorityMuis.
  ///
  /// In en, this message translates to:
  /// **'MUIS official timetable'**
  String get authorityMuis;

  /// No description provided for @authorityOther.
  ///
  /// In en, this message translates to:
  /// **'{authority} timetable'**
  String authorityOther(String authority);

  /// No description provided for @issueNotPublished.
  ///
  /// In en, this message translates to:
  /// **'The official timetable for this year is not published yet.'**
  String get issueNotPublished;

  /// No description provided for @issueOffline.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline, so Mihrab could not check for updates.'**
  String get issueOffline;

  /// No description provided for @issueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The timetable service is temporarily unavailable.'**
  String get issueUnavailable;

  /// No description provided for @issueInvalid.
  ///
  /// In en, this message translates to:
  /// **'The timetable update could not be verified and was not used.'**
  String get issueInvalid;

  /// No description provided for @issueStorage.
  ///
  /// In en, this message translates to:
  /// **'The timetable could not be saved on this device.'**
  String get issueStorage;

  /// No description provided for @hijriYearSuffix.
  ///
  /// In en, this message translates to:
  /// **'AH'**
  String get hijriYearSuffix;

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabiʻ al-awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabiʻ al-thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-awwal'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-thani'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Shaʻban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qadah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'No official timetable is saved for this location yet.'**
  String get calendarEmpty;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarDimmedNote.
  ///
  /// In en, this message translates to:
  /// **'Dimmed days have no official timetable saved on this device.'**
  String get calendarDimmedNote;

  /// No description provided for @calendarTodaySemantics.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get calendarTodaySemantics;

  /// No description provided for @calendarNoTimetableSemantics.
  ///
  /// In en, this message translates to:
  /// **'no official timetable'**
  String get calendarNoTimetableSemantics;

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaDirectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Direction unavailable'**
  String get qiblaDirectionUnavailable;

  /// No description provided for @qiblaAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get qiblaAllowLocation;

  /// No description provided for @qiblaGuideOnly.
  ///
  /// In en, this message translates to:
  /// **'A guide only. Confirm the direction with your local mosque if in doubt.'**
  String get qiblaGuideOnly;

  /// No description provided for @qiblaAligned.
  ///
  /// In en, this message translates to:
  /// **'Aligned'**
  String get qiblaAligned;

  /// No description provided for @qiblaLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get qiblaLocating;

  /// No description provided for @qiblaPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Mihrab, so Qibla cannot be calculated.'**
  String get qiblaPermissionDenied;

  /// No description provided for @qiblaPermissionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked. Enable it in iOS Settings > Privacy & Security > Location Services > Mihrab.'**
  String get qiblaPermissionRestricted;

  /// No description provided for @qiblaServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location Services are turned off. Turn them on in iOS Settings.'**
  String get qiblaServicesDisabled;

  /// No description provided for @qiblaPositionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction is undefined or your position is unavailable.'**
  String get qiblaPositionUnavailable;

  /// No description provided for @qiblaApproximate.
  ///
  /// In en, this message translates to:
  /// **'Your location is approximate, so the direction may be slightly off.'**
  String get qiblaApproximate;

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'No compass sensor available on this device, so there is no live arrow.'**
  String get qiblaNoCompass;

  /// No description provided for @qiblaCompassNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'Compass needs location access in iOS Settings.'**
  String get qiblaCompassNeedsLocation;

  /// No description provided for @qiblaCompassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction unavailable'**
  String get qiblaCompassUnavailable;

  /// No description provided for @qiblaCompassCaption.
  ///
  /// In en, this message translates to:
  /// **'Qibla {caption}'**
  String qiblaCompassCaption(String caption);

  /// No description provided for @qiblaCompassAvailable.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction available'**
  String get qiblaCompassAvailable;

  /// No description provided for @qiblaNoDirection.
  ///
  /// In en, this message translates to:
  /// **'No direction'**
  String get qiblaNoDirection;

  /// No description provided for @qiblaHeadingInvalid.
  ///
  /// In en, this message translates to:
  /// **'True north is not available yet, so the live arrow is off. Wave your phone in a figure 8 and keep Location on.'**
  String get qiblaHeadingInvalid;

  /// No description provided for @qiblaOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get qiblaOpenSettings;

  /// No description provided for @qiblaMiniNotLive.
  ///
  /// In en, this message translates to:
  /// **'Not live'**
  String get qiblaMiniNotLive;

  /// No description provided for @prayerLayoutGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid layout'**
  String get prayerLayoutGrid;

  /// No description provided for @prayerLayoutList.
  ///
  /// In en, this message translates to:
  /// **'List layout'**
  String get prayerLayoutList;

  /// No description provided for @prayerRemindersTile.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get prayerRemindersTile;

  /// No description provided for @prayerRemindersSemantics.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders, {state}'**
  String prayerRemindersSemantics(String state);

  /// No description provided for @nearbyLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location'**
  String get nearbyLocating;

  /// No description provided for @nearbySearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for mosques and surau'**
  String get nearbySearching;

  /// No description provided for @nearbyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No mosques or surau found'**
  String get nearbyEmptyTitle;

  /// No description provided for @nearbyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'We searched up to 25 km. OpenStreetMap coverage may be incomplete, so this does not mean none exist.'**
  String get nearbyEmptyBody;

  /// No description provided for @nearbySearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get nearbySearchAgain;

  /// No description provided for @nearbyIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Find mosques and surau near you'**
  String get nearbyIdleTitle;

  /// No description provided for @nearbyIdleBody.
  ///
  /// In en, this message translates to:
  /// **'Your current coordinates are sent once to the Mihrab server and to OpenStreetMap Overpass to find places. Mihrab does not track you in the background.'**
  String get nearbyIdleBody;

  /// No description provided for @nearbySearch.
  ///
  /// In en, this message translates to:
  /// **'Search nearby'**
  String get nearbySearch;

  /// No description provided for @nearbyPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get nearbyPermissionDeniedTitle;

  /// No description provided for @nearbyPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location while using Mihrab to find mosques near you.'**
  String get nearbyPermissionDeniedBody;

  /// No description provided for @nearbyForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Location access is off'**
  String get nearbyForeverTitle;

  /// No description provided for @nearbyForeverBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Location for Mihrab in Settings, then try again.'**
  String get nearbyForeverBody;

  /// No description provided for @nearbyServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Services are off'**
  String get nearbyServicesTitle;

  /// No description provided for @nearbyServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Location Services in Settings, then try again.'**
  String get nearbyServicesBody;

  /// No description provided for @nearbyTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location'**
  String get nearbyTimeoutTitle;

  /// No description provided for @nearbyTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'The device took too long. Try again with a clearer view of the sky.'**
  String get nearbyTimeoutBody;

  /// No description provided for @nearbyUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get nearbyUnavailableTitle;

  /// No description provided for @nearbyUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be read. Try again.'**
  String get nearbyUnavailableBody;

  /// No description provided for @nearbyOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach Mihrab'**
  String get nearbyOfflineTitle;

  /// No description provided for @nearbyOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get nearbyOfflineBody;

  /// No description provided for @nearbyBusyTitle.
  ///
  /// In en, this message translates to:
  /// **'Search temporarily unavailable'**
  String get nearbyBusyTitle;

  /// No description provided for @nearbyBusyBody.
  ///
  /// In en, this message translates to:
  /// **'The map data service is busy. Wait a moment and retry.'**
  String get nearbyBusyBody;

  /// No description provided for @nearbyInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Unexpected server answer'**
  String get nearbyInvalidTitle;

  /// No description provided for @nearbyInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'The server sent data Mihrab cannot read. Try again later.'**
  String get nearbyInvalidBody;

  /// No description provided for @nearbyCountOne.
  ///
  /// In en, this message translates to:
  /// **'{count} place within {radius}'**
  String nearbyCountOne(int count, String radius);

  /// No description provided for @nearbyCountMany.
  ///
  /// In en, this message translates to:
  /// **'{count} places within {radius}'**
  String nearbyCountMany(int count, String radius);

  /// No description provided for @nearbyStraightLineNote.
  ///
  /// In en, this message translates to:
  /// **'Distances are straight-line. Routing unavailable.'**
  String get nearbyStraightLineNote;

  /// No description provided for @nearbyCapped.
  ///
  /// In en, this message translates to:
  /// **' List is capped; more may exist.'**
  String get nearbyCapped;

  /// No description provided for @nearbyApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location is on, so results may be less accurate.'**
  String get nearbyApproximate;

  /// No description provided for @nearbyAttributionSemantics.
  ///
  /// In en, this message translates to:
  /// **'{text}. Opens copyright page.'**
  String nearbyAttributionSemantics(String text);

  /// No description provided for @nearbyMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get nearbyMap;

  /// No description provided for @nearbyList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get nearbyList;

  /// No description provided for @nearbyDragResize.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize results'**
  String get nearbyDragResize;

  /// No description provided for @nearbyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed mosque/surau'**
  String get nearbyUnnamed;

  /// No description provided for @nearbyStraightLine.
  ///
  /// In en, this message translates to:
  /// **'{distance} straight-line'**
  String nearbyStraightLine(String distance);

  /// No description provided for @nearbyDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get nearbyDirections;

  /// No description provided for @nearbyDirectionsTo.
  ///
  /// In en, this message translates to:
  /// **'Directions to {name}'**
  String nearbyDirectionsTo(String name);

  /// No description provided for @nearbyOpenDirectionsIn.
  ///
  /// In en, this message translates to:
  /// **'Open directions in'**
  String get nearbyOpenDirectionsIn;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer location'**
  String get locationTitle;

  /// No description provided for @locationSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected location'**
  String get locationSelected;

  /// No description provided for @locationAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic location'**
  String get locationAutomatic;

  /// No description provided for @locationAutomaticFooter.
  ///
  /// In en, this message translates to:
  /// **'For Malaysia, Mihrab shares your coordinates with Waktu Solat to find your prayer zone.'**
  String get locationAutomaticFooter;

  /// No description provided for @locationUseAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Use automatic location'**
  String get locationUseAutomatic;

  /// No description provided for @locationReplacesManual.
  ///
  /// In en, this message translates to:
  /// **'Replaces your manual choice'**
  String get locationReplacesManual;

  /// No description provided for @locationChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking location…'**
  String get locationChecking;

  /// No description provided for @locationRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh location'**
  String get locationRefresh;

  /// No description provided for @locationChooseManually.
  ///
  /// In en, this message translates to:
  /// **'Choose manually'**
  String get locationChooseManually;

  /// No description provided for @locationMalaysia.
  ///
  /// In en, this message translates to:
  /// **'Malaysia'**
  String get locationMalaysia;

  /// No description provided for @locationPrayerZones.
  ///
  /// In en, this message translates to:
  /// **'Prayer zones'**
  String get locationPrayerZones;

  /// No description provided for @locationSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get locationSingapore;

  /// No description provided for @locationNational.
  ///
  /// In en, this message translates to:
  /// **'National timetable'**
  String get locationNational;

  /// No description provided for @locationMalaysianZones.
  ///
  /// In en, this message translates to:
  /// **'Malaysian prayer zones'**
  String get locationMalaysianZones;

  /// No description provided for @locationLoadingZones.
  ///
  /// In en, this message translates to:
  /// **'Loading prayer zones'**
  String get locationLoadingZones;

  /// No description provided for @locationZonesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prayer zones unavailable'**
  String get locationZonesUnavailable;

  /// No description provided for @locationCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and retry.'**
  String get locationCheckConnection;

  /// No description provided for @locationFindZone.
  ///
  /// In en, this message translates to:
  /// **'Find a zone or area'**
  String get locationFindZone;

  /// No description provided for @locationNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching zones'**
  String get locationNoMatch;

  /// No description provided for @locationMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching zones'**
  String get locationMatching;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get locationUnavailable;

  /// No description provided for @locationLastKnown.
  ///
  /// In en, this message translates to:
  /// **'Last known'**
  String get locationLastKnown;

  /// No description provided for @locationManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get locationManual;

  /// No description provided for @locationChoosePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get locationChoosePrompt;

  /// No description provided for @locationTimetableUnavailableHere.
  ///
  /// In en, this message translates to:
  /// **'Prayer timetable unavailable here'**
  String get locationTimetableUnavailableHere;

  /// No description provided for @issuePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is off. Tap Refresh location to allow it, or choose a prayer location below.'**
  String get issuePermissionDenied;

  /// No description provided for @issuePermissionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Allow location in iOS Settings, or choose a prayer location below.'**
  String get issuePermissionRestricted;

  /// No description provided for @issueServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location Services is off in iOS Settings.'**
  String get issueServicesDisabled;

  /// No description provided for @issuePositionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mihrab couldn’t determine your location. Try again or choose it below.'**
  String get issuePositionUnavailable;

  /// No description provided for @issueAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Mihrab couldn’t confirm your area. Turn on Precise Location or choose your prayer location below.'**
  String get issueAmbiguous;

  /// No description provided for @issueUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Official timetables are available for Malaysia and Singapore.'**
  String get issueUnsupported;

  /// No description provided for @issueLocationOffline.
  ///
  /// In en, this message translates to:
  /// **'Mihrab couldn’t contact the prayer zone service. Check your connection and try again.'**
  String get issueLocationOffline;

  /// No description provided for @issueProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The prayer zone service is temporarily unavailable.'**
  String get issueProviderUnavailable;

  /// No description provided for @issueProviderInvalid.
  ///
  /// In en, this message translates to:
  /// **'The prayer zone service returned an unusable result.'**
  String get issueProviderInvalid;

  /// No description provided for @issueLocationStorage.
  ///
  /// In en, this message translates to:
  /// **'Mihrab couldn’t access the saved prayer location. Try again.'**
  String get issueLocationStorage;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Mihrab, so no reminders will be sent. Open iOS Settings > Notifications > Mihrab and allow notifications.'**
  String get remindersPermissionOff;

  /// No description provided for @remindersWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get remindersWhen;

  /// No description provided for @remindersWhenFooter.
  ///
  /// In en, this message translates to:
  /// **'Applies to the prayers switched on above. Reminders are planned for the next 7 days from your cached official timetable.'**
  String get remindersWhenFooter;

  /// No description provided for @remindersAtTime.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get remindersAtTime;

  /// No description provided for @remindersBefore.
  ///
  /// In en, this message translates to:
  /// **'Before prayer'**
  String get remindersBefore;

  /// No description provided for @remindersMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'Minutes before'**
  String get remindersMinutesBefore;

  /// No description provided for @remindersSound.
  ///
  /// In en, this message translates to:
  /// **'Play sound'**
  String get remindersSound;

  /// No description provided for @remindersFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get remindersFriday;

  /// No description provided for @remindersFridayFooter.
  ///
  /// In en, this message translates to:
  /// **'Reminds you 30 minutes before Dhuhr on Fridays (Jumu\'ah).'**
  String get remindersFridayFooter;

  /// No description provided for @remindersJumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah reminder'**
  String get remindersJumuah;

  /// No description provided for @remindersRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get remindersRamadan;

  /// No description provided for @remindersRamadanFooter.
  ///
  /// In en, this message translates to:
  /// **'Only on days the official calendar marks as Ramadan. Sahur reminds you 30 minutes before Imsak (or Fajr when Imsak is not published); Iftar reminds you at Maghrib.'**
  String get remindersRamadanFooter;

  /// No description provided for @remindersSahur.
  ///
  /// In en, this message translates to:
  /// **'Sahur reminder'**
  String get remindersSahur;

  /// No description provided for @remindersIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar reminder'**
  String get remindersIftar;

  /// No description provided for @remindersKeepUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Keep times up to date'**
  String get remindersKeepUpToDate;

  /// No description provided for @remindersKeepFooter.
  ///
  /// In en, this message translates to:
  /// **'iOS cannot refresh Mihrab while it is closed. Opening the app downloads the latest official times and renews your reminders. These reminders invite you to open it. Delivery timing and sound are decided by iOS and are not guaranteed.'**
  String get remindersKeepFooter;

  /// No description provided for @remindersDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder to open Mihrab'**
  String get remindersDaily;

  /// No description provided for @remindersTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get remindersTime;

  /// No description provided for @remindersWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn before times run out'**
  String get remindersWarn;

  /// No description provided for @notifAtTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer}'**
  String notifAtTimeTitle(String prayer);

  /// No description provided for @notifAtTimeBody.
  ///
  /// In en, this message translates to:
  /// **'It is time for {prayer}.'**
  String notifAtTimeBody(String prayer);

  /// No description provided for @notifBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} soon'**
  String notifBeforeTitle(String prayer);

  /// No description provided for @notifBeforeBody.
  ///
  /// In en, this message translates to:
  /// **'{prayer} is in {minutes} minutes.'**
  String notifBeforeBody(String prayer, int minutes);

  /// No description provided for @notifJumuahTitle.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get notifJumuahTitle;

  /// No description provided for @notifJumuahBody.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah prayer is coming up. Dhuhr is in {minutes} minutes.'**
  String notifJumuahBody(int minutes);

  /// No description provided for @notifRefreshRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times need a refresh'**
  String get notifRefreshRequiredTitle;

  /// No description provided for @notifRefreshRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Open Mihrab to download the latest official prayer times and renew your reminders.'**
  String get notifRefreshRequiredBody;

  /// No description provided for @notifSahurTitle.
  ///
  /// In en, this message translates to:
  /// **'Sahur ends soon'**
  String get notifSahurTitle;

  /// No description provided for @notifSahurBody.
  ///
  /// In en, this message translates to:
  /// **'{label} is in {minutes} minutes.'**
  String notifSahurBody(String label, int minutes);

  /// No description provided for @notifSahurFajrFallback.
  ///
  /// In en, this message translates to:
  /// **'Fajr (Imsak not provided)'**
  String get notifSahurFajrFallback;

  /// No description provided for @notifIftarTitle.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get notifIftarTitle;

  /// No description provided for @notifIftarBody.
  ///
  /// In en, this message translates to:
  /// **'It is time to break your fast (Maghrib).'**
  String get notifIftarBody;

  /// No description provided for @notifDailyRefreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Mihrab'**
  String get notifDailyRefreshTitle;

  /// No description provided for @notifDailyRefreshBody.
  ///
  /// In en, this message translates to:
  /// **'Open Mihrab to refresh prayer times and keep your reminders up to date.'**
  String get notifDailyRefreshBody;

  /// No description provided for @liveAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in 1 hour'**
  String liveAlertTitle(String prayer);

  /// No description provided for @liveStaleLabel.
  ///
  /// In en, this message translates to:
  /// **'{prayer} time'**
  String liveStaleLabel(String prayer);

  /// No description provided for @settingsDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settingsDeveloper;

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Tracker'**
  String get journalTitle;

  /// No description provided for @journalSegmentDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get journalSegmentDaily;

  /// No description provided for @journalSegmentQada.
  ///
  /// In en, this message translates to:
  /// **'Qada'**
  String get journalSegmentQada;

  /// No description provided for @journalSegmentFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get journalSegmentFasting;

  /// No description provided for @journalSegmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Journal section'**
  String get journalSegmentsLabel;

  /// No description provided for @journalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Private to this device. Nothing is uploaded.'**
  String get journalPrivacy;

  /// No description provided for @journalDailyHeading.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get journalDailyHeading;

  /// No description provided for @journalDailyNote.
  ///
  /// In en, this message translates to:
  /// **'Only prayers you mark are recorded. A prayer without a record is not counted as missed.'**
  String get journalDailyNote;

  /// No description provided for @journalRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get journalRecorded;

  /// No description provided for @journalNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get journalNotRecorded;

  /// No description provided for @journalMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get journalMarkDone;

  /// No description provided for @journalUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get journalUndo;

  /// No description provided for @journalRecentHeading.
  ///
  /// In en, this message translates to:
  /// **'Recent records'**
  String get journalRecentHeading;

  /// No description provided for @journalRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get journalRecentEmpty;

  /// No description provided for @journalRecentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 recorded'**
  String journalRecentCount(int count);

  /// No description provided for @journalQadaHeading.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get journalQadaHeading;

  /// No description provided for @journalQadaNote.
  ///
  /// In en, this message translates to:
  /// **'Your own ledger. It is separate from daily records and nothing is added automatically.'**
  String get journalQadaNote;

  /// No description provided for @journalQadaSelect.
  ///
  /// In en, this message translates to:
  /// **'Choose a prayer, then a quantity.'**
  String get journalQadaSelect;

  /// No description provided for @journalQadaOwed.
  ///
  /// In en, this message translates to:
  /// **'Add owed'**
  String get journalQadaOwed;

  /// No description provided for @journalQadaCompleted.
  ///
  /// In en, this message translates to:
  /// **'Record made up'**
  String get journalQadaCompleted;

  /// No description provided for @journalQadaQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get journalQadaQuantity;

  /// No description provided for @journalQadaHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get journalQadaHistory;

  /// No description provided for @journalQadaHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get journalQadaHistoryEmpty;

  /// No description provided for @journalQadaReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get journalQadaReverse;

  /// No description provided for @journalQadaReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get journalQadaReversed;

  /// No description provided for @journalQadaReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get journalQadaReversal;

  /// No description provided for @journalQadaReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this entry?'**
  String get journalQadaReverseTitle;

  /// No description provided for @journalQadaReverseBody.
  ///
  /// In en, this message translates to:
  /// **'A reversal row cancels this entry. It can only be done once and cannot be undone.'**
  String get journalQadaReverseBody;

  /// No description provided for @journalKindOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get journalKindOwed;

  /// No description provided for @journalKindCompleted.
  ///
  /// In en, this message translates to:
  /// **'Made up'**
  String get journalKindCompleted;

  /// No description provided for @journalQuantityDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get journalQuantityDecrease;

  /// No description provided for @journalQuantityIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get journalQuantityIncrease;

  /// No description provided for @journalOutstandingSemantics.
  ///
  /// In en, this message translates to:
  /// **'{prayer}, {count} outstanding'**
  String journalOutstandingSemantics(String prayer, int count);

  /// No description provided for @journalErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found.'**
  String get journalErrNotFound;

  /// No description provided for @journalErrReversalReverse.
  ///
  /// In en, this message translates to:
  /// **'A reversal cannot be reversed.'**
  String get journalErrReversalReverse;

  /// No description provided for @journalErrAlreadyReversed.
  ///
  /// In en, this message translates to:
  /// **'This entry was already reversed.'**
  String get journalErrAlreadyReversed;

  /// No description provided for @journalErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get journalErrGeneric;

  /// No description provided for @journalErrQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity between 1 and {max}.'**
  String journalErrQuantity(String max);

  /// No description provided for @journalErrNegative.
  ///
  /// In en, this message translates to:
  /// **'That would make the outstanding total negative.'**
  String get journalErrNegative;

  /// No description provided for @journalFastingHeading.
  ///
  /// In en, this message translates to:
  /// **'Fasting record'**
  String get journalFastingHeading;

  /// No description provided for @journalFastingNote.
  ///
  /// In en, this message translates to:
  /// **'Choose what you did on this date. Mihrab does not decide whether a fast was required.'**
  String get journalFastingNote;

  /// No description provided for @journalStatusUnrecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get journalStatusUnrecorded;

  /// No description provided for @journalStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Fasted'**
  String get journalStatusCompleted;

  /// No description provided for @journalStatusNotFasted.
  ///
  /// In en, this message translates to:
  /// **'Did not fast'**
  String get journalStatusNotFasted;

  /// No description provided for @journalStatusExempted.
  ///
  /// In en, this message translates to:
  /// **'Exempted'**
  String get journalStatusExempted;

  /// No description provided for @journalFastingHistory.
  ///
  /// In en, this message translates to:
  /// **'Fasting history'**
  String get journalFastingHistory;

  /// No description provided for @journalFastingHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No fasting records yet.'**
  String get journalFastingHistoryEmpty;

  /// No description provided for @journalHijriOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official Hijri date: {date} ({source})'**
  String journalHijriOfficial(String date, String source);

  /// No description provided for @journalHijriNone.
  ///
  /// In en, this message translates to:
  /// **'No official Hijri date for this day.'**
  String get journalHijriNone;

  /// No description provided for @journalRamadanNoTimetable.
  ///
  /// In en, this message translates to:
  /// **'Choose a location to see official Hijri dates. You can still record fasting by date.'**
  String get journalRamadanNoTimetable;

  /// No description provided for @journalRamadanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The official Hijri calendar is unavailable for this region, so Mihrab cannot tell when Ramadan starts. You can still record fasting by Gregorian date.'**
  String get journalRamadanUnavailable;

  /// No description provided for @journalRamadanNone.
  ///
  /// In en, this message translates to:
  /// **'The saved official timetable has no Ramadan dates.'**
  String get journalRamadanNone;

  /// No description provided for @journalRamadanToday.
  ///
  /// In en, this message translates to:
  /// **'Ramadan, day {day} (official {date})'**
  String journalRamadanToday(int day, String date);

  /// No description provided for @journalRamadanUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Official Ramadan dates in your saved timetable: {first} to {last} ({count} days).'**
  String journalRamadanUpcoming(String first, String last, int count);

  /// No description provided for @journalSahurImsak.
  ///
  /// In en, this message translates to:
  /// **'Sahur ends (Imsak)'**
  String get journalSahurImsak;

  /// No description provided for @journalSahurFajr.
  ///
  /// In en, this message translates to:
  /// **'Sahur ends (Fajr, Imsak not provided)'**
  String get journalSahurFajr;

  /// No description provided for @journalIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar (Maghrib)'**
  String get journalIftar;

  /// No description provided for @countdownLessThanMinute.
  ///
  /// In en, this message translates to:
  /// **'less than a minute'**
  String get countdownLessThanMinute;

  /// No description provided for @countdownHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour} other{{count} hours}}'**
  String countdownHours(int count);

  /// No description provided for @countdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute} other{{count} minutes}}'**
  String countdownMinutes(int count);

  /// No description provided for @hijriCalculatedMarker.
  ///
  /// In en, this message translates to:
  /// **'Calculated'**
  String get hijriCalculatedMarker;

  /// No description provided for @hijriCalculatedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}, calculated by AlAdhan (Umm al-Qura), may differ from the official date'**
  String hijriCalculatedSemantics(String date);

  /// No description provided for @hijriOfficialSemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}, official'**
  String hijriOfficialSemantics(String date);

  /// No description provided for @calendarHijriNote.
  ///
  /// In en, this message translates to:
  /// **'Small numbers are Hijri days. A leading ≈ means calculated by AlAdhan (Umm al-Qura), which may differ from the official date.'**
  String get calendarHijriNote;

  /// No description provided for @headerHijriUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hijri date unavailable'**
  String get headerHijriUnavailable;

  /// No description provided for @headerHijriUnavailableSource.
  ///
  /// In en, this message translates to:
  /// **'Hijri date unavailable ({source})'**
  String headerHijriUnavailableSource(String source);

  /// No description provided for @headerSavedChip.
  ///
  /// In en, this message translates to:
  /// **'Saved {date}'**
  String headerSavedChip(String date);

  /// No description provided for @locationAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get locationAuto;

  /// No description provided for @locationNationalShort.
  ///
  /// In en, this message translates to:
  /// **'National'**
  String get locationNationalShort;

  /// No description provided for @prayerRakaat.
  ///
  /// In en, this message translates to:
  /// **'{count} rakaat'**
  String prayerRakaat(int count);

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsPrayerAlerts.
  ///
  /// In en, this message translates to:
  /// **'Prayer & Alerts'**
  String get settingsPrayerAlerts;

  /// No description provided for @settingsTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get settingsTools;

  /// No description provided for @settingsToolsQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla compass'**
  String get settingsToolsQibla;

  /// No description provided for @journalQadaTotal.
  ///
  /// In en, this message translates to:
  /// **'Total outstanding'**
  String get journalQadaTotal;

  /// No description provided for @journalQadaTotalNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing outstanding'**
  String get journalQadaTotalNone;

  /// No description provided for @journalQadaTotalSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 prayer to make up} other{{count} prayers to make up}}'**
  String journalQadaTotalSummary(int count);

  /// No description provided for @journalFastingToday.
  ///
  /// In en, this message translates to:
  /// **'Fasting record'**
  String get journalFastingToday;

  /// No description provided for @journalRamadanHeading.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get journalRamadanHeading;

  /// No description provided for @journalDailySummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a prayer below to record it.'**
  String get journalDailySummaryHint;

  /// No description provided for @debugSystemStatus.
  ///
  /// In en, this message translates to:
  /// **'System Status'**
  String get debugSystemStatus;

  /// No description provided for @debugBackend.
  ///
  /// In en, this message translates to:
  /// **'Backend'**
  String get debugBackend;

  /// No description provided for @debugDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get debugDatabase;

  /// No description provided for @debugOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get debugOnline;

  /// No description provided for @debugConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get debugConnected;

  /// No description provided for @debugUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get debugUnavailable;

  /// No description provided for @debugRefreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get debugRefreshStatus;

  /// No description provided for @debugRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing…'**
  String get debugRefreshing;

  /// No description provided for @debugTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get debugTryAgain;

  /// No description provided for @debugCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete the backend check.'**
  String get debugCheckFailed;

  /// No description provided for @debugChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking backend status'**
  String get debugChecking;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get qiblaTurnRight;

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get qiblaTurnLeft;

  /// No description provided for @qiblaCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate compass'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaHeadingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Heading unavailable'**
  String get qiblaHeadingUnavailable;

  /// No description provided for @qiblaNorthUpPreview.
  ///
  /// In en, this message translates to:
  /// **'North-up preview'**
  String get qiblaNorthUpPreview;

  /// No description provided for @qiblaMiniCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate'**
  String get qiblaMiniCalibrate;

  /// No description provided for @qiblaCompassAligned.
  ///
  /// In en, this message translates to:
  /// **'Qibla aligned'**
  String get qiblaCompassAligned;

  /// No description provided for @qiblaAccuracyGood.
  ///
  /// In en, this message translates to:
  /// **'Compass accuracy: good'**
  String get qiblaAccuracyGood;

  /// No description provided for @qiblaAccuracyFair.
  ///
  /// In en, this message translates to:
  /// **'Compass accuracy: fair. Wave your phone in a figure 8 to calibrate.'**
  String get qiblaAccuracyFair;

  /// No description provided for @qiblaAccuracyPoor.
  ///
  /// In en, this message translates to:
  /// **'Compass accuracy: low. Move away from metal, magnets and electronics, then wave your phone in a figure 8. Alignment is paused.'**
  String get qiblaAccuracyPoor;

  /// No description provided for @journalDailyProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 prayed'**
  String journalDailyProgress(int count);

  /// No description provided for @journalStatusPrayed.
  ///
  /// In en, this message translates to:
  /// **'Prayed'**
  String get journalStatusPrayed;

  /// No description provided for @journalUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this record?'**
  String get journalUndoTitle;

  /// No description provided for @journalUndoBody.
  ///
  /// In en, this message translates to:
  /// **'{prayer} will go back to not recorded.'**
  String journalUndoBody(String prayer);

  /// No description provided for @journalUndoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove record'**
  String get journalUndoConfirm;

  /// No description provided for @journalMarkPrayedHint.
  ///
  /// In en, this message translates to:
  /// **'Double tap to mark as prayed'**
  String get journalMarkPrayedHint;

  /// No description provided for @journalUndoHint.
  ///
  /// In en, this message translates to:
  /// **'Double tap to remove this record'**
  String get journalUndoHint;

  /// No description provided for @journalFastingSummary.
  ///
  /// In en, this message translates to:
  /// **'Fasted {fasted} · Did not fast {notFasted} · Exempted {exempted}'**
  String journalFastingSummary(int fasted, int notFasted, int exempted);

  /// No description provided for @journalQadaActionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Add or record'**
  String get journalQadaActionsHeading;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
