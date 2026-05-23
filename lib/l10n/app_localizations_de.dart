// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Transport Colis Maghreb';

  @override
  String get continueAction => 'Weiter';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get saveAction => 'Speichern';

  @override
  String get skipAction => 'Überspringen';

  @override
  String get nextAction => 'Weiter';

  @override
  String get retryAction => 'Wiederholen';

  @override
  String get confirmAction => 'Bestätigen';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get addAction => 'Hinzufügen';

  @override
  String get generateAction => 'Generieren';

  @override
  String get finishAction => 'Fertigstellen';

  @override
  String get done => 'Fertig';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get loading => 'Laden...';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get approved => 'Genehmigt';

  @override
  String get required => 'Erforderlich';

  @override
  String get or => 'oder';

  @override
  String get activate => 'Aktivieren';

  @override
  String get deactivate => 'Deaktivieren';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get manage => 'Verwalten';

  @override
  String get stops => 'Stopps';

  @override
  String get splashTagline => 'Europa — Nordafrika';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get welcomeBack => 'Willkommen zurück';

  @override
  String get signInSubtitle => 'Anmelden um weiter zu versenden';

  @override
  String get emailOrPhone => 'E-Mail oder Telefon';

  @override
  String get emailOrPhoneHint => 'E-Mail oder Telefon eingeben';

  @override
  String get emailOrPhoneRequired => 'E-Mail oder Telefon ist erforderlich';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get passwordHint => 'Passwort eingeben';

  @override
  String get passwordRequired => 'Passwort ist erforderlich';

  @override
  String get forgotPasswordLink => 'Passwort vergessen?';

  @override
  String get signIn => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get howToUseApp => 'Wie möchten Sie das\nTamtrak-Ökosystem nutzen?';

  @override
  String get sendShipment => 'Eine Sendung verschicken';

  @override
  String get sendShipmentDesc =>
      'Buchen Sie Platz in verifizierten Fahrten und versenden Sie Ihr Paket einfach.';

  @override
  String get becomePartner => 'Lieferpartner werden';

  @override
  String get becomePartnerDesc =>
      'Erstellen Sie Fahrten und verdienen Sie mit dem Transport von Sendungen.';

  @override
  String get createYourAccount => 'Konto erstellen';

  @override
  String get joinCommunity =>
      'Treten Sie unserer vertrauenswürdigen Versand-Community bei';

  @override
  String get firstName => 'Vorname';

  @override
  String get lastName => 'Nachname';

  @override
  String get emailAddress => 'E-Mail-Adresse';

  @override
  String get countryLabel => 'Land';

  @override
  String get phoneOptional => 'Telefonnummer (Optional)';

  @override
  String get emailRequired => 'E-Mail ist erforderlich';

  @override
  String get enterValidEmail => 'Gültige E-Mail-Adresse eingeben';

  @override
  String get pleaseSelectCountry => 'Bitte wählen Sie Ihr Land';

  @override
  String get includeCountryCode => 'Mit Ländervorwahl (+212, +33…)';

  @override
  String get createStrongPassword => 'Erstellen Sie ein starkes Passwort';

  @override
  String get atLeast12Chars => 'Mindestens 12 Zeichen';

  @override
  String get oneUppercase => 'Ein Großbuchstabe (A–Z)';

  @override
  String get oneLowercase => 'Ein Kleinbuchstabe (a–z)';

  @override
  String get oneNumber => 'Eine Zahl (0–9)';

  @override
  String get oneSpecialChar => 'Ein Sonderzeichen (!@#\$...)';

  @override
  String get iAgreeTo => 'Ich stimme den ';

  @override
  String get termsAndConditions => 'Allgemeinen Geschäftsbedingungen';

  @override
  String get applyAsPartner => 'Als Lieferpartner\nbewerben';

  @override
  String get startEarning => 'Verdienen Sie mit dem Transport von Sendungen';

  @override
  String get accountReviewNotice =>
      'Ihr Konto wird vor der Aktivierung geprüft und verifiziert. Dies dauert in der Regel 24–48 Stunden.';

  @override
  String get phoneNumberLabel => 'Telefonnummer';

  @override
  String get countryOfResidence => 'Wohnsitzland';

  @override
  String get phoneRequired => 'Telefonnummer ist erforderlich';

  @override
  String get companyInformation => 'Unternehmensinformationen';

  @override
  String get companyOptional =>
      'Optional — ausfüllen, wenn Sie zu einem Lieferunternehmen gehören';

  @override
  String get companyName => 'Firmenname';

  @override
  String get registrationNumber => 'Registrierungsnummer (Optional)';

  @override
  String get companyRegHint => 'z.B. RC 123456';

  @override
  String get submitApplication => 'Bewerbung einreichen';

  @override
  String get forgotPasswordTitle => 'Passwort vergessen?';

  @override
  String get forgotPasswordDesc =>
      'Geben Sie Ihre E-Mail-Adresse ein und wir senden Ihnen\neinen Bestätigungscode zum Zurücksetzen Ihres Passworts.';

  @override
  String get sendVerificationCode => 'Bestätigungscode senden';

  @override
  String get backToSignIn => 'Zurück zur Anmeldung';

  @override
  String get verifyYourEmail => 'E-Mail bestätigen';

  @override
  String weSent7DigitCode(String email) {
    return 'Wir haben einen 6-stelligen Code an\n$email\ngesendet. Geben Sie ihn unten ein um Ihr Konto zu bestätigen.';
  }

  @override
  String get enter7DigitCode =>
      'Bitte geben Sie den vollständigen 6-stelligen Code ein.';

  @override
  String get verifyAndContinue => 'Bestätigen & Weiter';

  @override
  String get emailVerifiedSignIn =>
      'E-Mail bestätigt! Sie können sich jetzt anmelden.';

  @override
  String get emailVerifiedContinue =>
      'E-Mail bestätigt! Bitte melden Sie sich an um fortzufahren.';

  @override
  String get resetPasswordSuccess =>
      'Passwort erfolgreich zurückgesetzt! Sie können sich jetzt anmelden.';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein.';

  @override
  String get invalidPassword => 'Ungültiges Passwort.';

  @override
  String get pleaseEnterResetToken =>
      'Bitte geben Sie den Reset-Token aus Ihrer E-Mail ein.';

  @override
  String get pleaseEnterVerifyToken =>
      'Bitte geben Sie den Bestätigungs-Token aus Ihrer E-Mail ein.';

  @override
  String helloGreeting(String name) {
    return 'Hallo $name 👋';
  }

  @override
  String get searchCityHint => 'Stadt suchen…';

  @override
  String get allFilter => 'Alle';

  @override
  String get thisWeekFilter => 'Diese Woche';

  @override
  String get thisMonthFilter => 'Diesen Monat';

  @override
  String get profileTitle => 'Profil';

  @override
  String get personalInformation => 'Persönliche Daten';

  @override
  String get savedReceivers => 'Gespeicherte Empfänger';

  @override
  String get addressBook => 'Adressbuch';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get accountSection => 'Konto';

  @override
  String get appSettingsSection => 'App-Einstellungen';

  @override
  String get supportSection => 'Support';

  @override
  String get termsMenu => 'Allgemeine Geschäftsbedingungen';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get profileUpdated => 'Profil erfolgreich aktualisiert';

  @override
  String get updateProfileFailed =>
      'Profil konnte nicht aktualisiert werden. Bitte versuchen Sie es erneut.';

  @override
  String get signOut => 'Abmelden';

  @override
  String get languagePageTitle => 'Sprache';

  @override
  String get languagePrefNote =>
      'Ihre Spracheinstellung wird in der gesamten App angewendet.';

  @override
  String get failedUpdateLanguage =>
      'Sprache konnte nicht aktualisiert werden. Bitte versuchen Sie es erneut.';

  @override
  String get langFrench => 'Französisch';

  @override
  String get langEnglish => 'Englisch';

  @override
  String get langGerman => 'Deutsch';

  @override
  String get langSpanish => 'Spanisch';

  @override
  String get langItalian => 'Italienisch';

  @override
  String get langSwedish => 'Schwedisch';

  @override
  String get bookShipment => 'Sendung buchen';

  @override
  String get serviceFee => 'Servicegebühr';

  @override
  String get insuranceFee => 'Versicherungsgebühr';

  @override
  String get pickupFee => 'Abholgebühr';

  @override
  String get deliveryFee => 'Liefergebühr';

  @override
  String get pickupMethod => 'Abholmethode';

  @override
  String get pickupMethodDesc => 'Wie wir Ihr Paket am Abgangsort abholen';

  @override
  String get deliveryMethod => 'Liefermethode';

  @override
  String get deliveryMethodDesc => 'Wie das Paket den Empfänger erreicht';

  @override
  String get insurance => 'Versicherung';

  @override
  String get insuranceDesc => 'Optionaler Schutz für Ihre Sendung';

  @override
  String get parcelsSection => 'Pakete';

  @override
  String get addParcel => 'Paket hinzufügen';

  @override
  String get parcelWeight => 'Gewicht (kg)';

  @override
  String get dimensions => 'Abmessungen (cm)';

  @override
  String get estimatedValue => 'Geschätzter Wert (€)';

  @override
  String get description => 'Beschreibung';

  @override
  String get confirmParcels => 'Pakete bestätigen';

  @override
  String get editParcels => 'Pakete bearbeiten';

  @override
  String get selectReceiver => 'Empfänger auswählen';

  @override
  String get selectPickupStop => 'Abholstopp';

  @override
  String get selectDeliveryStop => 'Lieferstopp';

  @override
  String get reviewOrder => 'Bestellung überprüfen';

  @override
  String subtotal(int weight) {
    return 'Zwischensumme ($weight kg gesamt)';
  }

  @override
  String get promoCode => 'Aktionscode (optional)';

  @override
  String get applyPromo => 'Anwenden';

  @override
  String get departure => 'Abfahrt';

  @override
  String get estArrival => 'Voraussichtliche Ankunft';

  @override
  String get confirmBooking => 'Buchung bestätigen';

  @override
  String get bookingDetails => 'Buchungsdetails';

  @override
  String get pdfDownloaded => 'PDF erfolgreich heruntergeladen';

  @override
  String get totalPaid => 'Gesamt bezahlt';

  @override
  String get paidSoFar => 'Bisher bezahlt';

  @override
  String get remaining => 'Verbleibend';

  @override
  String get totalAmount => 'Gesamtbetrag';

  @override
  String get booked => 'Gebucht';

  @override
  String get parcels => 'Pakete';

  @override
  String get myBookings => 'Meine Buchungen';

  @override
  String get paymentCancelled => 'Zahlung wurde abgebrochen.';

  @override
  String get paymentSuccessful => 'Zahlung erfolgreich!';

  @override
  String get bookingConfirmed => 'Ihre Buchung wurde bestätigt';

  @override
  String get viewBooking => 'Buchung anzeigen';

  @override
  String get paymentSuccessTitle => 'Zahlung erfolgreich!';

  @override
  String get bookingReference => 'Buchungsreferenz';

  @override
  String get backToHome => 'Zurück zur Startseite';

  @override
  String get customsPdf => 'Zoll-PDF';

  @override
  String get customsPdfDesc =>
      'Erstellen Sie ein Zollanmeldedokument für Ihre aktive Fahrt.';

  @override
  String get pdfWillInclude => 'Die PDF enthält:';

  @override
  String get allShipmentDetails => 'Alle Sendungsbuchungsdetails';

  @override
  String get senderReceiverInfo => 'Absender- und Empfängerinformationen';

  @override
  String get declaredValues => 'Deklarierte Werte pro Paket';

  @override
  String get routeStopsDeparture => 'Route, Stopps und Abfahrtsdatum';

  @override
  String get partnerIdentity => 'Partneridentitätsreferenz';

  @override
  String get pdfPhase2Notice =>
      'PDF-Generierung verwendet das pdf-Paket (Phase 2). Tippen Sie auf Generieren um den Ablauf zu simulieren.';

  @override
  String get customsPdfGenerated => 'Zoll-PDF generiert — bereit zum Teilen';

  @override
  String get today => 'Heute';

  @override
  String get actionRequired => 'Aktion erforderlich';

  @override
  String get earningsSection => 'Einnahmen';

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get availableBalance => 'Verfügbares Guthaben';

  @override
  String get requestPayout => 'Auszahlung anfordern';

  @override
  String get capacityUsed => 'Kapazität genutzt';

  @override
  String shipmentCountLabel(int count) {
    return '$count Sendungen';
  }

  @override
  String departsInDays(int days) {
    return 'Fährt in $days Tag ab';
  }

  @override
  String departsInDaysPlural(int days) {
    return 'Fährt in $days Tagen ab';
  }

  @override
  String pendingPickupsLabel(int count) {
    return '$count ausstehende Abholungen';
  }

  @override
  String get payoutPending => 'Auszahlung ausstehend';

  @override
  String get payoutExpected => 'Erwartet in 2–3 Werktagen';

  @override
  String get generateCustomsPdfTitle => 'Zoll-PDF generieren';

  @override
  String get shipmentDeclarations =>
      'Sendungsdeklarationen für Ihre aktive Fahrt';

  @override
  String get createTripAction => 'Fahrt erstellen';

  @override
  String get scanQrAction => 'QR scannen';

  @override
  String get handoverAction => 'Übergabe';

  @override
  String get myTrips => 'Meine Fahrten';

  @override
  String get createTripTitle => 'Fahrt erstellen';

  @override
  String get manageTripTitle => 'Fahrt verwalten';

  @override
  String get addTripStops => 'Fahrtenstopps hinzufügen';

  @override
  String get manageStops => 'Stopps verwalten';

  @override
  String get saveStops => 'Stopps speichern';

  @override
  String get addStop => 'Stopp hinzufügen';

  @override
  String get skipNoStops => 'Überspringen — keine Stopps erforderlich';

  @override
  String get noStopsYet => 'Noch keine Stopps';

  @override
  String get noStopsDesc =>
      'Fügen Sie Zwischenstopps hinzu, an denen Pakete entlang der Route abgeholt oder abgeliefert werden können.';

  @override
  String get addFirstStop => 'Ersten Stopp hinzufügen';

  @override
  String get allowPickup => 'Abholung erlauben';

  @override
  String get allowDropoff => 'Ablieferung erlauben';

  @override
  String get openDate => 'Öffnungsdatum';

  @override
  String get opens => 'Öffnet';

  @override
  String get closes => 'Schließt';

  @override
  String get notSet => 'Nicht festgelegt';

  @override
  String get schedule => 'Zeitplan';

  @override
  String get fillCityForEachStop =>
      'Bitte geben Sie für jeden Stopp eine Stadt ein';

  @override
  String get tripCreatedSuccess => 'Fahrt erfolgreich erstellt';

  @override
  String get stopsSavedSuccess => 'Stopps erfolgreich gespeichert';

  @override
  String get failedToSaveStops => 'Stopps konnten nicht gespeichert werden';

  @override
  String get selectCountry => 'Land auswählen';

  @override
  String get stepTripDetails => 'Fahrtdetails';

  @override
  String get stepStops => 'Stopps';

  @override
  String stopLabel(int number) {
    return 'Stopp $number';
  }

  @override
  String get cityHint => 'Stadt (z.B. Lyon)';

  @override
  String get addressOptional => 'Vollständige Adresse (optional)';

  @override
  String get tripDetails => 'Fahrtdetails';

  @override
  String get departureLabel => 'Abfahrt';

  @override
  String get arrivalLabel => 'Ankunft';

  @override
  String get selectDate => 'Datum auswählen';

  @override
  String get capacityKg => 'Kapazität (kg)';

  @override
  String get capacityM3 => 'Volumen (m³)';

  @override
  String get pricingRules => 'Preisregeln';

  @override
  String get addPricingRule => 'Regel hinzufügen';

  @override
  String get minKg => 'Min kg';

  @override
  String get maxKg => 'Max kg';

  @override
  String get pricePerKg => '€/kg';

  @override
  String get saveDraft => 'Als Entwurf speichern';

  @override
  String get createTripButton => 'Fahrt erstellen';

  @override
  String get updateTripButton => 'Fahrt aktualisieren';

  @override
  String get deleteTripButton => 'Fahrt löschen';

  @override
  String get confirmDelete => 'Löschen bestätigen';

  @override
  String get confirmDeleteTrip =>
      'Möchten Sie diese Fahrt wirklich löschen? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get selectDepartureDates =>
      'Bitte wählen Sie Abfahrts- und Ankunftsdaten';

  @override
  String get failedToLoadTrips =>
      'Fahrten konnten nicht geladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get statusDraft => 'Entwurf';

  @override
  String get statusActive => 'Aktiv';

  @override
  String get statusInactive => 'Inaktiv';

  @override
  String get verifyPickup => 'Abholung bestätigen';

  @override
  String get scanQrTitle => 'QR-Code scannen';

  @override
  String get senderWithParcel => 'Absender mit Paket';

  @override
  String get senderWithParcelHint =>
      'Erforderlich • Absender neben oder mit seinen Paketen';

  @override
  String get senderId => 'Absender-ID';

  @override
  String get senderIdHint =>
      'Erforderlich • Personalausweis oder Reisepass des Absenders';

  @override
  String get uploadPhotoAction => 'Foto hochladen';

  @override
  String get alreadyUploaded => 'Bereits hochgeladen';

  @override
  String get confirmPickup => 'Abholung bestätigen';

  @override
  String get cashPayment => 'Barzahlung';

  @override
  String get cashPaymentTitle => 'Barzahlung einziehen';

  @override
  String get cashAmount => 'Einzuziehender Betrag';

  @override
  String get confirmCashPayment => 'Zahlung bestätigen';

  @override
  String get pickupVerified => 'Abholung erfolgreich bestätigt';

  @override
  String get cashCollected => 'Barzahlung eingezogen';

  @override
  String get requiredDocuments => 'Erforderliche Dokumente';

  @override
  String get optionalDocuments => 'Optionale Dokumente';

  @override
  String get selectSource => 'Quelle auswählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseFromGallery => 'Aus Galerie wählen';

  @override
  String get uploadFailed =>
      'Upload fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get documentsUnderReview => 'Verifizierung in Prüfung';

  @override
  String get documentsRejected => 'Dokumente abgelehnt';

  @override
  String get kycUnderReviewBanner =>
      'Ihre Dokumente werden geprüft. Route-Verwaltung und Auszahlungsanfragen sind vorübergehend deaktiviert. Aktive Lieferungen können noch abgeschlossen werden.';

  @override
  String get kycRejectedBanner =>
      'Ihre Dokumente wurden abgelehnt. Bitte laden Sie gültige Dokumente erneut hoch um vollen Zugang wiederherzustellen.';

  @override
  String get kycPendingTitle => 'Verifizierung ausstehend';

  @override
  String get kycPendingDesc =>
      'Ihr Antrag wird geprüft. Sie werden benachrichtigt, sobald er genehmigt wurde.';

  @override
  String get partnerProfileTitle => 'Profil';

  @override
  String get bankAccount => 'Bankkonto';

  @override
  String get kycDocuments => 'KYC-Dokumente';

  @override
  String get partnerPersonalInfo => 'Persönliche Daten';

  @override
  String get routeAndStops => 'Route & Stopps';

  @override
  String get finishTrip => 'Fahrt beenden';

  @override
  String get finishTripQuestion => 'Fahrt beenden?';

  @override
  String get finishTripConfirm =>
      'Diese Fahrt als abgeschlossen markieren? Dies kann nicht rückgängig gemacht werden.';

  @override
  String get tripMarkedComplete => 'Fahrt als abgeschlossen markiert';

  @override
  String get mapRecentered => 'Karte neu zentriert';

  @override
  String get stopCompleted => 'Stopp abgeschlossen';

  @override
  String get mapLegend => 'Kartenlegende';

  @override
  String get completedStop => 'Abgeschlossener Stopp';

  @override
  String get pendingPickupLabel => 'Ausstehende Abholung';

  @override
  String get deliveryPoint => 'Lieferpunkt';

  @override
  String get yourPosition => 'Ihre Position';

  @override
  String stopsCount(int count) {
    return 'Stopps ($count)';
  }

  @override
  String get confirmDelivery => 'Lieferung bestätigen';

  @override
  String get deliveryPhase2 => 'Lieferbestätigung — Phase 2';

  @override
  String get ledgerTitle => 'Hauptbuch';

  @override
  String get countryFrance => 'Frankreich';

  @override
  String get countrySweden => 'Schweden';

  @override
  String get countryMorocco => 'Marokko';

  @override
  String get countryBelgium => 'Belgien';

  @override
  String get countryNetherlands => 'Niederlande';

  @override
  String get countrySpain => 'Spanien';

  @override
  String get countryItaly => 'Italien';

  @override
  String get countryGermany => 'Deutschland';

  @override
  String get countrySwitzerland => 'Schweiz';

  @override
  String get countryDenmark => 'Dänemark';

  @override
  String get countryTunisia => 'Tunesien';

  @override
  String get countryAlgeria => 'Algerien';

  @override
  String get countryLibya => 'Libyen';

  @override
  String get countryEgypt => 'Ägypten';

  @override
  String get countryUK => 'Vereinigtes Königreich';

  @override
  String get countryOther => 'Sonstiges';

  @override
  String get addAddress => 'Adresse hinzufügen';

  @override
  String get editAddress => 'Adresse bearbeiten';

  @override
  String get streetAddress => 'Straßenadresse';

  @override
  String get city => 'Stadt';

  @override
  String get postalCode => 'Postleitzahl';

  @override
  String get saveAddress => 'Adresse speichern';

  @override
  String get noAddresses => 'Noch keine Adressen';

  @override
  String get addReceiver => 'Empfänger hinzufügen';

  @override
  String get editReceiver => 'Empfänger bearbeiten';

  @override
  String get receiverName => 'Vollständiger Name';

  @override
  String get receiverPhone => 'Telefonnummer';

  @override
  String get receiverEmail => 'E-Mail (Optional)';

  @override
  String get saveReceiver => 'Empfänger speichern';

  @override
  String get noReceivers => 'Noch keine gespeicherten Empfänger';

  @override
  String get somethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get noInternetConnection => 'Keine Internetverbindung';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get navHome => 'Startseite';

  @override
  String get navBookings => 'Buchungen';

  @override
  String get navProfile => 'Profil';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navPickups => 'Abholungen';

  @override
  String get navTrips => 'Fahrten';

  @override
  String get navLedger => 'Hauptbuch';

  @override
  String get fillRequiredFields => 'Bitte alle Pflichtfelder ausfüllen';

  @override
  String get bankDetailsSubmitted => 'Bankdaten zur Überprüfung eingereicht';

  @override
  String get changesSaved => 'Änderungen erfolgreich gespeichert';

  @override
  String get tripDeletedSuccess => 'Fahrt erfolgreich gelöscht';

  @override
  String get uploadRequiredPhotos =>
      'Bitte zuerst alle erforderlichen Fotos hochladen';

  @override
  String get verifyAllParcels => 'Bitte zuerst alle Pakete überprüfen';

  @override
  String get failedSaveReceiver =>
      'Empfänger konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get failedDeleteItem =>
      'Löschen fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get failedLoadProfile => 'Profil konnte nicht geladen werden';

  @override
  String get couldNotLoadProfile => 'Profil konnte nicht geladen werden.';

  @override
  String get failedLoadData => 'Laden fehlgeschlagen';

  @override
  String get deleteAddressTitle => 'Adresse löschen';

  @override
  String get failedSaveAddress =>
      'Adresse konnte nicht gespeichert werden. Erneut versuchen.';

  @override
  String get bankAccountDetails => 'Bankkontodetails';

  @override
  String get currentBankAccount => 'Aktuelles Bankkonto';

  @override
  String get updateBankInfo => 'Bankinformationen aktualisieren';

  @override
  String get bankName => 'Bankname';

  @override
  String get accountHolderName => 'Name des Kontoinhabers';

  @override
  String get ibanAccountNumber => 'IBAN / Kontonummer';

  @override
  String get importantLabel => 'Wichtig: ';

  @override
  String get bankAccountVerificationNote =>
      'Änderungen an Ihrem Bankkonto müssen verifiziert werden, bevor sie aktiv werden. Dieser Vorgang kann 1-2 Werktage dauern.';

  @override
  String get bankSecurityNote =>
      'Ihre Bankdaten sind verschlüsselt und sicher gespeichert. Nur die letzten 4 Ziffern sind sichtbar.';

  @override
  String get bankNameLabel => 'Bankname';

  @override
  String get accountHolderLabel => 'Kontoinhaber';

  @override
  String get accountNumberLabel => 'Kontonummer';

  @override
  String get verificationStatus => 'Verifizierungsstatus';

  @override
  String get verifiedStatus => 'Verifiziert';

  @override
  String get updateBankDetails => 'Bankdaten aktualisieren';

  @override
  String get successTitle => 'Erfolg';

  @override
  String get goToSignIn => 'Zur Anmeldung';

  @override
  String get resetPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get resetTokenLabel => 'Zurücksetz-Token';

  @override
  String get verifyTokenLabel => 'Verifizierungs-Token';

  @override
  String get tokenPastePlaceholder =>
      'Token hier einfügen (z.B. 96e9cedc-0866-...)';

  @override
  String get pasteFromClipboard => 'Aus Zwischenablage einfügen';

  @override
  String get newPasswordLabel => 'Neues Passwort';

  @override
  String get confirmNewPasswordLabel => 'Neues Passwort bestätigen';

  @override
  String get confirmNewPasswordHint => 'Neues Passwort erneut eingeben';

  @override
  String get skipVerifyLater => 'Überspringen — später verifizieren';

  @override
  String get useDifferentEmail => 'Andere E-Mail verwenden';

  @override
  String get howToFindToken => 'So finden Sie Ihren Token';

  @override
  String get failedResetPassword =>
      'Passwort zurücksetzen fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get verifyEmailButton => 'E-Mail verifizieren';

  @override
  String get uploadDocumentsTitle => 'Dokumente hochladen';

  @override
  String get uploadDocsSubtitle =>
      'Reichen Sie Ihre Dokumente ein, um die Verifizierung abzuschließen';

  @override
  String get importantInformation => 'Wichtige Informationen';

  @override
  String get docsClearReadable =>
      'Stellen Sie sicher, dass alle Dokumente klar und lesbar sind';

  @override
  String get docsWellLit =>
      'Fotos sollten gut beleuchtet und ohne Blendung sein';

  @override
  String get docsVerifTime =>
      'Die Verifizierung dauert in der Regel 24-48 Stunden';

  @override
  String get uploadProgress => 'Upload-Fortschritt';

  @override
  String get replaceFile => 'Datei ersetzen';

  @override
  String get uploadDocumentLabel => 'Dokument hochladen';

  @override
  String get imageSizeLimit => 'JPG, PNG oder PDF (max. 5 MB)';

  @override
  String get submitDocuments => 'Dokumente einreichen';

  @override
  String get confirmInfoAccurate =>
      'Mit dem Einreichen bestätigen Sie, dass alle Informationen korrekt sind';

  @override
  String get shipmentDetails => 'Sendungsdetails';

  @override
  String get identityVerification => 'Identitätsverifizierung';

  @override
  String get physicalConfirmation => 'Physische Bestätigung';

  @override
  String get senderLabel => 'Absender';

  @override
  String get receiverLabel => 'Empfänger';

  @override
  String get declaredWeight => 'Deklariertes Gewicht';

  @override
  String get routeLabel => 'Route';

  @override
  String get actualWeight => 'Tatsächliches Gewicht';

  @override
  String get dimensionsCm => 'Abmessungen (cm)';

  @override
  String get declaredValueLabel => 'Deklarierter Wert';

  @override
  String get quantityLabel => 'Menge';

  @override
  String get notesOptional => 'Notizen (Optional)';

  @override
  String get notesHint => 'Relevante Notizen oder Beobachtungen hinzufügen';

  @override
  String get parcelVerified => 'Paket verifiziert';

  @override
  String get verifyParcel => 'Paket verifizieren';

  @override
  String get verifyingLabel => 'Wird verifiziert…';

  @override
  String get unverifiedStatus => 'Nicht verifiziert';

  @override
  String get lengthLabel => 'Länge';

  @override
  String get widthLabel => 'Breite';

  @override
  String get heightLabel => 'Höhe';

  @override
  String get collectCashTitle => 'Bargeld beim Absender einsammeln';

  @override
  String get collectCashDesc =>
      'Bitte sammeln Sie den Barbetrag beim Absender ein, bevor Sie die Abholung bestätigen.';

  @override
  String get cashCollectedConfirm => 'Bargeld erhalten — Abholung bestätigen';

  @override
  String get gotItAction => 'Verstanden';

  @override
  String get loadingPickupDetails => 'Abholdetails werden geladen…';

  @override
  String get scanQrHint =>
      'Scannen Sie den QR-Code des Kunden, um Sendungsdetails aufzurufen.';

  @override
  String get enterCodeManually => 'Code manuell eingeben';

  @override
  String get enterBookingId => 'Buchungs-ID eingeben';

  @override
  String get pasteBookingIdHint => 'Buchungs-ID einfügen oder eingeben';

  @override
  String get tripDuplicated => 'Fahrt dupliziert';

  @override
  String get noActiveTrips => 'Noch keine aktiven Fahrten';

  @override
  String get noDrafts =>
      'Keine Entwürfe — tippen Sie auf +, um einen zu erstellen';

  @override
  String get noInactiveTrips => 'Keine inaktiven Fahrten';

  @override
  String get capacityLabel => 'Kapazität';

  @override
  String get routeDetailsTitle => 'Routendetails';

  @override
  String get departureDateLabel => 'Abfahrtsdatum';

  @override
  String get arrivalDateLabel => 'Ankunftsdatum';

  @override
  String get capacityConfigTitle => 'Kapazitätskonfiguration';

  @override
  String get totalCapacityWeight => 'Gesamtkapazität (Gewicht)';

  @override
  String get totalCapacityVolume => 'Gesamtkapazität (Volumen)';

  @override
  String get priceRangesLabel => 'Preisspannen';

  @override
  String get addPriceRange => 'Preisspanne hinzufügen';

  @override
  String get saveAndContinueToStops =>
      'Speichern und zu den Haltestellen fortfahren';

  @override
  String get createTripAndAddStops =>
      'Fahrt erstellen und Haltestellen hinzufügen';

  @override
  String get saveChangesAction => 'Änderungen speichern';

  @override
  String get selectCountryFirst => 'Zuerst Land auswählen';

  @override
  String get searchCityTitle => 'Stadt suchen';

  @override
  String get typeCityNameHint => 'Stadtname eingeben…';

  @override
  String get typeToSearchCities => 'Tippen, um Städte zu suchen';

  @override
  String get deleteTripCannotUndo =>
      'Diese Aktion kann nicht rückgängig gemacht werden. Alle zugehörigen Buchungen werden benachrichtigt.';

  @override
  String get adminConfiguredLabel => 'Vom Administrator konfiguriert';

  @override
  String get readOnlyLabel => 'Schreibgeschützt';

  @override
  String get adminConfiguredNote =>
      'Diese Werte werden vom Plattformadministrator basierend auf Ihrer Kontoebene festgelegt. Kontaktieren Sie den Support für Änderungsanfragen.';

  @override
  String get minPerBookingLabel => 'Min. pro Buchung';

  @override
  String get maxPerBookingLabel => 'Max. pro Buchung';

  @override
  String get pickupExtraFeeLabel => 'Zusätzliche Abholgebühr';

  @override
  String get deliveryExtraFeeLabel => 'Zusätzliche Liefergebühr';

  @override
  String get dangerZoneTitle => 'Gefahrenzone';

  @override
  String get dangerZoneDesc =>
      'Diese Fahrt dauerhaft löschen. Diese Aktion kann nicht rückgängig gemacht werden. Alle Kunden mit aktiven Buchungen werden benachrichtigt.';

  @override
  String get deleteThisTrip => 'Diese Fahrt löschen';

  @override
  String get manageTripStopsLabel => 'Fahrthalte verwalten';

  @override
  String get addTripStopsLabel => 'Fahrthalte hinzufügen';

  @override
  String get stopsConfigureAfterSave =>
      'Sie konfigurieren die Haltestellen nach dem Speichern der Fahrtdetails';

  @override
  String get stopsSetPickupDropoff =>
      'Abholungs-/Abgabepunkte entlang der Route festlegen';

  @override
  String get minKgLabel => 'Min. (kg)';

  @override
  String get maxKgLabel => 'Max. (kg)';

  @override
  String get pricePerKgLabel => 'Preis/kg';

  @override
  String get remainingPickupsTitle => 'Verbleibende Abholungen';

  @override
  String get noRemainingPickups =>
      'Keine verbleibenden Abholungen für diese Fahrt';

  @override
  String get becomeHub => 'Lagerbetreiber Werden';

  @override
  String get becomeHubDesc =>
      'Sendungen lagern, verwalten und übergeben – Effizienz und Einnahmen maximieren';

  @override
  String get hubSignupTitle => 'Hub-Konto erstellen';

  @override
  String get hubSignupSubtitle =>
      'Registrieren Sie Ihr Depot und beginnen Sie mit der Verwaltung von Sendungen.';

  @override
  String get hubNameLabel => 'Hub-Name';

  @override
  String get hubNameHint => 'z.B. Lyon Zentralhub';

  @override
  String get hubAddressLabel => 'Adresse';

  @override
  String get hubAddressHint => 'Vollständige Adresse Ihres Depots';

  @override
  String get hubCapacityKgLabel => 'Kapazität (kg)';

  @override
  String get hubCapacityKgHint => 'Maximales Gewicht in kg';

  @override
  String get hubVolumeM3Label => 'Volumen (m³)';

  @override
  String get hubVolumeM3Hint => 'Maximales Volumen in m³';

  @override
  String get createHubAccount => 'Hub-Konto erstellen';

  @override
  String get phaseHome => 'Zuhause';

  @override
  String get phaseNearMe => 'In der Nähe';

  @override
  String get phaseOnRoute => 'Auf Route';

  @override
  String get phaseCompleted => 'Abgeschlossen';

  @override
  String get nextStopLabel => 'Nächster Halt';

  @override
  String get distanceLabel => 'Entfernung';

  @override
  String get etaLabel => 'Ankunftszeit';

  @override
  String get batchPickupTitle => 'Sammelabholungen';

  @override
  String bookingsInBatch(int count) {
    return '$count Buchung(en)';
  }

  @override
  String get startHomePickups => 'Hausabholungen starten';

  @override
  String get startNearMePickups => 'Nahbereichsabholungen starten';

  @override
  String get startOnRoutePickups => 'Streckenabholungen starten';

  @override
  String get enableLocationDescription =>
      'Standortzugriff ist für die Live-Verfolgung erforderlich.';

  @override
  String get enableLocationCta => 'Aktivieren';

  @override
  String get mapLoadingError =>
      'Route konnte nicht geladen werden. Bitte erneut versuchen.';

  @override
  String get allPhasesCompleted => 'Alle Phasen abgeschlossen!';
}
