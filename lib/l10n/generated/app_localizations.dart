import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Hair Style App'**
  String get appTitle;

  /// Title for the photo capture screen
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get captureTitle;

  /// Button to take a photo with camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// Button to select photo from gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// Button to add an optional side view photo
  ///
  /// In en, this message translates to:
  /// **'+ Add side view (optional)'**
  String get addSideView;

  /// Continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Title for the preview screen
  ///
  /// In en, this message translates to:
  /// **'Preview a new hairstyle'**
  String get previewTitle;

  /// Tooltip for presets button
  ///
  /// In en, this message translates to:
  /// **'Browse Presets'**
  String get browsePresets;

  /// Settings label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Controls button label
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get controls;

  /// Section title for hairstyle selection
  ///
  /// In en, this message translates to:
  /// **'Hairstyles'**
  String get hairstyles;

  /// High quality render button
  ///
  /// In en, this message translates to:
  /// **'HQ Render'**
  String get hqRender;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Height slider label
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// Description for height slider
  ///
  /// In en, this message translates to:
  /// **'Adjust how high the fade climbs'**
  String get heightDescription;

  /// Contrast slider label
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrast;

  /// Description for contrast slider
  ///
  /// In en, this message translates to:
  /// **'Increase contrast between clipper guard steps'**
  String get contrastDescription;

  /// Smoothness slider label
  ///
  /// In en, this message translates to:
  /// **'Smoothness'**
  String get smoothness;

  /// Description for smoothness slider
  ///
  /// In en, this message translates to:
  /// **'Blend between guard steps'**
  String get smoothnessDescription;

  /// Line-up toggle title
  ///
  /// In en, this message translates to:
  /// **'Line-up (sharp edges)'**
  String get lineupTitle;

  /// Description for line-up toggle
  ///
  /// In en, this message translates to:
  /// **'Defines a sharper hairline/edges'**
  String get lineupDescription;

  /// Side emphasis toggle title
  ///
  /// In en, this message translates to:
  /// **'Emphasise side fade'**
  String get emphasiseSideTitle;

  /// Description for side emphasis toggle
  ///
  /// In en, this message translates to:
  /// **'Boost the side fade visibility'**
  String get emphasiseSideDescription;

  /// Reset button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Title for presets screen
  ///
  /// In en, this message translates to:
  /// **'Actual Models'**
  String get actualModels;

  /// Filters section title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// Popular filter chip
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// Straight hair texture
  ///
  /// In en, this message translates to:
  /// **'Straight'**
  String get straight;

  /// Wavy hair texture
  ///
  /// In en, this message translates to:
  /// **'Wavy'**
  String get wavy;

  /// Curly hair texture
  ///
  /// In en, this message translates to:
  /// **'Curly'**
  String get curly;

  /// Message shown when preset is applied
  ///
  /// In en, this message translates to:
  /// **'Preset \"{presetName}\" applied'**
  String presetApplied(String presetName);

  /// HQ render sheet title
  ///
  /// In en, this message translates to:
  /// **'Render in HQ'**
  String get renderInHQ;

  /// Quality selector label
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// Render button
  ///
  /// In en, this message translates to:
  /// **'Render now'**
  String get renderNow;

  /// Info button text
  ///
  /// In en, this message translates to:
  /// **'What changes are uploaded?'**
  String get whatChangesUploaded;

  /// Description of what gets uploaded
  ///
  /// In en, this message translates to:
  /// **'We upload your photo and a hair-only mask to OpenAI Images Edit API'**
  String get uploadDescription;

  /// HQ result screen title
  ///
  /// In en, this message translates to:
  /// **'HQ Result'**
  String get hqResult;

  /// Before label in result scrubber
  ///
  /// In en, this message translates to:
  /// **'BEFORE'**
  String get before;

  /// After label in result scrubber
  ///
  /// In en, this message translates to:
  /// **'AFTER'**
  String get after;

  /// Feedback prompt
  ///
  /// In en, this message translates to:
  /// **'Looks good?'**
  String get looksGood;

  /// Watermark toggle label
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get watermark;

  /// Watermark toggle description
  ///
  /// In en, this message translates to:
  /// **'Add app watermark to saved image'**
  String get watermarkDescription;

  /// Share button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Try another button
  ///
  /// In en, this message translates to:
  /// **'Try another'**
  String get tryAnother;

  /// Barber card button/title
  ///
  /// In en, this message translates to:
  /// **'Barber Card'**
  String get barberCard;

  /// Privacy section title
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacyAndData;

  /// Preferences section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Haptic feedback setting title
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// Haptic feedback description
  ///
  /// In en, this message translates to:
  /// **'Vibration on interactions'**
  String get hapticDescription;

  /// Units setting title
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// Metric units description
  ///
  /// In en, this message translates to:
  /// **'Metric (cm, mm)'**
  String get metric;

  /// Imperial units description
  ///
  /// In en, this message translates to:
  /// **'Imperial (inches)'**
  String get imperial;

  /// Delete data setting title
  ///
  /// In en, this message translates to:
  /// **'Delete My Data'**
  String get deleteMyData;

  /// Delete data description
  ///
  /// In en, this message translates to:
  /// **'Remove all local preferences and cached data'**
  String get deleteDataDescription;

  /// Privacy policy title
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Terms of service title
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Generic error label
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
