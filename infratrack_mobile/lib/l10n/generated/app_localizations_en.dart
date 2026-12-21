// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get chooseAppLanguage => 'Choose the language used in InfraTrack.';

  @override
  String get languageEnglishUS => 'English (US)';

  @override
  String get languageTagalog => 'Tagalog';

  @override
  String get languageCebuano => 'Cebuano (Bisaya)';

  @override
  String get languageUpdated => 'App language updated.';

  @override
  String get languageSaveFailed => 'Could not save your language preference.';

  @override
  String get home => 'Home';

  @override
  String get map => 'Map';

  @override
  String get report => 'Report';

  @override
  String get news => 'News';

  @override
  String get profile => 'Profile';

  @override
  String get quickAccess => 'QUICK ACCESS';

  @override
  String get accountSettings => 'ACCOUNT SETTINGS';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Theme, color, text, and layout';

  @override
  String get privacySecurity => 'Privacy & security';

  @override
  String get privacySecuritySubtitle => 'Password and account access';

  @override
  String get appGuide => 'APP GUIDE';

  @override
  String get takeTour => 'Take a tour';

  @override
  String get takeTourSubtitle => 'See the main features of InfraTrack';

  @override
  String welcomeTitle(String name) {
    return 'Mabuhay, $name';
  }

  @override
  String get welcomeSubtitle => 'Let’s make our community better, together.';

  @override
  String get notifications => 'Notifications';

  @override
  String get yourOpenReports => 'Your open reports';

  @override
  String get communityResolved => 'Community resolved';

  @override
  String get reportsNearYou => 'Reports near you';

  @override
  String get allCategories => 'All';

  @override
  String get categoryRoads => 'Roads';

  @override
  String get categoryPublicBuildings => 'Public Buildings';

  @override
  String get categoryDrainage => 'Drainage';

  @override
  String get categoryStreetlights => 'Streetlights';

  @override
  String get categoryElectricPoles => 'Electric Poles';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get addEvidence => 'Add evidence';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get confirmLocation => 'Confirm the location';

  @override
  String get describeIssue => 'Describe the issue';

  @override
  String get issueDetailsPrompt =>
      'What needs attention? Add details such as the condition, size, or a nearby landmark.';

  @override
  String get aiAssessment => 'AI assessment';

  @override
  String get analyzeReport => 'Analyze report';

  @override
  String get uploadEvidence => 'Upload evidence';

  @override
  String get sendReport => 'Send report';

  @override
  String get viewMyReports => 'View my reports';

  @override
  String get done => 'Done';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get recordVideo => 'Record a video';

  @override
  String get notNow => 'Not now';

  @override
  String get mapSearchReports => 'Search reports by title or category';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get loadingReports => 'Loading reports';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get locateMe => 'Locate me';

  @override
  String get retry => 'Retry';

  @override
  String get seeMap => 'See map';

  @override
  String get switchStreetView => 'Switch to street view';

  @override
  String get switchSatelliteView => 'Switch to satellite view';

  @override
  String get newSubmission => 'NEW SUBMISSION';

  @override
  String get reportHelpSubtitle =>
      'Help improve Mati City by sharing a clear, accurate report.';

  @override
  String get evidenceDetail =>
      'Optional, but a photo helps the team assess the issue.';

  @override
  String get categoryDetail => 'Pick the type that best describes the issue.';

  @override
  String get locationDetail =>
      'Your current location helps crews find the issue.';

  @override
  String get descriptionDetail =>
      'Include what happened and a nearby landmark if possible.';

  @override
  String get assessmentDetail =>
      'An admin reviews the findings and sets the report priority.';

  @override
  String get confirmLocationProgress => 'Confirm location';

  @override
  String get yourActivity => 'YOUR ACTIVITY';

  @override
  String get accountStatus => 'ACCOUNT STATUS';

  @override
  String get session => 'SESSION';

  @override
  String get myReports => 'My reports';

  @override
  String reportsCountSummary(int openCount, int resolvedCount) {
    return '$openCount open · $resolvedCount resolved';
  }

  @override
  String unreadCount(int count) {
    return '$count unread';
  }

  @override
  String get chatbotAssistant => 'Chatbot assistant';

  @override
  String get chatbotSubtitle => 'Ask about reports and city updates';

  @override
  String get chatBadge => 'Chat';

  @override
  String get cityUpdates => 'City updates';

  @override
  String get reportUpdates => 'Report updates';

  @override
  String get cityAdvisories => 'City advisories';

  @override
  String get comment => 'Comment';

  @override
  String get readMore => 'Read more';

  @override
  String get cityAdvisory => 'City advisory';

  @override
  String get reply => 'Reply';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get moreOptions => 'More options';

  @override
  String get clearChat => 'Clear chat';

  @override
  String get assistantPrompt => 'Ask the assistant...';

  @override
  String get sendMessage => 'Send message';

  @override
  String get noReportsMatchFilter => 'No reports match this filter';

  @override
  String get total => 'Total';

  @override
  String get open => 'Open';

  @override
  String get resolved => 'Resolved';

  @override
  String get before => 'BEFORE';

  @override
  String get after => 'AFTER';

  @override
  String get refreshFollowUp => 'Refresh follow-up';

  @override
  String get updatePrompt => 'Ask a question or share an update…';

  @override
  String get feedbackPrompt => 'Tell us what went well or could be better';

  @override
  String get reported => 'Reported';

  @override
  String get inspected => 'Inspected';

  @override
  String get inProgress => 'In progress';

  @override
  String get back => 'Back';

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get fullLegalName => 'Full legal name';

  @override
  String get nameHint => 'As shown on your ID';

  @override
  String get accountDetails => 'ACCOUNT DETAILS';

  @override
  String get contactDetailsSubtitle =>
      'Use contact details the city can reach.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get secureAccount => 'SECURE YOUR ACCOUNT';

  @override
  String get createPasswordSubtitle => 'Create a password only you can access.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Min. 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsMatch => 'Passwords match';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get repeatPasswordHint => 'Repeat your password';

  @override
  String get searchBarangays => 'Search barangays';

  @override
  String get idFront => 'Front side';

  @override
  String get idFrontHint => 'Clear, no glare';

  @override
  String get idBack => 'Back side';

  @override
  String get idBackHint => 'Required, no glare';

  @override
  String get appUpdateAvailableTitle => 'Update available';

  @override
  String appUpdateMessage(String version) {
    return 'InfraTrack version $version is ready.';
  }

  @override
  String get appUpdateReleaseNotesTitle => 'What\'s new';

  @override
  String get appUpdateNow => 'Update now';

  @override
  String get appUpdateLater => 'Later';

  @override
  String get appUpdateOpenFailed =>
      'Could not open the APK download link. Try again later.';
}

/// The translations for English, as used in the United States (`en_US`).
class AppLocalizationsEnUs extends AppLocalizationsEn {
  AppLocalizationsEnUs() : super('en_US');

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get chooseAppLanguage => 'Choose the language used in InfraTrack.';

  @override
  String get languageEnglishUS => 'English (US)';

  @override
  String get languageTagalog => 'Tagalog';

  @override
  String get languageCebuano => 'Cebuano (Bisaya)';

  @override
  String get languageUpdated => 'App language updated.';

  @override
  String get languageSaveFailed => 'Could not save your language preference.';

  @override
  String get home => 'Home';

  @override
  String get map => 'Map';

  @override
  String get report => 'Report';

  @override
  String get news => 'News';

  @override
  String get profile => 'Profile';

  @override
  String get quickAccess => 'QUICK ACCESS';

  @override
  String get accountSettings => 'ACCOUNT SETTINGS';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Theme, color, text, and layout';

  @override
  String get privacySecurity => 'Privacy & security';

  @override
  String get privacySecuritySubtitle => 'Password and account access';

  @override
  String get appGuide => 'APP GUIDE';

  @override
  String get takeTour => 'Take a tour';

  @override
  String get takeTourSubtitle => 'See the main features of InfraTrack';

  @override
  String welcomeTitle(String name) {
    return 'Mabuhay, $name';
  }

  @override
  String get welcomeSubtitle => 'Let’s make our community better, together.';

  @override
  String get notifications => 'Notifications';

  @override
  String get yourOpenReports => 'Your open reports';

  @override
  String get communityResolved => 'Community resolved';

  @override
  String get reportsNearYou => 'Reports near you';

  @override
  String get allCategories => 'All';

  @override
  String get categoryRoads => 'Roads';

  @override
  String get categoryPublicBuildings => 'Public Buildings';

  @override
  String get categoryDrainage => 'Drainage';

  @override
  String get categoryStreetlights => 'Streetlights';

  @override
  String get categoryElectricPoles => 'Electric Poles';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get addEvidence => 'Add evidence';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get confirmLocation => 'Confirm the location';

  @override
  String get describeIssue => 'Describe the issue';

  @override
  String get issueDetailsPrompt =>
      'What needs attention? Add details such as the condition, size, or a nearby landmark.';

  @override
  String get aiAssessment => 'AI assessment';

  @override
  String get analyzeReport => 'Analyze report';

  @override
  String get uploadEvidence => 'Upload evidence';

  @override
  String get sendReport => 'Send report';

  @override
  String get viewMyReports => 'View my reports';

  @override
  String get done => 'Done';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get recordVideo => 'Record a video';

  @override
  String get notNow => 'Not now';

  @override
  String get mapSearchReports => 'Search reports by title or category';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get loadingReports => 'Loading reports';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get locateMe => 'Locate me';

  @override
  String get retry => 'Retry';

  @override
  String get seeMap => 'See map';

  @override
  String get switchStreetView => 'Switch to street view';

  @override
  String get switchSatelliteView => 'Switch to satellite view';

  @override
  String get newSubmission => 'NEW SUBMISSION';

  @override
  String get reportHelpSubtitle =>
      'Help improve Mati City by sharing a clear, accurate report.';

  @override
  String get evidenceDetail =>
      'Optional, but a photo helps the team assess the issue.';

  @override
  String get categoryDetail => 'Pick the type that best describes the issue.';

  @override
  String get locationDetail =>
      'Your current location helps crews find the issue.';

  @override
  String get descriptionDetail =>
      'Include what happened and a nearby landmark if possible.';

  @override
  String get assessmentDetail =>
      'An admin reviews the findings and sets the report priority.';

  @override
  String get confirmLocationProgress => 'Confirm location';

  @override
  String get yourActivity => 'YOUR ACTIVITY';

  @override
  String get accountStatus => 'ACCOUNT STATUS';

  @override
  String get session => 'SESSION';

  @override
  String get myReports => 'My reports';

  @override
  String reportsCountSummary(int openCount, int resolvedCount) {
    return '$openCount open · $resolvedCount resolved';
  }

  @override
  String unreadCount(int count) {
    return '$count unread';
  }

  @override
  String get chatbotAssistant => 'Chatbot assistant';

  @override
  String get chatbotSubtitle => 'Ask about reports and city updates';

  @override
  String get chatBadge => 'Chat';

  @override
  String get cityUpdates => 'City updates';

  @override
  String get reportUpdates => 'Report updates';

  @override
  String get cityAdvisories => 'City advisories';

  @override
  String get comment => 'Comment';

  @override
  String get readMore => 'Read more';

  @override
  String get cityAdvisory => 'City advisory';

  @override
  String get reply => 'Reply';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get moreOptions => 'More options';

  @override
  String get clearChat => 'Clear chat';

  @override
  String get assistantPrompt => 'Ask the assistant...';

  @override
  String get sendMessage => 'Send message';

  @override
  String get noReportsMatchFilter => 'No reports match this filter';

  @override
  String get total => 'Total';

  @override
  String get open => 'Open';

  @override
  String get resolved => 'Resolved';

  @override
  String get before => 'BEFORE';

  @override
  String get after => 'AFTER';

  @override
  String get refreshFollowUp => 'Refresh follow-up';

  @override
  String get updatePrompt => 'Ask a question or share an update…';

  @override
  String get feedbackPrompt => 'Tell us what went well or could be better';

  @override
  String get reported => 'Reported';

  @override
  String get inspected => 'Inspected';

  @override
  String get inProgress => 'In progress';

  @override
  String get back => 'Back';

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get fullLegalName => 'Full legal name';

  @override
  String get nameHint => 'As shown on your ID';

  @override
  String get accountDetails => 'ACCOUNT DETAILS';

  @override
  String get contactDetailsSubtitle =>
      'Use contact details the city can reach.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get secureAccount => 'SECURE YOUR ACCOUNT';

  @override
  String get createPasswordSubtitle => 'Create a password only you can access.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Min. 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsMatch => 'Passwords match';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get repeatPasswordHint => 'Repeat your password';

  @override
  String get searchBarangays => 'Search barangays';

  @override
  String get idFront => 'Front side';

  @override
  String get idFrontHint => 'Clear, no glare';

  @override
  String get idBack => 'Back side';

  @override
  String get idBackHint => 'Required, no glare';

  @override
  String get appUpdateAvailableTitle => 'Update available';

  @override
  String appUpdateMessage(String version) {
    return 'InfraTrack version $version is ready.';
  }

  @override
  String get appUpdateReleaseNotesTitle => 'What\'s new';

  @override
  String get appUpdateNow => 'Update now';

  @override
  String get appUpdateLater => 'Later';

  @override
  String get appUpdateOpenFailed =>
      'Could not open the APK download link. Try again later.';
}
