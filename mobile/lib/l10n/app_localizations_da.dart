// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appName => 'Anchor Notes';

  @override
  String get commonBack => 'Tilbage';

  @override
  String get commonCancel => 'Annuller';

  @override
  String get commonClose => 'Luk';

  @override
  String get commonDone => 'Færdig';

  @override
  String get commonMenu => 'Menu';

  @override
  String get commonCloseMenu => 'Luk menuen';

  @override
  String get commonShowPassword => 'Vis adgangskode';

  @override
  String get commonHidePassword => 'Skjul adgangskode';

  @override
  String get commonSelectedNotes => 'Valgte noter';

  @override
  String get commonPlay => 'Afspil';

  @override
  String get commonPause => 'Pause';

  @override
  String commonPlayItem(String name) {
    return 'Afspil $name';
  }

  @override
  String commonPauseItem(String name) {
    return 'Sæt $name på pause';
  }

  @override
  String commonSwitchOn(String label) {
    return '$label, slået til';
  }

  @override
  String commonSwitchOff(String label) {
    return '$label, slået fra';
  }

  @override
  String get formOffline =>
      'Du er offline. Forbind til internettet for at fortsætte.';

  @override
  String get linkInvalid => 'Ugyldigt link';

  @override
  String get linkCantOpen => 'Linket kunne ikke åbnes';

  @override
  String get densityDefault => 'Standard';

  @override
  String get densityCompact => 'Kompakt';

  @override
  String get noteFontSans => 'Sans';

  @override
  String get noteFontSerif => 'Serif';

  @override
  String get noteFontMono => 'Mono';

  @override
  String get textSizeSmall => 'Lille';

  @override
  String get textSizeDefault => 'Standard';

  @override
  String get textSizeLarge => 'Stor';

  @override
  String get lineSpacingTight => 'Tæt';

  @override
  String get lineSpacingRelaxed => 'Luftig';

  @override
  String get errorOffline => 'Ingen internetforbindelse.';

  @override
  String get errorTimeout => 'Serveren svarede ikke rettidigt.';

  @override
  String get errorCertificate => 'Serverens certifikat er ikke troværdigt.';

  @override
  String get errorCancelled => 'Anmodningen blev annulleret.';

  @override
  String get errorSignInAgain => 'Log ind igen for at fortsætte.';

  @override
  String get errorForbidden => 'Det har du ikke tilladelse til.';

  @override
  String get errorNotFound => 'Elementet blev ikke fundet.';

  @override
  String get errorIncompatible =>
      'Denne app og din server er ikke kompatible. Opdater appen eller serveren for at fortsætte.';

  @override
  String get errorCheckInput => 'Tjek dine indtastninger.';

  @override
  String get errorGeneric => 'Noget gik galt. Prøv igen.';

  @override
  String get errorServer => 'Der opstod en fejl på serveren. Prøv igen senere.';

  @override
  String get commonSave => 'Gem';

  @override
  String get commonSaving => 'Gemmer …';

  @override
  String get commonUndo => 'Fortryd';

  @override
  String get fieldName => 'Navn';

  @override
  String get fieldNameHint => 'Dit navn';

  @override
  String get fieldEmail => 'E-mailadresse';

  @override
  String get fieldEmailHint => 'navn@eksempel.dk';

  @override
  String get fieldPassword => 'Adgangskode';

  @override
  String get fieldCurrentPassword => 'Nuværende adgangskode';

  @override
  String get fieldNewPassword => 'Ny adgangskode';

  @override
  String passwordHelp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mindst $count tegn.',
      one: 'Mindst 1 tegn.',
    );
    return '$_temp0';
  }

  @override
  String get authEnterName => 'Indtast dit navn.';

  @override
  String get authEnterEmail => 'Indtast din e-mailadresse.';

  @override
  String get authEnterValidEmail => 'Indtast en gyldig e-mailadresse.';

  @override
  String get authEnterPassword => 'Indtast din adgangskode.';

  @override
  String get authEnterCurrentPassword => 'Indtast din nuværende adgangskode.';

  @override
  String authPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adgangskoden skal være mindst $count tegn.',
      one: 'Adgangskoden skal være mindst 1 tegn.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTwoStepCode => 'Kode fra din Authenticator-app';

  @override
  String get authTwoStepCodeHelp =>
      'Mistet din telefon? Indtast i stedet en af dine gendannelseskoder.';

  @override
  String get authProviderCodeTitle => 'Ét trin mere';

  @override
  String authProviderCodeSubtitle(String provider) {
    return '$provider har logget dig ind. Indtast koden fra din Authenticator-app for at fuldføre.';
  }

  @override
  String get authEnterTwoStepCode => 'Indtast koden fra din Authenticator-app.';

  @override
  String get authWrongTwoStepCode =>
      'Koden er ikke rigtig. Tjek din Authenticator-app, og prøv igen.';

  @override
  String get authPasskeyOnly =>
      'Denne konto logger ind med en adgangsnøgle. Log ind på nettet, og scan derefter QR-koden under Indstillinger › Login på telefon.';

  @override
  String get authSecondFactorSetup =>
      'Din administrator kræver, at alle logger ind med en adgangsnøgle eller en Authenticator-app. Konfigurér en af dem i Anchor+ på nettet, og log derefter ind her.';

  @override
  String get authIncorrectCredentials =>
      'E-mailadressen eller adgangskoden er forkert.';

  @override
  String get authPasswordless =>
      'Denne konto har ingen adgangskode. Log i stedet ind via din loginudbyder.';

  @override
  String get authPendingApproval =>
      'Din konto er endnu ikke blevet godkendt af en administrator.';

  @override
  String authPasswordSignInOff(String provider) {
    return 'Login med e-mail og adgangskode er slået fra. Log i stedet ind med $provider.';
  }

  @override
  String authPasswordSignUpOff(String provider) {
    return 'Tilmelding med e-mail og adgangskode er slået fra. Tilmeld dig med $provider.';
  }

  @override
  String get authPasswordSignInOffHere =>
      'Login med e-mail og adgangskode er slået fra på denne server.';

  @override
  String get authPasswordSignUpOffHere =>
      'Tilmelding med e-mail og adgangskode er slået fra på denne server.';

  @override
  String get authRegistrationClosed =>
      'Man kan ikke oprette nye konti på denne server.';

  @override
  String get authEmailTaken =>
      'Der findes allerede en konto med denne e-mailadresse.';

  @override
  String get authWrongCurrentPassword =>
      'Din nuværende adgangskode er forkert.';

  @override
  String get authSamePassword =>
      'Den nye adgangskode skal være anderledes end den nuværende.';

  @override
  String get authUnreachable =>
      'Din server kan ikke nås. Tjek din forbindelse, og prøv igen.';

  @override
  String get authProviderNotSetUp =>
      'Der er ikke opsat en loginudbyder på denne server.';

  @override
  String get authProviderFailed =>
      'Loginet via din loginudbyder mislykkedes. Prøv igen.';

  @override
  String authProviderFailedWith(String detail) {
    return 'Loginet via din loginudbyder mislykkedes: $detail';
  }

  @override
  String get authSignIn => 'Log ind';

  @override
  String get authSigningIn => 'Logger ind …';

  @override
  String authContinueWith(String provider) {
    return 'Fortsæt med $provider';
  }

  @override
  String authOpeningProvider(String provider) {
    return '$provider åbnes …';
  }

  @override
  String get authWelcomeBack => 'Velkommen tilbage';

  @override
  String get authSignInToAnchor => 'Log ind for at bruge Anchor.';

  @override
  String authSignInTo(String server) {
    return 'Log ind på $server';
  }

  @override
  String get authOfflineSignIn =>
      'Du er offline. Forbind til internettet for at logge ind.';

  @override
  String get authNewToAnchor => 'Ny i Anchor?';

  @override
  String get authNoAccountNeeded => 'Vil du bare tage noter?';

  @override
  String get authUseWithoutServer => 'Brug uden server';

  @override
  String get authCreateAnAccount => 'Opret en konto';

  @override
  String get authOr => 'eller';

  @override
  String get authCreateAccount => 'Opret konto';

  @override
  String get authCreatingAccount => 'Kontoen oprettes …';

  @override
  String get authCreateYourAccount => 'Opret din konto';

  @override
  String get authApprovalNeeded =>
      'Nye konti skal godkendes af en administrator, før du kan logge ind.';

  @override
  String get authRegisterSubtitle => 'Gem dine tanker.';

  @override
  String get authAlreadyHaveAccount => 'Har du allerede en konto?';

  @override
  String authWelcomeName(String name) {
    return 'Velkommen til Anchor, $name';
  }

  @override
  String get authWaitingTitle => 'Venter på godkendelse';

  @override
  String get authWaitingMessage =>
      'En administrator skal godkende din konto, før du kan logge ind.';

  @override
  String get authBackToSignIn => 'Tilbage til login';

  @override
  String get passwordTitle => 'Adgangskode';

  @override
  String get passwordChange => 'Skift adgangskode';

  @override
  String get passwordChanging => 'Ændrer …';

  @override
  String get passwordChanged => 'Adgangskoden er ændret';

  @override
  String get passwordOffline =>
      'Du er offline. Forbind til internettet for at ændre din adgangskode.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSaved => 'Profilen er gemt';

  @override
  String get profileOffline =>
      'Du er offline. Forbind til internettet for at ændre din profil.';

  @override
  String get profilePhoto => 'Profilbillede';

  @override
  String get profilePhotoVisible => 'Personer, du deler noter med, kan se det.';

  @override
  String get profileTakePhoto => 'Tag et billede';

  @override
  String get profileChoosePhoto => 'Vælg et billede';

  @override
  String get profileRemovePhoto => 'Fjern billede';

  @override
  String get profilePhotoUpdated => 'Billedet er opdateret';

  @override
  String get profilePhotoUpdateFailed => 'Billedet kunne ikke opdateres';

  @override
  String get profilePhotoRemoved => 'Billedet er fjernet';

  @override
  String get profilePhotoRemoveFailed => 'Billedet kunne ikke fjernes';

  @override
  String get profileEmailAdminOnly =>
      'Kun en administrator kan ændre din e-mailadresse.';

  @override
  String get profileChangePhoto => 'Skift profilbillede';

  @override
  String get commonContinue => 'Videre';

  @override
  String commonExpandedItem(String label) {
    return '$label, udfoldet';
  }

  @override
  String commonCollapsedItem(String label) {
    return '$label, sammenfoldet';
  }

  @override
  String get serverTitle => 'Server';

  @override
  String get serverWelcome => 'Velkommen til Anchor+';

  @override
  String get serverSubtitle =>
      'Indtast din serveradresse for at synkronisere dine noter.';

  @override
  String get serverAddress => 'Serveradresse';

  @override
  String get serverAddressHint => 'notes.example.com';

  @override
  String get serverConnecting => 'Forbinder …';

  @override
  String get serverAdvanced => 'Avanceret';

  @override
  String get serverSelfSigned => 'Tillad selvsignerede certifikater';

  @override
  String get serverSelfSignedWarning =>
      'Brug det kun til en server, du selv administrerer. Anchor kan ikke bekræfte dets identitet.';

  @override
  String get serverHeaders => 'Ekstra headers';

  @override
  String get serverHeadersHelp =>
      'Til en proxy foran din server, f.eks. Cloudflare Access. Sendes kun til denne server. Indsæt linjer som Name: value i et navnefelt for at udfylde flere.';

  @override
  String get serverHeaderNameHint => 'Navn';

  @override
  String get serverHeaderValueHint => 'Værdi';

  @override
  String get serverHeaderNameLabel => 'Headernavn';

  @override
  String get serverHeaderValueLabel => 'Headerværdi';

  @override
  String get serverShowHeaderValue => 'Vis værdi';

  @override
  String get serverHideHeaderValue => 'Skjul værdi';

  @override
  String get serverAddHeader => 'Tilføj header';

  @override
  String get serverRemoveHeader => 'Fjern header';

  @override
  String serverRemoveNamedHeader(String name) {
    return 'Fjern $name';
  }

  @override
  String get serverHeaderRemoved => 'Headeren er fjernet';

  @override
  String serverHeaderLimit(int max) {
    return 'Højst $max headere.';
  }

  @override
  String get serverHeaderNeedsName => 'Indtast et navn.';

  @override
  String get serverHeaderNeedsValue => 'Indtast en værdi.';

  @override
  String get serverHeaderBadName => 'Kun bogstaver, tal og - _ .';

  @override
  String get serverHeaderBadValue =>
      'Indeholder tegn, en header ikke kan bære.';

  @override
  String get serverHeaderReserved => 'Anchor sætter selv denne header.';

  @override
  String get serverHeaderRepeated => 'Allerede tilføjet ovenfor.';

  @override
  String get serverSelfHosted =>
      'Noter på denne telefon flyttes ind på din konto.';

  @override
  String get serverEnterAddress => 'Indtast en serveradresse.';

  @override
  String get serverEnterValidAddress => 'Indtast en gyldig serveradresse.';

  @override
  String get serverConnectFailed =>
      'Forbindelsen til serveren kunne ikke oprettes. Prøv igen.';

  @override
  String serverNotAnchor(String host) {
    return '$host er ikke en Anchor-server. Tjek adressen.';
  }

  @override
  String serverUntrusted(String host) {
    return 'Certifikatet fra $host kunne ikke bekræftes. Hvis det er selvsigneret, så slå „Tillad selvsignerede certifikater“ til under „Avanceret“.';
  }

  @override
  String serverUnreachableNoScheme(String host) {
    return '$host kan ikke nås. Tjek adressen, eller tilføj http://, hvis din server ikke bruger https.';
  }

  @override
  String serverUnreachable(String host) {
    return '$host kan ikke nås. Tjek adressen og din forbindelse.';
  }

  @override
  String get serverConnectAnyway => 'Forbind alligevel';

  @override
  String serverLinkLabel(String host) {
    return 'Server $host. Skift server';
  }

  @override
  String get commonMore => 'Mere';

  @override
  String get commonCopy => 'Kopiér';

  @override
  String get commonSelect => 'Vælg';

  @override
  String get commonSelectAll => 'Vælg alle';

  @override
  String get commonDeselectAll => 'Ryd valg';

  @override
  String get commonStopSelecting => 'Afslut valg';

  @override
  String commonSelectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String settingsProfileCard(String name, String email) {
    return '$name, $email. Profil';
  }

  @override
  String get settingsAppearance => 'Udseende';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLanguageSystem => 'Telefonens sprog';

  @override
  String get settingsDensity => 'Visningstæthed';

  @override
  String get settingsDensityHelp =>
      'Med „Kompakt“ kan flere noter være på skærmen.';

  @override
  String get settingsAnimations => 'Animationer';

  @override
  String get settingsAnimationsHelp =>
      'Med „Hurtig“ åbner og lukker noter, ark og menuer på den halve tid.';

  @override
  String get animationsNormal => 'Normal';

  @override
  String get animationsFast => 'Hurtig';

  @override
  String get settingsColorScheme => 'Farveskema';

  @override
  String get settingsMaterialYou => 'Material You';

  @override
  String get settingsMaterialYouHelp =>
      'Din baggrunds farver, Materials former og bølgeeffekter. Erstatter farveskemaet.';

  @override
  String get colorSchemeAnchor => 'Anchor+';

  @override
  String get settingsCustomTheme => 'Eget tema';

  @override
  String get settingsCustomThemeOff => 'Ingen';

  @override
  String get settingsCustomThemeOn => 'Til';

  @override
  String get customThemeHelp =>
      'Indsæt et tema som JSON: farver til lyst, mørkt eller begge og en stil for skrifttyper, hjørner, skygger og tekstur. Det, der udelades, beholder farveskemaets farve og Anchors udseende. Gemmes på denne enhed; den samme JSON virker på nettet.';

  @override
  String get customThemeJsonLabel => 'Tema-JSON';

  @override
  String get customThemeApply => 'Anvend';

  @override
  String get customThemeReset => 'Nulstil';

  @override
  String get customThemeCopy => 'Kopiér aktuelt tema som JSON';

  @override
  String get customThemeApplied => 'Eget tema anvendt';

  @override
  String customThemeAppliedNamed(String name) {
    return 'Eget tema „$name“ anvendt';
  }

  @override
  String get customThemeRemoved => 'Eget tema fjernet';

  @override
  String get customThemeCopied => 'Aktuelt tema kopieret som JSON';

  @override
  String customThemeNotJson(String detail) {
    return 'Ikke gyldig JSON: $detail';
  }

  @override
  String get customThemeNotObject =>
      'Temaet skal være et JSON-objekt med \"light\"- eller \"dark\"-farver eller en \"style\"';

  @override
  String customThemeUnknownKey(String key, String expected) {
    return '$key: ukendt nøgle; forventede en af $expected';
  }

  @override
  String customThemeUnknownKeyGuess(String key, String guess, String expected) {
    return '$key: ukendt nøgle (mente du „$guess“?); forventede en af $expected';
  }

  @override
  String get customThemeNameNotText => 'name: skal være en streng';

  @override
  String customThemeModeNotObject(String mode) {
    return '$mode: skal være et objekt med farver';
  }

  @override
  String customThemeNotAColor(String key, String value) {
    return '$key: $value er ikke en farve; brug #rgb, #rrggbb eller #rrggbbaa';
  }

  @override
  String customThemeNotALineSpacing(String value) {
    return 'lineSpacing: $value er ikke \"tight\", \"default\" eller \"relaxed\"';
  }

  @override
  String get customThemeNoMode =>
      'Angiv mindst én af \"light\", \"dark\" eller \"style\"';

  @override
  String get customThemeStyleNotObject => 'style: skal være et objekt';

  @override
  String customThemeBadStyleValue(String key, String value, String expected) {
    return '$key: $value er ikke en af $expected';
  }

  @override
  String get customThemeRadiusNotValid =>
      'style.radius: skal være et tal fra 0 til 40 eller fire [x, y]-hjørner';

  @override
  String customThemePatternNotObject(String key) {
    return '$key: skal være et objekt med shape, size, thickness, color og opacity';
  }

  @override
  String customThemeNotNumber(String key, String min, String max) {
    return '$key: skal være et tal fra $min til $max';
  }

  @override
  String customThemeNotStyleColor(String key, String value) {
    return '$key: $value er hverken en farve eller en farvenøgle; brug #rgb, #rrggbb, #rrggbbaa eller en nøgle som foreground';
  }

  @override
  String get customThemeShadowNotValid =>
      'style.shadow: skal være \"none\" eller et objekt';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get themeAutomatic => 'Automatisk';

  @override
  String get settingsEditor => 'Editor';

  @override
  String get settingsFont => 'Skrifttype';

  @override
  String get settingsReminders => 'Påmindelser';

  @override
  String get settingsMorning => 'Morgen';

  @override
  String get settingsAfternoon => 'Eftermiddag';

  @override
  String get settingsEvening => 'Aften';

  @override
  String get settingsNight => 'Nat';

  @override
  String get settingsWeekStart => 'Ugen starter';

  @override
  String get settingsTextSize => 'Tekststørrelse';

  @override
  String get settingsLineSpacing => 'Linjeafstand';

  @override
  String get settingsLineSpacingByTheme =>
      'Bestemt af dit eget tema. Fjern \"lineSpacing\" fra det for at vælge her.';

  @override
  String get settingsMoveChecked => 'Flyt afkrydsede elementer nedad';

  @override
  String get settingsMoveCheckedHelp =>
      'Afkrydsede elementer placeres under de åbne.';

  @override
  String get settingsBurnDeleted => 'Brænd slettede noter';

  @override
  String get settingsBurnDeletedHelp =>
      'En slettet note brænder væk, hvor den stod. Slået fra forsvinder den bare.';

  @override
  String get settingsStrikeSparks => 'Gnister, når kort støder sammen';

  @override
  String get settingsStrikeSparksHelp =>
      'Efter en sletning flyver der gnister, hvor kortene smækker på plads.';

  @override
  String get settingsPreviewTitle => 'Weekend i Lissabon';

  @override
  String get settingsPreviewText =>
      'Tag lidt bagage med. Bakkerne er stejle, og sporene er fulde fra klokken ni.';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsSync => 'Synkronisering';

  @override
  String get settingsConnectServer => 'Forbind til en server';

  @override
  String get settingsConnectServerHelp =>
      'Synkronisér og del dine noter med din egen Anchor-server. Noterne på denne telefon flyttes ind på din konto, når du logger ind.';

  @override
  String get settingsPassword => 'Adgangskode';

  @override
  String settingsPasswordManaged(String provider) {
    return 'Din adgangskode styres af $provider.';
  }

  @override
  String get settingsPasswordManagedElsewhere =>
      'Din adgangskode styres af din loginudbyder.';

  @override
  String get settingsSignOut => 'Log ud';

  @override
  String get settingsSigningOut => 'Logger ud …';

  @override
  String get settingsSignOutTitle => 'Logge ud?';

  @override
  String settingsSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ændringer er endnu ikke synkroniseret, men forbliver på denne enhed og overføres, når du logger ind igen.',
      one:
          '1 ændring er endnu ikke synkroniseret, men forbliver på denne enhed og overføres, når du logger ind igen.',
      zero:
          'Dine noter forbliver på denne enhed og synkroniseres igen, når du logger ind.',
    );
    return '$_temp0';
  }

  @override
  String get settingsDevices => 'Enheder';

  @override
  String get devicesTitle => 'Enheder';

  @override
  String get devicesThisPhone => 'Denne telefon';

  @override
  String devicesSignedIn(String date) {
    return 'Logget ind $date';
  }

  @override
  String devicesSignedInLastActive(String date, String active) {
    return 'Logget ind $date, sidst aktiv $active';
  }

  @override
  String devicesSignedOut(String device) {
    return '$device er logget ud';
  }

  @override
  String devicesSignOutFailed(String device) {
    return '$device kunne ikke logges ud';
  }

  @override
  String get devicesLoadFailed => 'Dine enheder kunne ikke indlæses';

  @override
  String get devicesLoadFailedHelp => 'Tjek din forbindelse, og prøv igen.';

  @override
  String get settingsSignOutOthers => 'Log andre enheder ud';

  @override
  String get settingsSignOutOthersTitle => 'Logge dine andre enheder ud?';

  @override
  String get settingsSignOutOthersMessage =>
      'Inden for 15 minutter skal alle andre telefoner, browsere og computere logge ind igen. Denne telefon forbliver logget ind.';

  @override
  String get settingsSignOutOthersConfirm => 'Log andre ud';

  @override
  String get settingsSignOutOthersDone => 'Dine andre enheder er logget ud';

  @override
  String get settingsSignOutOthersFailed =>
      'Dine andre enheder kunne ikke logges ud';

  @override
  String get settingsUpdates => 'Opdateringer';

  @override
  String get settingsCheckForUpdates => 'Søg efter opdateringer';

  @override
  String get settingsUpdateChecking => 'Tjekker …';

  @override
  String settingsUpdateBuild(int build, String repository) {
    return 'Dette er build $build af $repository';
  }

  @override
  String get settingsCheckAutomatically => 'Søg automatisk';

  @override
  String get settingsCheckAutomaticallyHelp =>
      'Søg efter en ny version, når Anchor starter';

  @override
  String get settingsPreviewReleases => 'Modtag forhåndsversioner';

  @override
  String get settingsPreviewReleasesHelp =>
      'Release candidates, når din server kører :preview-imaget';

  @override
  String get settingsSearch => 'Søg';

  @override
  String get settingsPictureSearch => 'Find billeder ud fra, hvad de viser';

  @override
  String get settingsPictureSearchHelp =>
      'Søg efter „solnedgang ved havet“ eller „kvittering“, og find noter med sådanne billeder, på de fleste sprog. Din server downloader en model én gang (ca. 380 MB) og ser på hvert billede; intet forlader din server.';

  @override
  String pictureSearchDownloading(int percent) {
    return 'Downloader billedmodellen … $percent %';
  }

  @override
  String get pictureSearchFailed =>
      'Billedmodellen kunne ikke downloades. Slå funktionen fra og til igen for at prøve igen.';

  @override
  String pictureSearchIndexing(int indexed, int total) {
    return 'Ser på dine billeder … $indexed af $total';
  }

  @override
  String pictureSearchReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count billeder er klar til søgning.',
      one: 'Dit billede er klar til søgning.',
      zero: 'Dine billeder bliver søgbare, efterhånden som du tilføjer dem.',
    );
    return '$_temp0';
  }

  @override
  String get pictureSearchChangeFailed => 'Billedsøgning kunne ikke ændres';

  @override
  String get updateAvailable => 'Opdatering tilgængelig';

  @override
  String get updateSeeWhatsNew => 'Se, hvad der er nyt';

  @override
  String get updateWhatsNew => 'Nyheder';

  @override
  String updateMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'og $count mere',
      one: 'og 1 mere',
    );
    return '$_temp0';
  }

  @override
  String get updateInstall => 'Download og installér';

  @override
  String updateInstallSize(int megabytes) {
    return 'Download og installér ($megabytes MB)';
  }

  @override
  String updateDownloading(int percent) {
    return 'Downloader … $percent %';
  }

  @override
  String get updateViewRelease => 'Se udgivelsen på GitHub';

  @override
  String get updateCheckFailed => 'Kunne ikke søge efter opdateringer';

  @override
  String get updateDownloadFailed => 'Opdateringen kunne ikke downloades';

  @override
  String get updateUpToDate => 'Anchor er opdateret';

  @override
  String get settingsHelp => 'Hjælp';

  @override
  String get settingsLogs => 'Logfiler';

  @override
  String get settingsLogsHelp => 'Detaljer til fejlfinding';

  @override
  String get settingsPrivacyPolicy => 'Privatlivspolitik';

  @override
  String get settingsPrivacyPolicyHelp =>
      'Hvad appen gemmer på denne telefon og sender til din server';

  @override
  String get settingsSourceCode => 'Kildekode';

  @override
  String get settingsSourceCodeHelp =>
      'Fri software under GNU AGPL v3, uden garanti';

  @override
  String get settingsLicense => 'Licens';

  @override
  String get settingsLicenseHelp => '© Bidragyderne til Anchor og Anchor+';

  @override
  String get settingsOffline => 'Offline. Ændringer gemmes på denne enhed.';

  @override
  String get settingsLocalOnly => 'Noter gemmes kun på denne telefon.';

  @override
  String settingsSyncPaused(String reason) {
    return 'Synkronisering sat på pause. $reason';
  }

  @override
  String settingsCantReach(String host) {
    return '$host kan ikke nås';
  }

  @override
  String settingsConnectedTo(String host) {
    return 'Forbundet til $host';
  }

  @override
  String settingsConnectedToVersion(String host, String version) {
    return 'Forbundet til $host · Server $version';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Anchor $version';
  }

  @override
  String get settingsAppNameShort => 'Anchor+';

  @override
  String get settingsTagline => 'Dine tanker, sikkert opbevaret.';

  @override
  String get logsTitle => 'Logfiler';

  @override
  String get logsMenuHelp =>
      'Når du kopierer og gemmer, er tidligere sessioner også med.';

  @override
  String get logsCopyAll => 'Kopiér alle';

  @override
  String get logsSaveToFile => 'Gem som fil';

  @override
  String get logsClear => 'Slet logfiler';

  @override
  String get logsCopiedAll => 'Logfiler kopieret, også fra tidligere sessioner';

  @override
  String get logsCopiedNewest =>
      'De nyeste poster er kopieret. Med „Gem som fil“ får du alle.';

  @override
  String get logsClearTitle => 'Slette logfilerne?';

  @override
  String get logsClearMessage =>
      'Alle logfiler på denne enhed slettes. Det kan ikke fortrydes.';

  @override
  String get logsCleared => 'Logfilerne er slettet';

  @override
  String get logsSaveDialog => 'Gem logfiler';

  @override
  String logsSaved(String name) {
    return '$name gemt';
  }

  @override
  String get logsSaveFailed => 'Logfilerne kunne ikke gemmes';

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster kopieret',
      one: '1 post kopieret',
    );
    return '$_temp0';
  }

  @override
  String get logsSelectTitle => 'Vælg poster';

  @override
  String get logsSearch => 'Søg i logfiler';

  @override
  String get logsSelected => 'Valgte poster';

  @override
  String get logsLevel => 'Logniveau';

  @override
  String get logsAll => 'Alle';

  @override
  String get logsErrors => 'Fejl';

  @override
  String get logsWarnings => 'Advarsler';

  @override
  String get logsInfo => 'Info';

  @override
  String get logsDebug => 'Debug';

  @override
  String get logsSessionNote =>
      'Kun denne session vises. Når du kopierer og gemmer, er tidligere sessioner også med.';

  @override
  String get logsNoMatches => 'Ingen matchende poster';

  @override
  String get logsNoMatchesHelp => 'Prøv et andet ord, eller vælg „Alle“.';

  @override
  String get logsEmpty => 'Ingen poster endnu';

  @override
  String get logsEmptyHelp => 'Aktiviteter fra denne session vises her.';

  @override
  String get logLevelError => 'Fejl';

  @override
  String get logLevelWarning => 'Advarsel';

  @override
  String get logLevelInfo => 'Info';

  @override
  String get logLevelDebug => 'Debug';

  @override
  String get commonToday => 'I dag';

  @override
  String get commonTomorrow => 'I morgen';

  @override
  String get commonNotNow => 'Ikke nu';

  @override
  String get commonLater => 'Senere';

  @override
  String get commonOk => 'OK';

  @override
  String get commonOpenSettings => 'Åbn indstillinger';

  @override
  String get reminderTitle => 'Påmindelse';

  @override
  String get reminderSheetSubtitle => 'Du får besked på denne enhed.';

  @override
  String reminderDayTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String reminderWithRepeat(String when, String repeat) {
    return '$when · $repeat';
  }

  @override
  String reminderSpoken(String when) {
    return 'Påmindelse: $when';
  }

  @override
  String reminderSpokenLate(String when) {
    return 'Forfalden påmindelse: $when';
  }

  @override
  String get reminderLaterToday => 'Senere i dag';

  @override
  String get reminderThisAfternoon => 'I eftermiddag';

  @override
  String get reminderTonight => 'I nat';

  @override
  String get reminderTomorrowNight => 'I morgen nat';

  @override
  String get reminderTomorrowMorning => 'I morgen tidlig';

  @override
  String get reminderTomorrowAfternoon => 'I morgen eftermiddag';

  @override
  String get reminderTomorrowEvening => 'I morgen aften';

  @override
  String get reminderThisEvening => 'I aften';

  @override
  String get reminderNextWeek => 'Næste uge';

  @override
  String get reminderWeekend => 'I weekenden';

  @override
  String get reminderNextMonth => 'Næste måned';

  @override
  String get reminderNone => 'Ingen påmindelse';

  @override
  String get reminderPickTime => 'Vælg dato og klokkeslæt';

  @override
  String get reminderTimePassed => 'Dette tidspunkt er allerede passeret';

  @override
  String reminderInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Om $count minutter',
      one: 'Om et minut',
    );
    return '$_temp0';
  }

  @override
  String reminderInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Om $count timer',
      one: 'Om en time',
    );
    return '$_temp0';
  }

  @override
  String reminderInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Om $count dage',
      one: 'Om en dag',
    );
    return '$_temp0';
  }

  @override
  String get reminderRepeatsDaily => 'Hver dag';

  @override
  String reminderRepeatsWeekly(String weekday) {
    return 'Hver $weekday';
  }

  @override
  String reminderRepeatsMonthly(int day) {
    return 'Hver måned den $day.';
  }

  @override
  String reminderRepeatsMonthlyEnd(int day) {
    return 'Hver måned den $day. eller den sidste dag';
  }

  @override
  String reminderRepeatsYearly(String date) {
    return 'Hvert år den $date';
  }

  @override
  String get repeatOnce => 'Én gang';

  @override
  String get repeatDaily => 'Dagligt';

  @override
  String get repeatWeekly => 'Ugentligt';

  @override
  String get repeatMonthly => 'Månedligt';

  @override
  String get repeatYearly => 'Årligt';

  @override
  String get reminderWhen => 'Tidspunkt';

  @override
  String get reminderPickDate => 'Vælg dato';

  @override
  String get reminderDate => 'Dato';

  @override
  String get reminderTime => 'Klokkeslæt';

  @override
  String get reminderRepeat => 'Gentag';

  @override
  String get reminderRemove => 'Fjern';

  @override
  String get reminderSetFailed => 'Påmindelsen kunne ikke gemmes';

  @override
  String get reminderNotifyTitle => 'Tillade notifikationer?';

  @override
  String get reminderNotifyMessage =>
      'For at du kan få dine påmindelser på denne enhed, skal Anchor have tilladelse til notifikationer.';

  @override
  String get reminderExactTitle => 'Tillade alarmer og påmindelser?';

  @override
  String get reminderExactMessage =>
      'Android kan udsætte påmindelser for at spare på batteriet. Med denne tilladelse kommer de til tiden.';

  @override
  String get reminderNotificationsOff =>
      'Notifikationer er slået fra. Slå dem til i din enheds indstillinger.';

  @override
  String get monthPrevious => 'Forrige måned';

  @override
  String get monthNext => 'Næste måned';

  @override
  String get reminderChannelName => 'Påmindelser';

  @override
  String get reminderChannelDescription => 'Påmindelser til dine noter';

  @override
  String get reminderDone => 'Færdig';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String get tagsTitle => 'Etiketter';

  @override
  String get tagNotesTitle => 'Tilføj etiketter';

  @override
  String get tagSaveFailed => 'Etiketten kunne ikke gemmes';

  @override
  String get tagUpdateFailed => 'Etiketterne kunne ikke opdateres';

  @override
  String tagNameTaken(String name) {
    return 'Der findes allerede en etiket ved navn „$name“.';
  }

  @override
  String tagCreateNamed(String name) {
    return 'Opret „$name“';
  }

  @override
  String tagAdded(String tag) {
    return '$tag, tilføjet';
  }

  @override
  String tagNotAdded(String tag) {
    return '$tag, ikke tilføjet';
  }

  @override
  String tagAddedToSome(String tag) {
    return '$tag, tilføjet til nogle noter';
  }

  @override
  String get tagSearchOrCreate => 'Søg efter eller opret en etiket';

  @override
  String get tagsEmpty =>
      'Ingen etiketter endnu. Indtast et navn for at oprette en ny.';

  @override
  String tagSheetLabel(String name) {
    return 'Etiket $name';
  }

  @override
  String get tagColor => 'Farve';

  @override
  String get tagRename => 'Omdøb etiket';

  @override
  String get tagDelete => 'Slet etiket';

  @override
  String tagDeleteTitle(String name) {
    return 'Slette etiketten „$name“?';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Etiketten fjernes fra $count noter. Noterne selv forbliver.',
      one: 'Etiketten fjernes fra 1 note. Noten selv forbliver.',
    );
    return '$_temp0';
  }

  @override
  String get tagDeleteUnused => 'Denne etiket bruges ikke i nogen note.';

  @override
  String tagDeleted(String name) {
    return 'Etiketten „$name“ er slettet';
  }

  @override
  String get tagNew => 'Ny etiket';

  @override
  String tagMove(String name) {
    return 'Flyt $name';
  }

  @override
  String get tagOptions => 'Etiketindstillinger';

  @override
  String get tagNamePreview => 'etiketnavn';

  @override
  String get tagNameHint => 'Etikettens navn';

  @override
  String get tagCreate => 'Opret etiket';

  @override
  String get tagRenameAction => 'Omdøb';

  @override
  String get colorRed => 'Rød';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Lilla';

  @override
  String get colorDeepPurple => 'Mørkelilla';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorBlue => 'Blå';

  @override
  String get colorLightBlue => 'Lyseblå';

  @override
  String get colorCyan => 'Turkis';

  @override
  String get colorTeal => 'Blågrøn';

  @override
  String get colorGreen => 'Grøn';

  @override
  String get colorLightGreen => 'Lysegrøn';

  @override
  String get colorLime => 'Gulgrøn';

  @override
  String get colorAmber => 'Rav';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorDeepOrange => 'Dyb orange';

  @override
  String get colorBrown => 'Brun';

  @override
  String get colorBlueGrey => 'Blågrå';

  @override
  String get colorYellow => 'Gul';

  @override
  String get syncSignedOutLead => 'Du er logget ud.';

  @override
  String get syncSignedOutText =>
      'Log ind igen for at synkronisere dine noter.';

  @override
  String get syncSignInAgainTitle => 'Log ind igen';

  @override
  String get syncSignInAgainMessage =>
      'Dine noter forbliver på denne enhed og synkroniseres, når du logger ind.';

  @override
  String get syncServerOutdatedLead => 'Opdater din server.';

  @override
  String get syncServerOutdatedText =>
      'Den er for gammel til at synkronisere med denne app.';

  @override
  String get syncServerOutdatedTitle => 'Opdater serveren';

  @override
  String get syncServerOutdatedMessage =>
      'Din Anchor-server er for gammel til at synkronisere med denne app. Opdater serveren for at fortsætte.';

  @override
  String get syncAppOutdatedLead => 'Opdater Anchor.';

  @override
  String get syncAppOutdatedText =>
      'Denne app er for gammel til at synkronisere med din server.';

  @override
  String get syncAppOutdatedTitle => 'Opdater Anchor';

  @override
  String get syncAppOutdatedMessage =>
      'Denne app er for gammel til at synkronisere med din Anchor-server. Opdater appen for at fortsætte.';

  @override
  String syncPausedMessage(String reason) {
    return '$reason Indtil da forbliver dine noter på denne enhed.';
  }

  @override
  String get reminderAdd => 'Tilføj påmindelse';

  @override
  String get commonYesterday => 'I går';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ord',
      one: '1 ord',
    );
    return '$_temp0';
  }

  @override
  String get notesBackToTop => 'Til toppen';

  @override
  String get notesSelectTitle => 'Vælg noter';

  @override
  String get noteUntitled => 'Uden titel';

  @override
  String namesTwo(String first, String second) {
    return '$first og $second';
  }

  @override
  String namesMore(String first, String second, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$first, $second og $count andre',
      one: '$first, $second og 1 anden',
    );
    return '$_temp0';
  }

  @override
  String get shareOnlyYou => 'Kun du kan se denne note.';

  @override
  String get shareLoadFailed => 'Personerne med adgang kunne ikke indlæses.';

  @override
  String shareSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delt med $count personer.',
      one: 'Delt med 1 person.',
    );
    return '$_temp0';
  }

  @override
  String shareSharedWithOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Delt med $count personer. Opret forbindelse for at se, hvem der har adgang.',
      one:
          'Delt med 1 person. Opret forbindelse for at se, hvem der har adgang.',
    );
    return '$_temp0';
  }

  @override
  String shareSharedWithNames(String names) {
    return 'Delt med $names';
  }

  @override
  String shareSharedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delt med $count personer',
      one: 'Delt med 1 person',
    );
    return '$_temp0';
  }

  @override
  String get shareCanView => 'Kan se';

  @override
  String get shareCanEdit => 'Kan redigere';

  @override
  String get shareLink => 'Link';

  @override
  String get shareLinkAnyone => 'Alle med linket';

  @override
  String get shareLinkOff => 'Fra';

  @override
  String get shareLinkOffHint => 'Kun personer, du tilføjer, kan åbne den';

  @override
  String get shareLinkViewHint => 'Alle med linket kan læse den uden en konto';

  @override
  String get shareLinkEditHint => 'Alle med linket kan ændre titel og tekst';

  @override
  String get shareLinkAccess => 'Adgang via linket';

  @override
  String shareLinkChangeAccess(String access) {
    return '$access. Skift adgang via linket';
  }

  @override
  String get shareLinkCopy => 'Kopiér link';

  @override
  String get shareLinkShareIt => 'Send link';

  @override
  String get shareLinkCopied => 'Linket er kopieret';

  @override
  String get shareLinkMade => 'Link oprettet og kopieret';

  @override
  String get shareLinkTurnedOff =>
      'Linket er slået fra; det åbner ikke længere noten';

  @override
  String get shareLinkNowCanView => 'Alle med linket kan nu se';

  @override
  String get shareLinkNowCanEdit => 'Alle med linket kan nu redigere';

  @override
  String get shareLinkFailed => 'Linket kunne ikke ændres';

  @override
  String get shareLinkLoadFailed => 'Notens link kunne ikke indlæses.';

  @override
  String get shareLinkOpens => 'Alle med linket kan åbne den.';

  @override
  String dayTodayAt(String time) {
    return 'I dag kl. $time';
  }

  @override
  String dayYesterdayAt(String time) {
    return 'I går kl. $time';
  }

  @override
  String dayOnAt(String date, String time) {
    return '$date kl. $time';
  }

  @override
  String get editedToday => 'Redigeret i dag';

  @override
  String get editedYesterday => 'Redigeret i går';

  @override
  String editedOn(String date) {
    return 'Redigeret den $date';
  }

  @override
  String get editedJustNow => 'Redigeret netop nu';

  @override
  String editedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Redigeret for $count min. siden',
      one: 'Redigeret for 1 min. siden',
    );
    return '$_temp0';
  }

  @override
  String editedTodayAt(String time) {
    return 'Redigeret i dag kl. $time';
  }

  @override
  String editedYesterdayAt(String time) {
    return 'Redigeret i går kl. $time';
  }

  @override
  String editedOnAt(String date, String time) {
    return 'Redigeret den $date kl. $time';
  }

  @override
  String trashRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noter slettes her efter $count dage.',
      one: 'Noter slettes her efter 1 dag.',
    );
    return '$_temp0';
  }

  @override
  String trashEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slettede noter forbliver her i $count dage.',
      one: 'Slettede noter forbliver her i 1 dag.',
    );
    return '$_temp0';
  }

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage tilbage',
      one: '1 dag tilbage',
    );
    return '$_temp0';
  }

  @override
  String trashDeletesOn(String date) {
    return 'Slettes den $date.';
  }

  @override
  String trashDeletesAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slettes efter $count dage.',
      one: 'Slettes efter 1 dag.',
    );
    return '$_temp0';
  }

  @override
  String historyKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ved hver ændring af noten gemmes en version, som opbevares i $count dage.',
      one:
          'Ved hver ændring af noten gemmes en version, som opbevares i én dag.',
    );
    return '$_temp0';
  }

  @override
  String historyLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Versioner slettes efter $count dage.',
      one: 'Versioner slettes efter én dag.',
    );
    return '$_temp0';
  }

  @override
  String get historyEarlier => 'Tidligere version';

  @override
  String get historyNotSaved => 'Ikke gemt';

  @override
  String get historyBeforeRestore => 'Før gendannelse';

  @override
  String get historySomeone => 'Ukendt';

  @override
  String get historyYou => 'Du';

  @override
  String get navNotes => 'Noter';

  @override
  String get navArchive => 'Arkiv';

  @override
  String get navTrash => 'Papirkurv';

  @override
  String drawerAccount(String name) {
    return '$name, indstillinger';
  }

  @override
  String shareNowCanView(String person) {
    return '$person kan nu se noten';
  }

  @override
  String shareNowCanEdit(String person) {
    return '$person kan nu redigere noten';
  }

  @override
  String get revisionComparedCurrent => 'Sammenlignet med den aktuelle version';

  @override
  String revisionComparedTodayAt(String time) {
    return 'Sammenlignet med versionen fra i dag kl. $time';
  }

  @override
  String revisionComparedYesterdayAt(String time) {
    return 'Sammenlignet med versionen fra i går kl. $time';
  }

  @override
  String revisionComparedOnAt(String date, String time) {
    return 'Sammenlignet med versionen fra $date kl. $time';
  }

  @override
  String get listArchiveLine => 'Skjult i „Noter“';

  @override
  String listTrashLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slettes permanent efter $count dage',
      one: 'Slettes permanent efter 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get listOfflineSaved => 'Offline · Ændringer gemmes på denne enhed';

  @override
  String listOfflineChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count ændringer afventer',
      one: 'Offline · 1 ændring afventer',
    );
    return '$_temp0';
  }

  @override
  String get listSyncFailed => 'Synkroniseringen mislykkedes';

  @override
  String listTitleMenu(String title) {
    return '$title, åbn menuen';
  }

  @override
  String get searchNotes => 'Søg i noter';

  @override
  String get searchArchive => 'Søg i arkivet';

  @override
  String get searchTrash => 'Søg i papirkurven';

  @override
  String get actionTag => 'Etiketter';

  @override
  String get actionPin => 'Fastgør';

  @override
  String get actionUnpin => 'Frigør';

  @override
  String get actionColor => 'Farve';

  @override
  String get actionSend => 'Send';

  @override
  String get actionMakeCopy => 'Opret kopi';

  @override
  String get actionPrint => 'Udskriv';

  @override
  String get notePrintEmpty => 'Der er ikke noget at udskrive endnu';

  @override
  String get notePrintLocked => 'Denne note er låst.';

  @override
  String get notePrintFailed => 'Kunne ikke udskrive';

  @override
  String get noteSendEmpty => 'Der er ikke noget at sende endnu';

  @override
  String get noteCopyMade => 'Dette er din kopi';

  @override
  String get noteCopyFailed =>
      'Kopien kunne ikke oprettes. Det kræver forbindelse til serveren.';

  @override
  String notesColorChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Farven er ændret på $count noter',
      one: 'Farven er ændret på 1 note',
    );
    return '$_temp0';
  }

  @override
  String notesColorChangedExcept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Farven er ændret. $count noter, der kun er delt med dig til visning, forbliver uændrede',
      one:
          'Farven er ændret. 1 note, der kun er delt med dig til visning, forbliver uændret',
    );
    return '$_temp0';
  }

  @override
  String notesColorUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Disse noter er kun delt med dig til visning, så deres farve kan ikke ændres',
      one:
          'Denne note er kun delt med dig til visning, så dens farve kan ikke ændres',
    );
    return '$_temp0';
  }

  @override
  String get actionShare => 'Del';

  @override
  String get actionHistory => 'Versionshistorik';

  @override
  String get actionUncheckAll => 'Fjern alle afkrydsninger';

  @override
  String get actionSortByName => 'Sortér A til Å';

  @override
  String get actionDeleteChecked => 'Slet afkrydsede elementer';

  @override
  String get actionShowCheckboxes => 'Vis afkrydsningsfelter';

  @override
  String get actionHideCheckboxes => 'Skjul afkrydsningsfelter';

  @override
  String get actionArchive => 'Arkiv';

  @override
  String get actionUnarchive => 'Hent fra arkivet';

  @override
  String get actionDelete => 'Slet';

  @override
  String get actionRemove => 'Fjern';

  @override
  String get actionRestore => 'Gendan';

  @override
  String get actionDeletePermanently => 'Slet permanent';

  @override
  String notesPinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter fastgjort',
      one: 'Noten er fastgjort',
    );
    return '$_temp0';
  }

  @override
  String notesUnpinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter frigjort',
      one: 'Noten er frigjort',
    );
    return '$_temp0';
  }

  @override
  String notesArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter arkiveret',
      one: 'Noten er arkiveret',
    );
    return '$_temp0';
  }

  @override
  String notesUnarchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter hentet fra arkivet',
      one: 'Noten er hentet fra arkivet',
    );
    return '$_temp0';
  }

  @override
  String itemsUnchecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afkrydsninger fjernet',
      one: 'Afkrydsning fjernet',
    );
    return '$_temp0';
  }

  @override
  String checkboxesShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afkrydsningsfelter tilføjet',
      one: 'Afkrydsningsfelt tilføjet',
    );
    return '$_temp0';
  }

  @override
  String checkboxesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afkrydsningsfelter fjernet',
      one: 'Afkrydsningsfelt fjernet',
    );
    return '$_temp0';
  }

  @override
  String itemsSortedByName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementer sorteret A til Å',
      one: 'Element sorteret A til Å',
    );
    return '$_temp0';
  }

  @override
  String get itemsAlreadySorted => 'Allerede sorteret A til Å';

  @override
  String checkedItemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afkrydsede elementer slettet',
      one: 'Afkrydset element slettet',
    );
    return '$_temp0';
  }

  @override
  String itemChecked(String item) {
    return '„$item“ afkrydset';
  }

  @override
  String notesRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter gendannet',
      one: 'Noten er gendannet',
    );
    return '$_temp0';
  }

  @override
  String get noteRestoredFollow => 'Gå dertil';

  @override
  String notesDeletedForever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter slettet permanent',
      one: 'Noten er slettet permanent',
    );
    return '$_temp0';
  }

  @override
  String notesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter flyttet til papirkurven',
      one: 'Noten er flyttet til papirkurven',
    );
    return '$_temp0';
  }

  @override
  String notesRemovedFromYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count delte noter fjernet',
      one: 'Delt note fjernet',
    );
    return '$_temp0';
  }

  @override
  String notesTrashedMixed(String moved, String removed) {
    return '$moved $removed';
  }

  @override
  String notesMovedToTrashPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter flyttet til papirkurven.',
      one: '1 note flyttet til papirkurven.',
    );
    return '$_temp0';
  }

  @override
  String notesRemovedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count delte noter fjernet.',
      one: '1 delt note fjernet.',
    );
    return '$_temp0';
  }

  @override
  String get notesRemoveSharedTitle => 'Fjern den delte note?';

  @override
  String get notesRemoveSharedMessage =>
      'Du ser den først igen, hvis den deles med dig en gang mere.';

  @override
  String notesDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slette $count noter?',
      one: 'Slette 1 note?',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteSharedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count noter delt med dig fjernes fra dine noter. Du ser dem først igen, hvis de deles med dig en gang mere.',
      one:
          'En note delt med dig fjernes fra dine noter. Du ser den først igen, hvis den deles med dig en gang mere.',
    );
    return '$_temp0';
  }

  @override
  String get notesDeleteForeverOneTitle => 'Slette noten permanent?';

  @override
  String notesDeleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noterne kunne ikke slettes',
      one: 'Noten kunne ikke slettes',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteForeverTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slette $count noter permanent?',
      one: 'Slette 1 note permanent?',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteForeverMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Det kan ikke fortrydes. Alle, du har delt dem med, mister også adgangen.',
      one:
          'Det kan ikke fortrydes. Alle, du har delt den med, mister også adgangen.',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptyAction => 'Tøm papirkurven';

  @override
  String get trashNothing => 'Intet at slette';

  @override
  String get trashEmptyTitle => 'Tømme papirkurven?';

  @override
  String trashEmptyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter slettes permanent. Det kan ikke fortrydes.',
      one: '1 note slettes permanent. Det kan ikke fortrydes.',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptied => 'Papirkurven er tømt';

  @override
  String get listSelectNotes => 'Vælg noter';

  @override
  String get listViewOptions => 'Visningsindstillinger';

  @override
  String get listPressBackAgainToExit => 'Tryk på Tilbage igen for at afslutte';

  @override
  String searchTag(String tag) {
    return 'Søg i #$tag';
  }

  @override
  String get syncOverwroteLead => 'Ændret to steder';

  @override
  String syncOverwroteText(String title) {
    return 'Dine ændringer af „$title“ erstattede ændringer foretaget et andet sted. Tryk for at se dem i historikken.';
  }

  @override
  String syncOverwroteManyText(int count) {
    return 'Dine ændringer af $count noter erstattede ændringer foretaget et andet sted. Tryk for at se den førstes historik.';
  }

  @override
  String searchNoResults(String query) {
    return 'Ingen resultater for „$query“';
  }

  @override
  String get searchNoResultsHelp => 'Tjek stavemåden, eller prøv andre ord.';

  @override
  String get searchRegexInvalidHelp =>
      'Dette er ikke et gyldigt regulært udtryk, så der blev søgt efter teksten, som den er skrevet. Tjek mønsteret, eller slå „Regulært udtryk“ fra.';

  @override
  String get archiveEmptyTitle => 'Ingen arkiverede noter';

  @override
  String get archiveEmptyHelp =>
      'Arkivér noter, du vil gemme, men ikke se hver dag.';

  @override
  String get trashEmptyStateTitle => 'Papirkurven er tom';

  @override
  String tagEmptyTitle(String tag) {
    return 'Ingen noter med #$tag';
  }

  @override
  String get tagEmptyHelp => 'Nye noter, du opretter her, får denne etiket.';

  @override
  String get notesLoading => 'Noter indlæses';

  @override
  String get notesEmptyTitle => 'Ingen noter endnu';

  @override
  String get notesEmptyHelp => 'Tryk på „Ny note“ for at skrive din første.';

  @override
  String get notesLoadFailedTitle => 'Noter kunne ikke indlæses';

  @override
  String get notesLoadFailedHelp => 'Tjek din forbindelse, og prøv igen.';

  @override
  String get notesLoadPausedHelp =>
      'Dine noter vises her, så snart de er synkroniseret.';

  @override
  String get noteNewList => 'Ny liste';

  @override
  String get noteNew => 'Ny note';

  @override
  String get noteNewKinds => 'Ny liste eller kameranote';

  @override
  String get cardNotSynced => 'Endnu ikke synkroniseret';

  @override
  String cardPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billeder',
      one: '1 billede',
    );
    return '$_temp0';
  }

  @override
  String cardAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vedhæftede filer',
      one: '1 vedhæftet fil',
    );
    return '$_temp0';
  }

  @override
  String cardTickItem(String item) {
    return 'Afkryds $item';
  }

  @override
  String cardUntickItem(String item) {
    return 'Fjern afkrydsning af $item';
  }

  @override
  String cardOpenPicture(int number) {
    return 'Åbn billede $number';
  }

  @override
  String shareSharedBy(String name) {
    return 'Delt af $name';
  }

  @override
  String get actionSharing => 'Delt';

  @override
  String get actionMoveToTrash => 'Flyt til papirkurven';

  @override
  String get actionRemoveFromMine => 'Fjern fra mine noter';

  @override
  String get readOnlyInTrash => 'I papirkurven.';

  @override
  String get readOnlyViewOnly => 'Kun til visning.';

  @override
  String get readOnlyOwnerEdits =>
      'Kun den, der har delt noten, kan redigere den.';

  @override
  String readOnlySharedBy(String name) {
    return 'Delt af $name.';
  }

  @override
  String get noteArchived => 'Arkiveret';

  @override
  String get tagAdd => 'Tilføj etiket';

  @override
  String tagRemoveNamed(String tag) {
    return 'Fjern $tag';
  }

  @override
  String get starterList => 'Liste';

  @override
  String get starterAttachment => 'Billede eller lyd';

  @override
  String get attachmentPictureDeleted => 'Billedet er slettet';

  @override
  String get attachmentVoiceDeleted => 'Stemmenoten er slettet';

  @override
  String get attachmentAddLabel =>
      'Tilføj et billede, en optagelse eller en fil';

  @override
  String get attachmentAdd => 'Tilføj';

  @override
  String get pullOffline =>
      'Du er offline. Dine ændringer er gemt på denne enhed.';

  @override
  String get pullNoServer => 'Ingen server, allerede opdateret';

  @override
  String get pullSyncing => 'Synkroniserer …';

  @override
  String get pullUpToDate => 'Opdateret';

  @override
  String get pullFailed =>
      'Synkroniseringen mislykkedes. Dine ændringer er gemt på denne enhed.';

  @override
  String get searchClear => 'Ryd søgning';

  @override
  String get searchFilter => 'Filtrér noter';

  @override
  String searchFiltersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrér noter, $count filtre aktive',
      one: 'Filtrér noter, 1 filter aktivt',
    );
    return '$_temp0';
  }

  @override
  String get searchNoMatches => 'Ingen noter passer';

  @override
  String get searchNoMatchesHelp => 'Slå et filter fra for at se flere noter.';

  @override
  String get filterTitle => 'Filtrér noter';

  @override
  String get filterHelp => 'Vis kun noter, der passer';

  @override
  String filterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtre aktive',
      one: '1 filter aktivt',
    );
    return '$_temp0';
  }

  @override
  String get debugRecordingTitle => 'Fejlsøgningsoptagelse';

  @override
  String get debugStopRecording => 'Stop fejlsøgningsoptagelse';

  @override
  String get debugDiscard => 'Kassér';

  @override
  String get debugDiscardTitle => 'Kassere optagelsen?';

  @override
  String get debugDiscardMessage =>
      'Optagelsen og de problemer, du har markeret, går tabt.';

  @override
  String get debugShareFile => 'Del fil';

  @override
  String get debugPlay => 'Afspil';

  @override
  String get debugPause => 'Pause';

  @override
  String debugProblemHere(String time) {
    return 'Problem her ($time)';
  }

  @override
  String debugProblemAt(String time) {
    return 'Problem ved $time';
  }

  @override
  String get debugExpectation => 'Forventning';

  @override
  String get debugExpectationHint => 'Hvad skulle der være sket?';

  @override
  String get debugAdd => 'Tilføj';

  @override
  String get debugNoExpectation => '(ingen forventning)';

  @override
  String get debugProblemsHint =>
      'Gå til stedet, hvor det gik galt, og tryk på „Problem her“.\nVideoen gråtoner tekst og billeder; rapporten udelader det, du har skrevet.';

  @override
  String get debugCreateIssue => 'Opret issue';

  @override
  String get debugSaveReport => 'Gem fejlsøgningsrapport';

  @override
  String get debugBuilding => 'Opretter rapporten …';

  @override
  String get debugShareFailed => 'Rapporten kunne ikke deles';

  @override
  String get debugGithubFailed => 'GitHub kunne ikke åbnes';

  @override
  String get debugBuildFailed => 'Rapporten kunne ikke oprettes';

  @override
  String get actionMerge => 'Flet';

  @override
  String notesMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter flettet',
      one: '1 note flettet',
    );
    return '$_temp0';
  }

  @override
  String notesMergedKeptPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count noter flettet; billeder bliver hos deres noter i papirkurven',
      one: '1 note flettet; billeder bliver hos deres noter i papirkurven',
    );
    return '$_temp0';
  }

  @override
  String get notesMergePickTwo => 'Vælg mindst to noter at flette';

  @override
  String get notesMergeOwnOnly => 'Kun dine egne noter kan flettes';

  @override
  String get notesMergeFrozen =>
      'Ophæv frysningen af de frosne noter først, og flet dem derefter';

  @override
  String get notesMergeLocked =>
      'Åbn de låste noter først, og flet dem derefter';

  @override
  String get notesMergeFailed => 'Noterne kunne ikke flettes';

  @override
  String get filterSecrets => 'Hemmeligheder';

  @override
  String get filterSecretsHelp => 'Nøgler, tokens, id’er og adgangskoder';

  @override
  String get filterSearch => 'Søg';

  @override
  String get filterRegex => 'Regulært udtryk';

  @override
  String get filterMatchCase => 'Forskel på store og små bogstaver';

  @override
  String get searchHintRegex => 'Søg med et regex';

  @override
  String get searchHintMatchCase => 'Søg, skeln mellem store og små bogstaver';

  @override
  String get searchHintRegexMatchCase =>
      'Regex, skeln mellem store og små bogstaver';

  @override
  String get searchRegexIncomplete =>
      'Endnu ikke et fuldstændigt regulært udtryk: søger efter teksten, som den er skrevet';

  @override
  String get filterHas => 'Indeholder';

  @override
  String get filterPictures => 'Billeder';

  @override
  String get filterChecklists => 'Tjeklister';

  @override
  String get filterReminders => 'Påmindelser';

  @override
  String get filterTag => 'Etiketter';

  @override
  String get filterClear => 'Ryd filtre';

  @override
  String get lineText => 'Tekst';

  @override
  String get lineH1 => 'Overskrift 1';

  @override
  String get lineH2 => 'Overskrift 2';

  @override
  String get lineH3 => 'Overskrift 3';

  @override
  String get lineChecklist => 'Tjekliste';

  @override
  String get lineBullet => 'Punktliste';

  @override
  String get lineNumbered => 'Nummereret liste';

  @override
  String get lineQuote => 'Citat';

  @override
  String get lineCode => 'Kodeblok';

  @override
  String get editorLink => 'Link';

  @override
  String get slashWordsChecklist =>
      'todo to-do task checkbox list tjekliste opgave opgaver afkryds afhak færdig liste';

  @override
  String get slashWordsH1 => 'h1 title titel overskrift';

  @override
  String get slashWordsH2 =>
      'h2 subtitle undertitel underoverskrift mellemoverskrift';

  @override
  String get slashWordsH3 => 'h3 underoverskrift mellemoverskrift';

  @override
  String get slashWordsBullet =>
      'unordered ul dashes punkttegn stikord punkter bindestreger liste';

  @override
  String get slashWordsNumbered =>
      'ordered ol nummereret nummerering numre tal liste';

  @override
  String get slashWordsQuote => 'blockquote citation citat';

  @override
  String get slashWordsCode => 'pre snippet kode kodeblok programkode';

  @override
  String get slashWordsText =>
      'paragraph plain normal body afsnit brødtekst standard';

  @override
  String get slashDate => 'Dagens dato';

  @override
  String get slashWordsDate => 'date today now day dato i dag nu dag';

  @override
  String get slashWordsLink =>
      'url web address webadresse adresse internetadresse webside link';

  @override
  String get slashWordsAttachment =>
      'image img photo file voice recording attachment billede fil stemmenote optagelse vedhæftet lyd';

  @override
  String get barFormatting => 'Formatering';

  @override
  String get barList => 'Liste';

  @override
  String get barSelected => 'Markeret tekst';

  @override
  String get barStyles => 'Tekststile';

  @override
  String get barColors => 'Fremhævningsfarver';

  @override
  String get barLineStyles => 'Linjestile';

  @override
  String get toolOutdent => 'Formindsk indrykning';

  @override
  String get toolIndent => 'Forøg indrykning';

  @override
  String get toolBold => 'Fed';

  @override
  String get toolItalic => 'Kursiv';

  @override
  String get toolUnderline => 'Understreget';

  @override
  String get toolStrikethrough => 'Gennemstreget';

  @override
  String get toolInlineCode => 'Indlejret kode';

  @override
  String get toolHighlight => 'Fremhæv';

  @override
  String get toolAlignLeft => 'Venstrejustér';

  @override
  String get toolAlignCenter => 'Centrér';

  @override
  String get toolAlignRight => 'Højrejustér';

  @override
  String get toolAlignJustify => 'Lige margener';

  @override
  String get toolTextStyle => 'Farve og skrifttype';

  @override
  String get textStyleNone => 'Ingen';

  @override
  String get textStyleDefault => 'Standard';

  @override
  String get textStyleColor => 'Tekstfarve';

  @override
  String get textStyleFont => 'Skrifttype';

  @override
  String get textFontComic => 'Comic Sans';

  @override
  String get textFontHandwriting => 'Håndskrift';

  @override
  String get textFontTypewriter => 'Skrivemaskine';

  @override
  String get textFontRounded => 'Afrundet';

  @override
  String get textFontSlab => 'Slab';

  @override
  String get textFontMarker => 'Tusch';

  @override
  String get textStyleCustomHighlight => 'Egen fremhævning';

  @override
  String get textStyleCustomColor => 'Egen tekstfarve';

  @override
  String get colorGray => 'Grå';

  @override
  String get colorPickerHue => 'Farvetone';

  @override
  String get colorPickerSaturation => 'Mætning';

  @override
  String get colorPickerLightness => 'Lysstyrke';

  @override
  String get colorPickerBadHex => 'Brug #rgb eller #rrggbb';

  @override
  String get colorPickerApply => 'Anvend';

  @override
  String get toolRemoveHighlight => 'Fjern fremhævning';

  @override
  String get toolClearFormatting => 'Ryd formatering';

  @override
  String get toolRedo => 'Gentag';

  @override
  String get toolHideKeyboard => 'Skjul tastatur';

  @override
  String get editorEmptyItem => 'Tomt element';

  @override
  String get editorLinkCopied => 'Linket er kopieret';

  @override
  String get editorAddItem => 'Tilføj element';

  @override
  String editorCheckedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afkrydsede elementer',
      one: '1 afkrydset element',
    );
    return '$_temp0';
  }

  @override
  String get linkAdd => 'Tilføj link';

  @override
  String get linkEdit => 'Rediger link';

  @override
  String get linkTextHint => 'Tekst';

  @override
  String get commonOpen => 'Åbn';

  @override
  String get commonEdit => 'Rediger';

  @override
  String get commonRemove => 'Fjern';

  @override
  String get editorSlashHint => 'Tast / for flere muligheder';

  @override
  String get editorPastePicture => 'Indsæt billede';

  @override
  String get editorPlaceholder => 'Kom i gang med at skrive';

  @override
  String get commonTryAgain => 'Prøv igen';

  @override
  String get historyCurrent => 'Aktuelle version';

  @override
  String get historySavedOnPhone => 'Gemt på denne enhed';

  @override
  String get historyNoChanges => 'Ingen ændringer';

  @override
  String get historyEmptyTitle => 'Ingen tidligere versioner endnu';

  @override
  String get historyFetchFailed =>
      'Versioner fra dine andre enheder kunne ikke hentes.';

  @override
  String get historyOffline =>
      'Forbind til internettet for at se versioner fra dine andre enheder.';

  @override
  String diffAdded(int count) {
    return '$count tilføjet';
  }

  @override
  String diffRemoved(int count) {
    return '$count fjernet';
  }

  @override
  String diffChanged(int count) {
    return '$count ændret';
  }

  @override
  String diffLinesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linjer tilføjet',
      one: '1 linje tilføjet',
    );
    return '$_temp0';
  }

  @override
  String diffLinesRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linjer fjernet',
      one: '1 linje fjernet',
    );
    return '$_temp0';
  }

  @override
  String diffLinesChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linjer ændret',
      one: '1 linje ændret',
    );
    return '$_temp0';
  }

  @override
  String diffShowUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vis $count uændrede linjer',
      one: 'Vis 1 uændret linje',
    );
    return '$_temp0';
  }

  @override
  String diffUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uændrede linjer',
      one: '1 uændret linje',
    );
    return '$_temp0';
  }

  @override
  String get diffAddedMark => 'Tilføjet:';

  @override
  String get diffRemovedMark => 'Fjernet:';

  @override
  String get diffChangedMark => 'Ændret:';

  @override
  String get diffCheckedMark => 'Afkrydset:';

  @override
  String get diffUncheckedMark => 'Ikke afkrydset:';

  @override
  String get diffRemovedTitle => 'Gammel titel:';

  @override
  String get diffAddedTitle => 'Ny titel:';

  @override
  String get revisionNotSavedLead => 'Ikke gemt.';

  @override
  String get revisionNotSavedText =>
      'Denne ændring blev ikke gemt, fordi noten var blevet ændret på en anden enhed. Gendan den, eller kopiér det, du har brug for.';

  @override
  String get revisionAlreadyMatches =>
      'Noten svarer allerede til denne version';

  @override
  String get revisionRestoreFailed => 'Denne version kunne ikke gendannes';

  @override
  String get revisionRestoring => 'Gendanner …';

  @override
  String get revisionBackToList => 'Tilbage til versionslisten';

  @override
  String get revisionNewer => 'Nyere version';

  @override
  String get revisionOlder => 'Ældre version';

  @override
  String revisionPosition(int index, int count) {
    return '$index af $count';
  }

  @override
  String get revisionGone => 'Denne version er ikke længere tilgængelig.';

  @override
  String get revisionSameAsNext =>
      'Samme tekst som i den efterfølgende version.';

  @override
  String get revisionSameAsCurrent => 'Samme tekst som i den aktuelle version.';

  @override
  String get revisionEmpty => 'Denne version er tom.';

  @override
  String shareFailed(String name) {
    return 'Noten kunne ikke deles med $name';
  }

  @override
  String shareAccessFor(String name) {
    return 'Adgang for $name';
  }

  @override
  String shareRevoked(String name) {
    return '$name har ikke længere adgang';
  }

  @override
  String shareRevokeFailed(String name) {
    return 'Adgangen for $name kunne ikke fjernes';
  }

  @override
  String shareChangeFailed(String name) {
    return 'Adgangen for $name kunne ikke ændres';
  }

  @override
  String get shareSubtitle =>
      'Personer, du tilføjer, ser denne note i deres liste.';

  @override
  String get shareOffline => 'Forbind til internettet for at dele denne note.';

  @override
  String get shareSearchHint => 'Tilføj personer via navn eller e-mail';

  @override
  String get shareNoMatches =>
      'Ingen resultater. Du kan kun tilføje personer, der har en konto på denne server.';

  @override
  String get shareRecent => 'Senest delt med';

  @override
  String get sharePeople => 'Personer';

  @override
  String shareAddPerson(String name) {
    return 'Tilføj $name';
  }

  @override
  String get shareWithAccess => 'Personer med adgang';

  @override
  String shareYou(String name) {
    return '$name (dig)';
  }

  @override
  String get shareOwner => 'Ejer';

  @override
  String shareChangeAccess(String permission, String name) {
    return '$permission. Ændr adgangen for $name';
  }

  @override
  String get commonOffline => 'Offline';

  @override
  String commonDeleteItem(String name) {
    return 'Slet $name';
  }

  @override
  String get commonMoveUp => 'Flyt op';

  @override
  String get commonMoveDown => 'Flyt ned';

  @override
  String get commonMoveToTop => 'Flyt helt op';

  @override
  String get commonMoveToBottom => 'Flyt helt ned';

  @override
  String commonPosition(int index, int count) {
    return '$index af $count';
  }

  @override
  String get addToNote => 'Tilføj til noten';

  @override
  String get addPhotoUnsupported =>
      'Dette billede kunne ikke tilføjes. Prøv med JPEG eller PNG.';

  @override
  String get addMicDenied =>
      'Giv i indstillingerne adgang til mikrofonen for at optage';

  @override
  String get addTakePhoto => 'Tag et billede';

  @override
  String get addChoosePhoto => 'Vælg billeder';

  @override
  String get addRecordAudio => 'Optag lyd';

  @override
  String get recordingTitle => 'Optagelse';

  @override
  String get recordingHelp =>
      'Tal helt normalt. Optagelsen forbliver på denne enhed, indtil den er uploadet.';

  @override
  String get recordingReviewTitle => 'Din optagelse';

  @override
  String recordingReviewHelp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sekunder. Lyt til optagelsen, og gem den eller optag den igen.',
      one: '1 sekund. Lyt til optagelsen, og gem den eller optag den igen.',
    );
    return '$_temp0';
  }

  @override
  String get recordingStoppedAtLimit =>
      'Maksimal længde nået. Lyt til optagelsen, og gem den eller optag den igen.';

  @override
  String recordingElapsed(String time) {
    return 'Optager, $time';
  }

  @override
  String get recordingStop => 'Stop';

  @override
  String get recordingDiscard => 'Kassér';

  @override
  String get recordingAgain => 'Én gang til';

  @override
  String get voiceOffline =>
      'Du kan afspille denne stemmenote, når du er online igen';

  @override
  String get voiceNote => 'Stemmenote';

  @override
  String get voiceLoadFailed => 'Kunne ikke indlæse';

  @override
  String get attachmentUploading => 'Uploader …';

  @override
  String get attachmentUploadFailed => 'Upload mislykkedes';

  @override
  String voicePosition(String name) {
    return 'Position i $name';
  }

  @override
  String audioSave(String name) {
    return 'Gem $name';
  }

  @override
  String get audioSaveDialog => 'Gem lyd';

  @override
  String audioSaved(String name) {
    return '$name gemt';
  }

  @override
  String get audioSaveFailed => 'Lyden kunne ikke gemmes';

  @override
  String get pictureAllowPhotos =>
      'Giv i indstillingerne adgang til billeder for at gemme billeder';

  @override
  String get pictureCopy => 'Kopiér billede';

  @override
  String get pictureCopied => 'Billedet er kopieret';

  @override
  String get pictureCopyFailed => 'Billedet kunne ikke kopieres';

  @override
  String get pictureSaved => 'Gemt i billeder';

  @override
  String get pictureSaveFailed => 'Billedet kunne ikke gemmes';

  @override
  String get pictureOffline => 'Dette billede vises, når du er online igen';

  @override
  String get pictureLoadFailed => 'Dette billede kunne ikke indlæses';

  @override
  String get pictureShowTags => 'Vis genkendte etiketter';

  @override
  String get pictureHideTags => 'Skjul genkendte etiketter';

  @override
  String get pictureFindingTags => 'Finder etiketter';

  @override
  String get pictureTagsFailed => 'Etiketterne kunne ikke hentes';

  @override
  String get pictureTagsNotYet =>
      'Billedet er ikke blevet analyseret endnu. Prøv igen om lidt.';

  @override
  String pictureSearchTag(String tag) {
    return 'Søg i dine noter efter $tag';
  }

  @override
  String get pictureGrabText => 'Hent tekst fra billede';

  @override
  String get pictureReadingText => 'Læser billedets tekst';

  @override
  String get pictureOpenNote => 'Åbn note';

  @override
  String get pictureTextAdded => 'Teksten er tilføjet til noten';

  @override
  String get pictureNoText => 'Der blev ikke fundet nogen tekst i billedet';

  @override
  String get pictureTextFailed => 'Billedet kunne ikke læses';

  @override
  String get pictureSelectText => 'Markér tekst';

  @override
  String pictureWordsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ord markeret',
      one: '1 ord markeret',
    );
    return '$_temp0';
  }

  @override
  String get pictureSelectHint =>
      'Hold på et ord og træk for at markere tekst, eller hold ved siden af og træk en ramme';

  @override
  String get pictureInsertText => 'Indsæt i noten';

  @override
  String get pictureTextCopied => 'Teksten er kopieret';

  @override
  String get pictureSaveToPhotos => 'Gem i billeder';

  @override
  String attachmentRetry(String name) {
    return 'Prøv igen, $name';
  }

  @override
  String pictureOpen(String name) {
    return '$name, åbn';
  }

  @override
  String get groupPinned => 'Fastgjort';

  @override
  String get groupOthers => 'Øvrige';

  @override
  String get groupArchived => 'Arkiveret';

  @override
  String get groupPictureMatches => 'Billeder, der måske passer';

  @override
  String get noteBackground => 'Baggrund';

  @override
  String get notePattern => 'Mønster';

  @override
  String get noteColorDefault => 'Standard';

  @override
  String get patternDots => 'Prikker';

  @override
  String get patternGrid => 'Kvadrater';

  @override
  String get patternLines => 'Linjer';

  @override
  String get patternWaves => 'Bølger';

  @override
  String get patternGroceries => 'Indkøb';

  @override
  String get patternMusic => 'Musik';

  @override
  String get patternTravel => 'Rejser';

  @override
  String get patternCode => 'Kode';

  @override
  String get viewLayout => 'Layout';

  @override
  String get viewMasonry => 'Mosaik';

  @override
  String get viewGrid => 'Kvadrater';

  @override
  String get viewList => 'Liste';

  @override
  String get viewSortBy => 'Sortér efter';

  @override
  String get viewDateEdited => 'Redigeringsdato';

  @override
  String get viewDateCreated => 'Oprettelsesdato';

  @override
  String get viewTitle => 'Titel';

  @override
  String get viewSize => 'Størrelse';

  @override
  String get viewLargestFirst => 'Største først';

  @override
  String get viewSmallestFirst => 'Mindste først';

  @override
  String get viewAtoZ => 'A til Å';

  @override
  String get viewZtoA => 'Å til A';

  @override
  String get viewNewestFirst => 'Nyeste først';

  @override
  String get viewOldestFirst => 'Ældste først';

  @override
  String get noteUnsynced => 'Ændringer endnu ikke synkroniseret';

  @override
  String get noteOnThisPhone => 'På denne enhed';

  @override
  String get noteGone => 'Denne note er ikke længere tilgængelig';

  @override
  String get reminderRemoved => 'Påmindelsen er fjernet';

  @override
  String get versionRestored => 'Versionen er gendannet';

  @override
  String get attachmentPictureAdded => 'Billede tilføjet';

  @override
  String get attachmentVoiceAdded => 'Stemmenote tilføjet';

  @override
  String get attachmentPictureAddedOffline =>
      'Billede tilføjet. Uploades, når du er online igen.';

  @override
  String get attachmentVoiceAddedOffline =>
      'Stemmenote tilføjet. Uploades, når du er online igen.';

  @override
  String get attachmentPictureAddFailed => 'Billedet kunne ikke tilføjes';

  @override
  String get attachmentVoiceAddFailed => 'Stemmenoten kunne ikke tilføjes';

  @override
  String get attachmentAudioAdded => 'Lydfil tilføjet';

  @override
  String get attachmentAudioAddedOffline =>
      'Lydfil tilføjet. Uploades, når du er online igen.';

  @override
  String get attachmentAudioAddFailed => 'Lydfilen kunne ikke tilføjes';

  @override
  String get attachmentTooBig => 'Filer over 50 MB kan ikke tilføjes.';

  @override
  String get attachmentAudioDeleted => 'Lydfilen er slettet';

  @override
  String get audioFileOffline =>
      'Du kan afspille denne lydfil, når du er online igen';

  @override
  String get noteTitleHint => 'Titel';

  @override
  String get viewOrder => 'Rækkefølge';

  @override
  String get viewCards => 'Kort';

  @override
  String get viewCardPictures => 'Billeder på kort';

  @override
  String get viewCardPicturesHelp => 'Vis en notes billeder på dens kort';

  @override
  String get slashMenuLabel => 'Indsæt';

  @override
  String get slashNoResults => 'Ingen resultater';

  @override
  String get noteColor => 'Farve';

  @override
  String cardChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuldført',
      one: '1 fuldført',
    );
    return '$_temp0';
  }

  @override
  String cardAllChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count fuldførte',
      one: '1 af 1 fuldført',
    );
    return '$_temp0';
  }

  @override
  String get shareSheetTitle => 'Ny note';

  @override
  String shareTag(String name) {
    return 'Etiket $name';
  }

  @override
  String get shareSignIn => 'Log ind i Anchor for at gemme delt indhold.';

  @override
  String get shareOpenApp => 'Åbn Anchor';

  @override
  String get shareNothing => 'Her er intet, som Anchor kan gemme.';

  @override
  String shareNotAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer kunne ikke tilføjes.',
      one: '1 fil kunne ikke tilføjes.',
    );
    return '$_temp0';
  }

  @override
  String shareUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count filer kan ikke tilføjes. Anchor understøtter kun billeder og lydfiler.',
      one:
          '1 fil kan ikke tilføjes. Anchor understøtter kun billeder og lydfiler.',
    );
    return '$_temp0';
  }

  @override
  String shareTooBig(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer er større end 50 MB og kan ikke tilføjes.',
      one: '1 fil er større end 50 MB og kan ikke tilføjes.',
    );
    return '$_temp0';
  }

  @override
  String get shareOverLimit => 'Kun de første 20 filer tilføjes.';

  @override
  String shareRemoveItem(String name) {
    return 'Fjern $name';
  }

  @override
  String get actionLock => 'Lås';

  @override
  String get actionChangeLock => 'Skift lås';

  @override
  String get actionRemoveLock => 'Fjern lås';

  @override
  String get lockSheetTitle => 'Lås';

  @override
  String get lockSheetChangeTitle => 'Skift lås';

  @override
  String get lockSheetSubtitle => 'Hvad der åbner noten';

  @override
  String get lockKindBiometric => 'Fingeraftryk eller ansigt';

  @override
  String get lockKindBiometricHelp => 'Eller telefonens egen skærmlås';

  @override
  String get lockKindPin => 'Pinkode';

  @override
  String get lockKindPinHelp => 'Én pinkode til alle dine låste noter';

  @override
  String get lockKindPattern => 'Mønster';

  @override
  String get lockKindPatternHelp => 'Ét mønster til alle dine låste noter';

  @override
  String get lockKindTap => 'Bare et tryk';

  @override
  String get lockKindTapHelp => 'Skjuler noten, indtil du trykker';

  @override
  String noteLockedWith(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biometric': 'Låst med dit fingeraftryk eller ansigt',
      'pin': 'Låst med din pinkode',
      'pattern': 'Låst med dit mønster',
      'other': 'Låst med et tryk',
    });
    return '$_temp0';
  }

  @override
  String noteLockChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biometric': 'Nu låst med dit fingeraftryk eller ansigt',
      'pin': 'Nu låst med din pinkode',
      'pattern': 'Nu låst med dit mønster',
      'other': 'Nu låst med et tryk',
    });
    return '$_temp0';
  }

  @override
  String get noteLockRemoved => 'Låsen er fjernet';

  @override
  String notesLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter er låst',
      one: 'Noten er låst',
    );
    return '$_temp0';
  }

  @override
  String notesLockedSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count noter er låst. Låste noter, du ikke har åbnet, beholder deres lås.',
      one:
          '1 note er låst. Låste noter, du ikke har åbnet, beholder deres lås.',
    );
    return '$_temp0';
  }

  @override
  String notesLockOpenFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Åbn disse noter for at skifte deres låse',
      one: 'Åbn denne note for at skifte dens lås',
    );
    return '$_temp0';
  }

  @override
  String lockNeedsServer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Det kræver forbindelse til serveren at angive en pinkode',
      'other': 'Det kræver forbindelse til serveren at angive et mønster',
    });
    return '$_temp0';
  }

  @override
  String lockChangeNeedsServer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Det kræver forbindelse til serveren at ændre pinkoden',
      'other': 'Det kræver forbindelse til serveren at ændre mønsteret',
    });
    return '$_temp0';
  }

  @override
  String get lockUntitled => 'Låst note';

  @override
  String get lockTapToUnlock => 'Tryk for at låse op';

  @override
  String get lockUnlock => 'Lås op';

  @override
  String get lockEnterPin => 'Indtast din pinkode';

  @override
  String get lockDrawPattern => 'Tegn dit mønster';

  @override
  String get lockUseBiometric =>
      'Brug dit fingeraftryk, ansigt eller din skærmlås';

  @override
  String lockBiometricReason(String title) {
    return 'Lås „$title“ op';
  }

  @override
  String get lockTooManyTries =>
      'For mange forsøg. Lås din telefon op, og prøv igen.';

  @override
  String get lockCantCheck =>
      'Kan ikke kontrolleres på denne telefon endnu. Opret forbindelse til internettet, og prøv igen.';

  @override
  String lockWrong(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Forkert pinkode',
      'other': 'Forkert mønster',
    });
    return '$_temp0';
  }

  @override
  String get lockPatternGrid =>
      'Mønstergitter. Træk hen over mindst 4 prikker.';

  @override
  String get lockPinErase => 'Slet ciffer';

  @override
  String lockPinDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cifre',
      one: '1 ciffer',
      zero: 'Ingen cifre',
    );
    return '$_temp0';
  }

  @override
  String lockSetupTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Pinkode',
      'other': 'Mønster',
    });
    return '$_temp0';
  }

  @override
  String lockSetupChoose(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Vælg en pinkode',
      'other': 'Tegn et mønster',
    });
    return '$_temp0';
  }

  @override
  String lockSetupChooseNew(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Vælg en ny pinkode',
      'other': 'Tegn et nyt mønster',
    });
    return '$_temp0';
  }

  @override
  String lockSetupConfirm(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Indtast pinkoden igen',
      'other': 'Tegn mønsteret igen',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupCurrentHelp => 'Den, du bruger nu';

  @override
  String lockSetupChooseHelp(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': '4 til 12 cifre. Den åbner alle noter, du låser med en pinkode.',
      'other':
          'Forbind mindst 4 prikker. Det åbner alle noter, du låser med et mønster.',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupConfirmHelp => 'For en sikkerheds skyld';

  @override
  String lockSetupNotYours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Det er ikke din pinkode',
      'other': 'Det er ikke dit mønster',
    });
    return '$_temp0';
  }

  @override
  String lockSetupBadShape(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Brug 4 til 12 cifre',
      'other': 'Forbind mindst 4 prikker, hver kun én gang',
    });
    return '$_temp0';
  }

  @override
  String lockSetupMismatch(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Pinkoderne stemte ikke overens. Prøv igen.',
      'other': 'Mønstrene stemte ikke overens. Prøv igen.',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupForgot => 'Glemt? Brug din adgangskode';

  @override
  String get lockSetupPasswordTitle => 'Adgangskoden til din konto';

  @override
  String lockErrorWrongProof(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Forkert pinkode eller adgangskode',
      'other': 'Forkert mønster eller adgangskode',
    });
    return '$_temp0';
  }

  @override
  String lockErrorInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'En pinkode har 4 til 12 cifre',
      'other': 'Et mønster forbinder mindst 4 prikker',
    });
    return '$_temp0';
  }

  @override
  String get lockErrorUnsupported =>
      'Din server understøtter endnu ikke låste noter';

  @override
  String lockErrorOffline(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Pinkoden kunne ikke gemmes. Det kræver forbindelse til serveren.',
      'other':
          'Mønsteret kunne ikke gemmes. Det kræver forbindelse til serveren.',
    });
    return '$_temp0';
  }

  @override
  String lockSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Pinkoden er gemt',
      'other': 'Mønsteret er gemt',
    });
    return '$_temp0';
  }

  @override
  String get settingsNoteLocks => 'Notelåse';

  @override
  String settingsLockSet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Angiv pinkode',
      'other': 'Angiv mønster',
    });
    return '$_temp0';
  }

  @override
  String settingsLockChange(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Skift pinkode',
      'other': 'Skift mønster',
    });
    return '$_temp0';
  }

  @override
  String settingsLockHelp(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Åbner de noter, du låser med en pinkode',
      'other': 'Åbner de noter, du låser med et mønster',
    });
    return '$_temp0';
  }

  @override
  String get cardLocked => 'Låst';

  @override
  String get cardUnlocked => 'Låst, åben indtil skærmen slukker';

  @override
  String get settingsBackup => 'Sikkerhedskopi';

  @override
  String get backupExport => 'Eksportér sikkerhedskopi';

  @override
  String get backupExportHelp =>
      'Gem alle noter, etiketter, billeder og optagelser i én fil';

  @override
  String get backupExporting => 'Opretter sikkerhedskopien …';

  @override
  String get backupSaveTitle => 'Gem sikkerhedskopien';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter er gemt i sikkerhedskopien',
      one: '1 note er gemt i sikkerhedskopien',
    );
    return '$_temp0';
  }

  @override
  String backupMissingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vedhæftede filer var ikke på denne telefon og kunne ikke hentes.',
      one: '1 vedhæftet fil var ikke på denne telefon og kunne ikke hentes.',
    );
    return '$_temp0';
  }

  @override
  String get backupExportFailed => 'Sikkerhedskopien kunne ikke oprettes';

  @override
  String get backupRestore => 'Gendan sikkerhedskopi';

  @override
  String get backupRestoreHelp =>
      'Hent noterne tilbage fra en sikkerhedskopifil. Noter, der allerede er her, forbliver uændrede';

  @override
  String get backupRestoring => 'Gendanner …';

  @override
  String get backupPickTitle => 'Vælg en Anchor-sikkerhedskopi';

  @override
  String get backupOpenFailed => 'Filen kunne ikke åbnes';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter er gendannet',
      one: '1 note er gendannet',
    );
    return '$_temp0';
  }

  @override
  String backupAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count var her allerede.',
      one: '1 var her allerede.',
    );
    return '$_temp0';
  }

  @override
  String get backupNothingToRestore =>
      'Intet at gendanne: Alle noter er her allerede';

  @override
  String get backupRestoreFailed => 'Sikkerhedskopien kunne ikke gendannes';

  @override
  String get backupNotABackup => 'Denne fil er ikke en Anchor-sikkerhedskopi';

  @override
  String get backupDamaged => 'Denne sikkerhedskopi er beskadiget';

  @override
  String get backupTooNew =>
      'Denne sikkerhedskopi er fra en nyere version af Anchor. Opdater appen for at gendanne den.';

  @override
  String get attachmentFileAdded => 'Filen er tilføjet';

  @override
  String get attachmentFileAddedOffline =>
      'Filen er tilføjet. Den uploades, når du er online igen.';

  @override
  String get attachmentFileAddFailed => 'Filen kunne ikke tilføjes';

  @override
  String get attachmentFileDeleted => 'Filen er slettet';

  @override
  String attachmentsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vedhæftede filer tilføjet',
      one: '1 vedhæftet fil tilføjet',
    );
    return '$_temp0';
  }

  @override
  String attachmentsAddedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vedhæftede filer tilføjet. De uploades, når du er online igen.',
      one: '1 vedhæftet fil tilføjet. Den uploades, når du er online igen.',
    );
    return '$_temp0';
  }

  @override
  String get pictureInTextCamera => 'Tag et billede';

  @override
  String get pictureInTextChoose => 'Vælg billeder';

  @override
  String get pictureCrop => 'Beskær';

  @override
  String get pictureCropReset => 'Nulstil';

  @override
  String get cameraFlashOff => 'Blitz fra';

  @override
  String get cameraFlashOn => 'Blitz til';

  @override
  String get cameraNone => 'Der blev ikke fundet noget kamera';

  @override
  String get cameraNoPermission =>
      'Anchor skal have adgang til kameraet for at tage billeder';

  @override
  String get cameraFailed => 'Kameraet kunne ikke startes';

  @override
  String get cameraSwitch => 'Skift kamera';

  @override
  String get cameraShutter => 'Tag et billede';

  @override
  String get cameraPointAtPage => 'Ret kameraet mod en side';

  @override
  String get cameraPageFound => 'Siden er fundet';

  @override
  String cameraTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billeder taget',
      one: '1 billede taget',
    );
    return '$_temp0';
  }

  @override
  String cameraPicturesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billeder tilføjet',
      one: '1 billede tilføjet',
    );
    return '$_temp0';
  }

  @override
  String get inlinePicture => 'Billede';

  @override
  String get inlinePictureRetake => 'Tag igen';

  @override
  String get inlinePictureMirrorHorizontally => 'Spejlvend vandret';

  @override
  String get inlinePictureMirrorVertically => 'Spejlvend lodret';

  @override
  String get inlinePictureAddCaption => 'Tilføj billedtekst';

  @override
  String get inlinePictureEditCaption => 'Redigér billedtekst';

  @override
  String get inlinePictureCaptionHint => 'Billedtekst';

  @override
  String get inlinePictureChangeFailed => 'Billedet kunne ikke ændres';

  @override
  String get inlinePictureResize => 'Skift billedstørrelse';

  @override
  String get fileOffline => 'Filen kan åbnes, når du er online igen';

  @override
  String get fileLoadFailed => 'Filen kunne ikke indlæses';

  @override
  String get fileNoApp =>
      'Ingen app på denne telefon kan åbne den. Gem den i stedet.';

  @override
  String get fileSaveDialog => 'Gem fil';

  @override
  String fileSaved(String name) {
    return '$name gemt';
  }

  @override
  String get fileSaveFailed => 'Filen kunne ikke gemmes';

  @override
  String fileOpen(String name) {
    return 'Åbn $name';
  }

  @override
  String fileSave(String name) {
    return 'Gem $name';
  }

  @override
  String get addTakeSeveral => 'Tag flere';

  @override
  String get addFiles => 'Filer';

  @override
  String get addFolder => 'Mappe';

  @override
  String get addFolderFailed => 'Mappen kunne ikke læses';

  @override
  String get addFolderEmpty => 'Mappen er tom';

  @override
  String get actionAddImage => 'Tilføj billede';

  @override
  String get actionTakePicture => 'Tag billede';

  @override
  String get actionTakeSeveral => 'Tag flere';

  @override
  String get actionFreeze => 'Frys';

  @override
  String get actionUnfreeze => 'Ophæv frysning';

  @override
  String get noteFreezeHelp =>
      'Ingen kan ændre eller slette den, før du ophæver frysningen';

  @override
  String get noteFreezeFailed =>
      'Noten kunne ikke fryses. Det kræver forbindelse til serveren.';

  @override
  String get noteUnfreezeFailed =>
      'Frysningen kunne ikke ophæves. Det kræver forbindelse til serveren.';

  @override
  String notesFrozen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter er frosset',
      one: 'Noten er frosset',
    );
    return '$_temp0';
  }

  @override
  String notesUnfrozen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noter er tøet op',
      one: 'Noten er tøet op',
    );
    return '$_temp0';
  }

  @override
  String notesFrozenStay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Frosne noter kan ikke slettes. Ophæv frysningen først.',
      one: 'En frossen note kan ikke slettes. Ophæv frysningen først.',
    );
    return '$_temp0';
  }

  @override
  String get notesLockOrFreeze => 'Lås eller frys';

  @override
  String get readOnlyFrozenByOwner =>
      'Ejeren har frosset den, så den kan ikke ændres.';

  @override
  String get notePublicCanView => 'Offentlig: Alle med linket kan se den';

  @override
  String get notePublicCanEdit => 'Offentlig: Alle med linket kan redigere den';

  @override
  String get cardFrozen => 'Frosset';

  @override
  String get noteNewCamera => 'Kameranote';

  @override
  String get actionReminder => 'Påmindelse';

  @override
  String get actionCheckboxes => 'Afkrydsningsfelter';

  @override
  String get actionModifyQuickActions => 'Tilpas hurtighandlinger';

  @override
  String get settingsQuickActions => 'Hurtighandlinger';

  @override
  String get settingsQuickActionsHelp =>
      'I notens øverste bjælke, i denne rækkefølge. Der er plads til op til 5. Træk for at ændre rækkefølgen.';

  @override
  String get settingsQuickActionsEmpty => 'Ingen. Alt ligger under Mere.';

  @override
  String get settingsMoreActions => 'Under Mere';

  @override
  String get settingsMoreActionsHelp =>
      'Slå en fra for ikke at vise den nogen steder. Tryk på + for at lægge den i den øverste bjælke.';

  @override
  String get settingsQuickActionsReset => 'Nulstil hurtighandlinger';

  @override
  String settingsAddToBar(String action) {
    return 'Læg $action i den øverste bjælke';
  }

  @override
  String settingsMoveAction(String action) {
    return 'Flyt $action';
  }

  @override
  String settingsRemoveFromBar(String action) {
    return 'Fjern $action fra den øverste bjælke';
  }

  @override
  String get settingsCopySetup => 'Kopiér opsætning';

  @override
  String get settingsPasteSetup => 'Indsæt opsætning';

  @override
  String get settingsSetupCopied => 'Hurtighandlingerne er kopieret';

  @override
  String get settingsSetupPasted => 'Hurtighandlingerne er indsat';

  @override
  String get settingsSetupPasteFailed =>
      'Udklipsholderen indeholder ingen kopierede hurtighandlinger';

  @override
  String get authMagicCodeUsed =>
      'Denne QR-kode eller magiske link er udløbet. Opret en ny under Indstillinger på nettet.';

  @override
  String get magicLoginScan => 'Scan QR-kode';

  @override
  String get magicLoginScanTitle => 'Scan QR-koden til magisk login';

  @override
  String get magicLoginScanHint =>
      'Åbn Indstillinger på nettet, og tryk på „Vis QR-kode“ under „Log ind på din telefon“. Peg derefter kameraet mod den.';

  @override
  String get magicLoginNotOurs =>
      'Den QR-kode er ikke et magisk login. Brug den fra Indstillinger på nettet.';

  @override
  String get magicLoginNoPermission =>
      'Anchor skal have adgang til kameraet for at scanne QR-koden';

  @override
  String get magicLoginSigningIn => 'Logger ind …';

  @override
  String get magicLoginAlreadySignedIn =>
      'Du er allerede logget ind. Log først ud for at bruge et magisk link.';

  @override
  String liveImageConnecting(String device) {
    return 'Forbinder til $device …';
  }

  @override
  String liveImageWaiting(String device) {
    return 'Venter på $device. Åbn Anchor dér for at vise det.';
  }

  @override
  String liveImageScreenPaused(String device) {
    return '$device deler ikke sin skærm lige nu.';
  }

  @override
  String liveImageCameraPaused(String device) {
    return '$device kan ikke vise sit kamera lige nu.';
  }

  @override
  String get liveImageSomeDevice => 'den enhed, der tilføjede det';

  @override
  String get liveImageBadge => 'Live';

  @override
  String get liveImageCamera => 'Livekamera';

  @override
  String get liveImageScreen => 'Liveskærm';

  @override
  String get liveImageSoundOn => 'Slå lyden til';

  @override
  String get liveImageSoundOff => 'Slå lyden fra';

  @override
  String get liveImageMicMuted => 'Mikrofonen er slået fra';

  @override
  String liveImageViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ser med',
      one: '1 ser med',
      zero: 'Ingen ser med',
    );
    return '$_temp0';
  }

  @override
  String get liveImageStillKept => 'Stillbillede føjet til de vedhæftede filer';

  @override
  String get liveImageStillFailed =>
      'Stillbilledet af livebilledet kunne ikke gemmes';

  @override
  String get liveImageCameraOff => 'Dit kamera er slået fra.';

  @override
  String get liveImageTurnCameraOn => 'Slå kameraet til';

  @override
  String get liveImageCameraFailed => 'Kameraet kunne ikke slås til';

  @override
  String get liveImageMute => 'Slå mikrofonen fra';

  @override
  String get liveImageUnmute => 'Slå mikrofonen til';

  @override
  String get addLiveCamera => 'Livekamera';

  @override
  String get liveCameraTitle => 'Livekamera';

  @override
  String get liveCameraSubtitle =>
      'Viser denne telefons kamera live i noten på alle enheder, der åbner den, så længe Anchor er åben her.';

  @override
  String get liveCameraFront => 'Front';

  @override
  String get liveCameraBack => 'Tilbage';

  @override
  String get liveCameraMic => 'Mikrofon';

  @override
  String get liveCameraMicHint =>
      'Sender også lyden fra denne telefon; du kan slå den fra, mens der sendes live.';

  @override
  String get liveCameraAdd => 'Tilføj til noten';

  @override
  String get liveCameraNoCamera => 'Intet kamera kunne slås til.';

  @override
  String get flowchart => 'Rutediagram';

  @override
  String get slashWordsFlowchart =>
      'diagram chart flow process boxes arrows decision rutediagram flowdiagram forløb proces bokse pile beslutning';

  @override
  String get flowchartNew => 'Nyt rutediagram';

  @override
  String get flowchartEdit => 'Redigér rutediagram';

  @override
  String get flowchartAdd => 'Tilføj';

  @override
  String get flowchartStep => 'Trin';

  @override
  String get flowchartDecision => 'Beslutning';

  @override
  String get flowchartEnd => 'Slut';

  @override
  String get flowchartStartOrEnd => 'Start eller slut';

  @override
  String get flowchartWrite => 'Skriv';

  @override
  String get flowchartNextStep => 'Næste trin';

  @override
  String get flowchartFit => 'Vis alt';

  @override
  String get flowchartRemove => 'Fjern diagram';

  @override
  String get flowchartBoxText => 'Tekst i boksen';

  @override
  String get flowchartArrowText => 'Tekst på pilen';

  @override
  String get flowchartArrowHint => 'Etiket, fx ja';

  @override
  String get flowchartDiscardTitle => 'Kassere ændringerne?';

  @override
  String get flowchartDiscardMessage =>
      'Ændringerne i dette rutediagram er ikke blevet gemt.';

  @override
  String get flowchartDiscard => 'Kassér';

  @override
  String get flowchartRemoveTitle => 'Fjerne rutediagrammet?';

  @override
  String get flowchartRemoveMessage =>
      'Diagrammet fjernes fra noten. Med „Fortryd“ i noten får du det tilbage.';

  @override
  String flowchartCanvas(int boxes, int arrows) {
    return 'Rutediagram med $boxes bokse og $arrows pile. Tryk på en boks for at vælge den, og tryk igen for at skrive.';
  }

  @override
  String flowchartLabel(String name) {
    return 'Rutediagram: $name';
  }

  @override
  String get flowchartOpenHint =>
      'Åbner rutediagrammet, så du kan redigere det';

  @override
  String get pageScanTitle => 'Scan side';

  @override
  String get pageScanStraighten => 'Ret op';

  @override
  String get pageScanWhole => 'Hele billedet';

  @override
  String get pageScanFinding => 'Finder siden …';

  @override
  String get pageScanFound =>
      'Træk i et hjørne for at tilpasse rammen til siden.';

  @override
  String get pageScanNotFound =>
      'Ingen side fundet. Træk hjørnerne hen på sidens hjørner.';

  @override
  String get pageScanCorner => 'Sidehjørne';

  @override
  String get inlinePictureStraighten => 'Ret siden op';

  @override
  String get scanTitle => 'Scanning';

  @override
  String get scanNew => 'Ny scanning';

  @override
  String get scanAdd => 'Tilføj';

  @override
  String get scanDocument => 'Scan dokument';

  @override
  String get scanPage => 'Side';

  @override
  String scanPageNumber(int number, int count) {
    return 'Side $number af $count';
  }

  @override
  String scanPageNumberShort(int number) {
    return 'Side $number';
  }

  @override
  String scanPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sider',
      one: '1 side',
    );
    return '$_temp0';
  }

  @override
  String get scanBrightness => 'Lysstyrke';

  @override
  String get scanContrast => 'Kontrast';

  @override
  String get scanCleanup => 'Udjævn';

  @override
  String get scanThreshold => 'Blæk';

  @override
  String get scanCorners => 'Hjørner';

  @override
  String get scanTurnLeft => 'Drej til venstre';

  @override
  String get scanTurnRight => 'Drej til højre';

  @override
  String get scanProfileBw => 'S/H';

  @override
  String get scanProfileWhiteboard => 'Whiteboard';

  @override
  String get scanProfileText => 'Farvet tekst';

  @override
  String get scanProfileColor => 'Fuld farve';

  @override
  String get scanLookForAll => 'Brug til alle sider';

  @override
  String get scanMovePage => 'Flyt side';

  @override
  String get scanDeletePage => 'Slet side';

  @override
  String get scanNameHint => 'Navn til PDF’en';

  @override
  String get scanPhotoMissing =>
      'Nogle billeder er endnu ikke på denne telefon. Prøv igen om lidt.';

  @override
  String get scanPdfFailed => 'PDF’en kunne ikke oprettes.';

  @override
  String get scanSharePdf => 'Del PDF';

  @override
  String get scanSavePdf => 'Gem PDF';

  @override
  String get scanMakingPdf => 'Opretter PDF …';

  @override
  String get scanPdfSaved => 'PDF’en er gemt';

  @override
  String get scanNoPages =>
      'Ingen sider endnu. Tag eller vælg billeder af siderne.';

  @override
  String get scanTakePhotos => 'Tag billeder';

  @override
  String get scanPdfPaper => 'Papir';

  @override
  String get scanPaperLetter => 'Letter';

  @override
  String get scanPaperFit => 'Billedstørrelse';

  @override
  String get scanPdfMargin => 'Margen';

  @override
  String get scanMarginNone => 'Ingen';

  @override
  String scanMarginMm(int mm) {
    return '$mm mm';
  }

  @override
  String get scanPdfQuality => 'Kvalitet';

  @override
  String get scanQualitySmall => 'Lille';

  @override
  String get scanQualityStandard => 'Standard';

  @override
  String get scanQualityHigh => 'Høj';

  @override
  String get scanRemove => 'Fjern scanning';

  @override
  String get scanOpenHint => 'Åbner scanningen, så du kan ændre den';

  @override
  String get scanFromGallery => 'Fra galleri';

  @override
  String get settingsServer => 'Server';

  @override
  String get settingsServerAddresses => 'Adresser';

  @override
  String settingsServerAddressInUse(String address) {
    return 'I brug: $address';
  }

  @override
  String get serverAddressesTitle => 'Serveradresser';

  @override
  String get serverAddressesOrder => 'Prøves i denne rækkefølge';

  @override
  String get serverAddressesHelp =>
      'Tilføj flere adresser til den samme server, fx dens adresse derhjemme og en via VPN til, når du er ude. Appen prøver dem i rækkefølge og bruger den første, der svarer. Dine noter og din konto er de samme på alle adresser.';

  @override
  String get serverAddressesMain => 'Hovedadresse';

  @override
  String get serverAddressesInUse => 'I brug';

  @override
  String get serverAddressesMainInUse => 'Hovedadresse · I brug';

  @override
  String serverAddressesMoveUp(String address) {
    return 'Flyt $address op';
  }

  @override
  String serverAddressesMoveDown(String address) {
    return 'Flyt $address ned';
  }

  @override
  String serverAddressesRemove(String address) {
    return 'Fjern $address';
  }

  @override
  String get serverAddressesAdd => 'Tilføj adresse';

  @override
  String get serverAddressesAddHint => 'http://192.168.1.20:3000';

  @override
  String get serverAddressesAlreadyAdded =>
      'Denne adresse er allerede på listen';

  @override
  String get serverAddressesCheck => 'Tjek adresser nu';

  @override
  String get serverAddressesChecking => 'Tjekker …';

  @override
  String serverAddressesUsing(String address) {
    return 'Bruger nu $address';
  }

  @override
  String serverAddressesNoneAnswered(String address) {
    return 'Ingen adresse svarede. Bruger fortsat $address';
  }

  @override
  String get serverAddressesNone => 'Ingen server forbundet.';

  @override
  String get regularServerCrumb => 'Almindelig Anchor-server';

  @override
  String get regularServerCrumbLabel =>
      'Almindelig Anchor-server: Nogle Anchor+-funktioner er slået fra. Vis hvilke';

  @override
  String get regularServerTitle => 'En almindelig Anchor-server';

  @override
  String regularServerTitleHost(String host) {
    return '$host er en almindelig Anchor-server';
  }

  @override
  String get regularServerMessage =>
      'Noter, etiketter, påmindelser, deling med andre og sikkerhedskopier fungerer som normalt. De særlige Anchor+-funktioner kræver en Anchor+-server og er derfor slået fra: at låse, fryse og kopiere noter, redigere sammen live, livebilleder, offentlige links, billedsøgning, enheder, der er logget ind, og at trække noter i din egen rækkefølge.';

  @override
  String get regularServerConnect => 'Forbind';

  @override
  String magicLoginNeedsPlus(String host) {
    return '$host er en almindelig Anchor-server, som ikke understøtter login med kode. Log i stedet ind med din adgangskode.';
  }

  @override
  String get nativeNewNote => 'Ny note';

  @override
  String get nativeNewChecklist => 'Ny tjekliste';

  @override
  String get nativeLiveChannel => 'Livebilleder';

  @override
  String get nativeLiveTransmitting => 'Sender';

  @override
  String get nativeLiveTransmittingText => 'En note viser dit kamera live.';

  @override
  String get nativeLiveStop => 'Stop udsendelsen';

  @override
  String get nativeRecordingChannel => 'Taleoptagelser';

  @override
  String get nativeRecordingTitle => 'Optager lyd';

  @override
  String get nativeRecordingText => 'Åbn Anchor for at stoppe optagelsen.';

  @override
  String get nativeMusicUse =>
      'Anchor bruger dit musikbibliotek til at tilføje lydfiler til noter.';

  @override
  String get nativeCameraUse =>
      'Anchor bruger kameraet til at tage billeder til dine noter og dit profilbillede.';

  @override
  String get nativeFaceIdUse =>
      'Anchor bruger Face ID til at åbne de noter, du låser med det.';

  @override
  String get nativeLocalNetworkUse =>
      'Anchor forbinder til din server, når den er i dit lokale netværk.';

  @override
  String get nativeMicrophoneUse =>
      'Anchor bruger mikrofonen til at optage stemmenoter.';

  @override
  String get nativePhotoLibraryAddUse =>
      'Anchor gemmer billeder fra dine noter i dit billedbibliotek.';

  @override
  String get nativePhotoLibraryUse =>
      'Anchor bruger dit billedbibliotek, så du kan tilføje billeder til noter og vælge dit profilbillede.';

  @override
  String get authLastAdmin =>
      'Ud over dig er der ingen administratorer på denne server. Gør først en anden person til administrator.';

  @override
  String get deleteAccountTitle => 'Slet konto';

  @override
  String get deleteAccountWarning => 'Det kan ikke fortrydes.';

  @override
  String get deleteAccountMessage =>
      'Din konto, dine noter, etiketter, vedhæftede filer og påmindelser slettes permanent fra denne server, og du bliver logget ud på alle enheder. Noter, du har delt, og deres offentlige links holder op med at virke for alle. Billeder og filer, du har tilføjet til andres noter, bliver i de noter.';

  @override
  String get deleteAccountExport =>
      'Hvis du vil beholde en kopi af dine noter, så eksportér dem først i web-appens indstillinger.';

  @override
  String get deleteAccountPasswordHelp =>
      'Indtast din adgangskode for at bekræfte.';

  @override
  String get deleteAccountConfirm => 'Slet konto';

  @override
  String get deleteAccountDeleting => 'Sletter …';

  @override
  String get deleteAccountDone => 'Kontoen er slettet';

  @override
  String get deleteAccountOffline =>
      'Du er offline. Forbind til internettet for at slette din konto.';

  @override
  String get deleteAccountDialogTitle => 'Slette kontoen?';

  @override
  String get deleteAccountDialogMessage =>
      'Din konto og dine noter slettes permanent fra denne server.';

  @override
  String get settingsDeleteAccount => 'Slet konto';

  @override
  String get widgetNotesName => 'Noter';

  @override
  String get widgetNotesDescription =>
      'Dine noter som kort: alle, de fastgjorte eller en etiket.';

  @override
  String get widgetNoteName => 'Note';

  @override
  String get widgetNoteDescription =>
      'En note på din startskærm, med tjekliste til at afkrydse.';

  @override
  String get widgetCaptureName => 'Hurtig notering';

  @override
  String get widgetCaptureDescription =>
      'Skriv en note, start en tjekliste, tag et billede eller optag en stemmenote med ét tryk.';

  @override
  String get widgetRemindersName => 'Påmindelser';

  @override
  String get widgetRemindersDescription =>
      'Dine kommende påmindelser, hver i sin notens farve.';

  @override
  String get widgetCaptureNote => 'Note';

  @override
  String get widgetCapturePhoto => 'Billede';

  @override
  String get widgetCaptureVoice => 'Optagelse';

  @override
  String widgetItemsLeft(int count) {
    return '$count tilbage';
  }

  @override
  String widgetItemsChecked(int count) {
    return '$count afkrydsede';
  }

  @override
  String widgetMore(int count) {
    return '$count flere';
  }

  @override
  String get widgetSignedOut => 'Log ind for at se dine noter';

  @override
  String get widgetEmpty => 'Ingen noter endnu';

  @override
  String get widgetEmptyHint => 'Tryk på + for at skrive din første.';

  @override
  String get widgetNoteGone => 'Denne note er ikke tilgængelig';

  @override
  String get widgetPickAnotherIos =>
      'Tryk og hold nede for at vælge en anden note.';

  @override
  String get widgetPickAnother => 'Tryk for at vælge en anden note.';

  @override
  String get widgetViewOnly => 'Kun visning';

  @override
  String get widgetNoReminders => 'Ingen kommende påmindelser';

  @override
  String get widgetAddItem => 'Tilføj element';

  @override
  String get widgetShow => 'Vis';

  @override
  String get widgetShowAll => 'Alle noter';

  @override
  String get widgetShowPinned => 'Fastgjorte noter';

  @override
  String get widgetShowTag => 'Noter med en etiket';

  @override
  String get widgetTag => 'Etiketter';

  @override
  String get widgetChooseNotes => 'Vælg, hvad widget\'en viser';

  @override
  String get widgetChooseNote => 'Vælg note';

  @override
  String get widgetTickItem => 'Afkryds element';

  @override
  String get widgetNewChecklist => 'Ny tjekliste';

  @override
  String get widgetRecordVoiceNote => 'Optag stemmenote';

  @override
  String get widgetSetupNoteHint => 'Den vises på din startskærm.';

  @override
  String get widgetSetupNotesTitle => 'Note-widget';

  @override
  String get widgetShowAllHint => 'I rækkefølgen fra din liste';

  @override
  String get widgetShowPinnedHint => 'Kun de fastgjorte noter';

  @override
  String get widgetShowTagHint => 'Kun noterne med denne etiket';

  @override
  String get widgetNoTags => 'Du har ingen etiketter endnu.';

  @override
  String get widgetNotLoaded => 'Dine noter vises her';

  @override
  String get widgetNoPinned => 'Ingen fastgjorte noter';

  @override
  String get widgetNoPinnedHint => 'Fastgør en note for at se den her.';

  @override
  String get widgetNoTagged => 'Ingen noter med denne etiket';

  @override
  String get widgetChecked => 'Afkrydset';

  @override
  String get widgetNotChecked => 'Ikke afkrydset';
}
