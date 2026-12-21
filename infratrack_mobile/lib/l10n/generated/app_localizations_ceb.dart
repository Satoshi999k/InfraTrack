// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Cebuano (`ceb`).
class AppLocalizationsCeb extends AppLocalizations {
  AppLocalizationsCeb([String locale = 'ceb']) : super(locale);

  @override
  String get language => 'Pinulongan';

  @override
  String get appLanguage => 'Pinulongan sa app';

  @override
  String get chooseAppLanguage =>
      'Pilia ang pinulongan nga gamiton sa InfraTrack.';

  @override
  String get languageEnglishUS => 'English (US)';

  @override
  String get languageTagalog => 'Tagalog';

  @override
  String get languageCebuano => 'Cebuano (Bisaya)';

  @override
  String get languageUpdated => 'Gi-update ang pinulongan sa app.';

  @override
  String get languageSaveFailed => 'Dili ma-save ang gipiling pinulongan.';

  @override
  String get home => 'Balay';

  @override
  String get map => 'Mapa';

  @override
  String get report => 'Ireport';

  @override
  String get news => 'Balita';

  @override
  String get profile => 'Profile';

  @override
  String get quickAccess => 'DALI NGA ADTUAN';

  @override
  String get accountSettings => 'MGA SETTING SA ACCOUNT';

  @override
  String get appearance => 'Hitsura';

  @override
  String get appearanceSubtitle => 'Tema, kolor, teksto, ug porma';

  @override
  String get privacySecurity => 'Pribasiya ug seguridad';

  @override
  String get privacySecuritySubtitle => 'Password ug pag-access sa account';

  @override
  String get appGuide => 'GIYA SA APP';

  @override
  String get takeTour => 'Tan-awa ang giya';

  @override
  String get takeTourSubtitle => 'Ilha ang mga nag-unang feature sa InfraTrack';

  @override
  String welcomeTitle(String name) {
    return 'Mabuhay, $name';
  }

  @override
  String get welcomeSubtitle => 'Atong pauswagon ang atong komunidad, dungan.';

  @override
  String get notifications => 'Mga pahibalo';

  @override
  String get yourOpenReports => 'Imong mga bukas nga report';

  @override
  String get communityResolved => 'Mga report nga nasulbad sa komunidad';

  @override
  String get reportsNearYou => 'Mga report duol kanimo';

  @override
  String get allCategories => 'Tanan';

  @override
  String get categoryRoads => 'Mga dalan';

  @override
  String get categoryPublicBuildings => 'Mga publikong bilding';

  @override
  String get categoryDrainage => 'Agianan sa tubig';

  @override
  String get categoryStreetlights => 'Mga suga sa dalan';

  @override
  String get categoryElectricPoles => 'Mga poste sa kuryente';

  @override
  String get reportIssue => 'Isumbong ang problema';

  @override
  String get addEvidence => 'Idugang ang ebidensya';

  @override
  String get chooseCategory => 'Pilia ang kategoriya';

  @override
  String get confirmLocation => 'Kumpirmaha ang lokasyon';

  @override
  String get describeIssue => 'Ihulagway ang problema';

  @override
  String get issueDetailsPrompt =>
      'Unsa ang angay ayohon? Idugang ang detalye sama sa kahimtang, gidak-on, o duol nga timaan.';

  @override
  String get aiAssessment => 'Pagsusi sa AI';

  @override
  String get analyzeReport => 'Susiha ang report';

  @override
  String get uploadEvidence => 'I-upload ang ebidensya';

  @override
  String get sendReport => 'Ipadala ang report';

  @override
  String get viewMyReports => 'Tan-awa ang akong mga report';

  @override
  String get done => 'Nahuman';

  @override
  String get takePhoto => 'Pagkuha og litrato';

  @override
  String get recordVideo => 'Pagrekord og video';

  @override
  String get notNow => 'Dili karon';

  @override
  String get mapSearchReports =>
      'Pangitaa ang mga report sa titulo o kategoriya';

  @override
  String get clearSearch => 'Hawani ang pagpangita';

  @override
  String get loadingReports => 'Nagkarga sa mga report';

  @override
  String get zoomIn => 'Padak-a';

  @override
  String get zoomOut => 'Gamay-a';

  @override
  String get locateMe => 'Pangitaa ang akong lokasyon';

  @override
  String get retry => 'Sulayi pag-usab';

  @override
  String get seeMap => 'Tan-awa ang mapa';

  @override
  String get switchStreetView => 'Balhin sa mapa sa dalan';

  @override
  String get switchSatelliteView => 'Balhin sa satellite view';

  @override
  String get newSubmission => 'BAG-ONG REPORT';

  @override
  String get reportHelpSubtitle =>
      'Tabangi ang pagpaayo sa Mati City pinaagi sa klaro ug tukmang report.';

  @override
  String get evidenceDetail =>
      'Opsyonal, pero makatabang ang litrato sa team sa pagsusi sa problema.';

  @override
  String get categoryDetail => 'Pilia ang matang nga labing haom sa problema.';

  @override
  String get locationDetail =>
      'Makatabang ang imong lokasyon aron makit-an sa mga crew ang problema.';

  @override
  String get descriptionDetail =>
      'Iapil ang nahitabo ug duol nga timaan kon mahimo.';

  @override
  String get assessmentDetail =>
      'Susihon sa admin ang mga detalye ug magtakda sa prayoridad sa report.';

  @override
  String get confirmLocationProgress => 'Kumpirmaha ang lokasyon';

  @override
  String get yourActivity => 'IMONG MGA KALIHOKAN';

  @override
  String get accountStatus => 'KAHIMTANG SA ACCOUNT';

  @override
  String get session => 'SESSION';

  @override
  String get myReports => 'Akong mga report';

  @override
  String reportsCountSummary(int openCount, int resolvedCount) {
    return '$openCount bukas · $resolvedCount nasulbad';
  }

  @override
  String unreadCount(int count) {
    return '$count wala pa mabasa';
  }

  @override
  String get chatbotAssistant => 'Chatbot assistant';

  @override
  String get chatbotSubtitle =>
      'Pangutana bahin sa mga report ug balita sa siyudad';

  @override
  String get chatBadge => 'Chat';

  @override
  String get cityUpdates => 'Mga balita sa siyudad';

  @override
  String get reportUpdates => 'Mga update sa report';

  @override
  String get cityAdvisories => 'Mga pahibalo sa siyudad';

  @override
  String get comment => 'Komento';

  @override
  String get readMore => 'Basaha pa';

  @override
  String get cityAdvisory => 'Pahibalo sa siyudad';

  @override
  String get reply => 'Tubag';

  @override
  String get markAllRead => 'Markahi nga nabasa na ang tanan';

  @override
  String get moreOptions => 'Dugang nga mga kapilian';

  @override
  String get clearChat => 'Hawani ang chat';

  @override
  String get assistantPrompt => 'Pangutana sa assistant...';

  @override
  String get sendMessage => 'Ipadala ang mensahe';

  @override
  String get noReportsMatchFilter =>
      'Walay report nga motakdo niini nga filter';

  @override
  String get total => 'Kinatibuk-an';

  @override
  String get open => 'Bukas';

  @override
  String get resolved => 'Nasulbad';

  @override
  String get before => 'SA UNA';

  @override
  String get after => 'HUMAN';

  @override
  String get refreshFollowUp => 'I-refresh ang follow-up';

  @override
  String get updatePrompt => 'Pangutana o pagpaambit og update…';

  @override
  String get feedbackPrompt => 'Isulti kon unsay maayo o angay pa pauswagon';

  @override
  String get reported => 'Gi-report';

  @override
  String get inspected => 'Gisusi';

  @override
  String get inProgress => 'Nagpadayon';

  @override
  String get back => 'Balik';

  @override
  String get cancelReply => 'Undangi ang pagtubag';

  @override
  String get fullLegalName => 'Bug-os nga legal nga ngalan';

  @override
  String get nameHint => 'Sama sa naa sa imong ID';

  @override
  String get accountDetails => 'MGA DETALYE SA ACCOUNT';

  @override
  String get contactDetailsSubtitle =>
      'Gamita ang contact nga matawagan sa siyudad.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get mobileNumber => 'Numero sa cellphone';

  @override
  String get secureAccount => 'PANALIPDI ANG ACCOUNT';

  @override
  String get createPasswordSubtitle =>
      'Paghimo og password nga ikaw ra ang makahibalo.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Labing menos 8 ka karakter';

  @override
  String get confirmPassword => 'Kumpirmaha ang password';

  @override
  String get passwordsMatch => 'Magkapareho ang mga password';

  @override
  String get passwordsDoNotMatch => 'Dili magkapareho ang mga password';

  @override
  String get repeatPasswordHint => 'Isulod pag-usab ang password';

  @override
  String get searchBarangays => 'Pangitaa ang mga barangay';

  @override
  String get idFront => 'Atubangan';

  @override
  String get idFrontHint => 'Klaro, walay silaw';

  @override
  String get idBack => 'Likod';

  @override
  String get idBackHint => 'Kinahanglan, walay silaw';

  @override
  String get appUpdateAvailableTitle => 'Adunay bag-ong update';

  @override
  String appUpdateMessage(String version) {
    return 'Andam na i-install ang bersyon $version sa InfraTrack.';
  }

  @override
  String get appUpdateReleaseNotesTitle => 'Unsa ang bag-o';

  @override
  String get appUpdateNow => 'I-update karon';

  @override
  String get appUpdateLater => 'Sa ulahi';

  @override
  String get appUpdateOpenFailed =>
      'Dili maablihan ang link sa APK. Sulayi pag-usab unya.';
}

/// The translations for Cebuano, as used in Philippines (`ceb_PH`).
class AppLocalizationsCebPh extends AppLocalizationsCeb {
  AppLocalizationsCebPh() : super('ceb_PH');

  @override
  String get language => 'Pinulongan';

  @override
  String get appLanguage => 'Pinulongan sa app';

  @override
  String get chooseAppLanguage =>
      'Pilia ang pinulongan nga gamiton sa InfraTrack.';

  @override
  String get languageEnglishUS => 'English (US)';

  @override
  String get languageTagalog => 'Tagalog';

  @override
  String get languageCebuano => 'Cebuano (Bisaya)';

  @override
  String get languageUpdated => 'Gi-update ang pinulongan sa app.';

  @override
  String get languageSaveFailed => 'Dili ma-save ang gipiling pinulongan.';

  @override
  String get home => 'Balay';

  @override
  String get map => 'Mapa';

  @override
  String get report => 'Ireport';

  @override
  String get news => 'Balita';

  @override
  String get profile => 'Profile';

  @override
  String get quickAccess => 'DALI NGA ADTUAN';

  @override
  String get accountSettings => 'MGA SETTING SA ACCOUNT';

  @override
  String get appearance => 'Hitsura';

  @override
  String get appearanceSubtitle => 'Tema, kolor, teksto, ug porma';

  @override
  String get privacySecurity => 'Pribasiya ug seguridad';

  @override
  String get privacySecuritySubtitle => 'Password ug pag-access sa account';

  @override
  String get appGuide => 'GIYA SA APP';

  @override
  String get takeTour => 'Tan-awa ang giya';

  @override
  String get takeTourSubtitle => 'Ilha ang mga nag-unang feature sa InfraTrack';

  @override
  String welcomeTitle(String name) {
    return 'Mabuhay, $name';
  }

  @override
  String get welcomeSubtitle => 'Atong pauswagon ang atong komunidad, dungan.';

  @override
  String get notifications => 'Mga pahibalo';

  @override
  String get yourOpenReports => 'Imong mga bukas nga report';

  @override
  String get communityResolved => 'Mga report nga nasulbad sa komunidad';

  @override
  String get reportsNearYou => 'Mga report duol kanimo';

  @override
  String get allCategories => 'Tanan';

  @override
  String get categoryRoads => 'Mga dalan';

  @override
  String get categoryPublicBuildings => 'Mga publikong bilding';

  @override
  String get categoryDrainage => 'Agianan sa tubig';

  @override
  String get categoryStreetlights => 'Mga suga sa dalan';

  @override
  String get categoryElectricPoles => 'Mga poste sa kuryente';

  @override
  String get reportIssue => 'Isumbong ang problema';

  @override
  String get addEvidence => 'Idugang ang ebidensya';

  @override
  String get chooseCategory => 'Pilia ang kategoriya';

  @override
  String get confirmLocation => 'Kumpirmaha ang lokasyon';

  @override
  String get describeIssue => 'Ihulagway ang problema';

  @override
  String get issueDetailsPrompt =>
      'Unsa ang angay ayohon? Idugang ang detalye sama sa kahimtang, gidak-on, o duol nga timaan.';

  @override
  String get aiAssessment => 'Pagsusi sa AI';

  @override
  String get analyzeReport => 'Susiha ang report';

  @override
  String get uploadEvidence => 'I-upload ang ebidensya';

  @override
  String get sendReport => 'Ipadala ang report';

  @override
  String get viewMyReports => 'Tan-awa ang akong mga report';

  @override
  String get done => 'Nahuman';

  @override
  String get takePhoto => 'Pagkuha og litrato';

  @override
  String get recordVideo => 'Pagrekord og video';

  @override
  String get notNow => 'Dili karon';

  @override
  String get mapSearchReports =>
      'Pangitaa ang mga report sa titulo o kategoriya';

  @override
  String get clearSearch => 'Hawani ang pagpangita';

  @override
  String get loadingReports => 'Nagkarga sa mga report';

  @override
  String get zoomIn => 'Padak-a';

  @override
  String get zoomOut => 'Gamay-a';

  @override
  String get locateMe => 'Pangitaa ang akong lokasyon';

  @override
  String get retry => 'Sulayi pag-usab';

  @override
  String get seeMap => 'Tan-awa ang mapa';

  @override
  String get switchStreetView => 'Balhin sa mapa sa dalan';

  @override
  String get switchSatelliteView => 'Balhin sa satellite view';

  @override
  String get newSubmission => 'BAG-ONG REPORT';

  @override
  String get reportHelpSubtitle =>
      'Tabangi ang pagpaayo sa Mati City pinaagi sa klaro ug tukmang report.';

  @override
  String get evidenceDetail =>
      'Opsyonal, pero makatabang ang litrato sa team sa pagsusi sa problema.';

  @override
  String get categoryDetail => 'Pilia ang matang nga labing haom sa problema.';

  @override
  String get locationDetail =>
      'Makatabang ang imong lokasyon aron makit-an sa mga crew ang problema.';

  @override
  String get descriptionDetail =>
      'Iapil ang nahitabo ug duol nga timaan kon mahimo.';

  @override
  String get assessmentDetail =>
      'Susihon sa admin ang mga detalye ug magtakda sa prayoridad sa report.';

  @override
  String get confirmLocationProgress => 'Kumpirmaha ang lokasyon';

  @override
  String get yourActivity => 'IMONG MGA KALIHOKAN';

  @override
  String get accountStatus => 'KAHIMTANG SA ACCOUNT';

  @override
  String get session => 'SESSION';

  @override
  String get myReports => 'Akong mga report';

  @override
  String reportsCountSummary(int openCount, int resolvedCount) {
    return '$openCount bukas · $resolvedCount nasulbad';
  }

  @override
  String unreadCount(int count) {
    return '$count wala pa mabasa';
  }

  @override
  String get chatbotAssistant => 'Chatbot assistant';

  @override
  String get chatbotSubtitle =>
      'Pangutana bahin sa mga report ug balita sa siyudad';

  @override
  String get chatBadge => 'Chat';

  @override
  String get cityUpdates => 'Mga balita sa siyudad';

  @override
  String get reportUpdates => 'Mga update sa report';

  @override
  String get cityAdvisories => 'Mga pahibalo sa siyudad';

  @override
  String get comment => 'Komento';

  @override
  String get readMore => 'Basaha pa';

  @override
  String get cityAdvisory => 'Pahibalo sa siyudad';

  @override
  String get reply => 'Tubag';

  @override
  String get markAllRead => 'Markahi nga nabasa na ang tanan';

  @override
  String get moreOptions => 'Dugang nga mga kapilian';

  @override
  String get clearChat => 'Hawani ang chat';

  @override
  String get assistantPrompt => 'Pangutana sa assistant...';

  @override
  String get sendMessage => 'Ipadala ang mensahe';

  @override
  String get noReportsMatchFilter =>
      'Walay report nga motakdo niini nga filter';

  @override
  String get total => 'Kinatibuk-an';

  @override
  String get open => 'Bukas';

  @override
  String get resolved => 'Nasulbad';

  @override
  String get before => 'SA UNA';

  @override
  String get after => 'HUMAN';

  @override
  String get refreshFollowUp => 'I-refresh ang follow-up';

  @override
  String get updatePrompt => 'Pangutana o pagpaambit og update…';

  @override
  String get feedbackPrompt => 'Isulti kon unsay maayo o angay pa pauswagon';

  @override
  String get reported => 'Gi-report';

  @override
  String get inspected => 'Gisusi';

  @override
  String get inProgress => 'Nagpadayon';

  @override
  String get back => 'Balik';

  @override
  String get cancelReply => 'Undangi ang pagtubag';

  @override
  String get fullLegalName => 'Bug-os nga legal nga ngalan';

  @override
  String get nameHint => 'Sama sa naa sa imong ID';

  @override
  String get accountDetails => 'MGA DETALYE SA ACCOUNT';

  @override
  String get contactDetailsSubtitle =>
      'Gamita ang contact nga matawagan sa siyudad.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get mobileNumber => 'Numero sa cellphone';

  @override
  String get secureAccount => 'PANALIPDI ANG ACCOUNT';

  @override
  String get createPasswordSubtitle =>
      'Paghimo og password nga ikaw ra ang makahibalo.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Labing menos 8 ka karakter';

  @override
  String get confirmPassword => 'Kumpirmaha ang password';

  @override
  String get passwordsMatch => 'Magkapareho ang mga password';

  @override
  String get passwordsDoNotMatch => 'Dili magkapareho ang mga password';

  @override
  String get repeatPasswordHint => 'Isulod pag-usab ang password';

  @override
  String get searchBarangays => 'Pangitaa ang mga barangay';

  @override
  String get idFront => 'Atubangan';

  @override
  String get idFrontHint => 'Klaro, walay silaw';

  @override
  String get idBack => 'Likod';

  @override
  String get idBackHint => 'Kinahanglan, walay silaw';

  @override
  String get appUpdateAvailableTitle => 'Adunay bag-ong update';

  @override
  String appUpdateMessage(String version) {
    return 'Andam na i-install ang bersyon $version sa InfraTrack.';
  }

  @override
  String get appUpdateReleaseNotesTitle => 'Unsa ang bag-o';

  @override
  String get appUpdateNow => 'I-update karon';

  @override
  String get appUpdateLater => 'Sa ulahi';

  @override
  String get appUpdateOpenFailed =>
      'Dili maablihan ang link sa APK. Sulayi pag-usab unya.';
}
