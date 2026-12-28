import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated_localizations/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt')
  ];

  /// appTitle
  ///
  /// In en, this message translates to:
  /// **'Wiggle'**
  String get appTitle;

  /// appDescription
  ///
  /// In en, this message translates to:
  /// **'Move more, without thinking about it. Anti-sedentary reminders and micro-exercises.'**
  String get appDescription;

  /// home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// exercise
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// stats
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats;

  /// settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// startExercise
  ///
  /// In en, this message translates to:
  /// **'Start Exercise'**
  String get startExercise;

  /// skipExercise
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipExercise;

  /// completeExercise
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeExercise;

  /// moveMore
  ///
  /// In en, this message translates to:
  /// **'Move more'**
  String get moveMore;

  /// setReminder
  ///
  /// In en, this message translates to:
  /// **'Set Reminder'**
  String get setReminder;

  /// reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// english
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// spanish
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// french
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// german
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// italian
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// portuguese
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// welcome
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// getStarted
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// dailyReminders
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get dailyReminders;

  /// discreetMode
  ///
  /// In en, this message translates to:
  /// **'Discreet Mode'**
  String get discreetMode;

  /// stepsToday
  ///
  /// In en, this message translates to:
  /// **'Steps Today'**
  String get stepsToday;

  /// totalSteps
  ///
  /// In en, this message translates to:
  /// **'Total Steps'**
  String get totalSteps;

  /// averageSteps
  ///
  /// In en, this message translates to:
  /// **'Average Steps'**
  String get averageSteps;

  /// weeklyStats
  ///
  /// In en, this message translates to:
  /// **'Weekly Statistics'**
  String get weeklyStats;

  /// about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// feedback
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get feedback;

  /// privacyPolicy
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the privacy policy. Please try again later.'**
  String get privacyPolicyOpenError;

  /// noExercisesAvailable
  ///
  /// In en, this message translates to:
  /// **'No exercises available'**
  String get noExercisesAvailable;

  /// congratulations
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// exerciseCompleted
  ///
  /// In en, this message translates to:
  /// **'Exercise completed successfully'**
  String get exerciseCompleted;

  /// keepMoving
  ///
  /// In en, this message translates to:
  /// **'Keep moving!'**
  String get keepMoving;

  /// notificationTitle
  ///
  /// In en, this message translates to:
  /// **'Time to move!'**
  String get notificationTitle;

  /// notificationBody
  ///
  /// In en, this message translates to:
  /// **'Let\'s do a quick exercise together'**
  String get notificationBody;

  /// notifyAfter
  ///
  /// In en, this message translates to:
  /// **'Notify me after...'**
  String get notifyAfter;

  /// resetAfterSteps
  ///
  /// In en, this message translates to:
  /// **'Reset after how many steps?'**
  String get resetAfterSteps;

  /// workingHours
  ///
  /// In en, this message translates to:
  /// **'Working Hours Schedule'**
  String get workingHours;

  /// remindersOnlyDuringSchedule
  ///
  /// In en, this message translates to:
  /// **'Reminders only arrive during this time period.'**
  String get remindersOnlyDuringSchedule;

  /// activateToLimitReminders
  ///
  /// In en, this message translates to:
  /// **'Enable to limit reminders to your work hours.'**
  String get activateToLimitReminders;

  /// start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// end
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// activeDays
  ///
  /// In en, this message translates to:
  /// **'Active Days'**
  String get activeDays;

  /// discreetExercisesOnly
  ///
  /// In en, this message translates to:
  /// **'Discreet exercises only 🤫'**
  String get discreetExercisesOnly;

  /// discreetModeDescription
  ///
  /// In en, this message translates to:
  /// **'Perfect for the office: nothing flashy.'**
  String get discreetModeDescription;

  /// forMaximumReliability
  ///
  /// In en, this message translates to:
  /// **'For maximum reliability'**
  String get forMaximumReliability;

  /// allowPermissions
  ///
  /// In en, this message translates to:
  /// **'Allow Wiggle to ignore battery optimization and keep activity access enabled. On iPhone, keep the app running in the background.'**
  String get allowPermissions;

  /// checkPermissions
  ///
  /// In en, this message translates to:
  /// **'Check permissions'**
  String get checkPermissions;

  /// unableToStartMonitoring
  ///
  /// In en, this message translates to:
  /// **'Unable to start monitoring. Please check permissions.'**
  String get unableToStartMonitoring;

  /// monitoring
  ///
  /// In en, this message translates to:
  /// **'Monitoring'**
  String get monitoring;

  /// enabled
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// disabled
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// minutes
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// steps
  ///
  /// In en, this message translates to:
  /// **'steps'**
  String get steps;

  /// switchMonitoring
  ///
  /// In en, this message translates to:
  /// **'Activity Monitoring'**
  String get switchMonitoring;

  /// quickExercise
  ///
  /// In en, this message translates to:
  /// **'Quick Exercise'**
  String get quickExercise;

  /// progress
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// exercises
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// letsGo
  ///
  /// In en, this message translates to:
  /// **'LET\'S GO 🔥'**
  String get letsGo;

  /// holdOn
  ///
  /// In en, this message translates to:
  /// **'Hang in there, almost done! 💪'**
  String get holdOn;

  /// wellDone
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get wellDone;

  /// earnedBreak
  ///
  /// In en, this message translates to:
  /// **'You earned +1 break. Your body thanks you 🙌'**
  String get earnedBreak;

  /// finish
  ///
  /// In en, this message translates to:
  /// **'FINISH'**
  String get finish;

  /// all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// myProgress
  ///
  /// In en, this message translates to:
  /// **'My Progress'**
  String get myProgress;

  /// level
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// maxLevelReached
  ///
  /// In en, this message translates to:
  /// **'Max level reached, legend!'**
  String get maxLevelReached;

  /// badges
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// justMoved
  ///
  /// In en, this message translates to:
  /// **'You just moved, great!'**
  String get justMoved;

  /// badgeUnlocked
  ///
  /// In en, this message translates to:
  /// **'Badge unlocked'**
  String get badgeUnlocked;

  /// great
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get great;

  /// surpriseExercise
  ///
  /// In en, this message translates to:
  /// **'SURPRISE EXERCISE'**
  String get surpriseExercise;

  /// chooseExercise
  ///
  /// In en, this message translates to:
  /// **'CHOOSE AN EXERCISE'**
  String get chooseExercise;

  /// wantToMoveNow
  ///
  /// In en, this message translates to:
  /// **'Want to move now?'**
  String get wantToMoveNow;

  /// daysStreak
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get daysStreak;

  /// totalBreaks
  ///
  /// In en, this message translates to:
  /// **'total breaks'**
  String get totalBreaks;

  /// monitoringActive
  ///
  /// In en, this message translates to:
  /// **'Monitoring active'**
  String get monitoringActive;

  /// monitoringPaused
  ///
  /// In en, this message translates to:
  /// **'Monitoring paused'**
  String get monitoringPaused;

  /// monitoringOnDesc
  ///
  /// In en, this message translates to:
  /// **'We\'ll alert you if you stay still too long.'**
  String get monitoringOnDesc;

  /// monitoringOffDesc
  ///
  /// In en, this message translates to:
  /// **'Enable to receive reminders.'**
  String get monitoringOffDesc;

  /// unlockedCount
  ///
  /// In en, this message translates to:
  /// **'unlocked'**
  String get unlockedCount;

  /// breaksToNextLevel
  ///
  /// In en, this message translates to:
  /// **'breaks to next level'**
  String get breaksToNextLevel;

  /// systemDefault
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemDefault;

  /// letsGoButton
  ///
  /// In en, this message translates to:
  /// **'LET\'S GO 🔥'**
  String get letsGoButton;

  /// nextButton
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get nextButton;

  /// levelLabel
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// seriesDays
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get seriesDays;

  /// quickMovePrompt
  ///
  /// In en, this message translates to:
  /// **'Want to move now?'**
  String get quickMovePrompt;

  /// monitoringActiveDescription
  ///
  /// In en, this message translates to:
  /// **'We\'ll alert you if you stay still too long.'**
  String get monitoringActiveDescription;

  /// monitoringPausedDescription
  ///
  /// In en, this message translates to:
  /// **'Enable to receive reminders.'**
  String get monitoringPausedDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
