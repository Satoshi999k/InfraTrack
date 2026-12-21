import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ceb.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('ceb'),
    Locale('ceb', 'PH'),
    Locale('en'),
    Locale('en', 'US'),
    Locale('fil'),
    Locale('fil', 'PH'),
  ];

  /// No description provided for @language.
  ///
  /// In en_US, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In en_US, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @chooseAppLanguage.
  ///
  /// In en_US, this message translates to:
  /// **'Choose the language used in InfraTrack.'**
  String get chooseAppLanguage;

  /// No description provided for @languageEnglishUS.
  ///
  /// In en_US, this message translates to:
  /// **'English (US)'**
  String get languageEnglishUS;

  /// No description provided for @languageTagalog.
  ///
  /// In en_US, this message translates to:
  /// **'Tagalog'**
  String get languageTagalog;

  /// No description provided for @languageCebuano.
  ///
  /// In en_US, this message translates to:
  /// **'Cebuano (Bisaya)'**
  String get languageCebuano;

  /// No description provided for @languageUpdated.
  ///
  /// In en_US, this message translates to:
  /// **'App language updated.'**
  String get languageUpdated;

  /// No description provided for @languageSaveFailed.
  ///
  /// In en_US, this message translates to:
  /// **'Could not save your language preference.'**
  String get languageSaveFailed;

  /// No description provided for @home.
  ///
  /// In en_US, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @map.
  ///
  /// In en_US, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @report.
  ///
  /// In en_US, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @news.
  ///
  /// In en_US, this message translates to:
  /// **'News'**
  String get news;

  /// No description provided for @profile.
  ///
  /// In en_US, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @quickAccess.
  ///
  /// In en_US, this message translates to:
  /// **'QUICK ACCESS'**
  String get quickAccess;

  /// No description provided for @accountSettings.
  ///
  /// In en_US, this message translates to:
  /// **'ACCOUNT SETTINGS'**
  String get accountSettings;

  /// No description provided for @appearance.
  ///
  /// In en_US, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Theme, color, text, and layout'**
  String get appearanceSubtitle;

  /// No description provided for @privacySecurity.
  ///
  /// In en_US, this message translates to:
  /// **'Privacy & security'**
  String get privacySecurity;

  /// No description provided for @privacySecuritySubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Password and account access'**
  String get privacySecuritySubtitle;

  /// No description provided for @appGuide.
  ///
  /// In en_US, this message translates to:
  /// **'APP GUIDE'**
  String get appGuide;

  /// No description provided for @takeTour.
  ///
  /// In en_US, this message translates to:
  /// **'Take a tour'**
  String get takeTour;

  /// No description provided for @takeTourSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'See the main features of InfraTrack'**
  String get takeTourSubtitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Mabuhay, {name}'**
  String welcomeTitle(String name);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Let’s make our community better, together.'**
  String get welcomeSubtitle;

  /// No description provided for @notifications.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @yourOpenReports.
  ///
  /// In en_US, this message translates to:
  /// **'Your open reports'**
  String get yourOpenReports;

  /// No description provided for @communityResolved.
  ///
  /// In en_US, this message translates to:
  /// **'Community resolved'**
  String get communityResolved;

  /// No description provided for @reportsNearYou.
  ///
  /// In en_US, this message translates to:
  /// **'Reports near you'**
  String get reportsNearYou;

  /// No description provided for @allCategories.
  ///
  /// In en_US, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @categoryRoads.
  ///
  /// In en_US, this message translates to:
  /// **'Roads'**
  String get categoryRoads;

  /// No description provided for @categoryPublicBuildings.
  ///
  /// In en_US, this message translates to:
  /// **'Public Buildings'**
  String get categoryPublicBuildings;

  /// No description provided for @categoryDrainage.
  ///
  /// In en_US, this message translates to:
  /// **'Drainage'**
  String get categoryDrainage;

  /// No description provided for @categoryStreetlights.
  ///
  /// In en_US, this message translates to:
  /// **'Streetlights'**
  String get categoryStreetlights;

  /// No description provided for @categoryElectricPoles.
  ///
  /// In en_US, this message translates to:
  /// **'Electric Poles'**
  String get categoryElectricPoles;

  /// No description provided for @reportIssue.
  ///
  /// In en_US, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @addEvidence.
  ///
  /// In en_US, this message translates to:
  /// **'Add evidence'**
  String get addEvidence;

  /// No description provided for @chooseCategory.
  ///
  /// In en_US, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @confirmLocation.
  ///
  /// In en_US, this message translates to:
  /// **'Confirm the location'**
  String get confirmLocation;

  /// No description provided for @describeIssue.
  ///
  /// In en_US, this message translates to:
  /// **'Describe the issue'**
  String get describeIssue;

  /// No description provided for @issueDetailsPrompt.
  ///
  /// In en_US, this message translates to:
  /// **'What needs attention? Add details such as the condition, size, or a nearby landmark.'**
  String get issueDetailsPrompt;

  /// No description provided for @aiAssessment.
  ///
  /// In en_US, this message translates to:
  /// **'AI assessment'**
  String get aiAssessment;

  /// No description provided for @analyzeReport.
  ///
  /// In en_US, this message translates to:
  /// **'Analyze report'**
  String get analyzeReport;

  /// No description provided for @uploadEvidence.
  ///
  /// In en_US, this message translates to:
  /// **'Upload evidence'**
  String get uploadEvidence;

  /// No description provided for @sendReport.
  ///
  /// In en_US, this message translates to:
  /// **'Send report'**
  String get sendReport;

  /// No description provided for @viewMyReports.
  ///
  /// In en_US, this message translates to:
  /// **'View my reports'**
  String get viewMyReports;

  /// No description provided for @done.
  ///
  /// In en_US, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @takePhoto.
  ///
  /// In en_US, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @recordVideo.
  ///
  /// In en_US, this message translates to:
  /// **'Record a video'**
  String get recordVideo;

  /// No description provided for @notNow.
  ///
  /// In en_US, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @mapSearchReports.
  ///
  /// In en_US, this message translates to:
  /// **'Search reports by title or category'**
  String get mapSearchReports;

  /// No description provided for @clearSearch.
  ///
  /// In en_US, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @loadingReports.
  ///
  /// In en_US, this message translates to:
  /// **'Loading reports'**
  String get loadingReports;

  /// No description provided for @zoomIn.
  ///
  /// In en_US, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en_US, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @locateMe.
  ///
  /// In en_US, this message translates to:
  /// **'Locate me'**
  String get locateMe;

  /// No description provided for @retry.
  ///
  /// In en_US, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @seeMap.
  ///
  /// In en_US, this message translates to:
  /// **'See map'**
  String get seeMap;

  /// No description provided for @switchStreetView.
  ///
  /// In en_US, this message translates to:
  /// **'Switch to street view'**
  String get switchStreetView;

  /// No description provided for @switchSatelliteView.
  ///
  /// In en_US, this message translates to:
  /// **'Switch to satellite view'**
  String get switchSatelliteView;

  /// No description provided for @newSubmission.
  ///
  /// In en_US, this message translates to:
  /// **'NEW SUBMISSION'**
  String get newSubmission;

  /// No description provided for @reportHelpSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Help improve Mati City by sharing a clear, accurate report.'**
  String get reportHelpSubtitle;

  /// No description provided for @evidenceDetail.
  ///
  /// In en_US, this message translates to:
  /// **'Optional, but a photo helps the team assess the issue.'**
  String get evidenceDetail;

  /// No description provided for @categoryDetail.
  ///
  /// In en_US, this message translates to:
  /// **'Pick the type that best describes the issue.'**
  String get categoryDetail;

  /// No description provided for @locationDetail.
  ///
  /// In en_US, this message translates to:
  /// **'Your current location helps crews find the issue.'**
  String get locationDetail;

  /// No description provided for @descriptionDetail.
  ///
  /// In en_US, this message translates to:
  /// **'Include what happened and a nearby landmark if possible.'**
  String get descriptionDetail;

  /// No description provided for @assessmentDetail.
  ///
  /// In en_US, this message translates to:
  /// **'An admin reviews the findings and sets the report priority.'**
  String get assessmentDetail;

  /// No description provided for @confirmLocationProgress.
  ///
  /// In en_US, this message translates to:
  /// **'Confirm location'**
  String get confirmLocationProgress;

  /// No description provided for @yourActivity.
  ///
  /// In en_US, this message translates to:
  /// **'YOUR ACTIVITY'**
  String get yourActivity;

  /// No description provided for @accountStatus.
  ///
  /// In en_US, this message translates to:
  /// **'ACCOUNT STATUS'**
  String get accountStatus;

  /// No description provided for @session.
  ///
  /// In en_US, this message translates to:
  /// **'SESSION'**
  String get session;

  /// No description provided for @myReports.
  ///
  /// In en_US, this message translates to:
  /// **'My reports'**
  String get myReports;

  /// No description provided for @reportsCountSummary.
  ///
  /// In en_US, this message translates to:
  /// **'{openCount} open · {resolvedCount} resolved'**
  String reportsCountSummary(int openCount, int resolvedCount);

  /// No description provided for @unreadCount.
  ///
  /// In en_US, this message translates to:
  /// **'{count} unread'**
  String unreadCount(int count);

  /// No description provided for @chatbotAssistant.
  ///
  /// In en_US, this message translates to:
  /// **'Chatbot assistant'**
  String get chatbotAssistant;

  /// No description provided for @chatbotSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Ask about reports and city updates'**
  String get chatbotSubtitle;

  /// No description provided for @chatBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Chat'**
  String get chatBadge;

  /// No description provided for @cityUpdates.
  ///
  /// In en_US, this message translates to:
  /// **'City updates'**
  String get cityUpdates;

  /// No description provided for @reportUpdates.
  ///
  /// In en_US, this message translates to:
  /// **'Report updates'**
  String get reportUpdates;

  /// No description provided for @cityAdvisories.
  ///
  /// In en_US, this message translates to:
  /// **'City advisories'**
  String get cityAdvisories;

  /// No description provided for @comment.
  ///
  /// In en_US, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @readMore.
  ///
  /// In en_US, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @cityAdvisory.
  ///
  /// In en_US, this message translates to:
  /// **'City advisory'**
  String get cityAdvisory;

  /// No description provided for @reply.
  ///
  /// In en_US, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @markAllRead.
  ///
  /// In en_US, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @moreOptions.
  ///
  /// In en_US, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @clearChat.
  ///
  /// In en_US, this message translates to:
  /// **'Clear chat'**
  String get clearChat;

  /// No description provided for @assistantPrompt.
  ///
  /// In en_US, this message translates to:
  /// **'Ask the assistant...'**
  String get assistantPrompt;

  /// No description provided for @sendMessage.
  ///
  /// In en_US, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @noReportsMatchFilter.
  ///
  /// In en_US, this message translates to:
  /// **'No reports match this filter'**
  String get noReportsMatchFilter;

  /// No description provided for @total.
  ///
  /// In en_US, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @open.
  ///
  /// In en_US, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @resolved.
  ///
  /// In en_US, this message translates to:
  /// **'Resolved'**
  String get resolved;

  /// No description provided for @before.
  ///
  /// In en_US, this message translates to:
  /// **'BEFORE'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en_US, this message translates to:
  /// **'AFTER'**
  String get after;

  /// No description provided for @refreshFollowUp.
  ///
  /// In en_US, this message translates to:
  /// **'Refresh follow-up'**
  String get refreshFollowUp;

  /// No description provided for @updatePrompt.
  ///
  /// In en_US, this message translates to:
  /// **'Ask a question or share an update…'**
  String get updatePrompt;

  /// No description provided for @feedbackPrompt.
  ///
  /// In en_US, this message translates to:
  /// **'Tell us what went well or could be better'**
  String get feedbackPrompt;

  /// No description provided for @reported.
  ///
  /// In en_US, this message translates to:
  /// **'Reported'**
  String get reported;

  /// No description provided for @inspected.
  ///
  /// In en_US, this message translates to:
  /// **'Inspected'**
  String get inspected;

  /// No description provided for @inProgress.
  ///
  /// In en_US, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @back.
  ///
  /// In en_US, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancelReply.
  ///
  /// In en_US, this message translates to:
  /// **'Cancel reply'**
  String get cancelReply;

  /// No description provided for @fullLegalName.
  ///
  /// In en_US, this message translates to:
  /// **'Full legal name'**
  String get fullLegalName;

  /// No description provided for @nameHint.
  ///
  /// In en_US, this message translates to:
  /// **'As shown on your ID'**
  String get nameHint;

  /// No description provided for @accountDetails.
  ///
  /// In en_US, this message translates to:
  /// **'ACCOUNT DETAILS'**
  String get accountDetails;

  /// No description provided for @contactDetailsSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Use contact details the city can reach.'**
  String get contactDetailsSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en_US, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @mobileNumber.
  ///
  /// In en_US, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @secureAccount.
  ///
  /// In en_US, this message translates to:
  /// **'SECURE YOUR ACCOUNT'**
  String get secureAccount;

  /// No description provided for @createPasswordSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Create a password only you can access.'**
  String get createPasswordSubtitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en_US, this message translates to:
  /// **'Min. 8 characters'**
  String get passwordHint;

  /// No description provided for @confirmPassword.
  ///
  /// In en_US, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsMatch.
  ///
  /// In en_US, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en_US, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @repeatPasswordHint.
  ///
  /// In en_US, this message translates to:
  /// **'Repeat your password'**
  String get repeatPasswordHint;

  /// No description provided for @searchBarangays.
  ///
  /// In en_US, this message translates to:
  /// **'Search barangays'**
  String get searchBarangays;

  /// No description provided for @idFront.
  ///
  /// In en_US, this message translates to:
  /// **'Front side'**
  String get idFront;

  /// No description provided for @idFrontHint.
  ///
  /// In en_US, this message translates to:
  /// **'Clear, no glare'**
  String get idFrontHint;

  /// No description provided for @idBack.
  ///
  /// In en_US, this message translates to:
  /// **'Back side'**
  String get idBack;

  /// No description provided for @idBackHint.
  ///
  /// In en_US, this message translates to:
  /// **'Required, no glare'**
  String get idBackHint;

  /// No description provided for @appUpdateAvailableTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Update available'**
  String get appUpdateAvailableTitle;

  /// No description provided for @appUpdateMessage.
  ///
  /// In en_US, this message translates to:
  /// **'InfraTrack version {version} is ready.'**
  String appUpdateMessage(String version);

  /// No description provided for @appUpdateReleaseNotesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'What\'s new'**
  String get appUpdateReleaseNotesTitle;

  /// No description provided for @appUpdateNow.
  ///
  /// In en_US, this message translates to:
  /// **'Update now'**
  String get appUpdateNow;

  /// No description provided for @appUpdateLater.
  ///
  /// In en_US, this message translates to:
  /// **'Later'**
  String get appUpdateLater;

  /// No description provided for @appUpdateOpenFailed.
  ///
  /// In en_US, this message translates to:
  /// **'Could not open the APK download link. Try again later.'**
  String get appUpdateOpenFailed;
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
      <String>['ceb', 'en', 'fil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ceb':
      {
        switch (locale.countryCode) {
          case 'PH':
            return AppLocalizationsCebPh();
        }
        break;
      }
    case 'en':
      {
        switch (locale.countryCode) {
          case 'US':
            return AppLocalizationsEnUs();
        }
        break;
      }
    case 'fil':
      {
        switch (locale.countryCode) {
          case 'PH':
            return AppLocalizationsFilPh();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ceb':
      return AppLocalizationsCeb();
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
