import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport Colis Maghreb'**
  String get appTitle;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @skipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipAction;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @generateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateAction;

  /// No description provided for @finishAction.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishAction;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get version;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @stops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get stops;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Europe — North Africa'**
  String get splashTagline;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue shipping'**
  String get signInSubtitle;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or Phone'**
  String get emailOrPhone;

  /// No description provided for @emailOrPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone'**
  String get emailOrPhoneHint;

  /// No description provided for @emailOrPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Email or phone is required'**
  String get emailOrPhoneRequired;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @howToUseApp.
  ///
  /// In en, this message translates to:
  /// **'How would you like\nto use Tamtrak ecosystem?'**
  String get howToUseApp;

  /// No description provided for @sendShipment.
  ///
  /// In en, this message translates to:
  /// **'Send a Shipment'**
  String get sendShipment;

  /// No description provided for @sendShipmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Book space in verified trips and ship your parcel easily.'**
  String get sendShipmentDesc;

  /// No description provided for @becomePartner.
  ///
  /// In en, this message translates to:
  /// **'Become a Delivery Operator'**
  String get becomePartner;

  /// No description provided for @becomePartnerDesc.
  ///
  /// In en, this message translates to:
  /// **'Create trips and earn by co-transporting shipments.'**
  String get becomePartnerDesc;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @joinCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join our trusted shipping community'**
  String get joinCommunity;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneOptional;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @pleaseSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Please select your country'**
  String get pleaseSelectCountry;

  /// No description provided for @includeCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Include country code (+212, +33…)'**
  String get includeCountryCode;

  /// No description provided for @createStrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a strong password'**
  String get createStrongPassword;

  /// No description provided for @atLeast12Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters'**
  String get atLeast12Chars;

  /// No description provided for @oneUppercase.
  ///
  /// In en, this message translates to:
  /// **'One uppercase letter (A–Z)'**
  String get oneUppercase;

  /// No description provided for @oneLowercase.
  ///
  /// In en, this message translates to:
  /// **'One lowercase letter (a–z)'**
  String get oneLowercase;

  /// No description provided for @oneNumber.
  ///
  /// In en, this message translates to:
  /// **'One number (0–9)'**
  String get oneNumber;

  /// No description provided for @oneSpecialChar.
  ///
  /// In en, this message translates to:
  /// **'One special character (!@#\$...)'**
  String get oneSpecialChar;

  /// No description provided for @iAgreeTo.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get iAgreeTo;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @applyAsPartner.
  ///
  /// In en, this message translates to:
  /// **'Apply as Delivery\nPartner'**
  String get applyAsPartner;

  /// No description provided for @startEarning.
  ///
  /// In en, this message translates to:
  /// **'Start earning by transporting shipments'**
  String get startEarning;

  /// No description provided for @accountReviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account will be reviewed and verified before activation. This typically takes 24-48 hours.'**
  String get accountReviewNotice;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @countryOfResidence.
  ///
  /// In en, this message translates to:
  /// **'Country of Residence'**
  String get countryOfResidence;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @companyInformation.
  ///
  /// In en, this message translates to:
  /// **'Company Information'**
  String get companyInformation;

  /// No description provided for @companyOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional — fill if you belong to a delivery company'**
  String get companyOptional;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration Number (Optional)'**
  String get registrationNumber;

  /// No description provided for @companyRegHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. RC 123456'**
  String get companyRegHint;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you\na verification code to reset your password.'**
  String get forgotPasswordDesc;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendVerificationCode;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @verifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get verifyYourEmail;

  /// No description provided for @weSent7DigitCode.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to\n{email}\nEnter it below to verify your account.'**
  String weSent7DigitCode(String email);

  /// No description provided for @enter7DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the complete 6-digit code.'**
  String get enter7DigitCode;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// No description provided for @emailVerifiedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Email verified! You can now sign in.'**
  String get emailVerifiedSignIn;

  /// No description provided for @emailVerifiedContinue.
  ///
  /// In en, this message translates to:
  /// **'Email verified! Please sign in to continue.'**
  String get emailVerifiedContinue;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully! You can now sign in.'**
  String get resetPasswordSuccess;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid password.'**
  String get invalidPassword;

  /// No description provided for @pleaseEnterResetToken.
  ///
  /// In en, this message translates to:
  /// **'Please enter the reset token from your email.'**
  String get pleaseEnterResetToken;

  /// No description provided for @pleaseEnterVerifyToken.
  ///
  /// In en, this message translates to:
  /// **'Please enter the verification token from your email.'**
  String get pleaseEnterVerifyToken;

  /// No description provided for @helloGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello {name} 👋'**
  String helloGreeting(String name);

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search city…'**
  String get searchCityHint;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @thisWeekFilter.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeekFilter;

  /// No description provided for @thisMonthFilter.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonthFilter;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @savedReceivers.
  ///
  /// In en, this message translates to:
  /// **'Saved Receivers'**
  String get savedReceivers;

  /// No description provided for @addressBook.
  ///
  /// In en, this message translates to:
  /// **'Address Book'**
  String get addressBook;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @appSettingsSection.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettingsSection;

  /// No description provided for @supportSection.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSection;

  /// No description provided for @termsMenu.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsMenu;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @updateProfileFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile. Please try again.'**
  String get updateProfileFailed;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @languagePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languagePageTitle;

  /// No description provided for @languagePrefNote.
  ///
  /// In en, this message translates to:
  /// **'Your language preference will be applied throughout the app.'**
  String get languagePrefNote;

  /// No description provided for @failedUpdateLanguage.
  ///
  /// In en, this message translates to:
  /// **'Failed to update language. Please try again.'**
  String get failedUpdateLanguage;

  /// No description provided for @langFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get langFrench;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get langGerman;

  /// No description provided for @langSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get langSpanish;

  /// No description provided for @langItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get langItalian;

  /// No description provided for @langSwedish.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get langSwedish;

  /// No description provided for @bookShipment.
  ///
  /// In en, this message translates to:
  /// **'Book Shipment'**
  String get bookShipment;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get serviceFee;

  /// No description provided for @insuranceFee.
  ///
  /// In en, this message translates to:
  /// **'Insurance fee'**
  String get insuranceFee;

  /// No description provided for @pickupFee.
  ///
  /// In en, this message translates to:
  /// **'Pickup fee'**
  String get pickupFee;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get deliveryFee;

  /// No description provided for @pickupMethod.
  ///
  /// In en, this message translates to:
  /// **'Pickup Method'**
  String get pickupMethod;

  /// No description provided for @pickupMethodDesc.
  ///
  /// In en, this message translates to:
  /// **'How we collect your parcel at departure'**
  String get pickupMethodDesc;

  /// No description provided for @deliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get deliveryMethod;

  /// No description provided for @deliveryMethodDesc.
  ///
  /// In en, this message translates to:
  /// **'How the parcel reaches the receiver'**
  String get deliveryMethodDesc;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insurance;

  /// No description provided for @insuranceDesc.
  ///
  /// In en, this message translates to:
  /// **'Optional coverage for your shipment'**
  String get insuranceDesc;

  /// No description provided for @parcelsSection.
  ///
  /// In en, this message translates to:
  /// **'Parcels'**
  String get parcelsSection;

  /// No description provided for @addParcel.
  ///
  /// In en, this message translates to:
  /// **'Add Parcel'**
  String get addParcel;

  /// No description provided for @parcelWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get parcelWeight;

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions (cm)'**
  String get dimensions;

  /// No description provided for @estimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated Value (€)'**
  String get estimatedValue;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @confirmParcels.
  ///
  /// In en, this message translates to:
  /// **'Confirm Parcels'**
  String get confirmParcels;

  /// No description provided for @editParcels.
  ///
  /// In en, this message translates to:
  /// **'Edit Parcels'**
  String get editParcels;

  /// No description provided for @selectReceiver.
  ///
  /// In en, this message translates to:
  /// **'Select Receiver'**
  String get selectReceiver;

  /// No description provided for @selectPickupStop.
  ///
  /// In en, this message translates to:
  /// **'Pickup Stop'**
  String get selectPickupStop;

  /// No description provided for @selectDeliveryStop.
  ///
  /// In en, this message translates to:
  /// **'Delivery Stop'**
  String get selectDeliveryStop;

  /// No description provided for @reviewOrder.
  ///
  /// In en, this message translates to:
  /// **'Review Order'**
  String get reviewOrder;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({weight}kg total)'**
  String subtotal(int weight);

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo code (optional)'**
  String get promoCode;

  /// No description provided for @applyPromo.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyPromo;

  /// No description provided for @departure.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// No description provided for @estArrival.
  ///
  /// In en, this message translates to:
  /// **'Est. Arrival'**
  String get estArrival;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking Details'**
  String get bookingDetails;

  /// No description provided for @pdfDownloaded.
  ///
  /// In en, this message translates to:
  /// **'PDF downloaded successfully'**
  String get pdfDownloaded;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @paidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Paid So Far'**
  String get paidSoFar;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// No description provided for @parcels.
  ///
  /// In en, this message translates to:
  /// **'Parcels'**
  String get parcels;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment was cancelled.'**
  String get paymentCancelled;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessful;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your booking has been confirmed'**
  String get bookingConfirmed;

  /// No description provided for @viewBooking.
  ///
  /// In en, this message translates to:
  /// **'View Booking'**
  String get viewBooking;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessTitle;

  /// No description provided for @bookingReference.
  ///
  /// In en, this message translates to:
  /// **'Booking Reference'**
  String get bookingReference;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @customsPdf.
  ///
  /// In en, this message translates to:
  /// **'Customs PDF'**
  String get customsPdf;

  /// No description provided for @customsPdfDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate a customs declaration document for your active trip.'**
  String get customsPdfDesc;

  /// No description provided for @pdfWillInclude.
  ///
  /// In en, this message translates to:
  /// **'The PDF will include:'**
  String get pdfWillInclude;

  /// No description provided for @allShipmentDetails.
  ///
  /// In en, this message translates to:
  /// **'All shipment booking details'**
  String get allShipmentDetails;

  /// No description provided for @senderReceiverInfo.
  ///
  /// In en, this message translates to:
  /// **'Sender & receiver information'**
  String get senderReceiverInfo;

  /// No description provided for @declaredValues.
  ///
  /// In en, this message translates to:
  /// **'Declared values per parcel'**
  String get declaredValues;

  /// No description provided for @routeStopsDeparture.
  ///
  /// In en, this message translates to:
  /// **'Route, stops and departure date'**
  String get routeStopsDeparture;

  /// No description provided for @partnerIdentity.
  ///
  /// In en, this message translates to:
  /// **'Partner identity reference'**
  String get partnerIdentity;

  /// No description provided for @pdfPhase2Notice.
  ///
  /// In en, this message translates to:
  /// **'PDF generation uses the pdf package (Phase 2). Tap Generate to simulate the flow.'**
  String get pdfPhase2Notice;

  /// No description provided for @customsPdfGenerated.
  ///
  /// In en, this message translates to:
  /// **'Customs PDF generated — ready to share'**
  String get customsPdfGenerated;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @actionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action Required'**
  String get actionRequired;

  /// No description provided for @earningsSection.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsSection;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get availableBalance;

  /// No description provided for @requestPayout.
  ///
  /// In en, this message translates to:
  /// **'Request Payout'**
  String get requestPayout;

  /// No description provided for @capacityUsed.
  ///
  /// In en, this message translates to:
  /// **'Capacity Used'**
  String get capacityUsed;

  /// No description provided for @shipmentCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} shipments'**
  String shipmentCountLabel(int count);

  /// No description provided for @departsInDays.
  ///
  /// In en, this message translates to:
  /// **'Departs in {days} day'**
  String departsInDays(int days);

  /// No description provided for @departsInDaysPlural.
  ///
  /// In en, this message translates to:
  /// **'Departs in {days} days'**
  String departsInDaysPlural(int days);

  /// No description provided for @pendingPickupsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Pending Pickups'**
  String pendingPickupsLabel(int count);

  /// No description provided for @payoutPending.
  ///
  /// In en, this message translates to:
  /// **'Payout Pending'**
  String get payoutPending;

  /// No description provided for @payoutExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected in 2-3 business days'**
  String get payoutExpected;

  /// No description provided for @generateCustomsPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate Customs PDF'**
  String get generateCustomsPdfTitle;

  /// No description provided for @shipmentDeclarations.
  ///
  /// In en, this message translates to:
  /// **'Shipment declarations for your active trip'**
  String get shipmentDeclarations;

  /// No description provided for @createTripAction.
  ///
  /// In en, this message translates to:
  /// **'Create Trip'**
  String get createTripAction;

  /// No description provided for @scanQrAction.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQrAction;

  /// No description provided for @handoverAction.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get handoverAction;

  /// No description provided for @myTrips.
  ///
  /// In en, this message translates to:
  /// **'My Trips'**
  String get myTrips;

  /// No description provided for @createTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Trip'**
  String get createTripTitle;

  /// No description provided for @manageTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Trip'**
  String get manageTripTitle;

  /// No description provided for @addTripStops.
  ///
  /// In en, this message translates to:
  /// **'Add Trip Stops'**
  String get addTripStops;

  /// No description provided for @manageStops.
  ///
  /// In en, this message translates to:
  /// **'Manage Stops'**
  String get manageStops;

  /// No description provided for @saveStops.
  ///
  /// In en, this message translates to:
  /// **'Save Stops'**
  String get saveStops;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add Stop'**
  String get addStop;

  /// No description provided for @skipNoStops.
  ///
  /// In en, this message translates to:
  /// **'Skip — no stops needed'**
  String get skipNoStops;

  /// No description provided for @noStopsYet.
  ///
  /// In en, this message translates to:
  /// **'No stops yet'**
  String get noStopsYet;

  /// No description provided for @noStopsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add intermediate stops where passengers can drop off or pick up parcels along the route.'**
  String get noStopsDesc;

  /// No description provided for @addFirstStop.
  ///
  /// In en, this message translates to:
  /// **'Add First Stop'**
  String get addFirstStop;

  /// No description provided for @allowPickup.
  ///
  /// In en, this message translates to:
  /// **'Allow Pickup'**
  String get allowPickup;

  /// No description provided for @allowDropoff.
  ///
  /// In en, this message translates to:
  /// **'Allow Dropoff'**
  String get allowDropoff;

  /// No description provided for @openDate.
  ///
  /// In en, this message translates to:
  /// **'Open Date'**
  String get openDate;

  /// No description provided for @opens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get opens;

  /// No description provided for @closes.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get closes;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @fillCityForEachStop.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the city for each stop'**
  String get fillCityForEachStop;

  /// No description provided for @tripCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Trip created successfully'**
  String get tripCreatedSuccess;

  /// No description provided for @stopsSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Stops saved successfully'**
  String get stopsSavedSuccess;

  /// No description provided for @failedToSaveStops.
  ///
  /// In en, this message translates to:
  /// **'Failed to save stops'**
  String get failedToSaveStops;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @stepTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get stepTripDetails;

  /// No description provided for @stepStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get stepStops;

  /// No description provided for @stopLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop {number}'**
  String stopLabel(int number);

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'City (e.g. Lyon)'**
  String get cityHint;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Full address (optional)'**
  String get addressOptional;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get tripDetails;

  /// No description provided for @departureLabel.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departureLabel;

  /// No description provided for @arrivalLabel.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get arrivalLabel;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @capacityKg.
  ///
  /// In en, this message translates to:
  /// **'Capacity (kg)'**
  String get capacityKg;

  /// No description provided for @capacityM3.
  ///
  /// In en, this message translates to:
  /// **'Volume (m³)'**
  String get capacityM3;

  /// No description provided for @pricingRules.
  ///
  /// In en, this message translates to:
  /// **'Pricing Rules'**
  String get pricingRules;

  /// No description provided for @addPricingRule.
  ///
  /// In en, this message translates to:
  /// **'Add Rule'**
  String get addPricingRule;

  /// No description provided for @minKg.
  ///
  /// In en, this message translates to:
  /// **'Min kg'**
  String get minKg;

  /// No description provided for @maxKg.
  ///
  /// In en, this message translates to:
  /// **'Max kg'**
  String get maxKg;

  /// No description provided for @pricePerKg.
  ///
  /// In en, this message translates to:
  /// **'€/kg'**
  String get pricePerKg;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get saveDraft;

  /// No description provided for @createTripButton.
  ///
  /// In en, this message translates to:
  /// **'Create Trip'**
  String get createTripButton;

  /// No description provided for @updateTripButton.
  ///
  /// In en, this message translates to:
  /// **'Update Trip'**
  String get updateTripButton;

  /// No description provided for @deleteTripButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Trip'**
  String get deleteTripButton;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteTrip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this trip? This action cannot be undone.'**
  String get confirmDeleteTrip;

  /// No description provided for @selectDepartureDates.
  ///
  /// In en, this message translates to:
  /// **'Please select departure and arrival dates'**
  String get selectDepartureDates;

  /// No description provided for @failedToLoadTrips.
  ///
  /// In en, this message translates to:
  /// **'Failed to load trips. Please try again.'**
  String get failedToLoadTrips;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @verifyPickup.
  ///
  /// In en, this message translates to:
  /// **'Verify Pickup'**
  String get verifyPickup;

  /// No description provided for @scanQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrTitle;

  /// No description provided for @senderWithParcel.
  ///
  /// In en, this message translates to:
  /// **'Sender with Parcel'**
  String get senderWithParcel;

  /// No description provided for @senderWithParcelHint.
  ///
  /// In en, this message translates to:
  /// **'Required • Sender beside or holding their parcel(s)'**
  String get senderWithParcelHint;

  /// No description provided for @senderId.
  ///
  /// In en, this message translates to:
  /// **'Sender ID'**
  String get senderId;

  /// No description provided for @senderIdHint.
  ///
  /// In en, this message translates to:
  /// **'Required • National ID card or passport of the sender'**
  String get senderIdHint;

  /// No description provided for @uploadPhotoAction.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get uploadPhotoAction;

  /// No description provided for @alreadyUploaded.
  ///
  /// In en, this message translates to:
  /// **'Already Uploaded'**
  String get alreadyUploaded;

  /// No description provided for @confirmPickup.
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup'**
  String get confirmPickup;

  /// No description provided for @cashPayment.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment'**
  String get cashPayment;

  /// No description provided for @cashPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect Cash Payment'**
  String get cashPaymentTitle;

  /// No description provided for @cashAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to collect'**
  String get cashAmount;

  /// No description provided for @confirmCashPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmCashPayment;

  /// No description provided for @pickupVerified.
  ///
  /// In en, this message translates to:
  /// **'Pickup verified successfully'**
  String get pickupVerified;

  /// No description provided for @cashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash payment collected'**
  String get cashCollected;

  /// No description provided for @requiredDocuments.
  ///
  /// In en, this message translates to:
  /// **'Required Documents'**
  String get requiredDocuments;

  /// No description provided for @optionalDocuments.
  ///
  /// In en, this message translates to:
  /// **'Optional Documents'**
  String get optionalDocuments;

  /// No description provided for @selectSource.
  ///
  /// In en, this message translates to:
  /// **'Select Source'**
  String get selectSource;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Please try again.'**
  String get uploadFailed;

  /// No description provided for @documentsUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Verification Under Review'**
  String get documentsUnderReview;

  /// No description provided for @documentsRejected.
  ///
  /// In en, this message translates to:
  /// **'Documents Rejected'**
  String get documentsRejected;

  /// No description provided for @kycUnderReviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Your documents are under review. Route management and payout requests are temporarily disabled. Active deliveries can still be completed.'**
  String get kycUnderReviewBanner;

  /// No description provided for @kycRejectedBanner.
  ///
  /// In en, this message translates to:
  /// **'Your documents were rejected. Please re-upload valid documents to restore full access.'**
  String get kycRejectedBanner;

  /// No description provided for @kycPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Pending'**
  String get kycPendingTitle;

  /// No description provided for @kycPendingDesc.
  ///
  /// In en, this message translates to:
  /// **'Your application is being reviewed. You\'ll be notified once approved.'**
  String get kycPendingDesc;

  /// No description provided for @partnerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get partnerProfileTitle;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get bankAccount;

  /// No description provided for @kycDocuments.
  ///
  /// In en, this message translates to:
  /// **'KYC Documents'**
  String get kycDocuments;

  /// No description provided for @partnerPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get partnerPersonalInfo;

  /// No description provided for @routeAndStops.
  ///
  /// In en, this message translates to:
  /// **'Route & Stops'**
  String get routeAndStops;

  /// No description provided for @finishTrip.
  ///
  /// In en, this message translates to:
  /// **'Finish Trip'**
  String get finishTrip;

  /// No description provided for @finishTripQuestion.
  ///
  /// In en, this message translates to:
  /// **'Finish Trip?'**
  String get finishTripQuestion;

  /// No description provided for @finishTripConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this trip as completed? This cannot be undone.'**
  String get finishTripConfirm;

  /// No description provided for @tripMarkedComplete.
  ///
  /// In en, this message translates to:
  /// **'Trip marked as complete'**
  String get tripMarkedComplete;

  /// No description provided for @mapRecentered.
  ///
  /// In en, this message translates to:
  /// **'Map re-centered'**
  String get mapRecentered;

  /// No description provided for @stopCompleted.
  ///
  /// In en, this message translates to:
  /// **'Stop Completed'**
  String get stopCompleted;

  /// No description provided for @mapLegend.
  ///
  /// In en, this message translates to:
  /// **'Map Legend'**
  String get mapLegend;

  /// No description provided for @completedStop.
  ///
  /// In en, this message translates to:
  /// **'Completed stop'**
  String get completedStop;

  /// No description provided for @pendingPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending pickup'**
  String get pendingPickupLabel;

  /// No description provided for @deliveryPoint.
  ///
  /// In en, this message translates to:
  /// **'Delivery point'**
  String get deliveryPoint;

  /// No description provided for @yourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your position'**
  String get yourPosition;

  /// No description provided for @stopsCount.
  ///
  /// In en, this message translates to:
  /// **'Stops ({count})'**
  String stopsCount(int count);

  /// No description provided for @confirmDelivery.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delivery'**
  String get confirmDelivery;

  /// No description provided for @deliveryPhase2.
  ///
  /// In en, this message translates to:
  /// **'Delivery confirmation — Phase 2'**
  String get deliveryPhase2;

  /// No description provided for @ledgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledgerTitle;

  /// No description provided for @countryFrance.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get countryFrance;

  /// No description provided for @countrySweden.
  ///
  /// In en, this message translates to:
  /// **'Sweden'**
  String get countrySweden;

  /// No description provided for @countryMorocco.
  ///
  /// In en, this message translates to:
  /// **'Morocco'**
  String get countryMorocco;

  /// No description provided for @countryBelgium.
  ///
  /// In en, this message translates to:
  /// **'Belgium'**
  String get countryBelgium;

  /// No description provided for @countryNetherlands.
  ///
  /// In en, this message translates to:
  /// **'Netherlands'**
  String get countryNetherlands;

  /// No description provided for @countrySpain.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get countrySpain;

  /// No description provided for @countryItaly.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get countryItaly;

  /// No description provided for @countryGermany.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get countryGermany;

  /// No description provided for @countrySwitzerland.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get countrySwitzerland;

  /// No description provided for @countryDenmark.
  ///
  /// In en, this message translates to:
  /// **'Denmark'**
  String get countryDenmark;

  /// No description provided for @countryTunisia.
  ///
  /// In en, this message translates to:
  /// **'Tunisia'**
  String get countryTunisia;

  /// No description provided for @countryAlgeria.
  ///
  /// In en, this message translates to:
  /// **'Algeria'**
  String get countryAlgeria;

  /// No description provided for @countryLibya.
  ///
  /// In en, this message translates to:
  /// **'Libya'**
  String get countryLibya;

  /// No description provided for @countryEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get countryEgypt;

  /// No description provided for @countryUK.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryUK;

  /// No description provided for @countryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get countryOther;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit Address'**
  String get editAddress;

  /// No description provided for @streetAddress.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get streetAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @noAddresses.
  ///
  /// In en, this message translates to:
  /// **'No addresses yet'**
  String get noAddresses;

  /// No description provided for @addReceiver.
  ///
  /// In en, this message translates to:
  /// **'Add Receiver'**
  String get addReceiver;

  /// No description provided for @editReceiver.
  ///
  /// In en, this message translates to:
  /// **'Edit Receiver'**
  String get editReceiver;

  /// No description provided for @receiverName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get receiverName;

  /// No description provided for @receiverPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get receiverPhone;

  /// No description provided for @receiverEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get receiverEmail;

  /// No description provided for @saveReceiver.
  ///
  /// In en, this message translates to:
  /// **'Save Receiver'**
  String get saveReceiver;

  /// No description provided for @noReceivers.
  ///
  /// In en, this message translates to:
  /// **'No saved receivers yet'**
  String get noReceivers;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navPickups.
  ///
  /// In en, this message translates to:
  /// **'Pickups'**
  String get navPickups;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get navLedger;

  /// No description provided for @fillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields'**
  String get fillRequiredFields;

  /// No description provided for @bankDetailsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Bank details submitted for verification'**
  String get bankDetailsSubmitted;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved successfully'**
  String get changesSaved;

  /// No description provided for @tripDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Trip deleted successfully'**
  String get tripDeletedSuccess;

  /// No description provided for @uploadRequiredPhotos.
  ///
  /// In en, this message translates to:
  /// **'Please upload all required photos first'**
  String get uploadRequiredPhotos;

  /// No description provided for @verifyAllParcels.
  ///
  /// In en, this message translates to:
  /// **'Please verify all parcels first'**
  String get verifyAllParcels;

  /// No description provided for @failedSaveReceiver.
  ///
  /// In en, this message translates to:
  /// **'Failed to save receiver. Please try again.'**
  String get failedSaveReceiver;

  /// No description provided for @failedDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete. Please try again.'**
  String get failedDeleteItem;

  /// No description provided for @failedLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile'**
  String get failedLoadProfile;

  /// No description provided for @couldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile.'**
  String get couldNotLoadProfile;

  /// No description provided for @failedLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedLoadData;

  /// No description provided for @deleteAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Address'**
  String get deleteAddressTitle;

  /// No description provided for @failedSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Failed to save address. Try again.'**
  String get failedSaveAddress;

  /// No description provided for @bankAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank Account Details'**
  String get bankAccountDetails;

  /// No description provided for @currentBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Current Bank Account'**
  String get currentBankAccount;

  /// No description provided for @updateBankInfo.
  ///
  /// In en, this message translates to:
  /// **'Update Bank Information'**
  String get updateBankInfo;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankName;

  /// No description provided for @accountHolderName.
  ///
  /// In en, this message translates to:
  /// **'Account Holder Name'**
  String get accountHolderName;

  /// No description provided for @ibanAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'IBAN / Account Number'**
  String get ibanAccountNumber;

  /// No description provided for @importantLabel.
  ///
  /// In en, this message translates to:
  /// **'Important: '**
  String get importantLabel;

  /// No description provided for @bankAccountVerificationNote.
  ///
  /// In en, this message translates to:
  /// **'Changes to your bank account will require verification before becoming active. This process may take 1-2 business days.'**
  String get bankAccountVerificationNote;

  /// No description provided for @bankSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Your bank information is encrypted and securely stored. Only the last 4 digits are visible.'**
  String get bankSecurityNote;

  /// No description provided for @bankNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankNameLabel;

  /// No description provided for @accountHolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Holder'**
  String get accountHolderLabel;

  /// No description provided for @accountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get accountNumberLabel;

  /// No description provided for @verificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Verification Status'**
  String get verificationStatus;

  /// No description provided for @verifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedStatus;

  /// No description provided for @updateBankDetails.
  ///
  /// In en, this message translates to:
  /// **'Update Bank Details'**
  String get updateBankDetails;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get successTitle;

  /// No description provided for @goToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to Sign In'**
  String get goToSignIn;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset Token'**
  String get resetTokenLabel;

  /// No description provided for @verifyTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Token'**
  String get verifyTokenLabel;

  /// No description provided for @tokenPastePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Paste token here (e.g. 96e9cedc-0866-...)'**
  String get tokenPastePlaceholder;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get pasteFromClipboard;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @confirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get confirmNewPasswordHint;

  /// No description provided for @skipVerifyLater.
  ///
  /// In en, this message translates to:
  /// **'Skip for now — verify later'**
  String get skipVerifyLater;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @howToFindToken.
  ///
  /// In en, this message translates to:
  /// **'How to find your token'**
  String get howToFindToken;

  /// No description provided for @failedResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Failed to reset password. Please try again.'**
  String get failedResetPassword;

  /// No description provided for @verifyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmailButton;

  /// No description provided for @uploadDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Documents'**
  String get uploadDocumentsTitle;

  /// No description provided for @uploadDocsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your documents to complete verification'**
  String get uploadDocsSubtitle;

  /// No description provided for @importantInformation.
  ///
  /// In en, this message translates to:
  /// **'Important Information'**
  String get importantInformation;

  /// No description provided for @docsClearReadable.
  ///
  /// In en, this message translates to:
  /// **'Ensure all documents are clear and readable'**
  String get docsClearReadable;

  /// No description provided for @docsWellLit.
  ///
  /// In en, this message translates to:
  /// **'Photos should be well-lit with no glare'**
  String get docsWellLit;

  /// No description provided for @docsVerifTime.
  ///
  /// In en, this message translates to:
  /// **'Verification typically takes 24-48 hours'**
  String get docsVerifTime;

  /// No description provided for @uploadProgress.
  ///
  /// In en, this message translates to:
  /// **'Upload Progress'**
  String get uploadProgress;

  /// No description provided for @replaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace File'**
  String get replaceFile;

  /// No description provided for @uploadDocumentLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocumentLabel;

  /// No description provided for @imageSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or PDF (max 5MB)'**
  String get imageSizeLimit;

  /// No description provided for @submitDocuments.
  ///
  /// In en, this message translates to:
  /// **'Submit Documents'**
  String get submitDocuments;

  /// No description provided for @confirmInfoAccurate.
  ///
  /// In en, this message translates to:
  /// **'By submitting, you confirm all information is accurate'**
  String get confirmInfoAccurate;

  /// No description provided for @shipmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Shipment Details'**
  String get shipmentDetails;

  /// No description provided for @identityVerification.
  ///
  /// In en, this message translates to:
  /// **'Identity Verification'**
  String get identityVerification;

  /// No description provided for @physicalConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Physical Confirmation'**
  String get physicalConfirmation;

  /// No description provided for @senderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get senderLabel;

  /// No description provided for @receiverLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiverLabel;

  /// No description provided for @declaredWeight.
  ///
  /// In en, this message translates to:
  /// **'Declared Weight'**
  String get declaredWeight;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @actualWeight.
  ///
  /// In en, this message translates to:
  /// **'Actual Weight'**
  String get actualWeight;

  /// No description provided for @dimensionsCm.
  ///
  /// In en, this message translates to:
  /// **'Dimensions (cm)'**
  String get dimensionsCm;

  /// No description provided for @declaredValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Declared Value'**
  String get declaredValueLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Add any relevant notes or observations'**
  String get notesHint;

  /// No description provided for @parcelVerified.
  ///
  /// In en, this message translates to:
  /// **'Parcel Verified'**
  String get parcelVerified;

  /// No description provided for @verifyParcel.
  ///
  /// In en, this message translates to:
  /// **'Verify Parcel'**
  String get verifyParcel;

  /// No description provided for @verifyingLabel.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifyingLabel;

  /// No description provided for @unverifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get unverifiedStatus;

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthLabel;

  /// No description provided for @widthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get widthLabel;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @collectCashTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect Cash from Sender'**
  String get collectCashTitle;

  /// No description provided for @collectCashDesc.
  ///
  /// In en, this message translates to:
  /// **'Please collect the cash amount from the sender before confirming pickup.'**
  String get collectCashDesc;

  /// No description provided for @cashCollectedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cash Collected — Confirm Pickup'**
  String get cashCollectedConfirm;

  /// No description provided for @gotItAction.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotItAction;

  /// No description provided for @loadingPickupDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading pickup details…'**
  String get loadingPickupDetails;

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the customer\'s QR code to access shipment details.'**
  String get scanQrHint;

  /// No description provided for @enterCodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Code Manually'**
  String get enterCodeManually;

  /// No description provided for @enterBookingId.
  ///
  /// In en, this message translates to:
  /// **'Enter Booking ID'**
  String get enterBookingId;

  /// No description provided for @pasteBookingIdHint.
  ///
  /// In en, this message translates to:
  /// **'Paste or type the booking ID'**
  String get pasteBookingIdHint;

  /// No description provided for @tripDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Trip duplicated'**
  String get tripDuplicated;

  /// No description provided for @noActiveTrips.
  ///
  /// In en, this message translates to:
  /// **'No active trips yet'**
  String get noActiveTrips;

  /// No description provided for @noDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts — tap + to create one'**
  String get noDrafts;

  /// No description provided for @noInactiveTrips.
  ///
  /// In en, this message translates to:
  /// **'No inactive trips'**
  String get noInactiveTrips;

  /// No description provided for @capacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get capacityLabel;

  /// No description provided for @routeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Route Details'**
  String get routeDetailsTitle;

  /// No description provided for @departureDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Departure Date'**
  String get departureDateLabel;

  /// No description provided for @arrivalDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Arrival Date'**
  String get arrivalDateLabel;

  /// No description provided for @capacityConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Capacity Configuration'**
  String get capacityConfigTitle;

  /// No description provided for @totalCapacityWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Capacity (Weight)'**
  String get totalCapacityWeight;

  /// No description provided for @totalCapacityVolume.
  ///
  /// In en, this message translates to:
  /// **'Total Capacity (Volume)'**
  String get totalCapacityVolume;

  /// No description provided for @priceRangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Ranges'**
  String get priceRangesLabel;

  /// No description provided for @addPriceRange.
  ///
  /// In en, this message translates to:
  /// **'Add Price Range'**
  String get addPriceRange;

  /// No description provided for @saveAndContinueToStops.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue to Stops'**
  String get saveAndContinueToStops;

  /// No description provided for @createTripAndAddStops.
  ///
  /// In en, this message translates to:
  /// **'Create Trip & Add Stops'**
  String get createTripAndAddStops;

  /// No description provided for @saveChangesAction.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesAction;

  /// No description provided for @selectCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select country first'**
  String get selectCountryFirst;

  /// No description provided for @searchCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Search City'**
  String get searchCityTitle;

  /// No description provided for @typeCityNameHint.
  ///
  /// In en, this message translates to:
  /// **'Type a city name…'**
  String get typeCityNameHint;

  /// No description provided for @typeToSearchCities.
  ///
  /// In en, this message translates to:
  /// **'Type to search cities'**
  String get typeToSearchCities;

  /// No description provided for @deleteTripCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. All associated bookings will be notified.'**
  String get deleteTripCannotUndo;

  /// No description provided for @adminConfiguredLabel.
  ///
  /// In en, this message translates to:
  /// **'Admin Configured'**
  String get adminConfiguredLabel;

  /// No description provided for @readOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get readOnlyLabel;

  /// No description provided for @adminConfiguredNote.
  ///
  /// In en, this message translates to:
  /// **'These values are set by the platform admin based on your account tier. Contact support to request changes.'**
  String get adminConfiguredNote;

  /// No description provided for @minPerBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Min per Booking'**
  String get minPerBookingLabel;

  /// No description provided for @maxPerBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Max per Booking'**
  String get maxPerBookingLabel;

  /// No description provided for @pickupExtraFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup Extra Fee'**
  String get pickupExtraFeeLabel;

  /// No description provided for @deliveryExtraFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Extra Fee'**
  String get deliveryExtraFeeLabel;

  /// No description provided for @dangerZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZoneTitle;

  /// No description provided for @dangerZoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete this trip. This action cannot be undone. All clients with active bookings on this trip will be notified.'**
  String get dangerZoneDesc;

  /// No description provided for @deleteThisTrip.
  ///
  /// In en, this message translates to:
  /// **'Delete This Trip'**
  String get deleteThisTrip;

  /// No description provided for @manageTripStopsLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage Trip Stops'**
  String get manageTripStopsLabel;

  /// No description provided for @addTripStopsLabel.
  ///
  /// In en, this message translates to:
  /// **'Add trip stops'**
  String get addTripStopsLabel;

  /// No description provided for @stopsConfigureAfterSave.
  ///
  /// In en, this message translates to:
  /// **'You\'ll configure stops after saving trip details'**
  String get stopsConfigureAfterSave;

  /// No description provided for @stopsSetPickupDropoff.
  ///
  /// In en, this message translates to:
  /// **'Set pickup/dropoff points along the route'**
  String get stopsSetPickupDropoff;

  /// No description provided for @minKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Min (kg)'**
  String get minKgLabel;

  /// No description provided for @maxKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Max (kg)'**
  String get maxKgLabel;

  /// No description provided for @pricePerKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Price/kg'**
  String get pricePerKgLabel;

  /// No description provided for @remainingPickupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remaining Pickups'**
  String get remainingPickupsTitle;

  /// No description provided for @noRemainingPickups.
  ///
  /// In en, this message translates to:
  /// **'No remaining pickups for this trip'**
  String get noRemainingPickups;

  /// No description provided for @becomeHub.
  ///
  /// In en, this message translates to:
  /// **'Become a Warehouse Operator'**
  String get becomeHub;

  /// No description provided for @becomeHubDesc.
  ///
  /// In en, this message translates to:
  /// **'Store, manage, and hand over shipments—maximize efficiency and revenue'**
  String get becomeHubDesc;

  /// No description provided for @hubSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Hub Account'**
  String get hubSignupTitle;

  /// No description provided for @hubSignupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your depot and start managing shipments.'**
  String get hubSignupSubtitle;

  /// No description provided for @hubNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Hub Name'**
  String get hubNameLabel;

  /// No description provided for @hubNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lyon Central Hub'**
  String get hubNameHint;

  /// No description provided for @hubAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hubAddressLabel;

  /// No description provided for @hubAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Full address of your depot'**
  String get hubAddressHint;

  /// No description provided for @hubCapacityKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity (kg)'**
  String get hubCapacityKgLabel;

  /// No description provided for @hubCapacityKgHint.
  ///
  /// In en, this message translates to:
  /// **'Maximum weight in kg'**
  String get hubCapacityKgHint;

  /// No description provided for @hubVolumeM3Label.
  ///
  /// In en, this message translates to:
  /// **'Volume (m³)'**
  String get hubVolumeM3Label;

  /// No description provided for @hubVolumeM3Hint.
  ///
  /// In en, this message translates to:
  /// **'Maximum volume in m³'**
  String get hubVolumeM3Hint;

  /// No description provided for @createHubAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Hub Account'**
  String get createHubAccount;

  /// No description provided for @phaseHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get phaseHome;

  /// No description provided for @phaseNearMe.
  ///
  /// In en, this message translates to:
  /// **'Near Me'**
  String get phaseNearMe;

  /// No description provided for @phaseOnRoute.
  ///
  /// In en, this message translates to:
  /// **'On Route'**
  String get phaseOnRoute;

  /// No description provided for @phaseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get phaseCompleted;

  /// No description provided for @nextStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Stop'**
  String get nextStopLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @etaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get etaLabel;

  /// No description provided for @batchPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Pickups'**
  String get batchPickupTitle;

  /// No description provided for @bookingsInBatch.
  ///
  /// In en, this message translates to:
  /// **'{count} booking(s)'**
  String bookingsInBatch(int count);

  /// No description provided for @startHomePickups.
  ///
  /// In en, this message translates to:
  /// **'Start Home Pickups'**
  String get startHomePickups;

  /// No description provided for @startNearMePickups.
  ///
  /// In en, this message translates to:
  /// **'Start Near-Me Pickups'**
  String get startNearMePickups;

  /// No description provided for @startOnRoutePickups.
  ///
  /// In en, this message translates to:
  /// **'Start On-Route Pickups'**
  String get startOnRoutePickups;

  /// No description provided for @enableLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Location access is required for live tracking.'**
  String get enableLocationDescription;

  /// No description provided for @enableLocationCta.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableLocationCta;

  /// No description provided for @mapLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load route. Please try again.'**
  String get mapLoadingError;

  /// No description provided for @allPhasesCompleted.
  ///
  /// In en, this message translates to:
  /// **'All phases completed!'**
  String get allPhasesCompleted;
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
      <String>['de', 'en', 'fr'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
