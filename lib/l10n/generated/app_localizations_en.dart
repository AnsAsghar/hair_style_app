// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hair Style App';

  @override
  String get captureTitle => 'Add a photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get addSideView => '+ Add side view (optional)';

  @override
  String get continueButton => 'Continue';

  @override
  String get previewTitle => 'Preview a new hairstyle';

  @override
  String get browsePresets => 'Browse Presets';

  @override
  String get settings => 'Settings';

  @override
  String get controls => 'Controls';

  @override
  String get hairstyles => 'Hairstyles';

  @override
  String get hqRender => 'HQ Render';

  @override
  String get save => 'Save';

  @override
  String get height => 'Height';

  @override
  String get heightDescription => 'Adjust how high the fade climbs';

  @override
  String get contrast => 'Contrast';

  @override
  String get contrastDescription =>
      'Increase contrast between clipper guard steps';

  @override
  String get smoothness => 'Smoothness';

  @override
  String get smoothnessDescription => 'Blend between guard steps';

  @override
  String get lineupTitle => 'Line-up (sharp edges)';

  @override
  String get lineupDescription => 'Defines a sharper hairline/edges';

  @override
  String get emphasiseSideTitle => 'Emphasise side fade';

  @override
  String get emphasiseSideDescription => 'Boost the side fade visibility';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get actualModels => 'Actual Models';

  @override
  String get filters => 'Filters';

  @override
  String get popular => 'Popular';

  @override
  String get straight => 'Straight';

  @override
  String get wavy => 'Wavy';

  @override
  String get curly => 'Curly';

  @override
  String presetApplied(String presetName) {
    return 'Preset \"$presetName\" applied';
  }

  @override
  String get renderInHQ => 'Render in HQ';

  @override
  String get quality => 'Quality';

  @override
  String get renderNow => 'Render now';

  @override
  String get whatChangesUploaded => 'What changes are uploaded?';

  @override
  String get uploadDescription =>
      'We upload your photo and a hair-only mask to OpenAI Images Edit API';

  @override
  String get hqResult => 'HQ Result';

  @override
  String get before => 'BEFORE';

  @override
  String get after => 'AFTER';

  @override
  String get looksGood => 'Looks good?';

  @override
  String get watermark => 'Watermark';

  @override
  String get watermarkDescription => 'Add app watermark to saved image';

  @override
  String get share => 'Share';

  @override
  String get tryAnother => 'Try another';

  @override
  String get barberCard => 'Barber Card';

  @override
  String get privacyAndData => 'Privacy & Data';

  @override
  String get preferences => 'Preferences';

  @override
  String get about => 'About';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticDescription => 'Vibration on interactions';

  @override
  String get units => 'Units';

  @override
  String get metric => 'Metric (cm, mm)';

  @override
  String get imperial => 'Imperial (inches)';

  @override
  String get deleteMyData => 'Delete My Data';

  @override
  String get deleteDataDescription =>
      'Remove all local preferences and cached data';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';
}
