import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_zh.dart';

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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('ur'),
    Locale('zh')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ProductChat Studio'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Conversational AI for Product Photos'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get navEditor;

  /// No description provided for @navBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get navBatch;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionRemoveBg.
  ///
  /// In en, this message translates to:
  /// **'Remove BG'**
  String get actionRemoveBg;

  /// No description provided for @actionEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get actionEnhance;

  /// No description provided for @actionShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get actionShadow;

  /// No description provided for @actionRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get actionRecipes;

  /// No description provided for @actionCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get actionCheck;

  /// No description provided for @actionRelight.
  ///
  /// In en, this message translates to:
  /// **'Relight'**
  String get actionRelight;

  /// No description provided for @actionWhiteBalance.
  ///
  /// In en, this message translates to:
  /// **'White balance'**
  String get actionWhiteBalance;

  /// No description provided for @actionFaceBrighten.
  ///
  /// In en, this message translates to:
  /// **'Brighten face'**
  String get actionFaceBrighten;

  /// No description provided for @actionInpaint.
  ///
  /// In en, this message translates to:
  /// **'Remove Object'**
  String get actionInpaint;

  /// No description provided for @actionExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get actionExport;

  /// No description provided for @actionPortraitBlur.
  ///
  /// In en, this message translates to:
  /// **'Portrait blur'**
  String get actionPortraitBlur;

  /// No description provided for @actionDeblur.
  ///
  /// In en, this message translates to:
  /// **'Deblur'**
  String get actionDeblur;

  /// No description provided for @actionLowLight.
  ///
  /// In en, this message translates to:
  /// **'Low light'**
  String get actionLowLight;

  /// No description provided for @actionUpscaleFaithful.
  ///
  /// In en, this message translates to:
  /// **'Upscale true'**
  String get actionUpscaleFaithful;

  /// No description provided for @actionUpscaleCrisp.
  ///
  /// In en, this message translates to:
  /// **'Upscale crisp'**
  String get actionUpscaleCrisp;

  /// No description provided for @actionModelPacks.
  ///
  /// In en, this message translates to:
  /// **'Model packs'**
  String get actionModelPacks;

  /// No description provided for @homePickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo and the action runs on it.'**
  String get homePickHint;

  /// No description provided for @homeWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get homeWorking;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeRemoveBg.
  ///
  /// In en, this message translates to:
  /// **'Remove BG'**
  String get homeRemoveBg;

  /// No description provided for @homeEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get homeEnhance;

  /// No description provided for @homeShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get homeShadow;

  /// No description provided for @emptyChat.
  ///
  /// In en, this message translates to:
  /// **'Upload a product photo to begin'**
  String get emptyChat;

  /// No description provided for @emptyChatHint.
  ///
  /// In en, this message translates to:
  /// **'Or type your command directly'**
  String get emptyChatHint;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'From Gallery'**
  String get fromGallery;

  /// No description provided for @voiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice Input'**
  String get voiceInput;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your command...'**
  String get typeMessage;

  /// No description provided for @chatStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Studio'**
  String get chatStudioTitle;

  /// No description provided for @chatStudioWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome! Upload an image and type your command.'**
  String get chatStudioWelcome;

  /// No description provided for @chatStudioType.
  ///
  /// In en, this message translates to:
  /// **'Type your command...'**
  String get chatStudioType;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get done;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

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

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get start;

  /// No description provided for @outOfCredits.
  ///
  /// In en, this message translates to:
  /// **'Out of credits. Tap to upgrade.'**
  String get outOfCredits;

  /// No description provided for @featureProOnly.
  ///
  /// In en, this message translates to:
  /// **'This feature requires Pro. Tap to upgrade.'**
  String get featureProOnly;

  /// No description provided for @featureDisabled.
  ///
  /// In en, this message translates to:
  /// **'This feature is under development'**
  String get featureDisabled;

  /// No description provided for @modelNotReady.
  ///
  /// In en, this message translates to:
  /// **'Model not loaded. Download it from Settings.'**
  String get modelNotReady;

  /// No description provided for @downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download Model'**
  String get downloadModel;

  /// No description provided for @creditsRefunded.
  ///
  /// In en, this message translates to:
  /// **'Credits refunded'**
  String get creditsRefunded;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice Commands'**
  String get voiceTitle;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get voiceStart;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceStop;

  /// No description provided for @voiceSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get voiceSpeak;

  /// No description provided for @voiceStopSpeak.
  ///
  /// In en, this message translates to:
  /// **'Stop speaking'**
  String get voiceStopSpeak;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get voiceListening;

  /// No description provided for @voiceError.
  ///
  /// In en, this message translates to:
  /// **'Voice error'**
  String get voiceError;

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice Settings'**
  String get voiceSettings;

  /// No description provided for @voiceFeedback.
  ///
  /// In en, this message translates to:
  /// **'Voice Feedback'**
  String get voiceFeedback;

  /// No description provided for @voiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice Language'**
  String get voiceLanguage;

  /// No description provided for @voiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speech Rate'**
  String get voiceSpeed;

  /// No description provided for @voicePitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get voicePitch;

  /// No description provided for @voicePresets.
  ///
  /// In en, this message translates to:
  /// **'Voice Presets'**
  String get voicePresets;

  /// No description provided for @voiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice Search'**
  String get voiceSearch;

  /// No description provided for @modelsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Models'**
  String get modelsTitle;

  /// How many engines are installed, out of the total.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} ready'**
  String modelsReadyCount(int ready, int total);

  /// No description provided for @modelsDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Download only what you need'**
  String get modelsDownloadHint;

  /// No description provided for @modelsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get modelsDownload;

  /// No description provided for @modelsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get modelsCancel;

  /// No description provided for @modelsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get modelsDelete;

  /// No description provided for @modelsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get modelsReady;

  /// No description provided for @modelsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get modelsFailed;

  /// No description provided for @modelsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get modelsDownloading;

  /// No description provided for @modelsVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get modelsVerifying;

  /// No description provided for @maskPainterTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw Mask'**
  String get maskPainterTitle;

  /// No description provided for @maskPainterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get maskPainterApply;

  /// No description provided for @maskPainterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get maskPainterClear;

  /// No description provided for @maskPainterUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get maskPainterUndo;

  /// No description provided for @maskPainterBrushSize.
  ///
  /// In en, this message translates to:
  /// **'Brush Size'**
  String get maskPainterBrushSize;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get settingsPro;

  /// No description provided for @settingsProSub.
  ///
  /// In en, this message translates to:
  /// **'From \$4.99/month'**
  String get settingsProSub;

  /// No description provided for @settingsCredits.
  ///
  /// In en, this message translates to:
  /// **'Buy Credits'**
  String get settingsCredits;

  /// No description provided for @settingsCreditsSub.
  ///
  /// In en, this message translates to:
  /// **'Add credits to your account'**
  String get settingsCreditsSub;

  /// No description provided for @settingsModels.
  ///
  /// In en, this message translates to:
  /// **'AI Models'**
  String get settingsModels;

  /// No description provided for @settingsModelsSub.
  ///
  /// In en, this message translates to:
  /// **'Download/delete on-device models'**
  String get settingsModelsSub;

  /// No description provided for @settingsBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand Identity'**
  String get settingsBrand;

  /// No description provided for @settingsBrandColor.
  ///
  /// In en, this message translates to:
  /// **'Brand Color'**
  String get settingsBrandColor;

  /// No description provided for @settingsBrandFont.
  ///
  /// In en, this message translates to:
  /// **'Preferred Font'**
  String get settingsBrandFont;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsThemeAuto;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get settingsSound;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get settingsHaptics;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get settingsClearHistory;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsFAQ.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get settingsFAQ;

  /// No description provided for @settingsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get settingsContact;

  /// No description provided for @settingsRate.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get settingsRate;

  /// No description provided for @settingsShare.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get settingsShare;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTerms;

  /// No description provided for @settingsDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer Options'**
  String get settingsDeveloper;

  /// No description provided for @settingsMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace Integration'**
  String get settingsMarketplace;

  /// No description provided for @settingsFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get settingsFavorites;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get settingsUpdate;

  /// No description provided for @settingsAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get settingsAnalytics;

  /// No description provided for @settingsRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get settingsRoadmap;

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get billingTitle;

  /// No description provided for @billingUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock Everything'**
  String get billingUnlock;

  /// No description provided for @billingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited images • All models • No watermark'**
  String get billingSubtitle;

  /// No description provided for @billingLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Access'**
  String get billingLifetime;

  /// No description provided for @billingLifetimeDesc.
  ///
  /// In en, this message translates to:
  /// **'One-time payment, forever yours'**
  String get billingLifetimeDesc;

  /// No description provided for @billingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Pro Monthly'**
  String get billingMonthly;

  /// No description provided for @billingYearly.
  ///
  /// In en, this message translates to:
  /// **'Pro Yearly'**
  String get billingYearly;

  /// No description provided for @billingYearlySave.
  ///
  /// In en, this message translates to:
  /// **'Save 50%'**
  String get billingYearlySave;

  /// No description provided for @billingCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get billingCredits;

  /// No description provided for @billingRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get billingRestore;

  /// No description provided for @billingTrial.
  ///
  /// In en, this message translates to:
  /// **'Try Pro Free for 7 Days'**
  String get billingTrial;

  /// No description provided for @billingTrialSub.
  ///
  /// In en, this message translates to:
  /// **'No credit card required'**
  String get billingTrialSub;

  /// No description provided for @billingStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get billingStart;

  /// No description provided for @billingPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Have a promo code?'**
  String get billingPromoCode;

  /// No description provided for @billingSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription Status'**
  String get billingSubscription;

  /// No description provided for @billingPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get billingPaymentHistory;

  /// No description provided for @billingNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get billingNoPayments;

  /// No description provided for @billingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get billingCancel;

  /// No description provided for @batchTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Processing'**
  String get batchTitle;

  /// No description provided for @batchSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get batchSelect;

  /// No description provided for @batchProcess.
  ///
  /// In en, this message translates to:
  /// **'Process All'**
  String get batchProcess;

  /// How many of the queued images are finished.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} processed'**
  String batchProgress(int done, int total);

  /// No description provided for @batchProOnly.
  ///
  /// In en, this message translates to:
  /// **'Batch Processing is Pro'**
  String get batchProOnly;

  /// No description provided for @complianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Compliance Check'**
  String get complianceTitle;

  /// No description provided for @complianceSelectPlatform.
  ///
  /// In en, this message translates to:
  /// **'Select platform'**
  String get complianceSelectPlatform;

  /// No description provided for @complianceCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get complianceCheck;

  /// No description provided for @compliancePassed.
  ///
  /// In en, this message translates to:
  /// **'Ready for {platform}'**
  String compliancePassed(String platform);

  /// No description provided for @complianceIssues.
  ///
  /// In en, this message translates to:
  /// **'Issues found'**
  String get complianceIssues;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Your edits will appear here'**
  String get historyEmptySub;

  /// No description provided for @brandTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand Identity'**
  String get brandTitle;

  /// No description provided for @brandLogo.
  ///
  /// In en, this message translates to:
  /// **'Your Logo'**
  String get brandLogo;

  /// No description provided for @brandColor.
  ///
  /// In en, this message translates to:
  /// **'Brand Color'**
  String get brandColor;

  /// No description provided for @brandFont.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get brandFont;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'Tagline (optional)'**
  String get brandTagline;

  /// No description provided for @brandWatermark.
  ///
  /// In en, this message translates to:
  /// **'Show watermark'**
  String get brandWatermark;

  /// No description provided for @brandPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get brandPreview;

  /// No description provided for @brandSave.
  ///
  /// In en, this message translates to:
  /// **'Save Brand'**
  String get brandSave;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @errorDecode.
  ///
  /// In en, this message translates to:
  /// **'Failed to decode image'**
  String get errorDecode;

  /// No description provided for @errorModelMissing.
  ///
  /// In en, this message translates to:
  /// **'Model not downloaded'**
  String get errorModelMissing;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get errorPermissionDenied;

  /// No description provided for @errorStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Storage full'**
  String get errorStorageFull;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get confirmDeleteMessage;

  /// No description provided for @confirmClear.
  ///
  /// In en, this message translates to:
  /// **'Clear?'**
  String get confirmClear;

  /// No description provided for @confirmClearMessage.
  ///
  /// In en, this message translates to:
  /// **'All items will be removed.'**
  String get confirmClearMessage;

  /// No description provided for @actionText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get actionText;

  /// No description provided for @actionLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get actionLayers;

  /// No description provided for @actionStraighten.
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get actionStraighten;

  /// No description provided for @actionFixAngle.
  ///
  /// In en, this message translates to:
  /// **'Fix angle'**
  String get actionFixAngle;

  /// No description provided for @actionQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get actionQuality;

  /// No description provided for @actionAutoFrame.
  ///
  /// In en, this message translates to:
  /// **'Auto frame'**
  String get actionAutoFrame;

  /// No description provided for @actionReadLabel.
  ///
  /// In en, this message translates to:
  /// **'Read label'**
  String get actionReadLabel;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editorTitle;

  /// No description provided for @editorReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get editorReset;

  /// No description provided for @editorDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editorDone;

  /// No description provided for @editorNoImage.
  ///
  /// In en, this message translates to:
  /// **'Upload an image from chat first'**
  String get editorNoImage;

  /// No description provided for @editorNoText.
  ///
  /// In en, this message translates to:
  /// **'No text was found in this photo.'**
  String get editorNoText;

  /// No description provided for @editorExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Please try again.'**
  String get editorExportFailed;

  /// No description provided for @editorExported.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get editorExported;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTierLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime active'**
  String get settingsTierLifetime;

  /// No description provided for @settingsTierPro.
  ///
  /// In en, this message translates to:
  /// **'Pro active'**
  String get settingsTierPro;

  /// No description provided for @settingsTierFree.
  ///
  /// In en, this message translates to:
  /// **'Free tier'**
  String get settingsTierFree;

  /// No description provided for @settingsTierLifetimeSub.
  ///
  /// In en, this message translates to:
  /// **'Permanent local entitlement.'**
  String get settingsTierLifetimeSub;

  /// No description provided for @settingsRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestorePurchases;

  /// No description provided for @settingsViewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Pro and Lifetime plans'**
  String get settingsViewPlans;

  /// No description provided for @settingsSubscriptionStatus.
  ///
  /// In en, this message translates to:
  /// **'Subscription Status'**
  String get settingsSubscriptionStatus;

  /// No description provided for @settingsManagePlan.
  ///
  /// In en, this message translates to:
  /// **'Manage your plan'**
  String get settingsManagePlan;

  /// No description provided for @settingsPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo Code'**
  String get settingsPromoCode;

  /// No description provided for @settingsRedeemCode.
  ///
  /// In en, this message translates to:
  /// **'Redeem a code'**
  String get settingsRedeemCode;

  /// No description provided for @settingsLocalUsage.
  ///
  /// In en, this message translates to:
  /// **'Local usage statistics'**
  String get settingsLocalUsage;

  /// No description provided for @settingsInviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get settingsInviteFriends;

  /// No description provided for @settingsEarnCredits.
  ///
  /// In en, this message translates to:
  /// **'Earn credits with referrals'**
  String get settingsEarnCredits;

  /// No description provided for @settingsSeeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'See upcoming features'**
  String get settingsSeeUpcoming;

  /// No description provided for @settingsBatchProcessing.
  ///
  /// In en, this message translates to:
  /// **'Batch processing'**
  String get settingsBatchProcessing;

  /// No description provided for @settingsModelsAndCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Models and capabilities'**
  String get settingsModelsAndCapabilities;

  /// No description provided for @settingsPrivacyAndTerms.
  ///
  /// In en, this message translates to:
  /// **'Privacy and Terms'**
  String get settingsPrivacyAndTerms;

  /// No description provided for @settingsReviewChecklist.
  ///
  /// In en, this message translates to:
  /// **'Review checklist'**
  String get settingsReviewChecklist;

  /// No description provided for @settingsGettingStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get settingsGettingStarted;

  /// No description provided for @settingsAboutSub.
  ///
  /// In en, this message translates to:
  /// **'Version, links, credits'**
  String get settingsAboutSub;

  /// No description provided for @settingsGetLatest.
  ///
  /// In en, this message translates to:
  /// **'Get the latest version'**
  String get settingsGetLatest;

  /// No description provided for @settingsYourSavedImages.
  ///
  /// In en, this message translates to:
  /// **'Your saved images'**
  String get settingsYourSavedImages;

  /// No description provided for @settingsHelpUsImprove.
  ///
  /// In en, this message translates to:
  /// **'Help us improve'**
  String get settingsHelpUsImprove;

  /// No description provided for @settingsEditorPresets.
  ///
  /// In en, this message translates to:
  /// **'Editor Presets'**
  String get settingsEditorPresets;

  /// No description provided for @settingsSaveCombinations.
  ///
  /// In en, this message translates to:
  /// **'Save operation combinations'**
  String get settingsSaveCombinations;

  /// No description provided for @settingsMarketplaceSub.
  ///
  /// In en, this message translates to:
  /// **'Shopify, WooCommerce'**
  String get settingsMarketplaceSub;

  /// No description provided for @settingsVoiceAndAudio.
  ///
  /// In en, this message translates to:
  /// **'Voice & Audio'**
  String get settingsVoiceAndAudio;

  /// No description provided for @settingsVoiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice Settings'**
  String get settingsVoiceSettings;

  /// No description provided for @settingsLanguageSpeedPitch.
  ///
  /// In en, this message translates to:
  /// **'Language, speed, pitch'**
  String get settingsLanguageSpeedPitch;

  /// No description provided for @settingsVoicePresets.
  ///
  /// In en, this message translates to:
  /// **'Voice Presets'**
  String get settingsVoicePresets;

  /// No description provided for @settingsSavedVoiceCommands.
  ///
  /// In en, this message translates to:
  /// **'Saved voice commands'**
  String get settingsSavedVoiceCommands;

  /// No description provided for @settingsVoiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice Search'**
  String get settingsVoiceSearch;

  /// No description provided for @settingsSearchByVoice.
  ///
  /// In en, this message translates to:
  /// **'Search history by voice'**
  String get settingsSearchByVoice;

  /// No description provided for @settingsConfigureLocally.
  ///
  /// In en, this message translates to:
  /// **'Configure locally'**
  String get settingsConfigureLocally;

  /// No description provided for @settingsProRequired.
  ///
  /// In en, this message translates to:
  /// **'Pro or Lifetime required'**
  String get settingsProRequired;

  /// No description provided for @settingsFullHistory.
  ///
  /// In en, this message translates to:
  /// **'Full successful edit history'**
  String get settingsFullHistory;

  /// No description provided for @settingsLatestFive.
  ///
  /// In en, this message translates to:
  /// **'Latest 5 successful edits'**
  String get settingsLatestFive;

  /// No description provided for @settingsUpTo100.
  ///
  /// In en, this message translates to:
  /// **'Up to 100 images'**
  String get settingsUpTo100;

  /// No description provided for @settingsManagedByPlay.
  ///
  /// In en, this message translates to:
  /// **'managed by Google Play'**
  String get settingsManagedByPlay;

  /// No description provided for @chatSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Select product image'**
  String get chatSelectImage;

  /// No description provided for @chatChangeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get chatChangeImage;

  /// No description provided for @chatSmartSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Smart suggestions'**
  String get chatSmartSuggestions;

  /// No description provided for @chatProEnabled.
  ///
  /// In en, this message translates to:
  /// **'Pro enabled'**
  String get chatProEnabled;

  /// No description provided for @chatProEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'All available local operations are enabled.'**
  String get chatProEnabledSub;

  /// Free-tier subtitle: the tool policy and the monthly allowance, which comes from AppConstants.freeMonthlyQuota.
  ///
  /// In en, this message translates to:
  /// **'Any tool, {count} photos a month • watermark'**
  String chatFreeSub(int count);

  /// No description provided for @chatRemoveBg.
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get chatRemoveBg;

  /// No description provided for @chatSmartProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Smart Product Photo'**
  String get chatSmartProductPhoto;

  /// No description provided for @chatOpenEditor.
  ///
  /// In en, this message translates to:
  /// **'Open editor'**
  String get chatOpenEditor;

  /// No description provided for @chatSelectToBegin.
  ///
  /// In en, this message translates to:
  /// **'Select a product image to begin'**
  String get chatSelectToBegin;

  /// No description provided for @homeNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get homeNoProjects;

  /// No description provided for @homeCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create your first product photo'**
  String get homeCreateFirst;

  /// No description provided for @homeWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcomeBack;

  /// No description provided for @chatRemoveBgHint.
  ///
  /// In en, this message translates to:
  /// **'Remove the background from this photo'**
  String get chatRemoveBgHint;

  /// No description provided for @chatSmartPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Create a smart product photo on this device'**
  String get chatSmartPhotoHint;

  /// No description provided for @chatBgFailed.
  ///
  /// In en, this message translates to:
  /// **'Background removal failed.'**
  String get chatBgFailed;

  /// No description provided for @chatSmartFailed.
  ///
  /// In en, this message translates to:
  /// **'Smart Product Photo failed.'**
  String get chatSmartFailed;

  /// No description provided for @chatPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open that image.'**
  String get chatPickFailed;

  /// No description provided for @suggestDarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Image is dark'**
  String get suggestDarkTitle;

  /// No description provided for @suggestDarkBody.
  ///
  /// In en, this message translates to:
  /// **'Brightness is low. Improve the lighting?'**
  String get suggestDarkBody;

  /// No description provided for @suggestBrightTitle.
  ///
  /// In en, this message translates to:
  /// **'Image is overexposed'**
  String get suggestBrightTitle;

  /// No description provided for @suggestBrightBody.
  ///
  /// In en, this message translates to:
  /// **'Too bright. Reduce the highlights?'**
  String get suggestBrightBody;

  /// No description provided for @suggestLowResTitle.
  ///
  /// In en, this message translates to:
  /// **'Low resolution'**
  String get suggestLowResTitle;

  /// Pixel size of the photo, followed by an offer to enlarge it.
  ///
  /// In en, this message translates to:
  /// **'{width}×{height}. Enlarge it?'**
  String suggestLowResBody(int width, int height);

  /// No description provided for @suggestBusyBgTitle.
  ///
  /// In en, this message translates to:
  /// **'Complex background'**
  String get suggestBusyBgTitle;

  /// No description provided for @suggestBusyBgBody.
  ///
  /// In en, this message translates to:
  /// **'Remove the background for a cleaner look?'**
  String get suggestBusyBgBody;

  /// No description provided for @suggestFlatBgTitle.
  ///
  /// In en, this message translates to:
  /// **'Plain background'**
  String get suggestFlatBgTitle;

  /// No description provided for @suggestFlatBgBody.
  ///
  /// In en, this message translates to:
  /// **'Clean cut-out available for this photo'**
  String get suggestFlatBgBody;

  /// No description provided for @suggestNoShadowTitle.
  ///
  /// In en, this message translates to:
  /// **'No shadow'**
  String get suggestNoShadowTitle;

  /// No description provided for @suggestNoShadowBody.
  ///
  /// In en, this message translates to:
  /// **'Add a realistic shadow for depth?'**
  String get suggestNoShadowBody;

  /// No description provided for @suggestSmallTitle.
  ///
  /// In en, this message translates to:
  /// **'Product looks small'**
  String get suggestSmallTitle;

  /// How much of the frame the product covers, as a whole percentage.
  ///
  /// In en, this message translates to:
  /// **'Product fills {percent}% of the frame. Crop closer?'**
  String suggestSmallBody(String percent);

  /// No description provided for @suggestAspectTitle.
  ///
  /// In en, this message translates to:
  /// **'Not square'**
  String get suggestAspectTitle;

  /// No description provided for @suggestAspectBody.
  ///
  /// In en, this message translates to:
  /// **'Marketplaces prefer a 1:1 square'**
  String get suggestAspectBody;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'On-device AI for product photos'**
  String get splashTagline;

  /// No description provided for @batchUnderDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Batch processing is not available yet'**
  String get batchUnderDevelopment;

  /// No description provided for @batchEnabled.
  ///
  /// In en, this message translates to:
  /// **'Batch enabled'**
  String get batchEnabled;

  /// No description provided for @batchRequiresPro.
  ///
  /// In en, this message translates to:
  /// **'Batch requires Pro or Lifetime'**
  String get batchRequiresPro;

  /// No description provided for @batchUpTo100.
  ///
  /// In en, this message translates to:
  /// **'Up to 100 images per operation.'**
  String get batchUpTo100;

  /// No description provided for @batchChooseOperation.
  ///
  /// In en, this message translates to:
  /// **'Choose an operation'**
  String get batchChooseOperation;

  /// No description provided for @batchSameOperation.
  ///
  /// In en, this message translates to:
  /// **'The same local operation is applied to every chosen image.'**
  String get batchSameOperation;

  /// No description provided for @batchSelectImages.
  ///
  /// In en, this message translates to:
  /// **'Select images'**
  String get batchSelectImages;

  /// Button label on the failed-items retry action, with the count.
  ///
  /// In en, this message translates to:
  /// **'Retry failed ({count})'**
  String batchRetryFailed(int count);

  /// No description provided for @batchRetryItem.
  ///
  /// In en, this message translates to:
  /// **'Retry this image'**
  String get batchRetryItem;

  /// No description provided for @batchPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get batchPause;

  /// No description provided for @batchResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get batchResume;

  /// No description provided for @batchAddShadow.
  ///
  /// In en, this message translates to:
  /// **'Add shadow'**
  String get batchAddShadow;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock ProductChat Studio'**
  String get paywallTitle;

  /// No description provided for @paywallAvailableCredits.
  ///
  /// In en, this message translates to:
  /// **'Available credits'**
  String get paywallAvailableCredits;

  /// No description provided for @paywallFreeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Free monthly images'**
  String get paywallFreeMonthly;

  /// No description provided for @paywallFreeAnyTool.
  ///
  /// In en, this message translates to:
  /// **'Any tool, with a Free watermark'**
  String get paywallFreeAnyTool;

  /// No description provided for @paywallTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Try Pro free for 7 days'**
  String get paywallTrialTitle;

  /// No description provided for @paywallTrialSub.
  ///
  /// In en, this message translates to:
  /// **'No credit card required'**
  String get paywallTrialSub;

  /// No description provided for @paywallStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get paywallStart;

  /// No description provided for @paywallHavePromo.
  ///
  /// In en, this message translates to:
  /// **'Have a promo code?'**
  String get paywallHavePromo;

  /// No description provided for @paywallSectionLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get paywallSectionLifetime;

  /// No description provided for @paywallSectionSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get paywallSectionSubscriptions;

  /// No description provided for @paywallSectionCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get paywallSectionCredits;

  /// No description provided for @paywallNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Products are not available in Google Play yet.'**
  String get paywallNotConfigured;

  /// No description provided for @paywallRetryPlay.
  ///
  /// In en, this message translates to:
  /// **'Retry Google Play connection'**
  String get paywallRetryPlay;

  /// No description provided for @paywallFinePrint.
  ///
  /// In en, this message translates to:
  /// **'Google Play prices are shown when available. Credits are not added for pending, failed or restored consumable purchases. Pro access requires a verified entitlement.'**
  String get paywallFinePrint;

  /// No description provided for @paywallLifetimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Pro'**
  String get paywallLifetimeTitle;

  /// No description provided for @paywallLifetimeSub.
  ///
  /// In en, this message translates to:
  /// **'Every Pro feature, forever'**
  String get paywallLifetimeSub;

  /// Subscription product name, then the plan kind.
  ///
  /// In en, this message translates to:
  /// **'{name} — Pro subscription'**
  String paywallSubTitle(String name);

  /// No description provided for @paywallSubSub.
  ///
  /// In en, this message translates to:
  /// **'Pro access; verified separately'**
  String get paywallSubSub;

  /// How many credits a top-up pack contains.
  ///
  /// In en, this message translates to:
  /// **'{count} credits'**
  String paywallCreditsCount(int count);

  /// No description provided for @modelsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Enhancements run on this phone. Nothing you edit is uploaded.'**
  String get modelsPrivacy;

  /// No description provided for @modelsAllOffline.
  ///
  /// In en, this message translates to:
  /// **'Every feature is available offline'**
  String get modelsAllOffline;

  /// Download size still outstanding, in whole megabytes.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB left to install · download once, then offline'**
  String modelsMbLeft(int mb);

  /// Feature count for a pack, then its size. The size is a String because it carries one decimal place.
  ///
  /// In en, this message translates to:
  /// **'{count} features · {mb} MB'**
  String modelsFeaturesMb(int count, String mb);

  /// No description provided for @modelsInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get modelsInstalled;

  /// No description provided for @modelsInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get modelsInstalling;

  /// Install button label, with the pack size.
  ///
  /// In en, this message translates to:
  /// **'Install {mb} MB'**
  String modelsInstallMb(int mb);

  /// No description provided for @modelsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get modelsRetry;

  /// No description provided for @modelsInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get modelsInstall;

  /// Accessibility hint for the delete button.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String modelsRemoveHint(String name);

  /// No description provided for @modelsDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get modelsDownloadFailed;

  /// No description provided for @modelsCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The download was corrupted. Tap install to try again.'**
  String get modelsCorrupt;

  /// No description provided for @modelsDownloadFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and try again.'**
  String get modelsDownloadFailedHint;

  /// No description provided for @modelsPackCutClean.
  ///
  /// In en, this message translates to:
  /// **'Remove backgrounds, erase objects, and select any product by touch'**
  String get modelsPackCutClean;

  /// No description provided for @modelsPackLightDepth.
  ///
  /// In en, this message translates to:
  /// **'Real depth, grounding shadows, studio lighting, quality scoring'**
  String get modelsPackLightDepth;

  /// No description provided for @modelsPackDetail.
  ///
  /// In en, this message translates to:
  /// **'Faithful upscaling, detail repair, and denoising'**
  String get modelsPackDetail;

  /// No description provided for @modelsPackText.
  ///
  /// In en, this message translates to:
  /// **'Read the label, erase printed text, separate people from products'**
  String get modelsPackText;

  /// No description provided for @modelsPackNameCutClean.
  ///
  /// In en, this message translates to:
  /// **'Cut & Clean'**
  String get modelsPackNameCutClean;

  /// No description provided for @modelsPackNameLightDepth.
  ///
  /// In en, this message translates to:
  /// **'Light & Shape'**
  String get modelsPackNameLightDepth;

  /// No description provided for @modelsPackNameDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail & Sharpness'**
  String get modelsPackNameDetail;

  /// No description provided for @modelsPackNameText.
  ///
  /// In en, this message translates to:
  /// **'Text & Detection'**
  String get modelsPackNameText;

  /// Names the model pack the user needs to download to use this tool.
  ///
  /// In en, this message translates to:
  /// **'One more download needed — {pack} in Settings → Model packs.'**
  String errModelMissingPack(String pack);

  /// No description provided for @errModelMissingGeneric.
  ///
  /// In en, this message translates to:
  /// **'This tool needs a model pack. Open Settings → Model packs.'**
  String get errModelMissingGeneric;

  /// No description provided for @errShadow.
  ///
  /// In en, this message translates to:
  /// **'The shadow could not be added to this photo.'**
  String get errShadow;

  /// No description provided for @errRelight.
  ///
  /// In en, this message translates to:
  /// **'The lighting could not be changed on this photo.'**
  String get errRelight;

  /// No description provided for @errPortraitBlur.
  ///
  /// In en, this message translates to:
  /// **'The background blur could not be applied.'**
  String get errPortraitBlur;

  /// No description provided for @errRestore.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be repaired.'**
  String get errRestore;

  /// No description provided for @errUpscale.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be enlarged.'**
  String get errUpscale;

  /// No description provided for @errInference.
  ///
  /// In en, this message translates to:
  /// **'The model could not process this photo.'**
  String get errInference;

  /// No description provided for @errInpaint.
  ///
  /// In en, this message translates to:
  /// **'The erased area could not be filled.'**
  String get errInpaint;

  /// No description provided for @errDepth.
  ///
  /// In en, this message translates to:
  /// **'The depth of this photo could not be read.'**
  String get errDepth;

  /// No description provided for @errOutputInvalid.
  ///
  /// In en, this message translates to:
  /// **'The result was empty. Try again.'**
  String get errOutputInvalid;

  /// No description provided for @errOutputUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The result could not be opened. Try again.'**
  String get errOutputUnreadable;

  /// No description provided for @errRestoreOutputUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The repaired image could not be opened.'**
  String get errRestoreOutputUnreadable;

  /// No description provided for @errDecode.
  ///
  /// In en, this message translates to:
  /// **'This image format could not be opened.'**
  String get errDecode;

  /// No description provided for @errEncode.
  ///
  /// In en, this message translates to:
  /// **'The result could not be saved.'**
  String get errEncode;

  /// No description provided for @errNoStraightLines.
  ///
  /// In en, this message translates to:
  /// **'This photo has no clear straight edges to line up. Try a photo with a table, wall or paper edge in it.'**
  String get errNoStraightLines;

  /// No description provided for @errAlreadyLevel.
  ///
  /// In en, this message translates to:
  /// **'This photo is already straight.'**
  String get errAlreadyLevel;

  /// No description provided for @errNoQuadrilateral.
  ///
  /// In en, this message translates to:
  /// **'Could not find four corners in this photo. Frame the whole sheet or box and try again.'**
  String get errNoQuadrilateral;

  /// No description provided for @errSaliencyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not work out where the subject is in this photo.'**
  String get errSaliencyFailed;

  /// No description provided for @errSaliencyUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read where the subject is. Try again.'**
  String get errSaliencyUnreadable;

  /// No description provided for @errNoSalientRegion.
  ///
  /// In en, this message translates to:
  /// **'This photo has nothing standing out to frame. Try a photo with a clear subject.'**
  String get errNoSalientRegion;

  /// No description provided for @errNoColorCast.
  ///
  /// In en, this message translates to:
  /// **'The colours in this photo already look correct, so nothing was changed.'**
  String get errNoColorCast;

  /// No description provided for @errNoFaceFound.
  ///
  /// In en, this message translates to:
  /// **'No face was found in this photo. This tool is for photos of people.'**
  String get errNoFaceFound;

  /// No description provided for @errFaceFailed.
  ///
  /// In en, this message translates to:
  /// **'The face could not be brightened in this photo.'**
  String get errFaceFailed;

  /// No description provided for @errOutOfMemory.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large for this phone. Try a smaller one.'**
  String get errOutOfMemory;

  /// No description provided for @errDelegate.
  ///
  /// In en, this message translates to:
  /// **'This phone could not run the model. The result may still work on a smaller photo.'**
  String get errDelegate;

  /// No description provided for @errPermission.
  ///
  /// In en, this message translates to:
  /// **'The app needs permission to open this file.'**
  String get errPermission;

  /// No description provided for @errNoSpace.
  ///
  /// In en, this message translates to:
  /// **'There is no free space to save the result.'**
  String get errNoSpace;

  /// No description provided for @errFileGone.
  ///
  /// In en, this message translates to:
  /// **'That photo is no longer available. Pick it again.'**
  String get errFileGone;

  /// No description provided for @errFallback.
  ///
  /// In en, this message translates to:
  /// **'That did not work.'**
  String get errFallback;

  /// No description provided for @errGatePro.
  ///
  /// In en, this message translates to:
  /// **'This tool needs Pro. Tap the pill to upgrade.'**
  String get errGatePro;

  /// The monthly Free allowance, when it is used up.
  ///
  /// In en, this message translates to:
  /// **'Your {count} free images this month are used up. Upgrade to Pro to keep editing.'**
  String errGateQuota(int count);

  /// No description provided for @errGateCredits.
  ///
  /// In en, this message translates to:
  /// **'Not enough credits for this tool. Open the Credits screen.'**
  String get errGateCredits;

  /// No description provided for @errWatermark.
  ///
  /// In en, this message translates to:
  /// **'The Free watermark could not be applied, so nothing was saved.'**
  String get errWatermark;

  /// No description provided for @errCreditsMoved.
  ///
  /// In en, this message translates to:
  /// **'Your credits changed before the edit finished. Try again.'**
  String get errCreditsMoved;

  /// No description provided for @errQuotaRace.
  ///
  /// In en, this message translates to:
  /// **'Your free images ran out before the edit finished. Upgrade to Pro to continue.'**
  String get errQuotaRace;

  /// No description provided for @chatHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get chatHistoryTitle;

  /// No description provided for @chatHistoryClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get chatHistoryClearTitle;

  /// No description provided for @chatHistoryClearBody.
  ///
  /// In en, this message translates to:
  /// **'Cannot be undone'**
  String get chatHistoryClearBody;

  /// No description provided for @chatHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get chatHistoryEmptyTitle;

  /// No description provided for @chatHistoryEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Your edits will appear here'**
  String get chatHistoryEmptySub;

  /// No description provided for @historyOpRemoveBg.
  ///
  /// In en, this message translates to:
  /// **'Background removed'**
  String get historyOpRemoveBg;

  /// No description provided for @historyOpEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get historyOpEnhance;

  /// No description provided for @historyOpShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow added'**
  String get historyOpShadow;

  /// No description provided for @historyOpRelight.
  ///
  /// In en, this message translates to:
  /// **'Lighting changed'**
  String get historyOpRelight;

  /// No description provided for @historyOpWhiteBalance.
  ///
  /// In en, this message translates to:
  /// **'Colour balanced'**
  String get historyOpWhiteBalance;

  /// No description provided for @historyOpInpaint.
  ///
  /// In en, this message translates to:
  /// **'Object removed'**
  String get historyOpInpaint;

  /// No description provided for @historyOpDeblur.
  ///
  /// In en, this message translates to:
  /// **'Sharpened'**
  String get historyOpDeblur;

  /// No description provided for @historyOpLowLight.
  ///
  /// In en, this message translates to:
  /// **'Brightened'**
  String get historyOpLowLight;

  /// No description provided for @historyOpUpscale.
  ///
  /// In en, this message translates to:
  /// **'Enlarged'**
  String get historyOpUpscale;

  /// No description provided for @historyOpPortraitBlur.
  ///
  /// In en, this message translates to:
  /// **'Background blurred'**
  String get historyOpPortraitBlur;

  /// No description provided for @historyOpFaceBrighten.
  ///
  /// In en, this message translates to:
  /// **'Face brightened'**
  String get historyOpFaceBrighten;

  /// No description provided for @historyOpStraighten.
  ///
  /// In en, this message translates to:
  /// **'Straightened'**
  String get historyOpStraighten;

  /// No description provided for @historyOpPerspectiveFix.
  ///
  /// In en, this message translates to:
  /// **'Perspective fixed'**
  String get historyOpPerspectiveFix;

  /// No description provided for @historyOpAiEdit.
  ///
  /// In en, this message translates to:
  /// **'AI edit'**
  String get historyOpAiEdit;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// How long ago an edit was made, in minutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String timeMinutesAgo(int count);

  /// How long ago an edit was made, in hours.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String timeHoursAgo(int count);

  /// How long ago an edit was made, in days.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @smartAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Analysis'**
  String get smartAnalysisTitle;

  /// No description provided for @ratingTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying ProductChat?'**
  String get ratingTitle;

  /// No description provided for @ratingRateNow.
  ///
  /// In en, this message translates to:
  /// **'Rate Now'**
  String get ratingRateNow;

  /// No description provided for @errorBoundaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorBoundaryTitle;

  /// No description provided for @errorBoundaryBody.
  ///
  /// In en, this message translates to:
  /// **'We recorded the error. You can try again or restart the app.'**
  String get errorBoundaryBody;

  /// No description provided for @betaGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get betaGotIt;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @ratingBody.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps us improve and reach more sellers.'**
  String get ratingBody;

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Error Details'**
  String get errorDetails;

  /// No description provided for @debugDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get debugDetails;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get errorUnknown;

  /// No description provided for @errorNoStack.
  ///
  /// In en, this message translates to:
  /// **'No stack trace'**
  String get errorNoStack;

  /// No description provided for @betaBadge.
  ///
  /// In en, this message translates to:
  /// **'BETA'**
  String get betaBadge;

  /// No description provided for @soonBadge.
  ///
  /// In en, this message translates to:
  /// **'SOON'**
  String get soonBadge;

  /// No description provided for @betaFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Beta Feature'**
  String get betaFeatureTitle;

  /// No description provided for @betaFeatureBody.
  ///
  /// In en, this message translates to:
  /// **'This feature is in beta. Your feedback helps us improve it.'**
  String get betaFeatureBody;

  /// No description provided for @betaMiGan.
  ///
  /// In en, this message translates to:
  /// **'First use requires a ~30MB model download'**
  String get betaMiGan;

  /// No description provided for @betaRealEsrgan.
  ///
  /// In en, this message translates to:
  /// **'First use requires a ~67MB model download'**
  String get betaRealEsrgan;

  /// No description provided for @betaBatch.
  ///
  /// In en, this message translates to:
  /// **'Beta: batches up to 50 images recommended'**
  String get betaBatch;

  /// No description provided for @betaBrand.
  ///
  /// In en, this message translates to:
  /// **'Beta — your feedback helps us improve'**
  String get betaBrand;

  /// No description provided for @betaRecipes.
  ///
  /// In en, this message translates to:
  /// **'One-tap recipes — beta quality'**
  String get betaRecipes;

  /// No description provided for @betaRelight.
  ///
  /// In en, this message translates to:
  /// **'Advanced lighting — feedback appreciated'**
  String get betaRelight;

  /// No description provided for @subTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subTitle;

  /// No description provided for @subLifetimePro.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Pro'**
  String get subLifetimePro;

  /// No description provided for @subProActive.
  ///
  /// In en, this message translates to:
  /// **'Pro Active'**
  String get subProActive;

  /// No description provided for @subFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free Trial'**
  String get subFreeTrial;

  /// No description provided for @subFreeTier.
  ///
  /// In en, this message translates to:
  /// **'Free Tier'**
  String get subFreeTier;

  /// No description provided for @subForeverYours.
  ///
  /// In en, this message translates to:
  /// **'Forever yours'**
  String get subForeverYours;

  /// No description provided for @subRenewsIn.
  ///
  /// In en, this message translates to:
  /// **'Renews in {count} days'**
  String subRenewsIn(int count);

  /// No description provided for @subDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} days remaining'**
  String subDaysRemaining(int count);

  /// No description provided for @subFreeImagesLeft.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} free images this month'**
  String subFreeImagesLeft(int remaining, int total);

  /// No description provided for @subFreeQuota.
  ///
  /// In en, this message translates to:
  /// **'Free Quota'**
  String get subFreeQuota;

  /// No description provided for @subUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get subUsed;

  /// No description provided for @subRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get subRemaining;

  /// No description provided for @subNextReset.
  ///
  /// In en, this message translates to:
  /// **'Next reset'**
  String get subNextReset;

  /// No description provided for @subCreditsBalance.
  ///
  /// In en, this message translates to:
  /// **'Credits Balance'**
  String get subCreditsBalance;

  /// No description provided for @subCreditsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} credits'**
  String subCreditsCount(int count);

  /// No description provided for @subBuyMore.
  ///
  /// In en, this message translates to:
  /// **'Buy More'**
  String get subBuyMore;

  /// No description provided for @subUpgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get subUpgradeToPro;

  /// No description provided for @subPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get subPaymentHistory;

  /// No description provided for @subNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get subNoPayments;

  /// No description provided for @subManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get subManage;

  /// No description provided for @subRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get subRestorePurchases;

  /// No description provided for @subPurchasesRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get subPurchasesRestored;

  /// No description provided for @subRefundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get subRefundPolicy;

  /// No description provided for @subCancelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get subCancelSubscription;

  /// No description provided for @subCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription?'**
  String get subCancelTitle;

  /// No description provided for @subCancelBody.
  ///
  /// In en, this message translates to:
  /// **'To cancel, go through your app store settings:\n\n• Google Play: Subscriptions\n• App Store: Subscriptions'**
  String get subCancelBody;

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'Promo Code'**
  String get promoTitle;

  /// No description provided for @promoHeading.
  ///
  /// In en, this message translates to:
  /// **'Have a promo code?'**
  String get promoHeading;

  /// No description provided for @promoSubheading.
  ///
  /// In en, this message translates to:
  /// **'Enter it below to unlock rewards'**
  String get promoSubheading;

  /// No description provided for @promoRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get promoRedeem;

  /// No description provided for @promoDebugExamples.
  ///
  /// In en, this message translates to:
  /// **'Example codes (debug builds only):'**
  String get promoDebugExamples;

  /// No description provided for @promoCreditsAdded.
  ///
  /// In en, this message translates to:
  /// **'+{count} credits added'**
  String promoCreditsAdded(int count);

  /// No description provided for @promoProActivated.
  ///
  /// In en, this message translates to:
  /// **'Pro activated for {count} days'**
  String promoProActivated(int count);

  /// No description provided for @promoDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'{count}% discount applied'**
  String promoDiscountApplied(int count);

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'Code applied'**
  String get promoApplied;

  /// No description provided for @promoEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get promoEnterCode;

  /// No description provided for @promoAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Code already used'**
  String get promoAlreadyUsed;

  /// No description provided for @promoInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid code'**
  String get promoInvalid;

  /// No description provided for @promoExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get promoExpired;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get refundTitle;

  /// No description provided for @refundUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: September 15, 2026'**
  String get refundUpdated;

  /// No description provided for @refundPrecedence.
  ///
  /// In en, this message translates to:
  /// **'This translation is provided for convenience. If it differs from the English version, the English version governs.'**
  String get refundPrecedence;

  /// No description provided for @refundS1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Overview'**
  String get refundS1Title;

  /// No description provided for @refundS1Body.
  ///
  /// In en, this message translates to:
  /// **'We want you to be completely satisfied with ProductChat Studio. If you are not satisfied, this policy explains your options.'**
  String get refundS1Body;

  /// No description provided for @refundS2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Subscriptions'**
  String get refundS2Title;

  /// No description provided for @refundS2Body.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are managed by Google Play or the App Store.\n\nRefunds for subscriptions:\n• Within 48 hours: contact the app store directly\n• After 48 hours: refunds are at the store\'s discretion\n• Cancellations: you keep Pro until the end of the billing period'**
  String get refundS2Body;

  /// No description provided for @refundS3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Credits'**
  String get refundS3Title;

  /// No description provided for @refundS3Body.
  ///
  /// In en, this message translates to:
  /// **'Credits are consumed on first use.\n\nRefundable:\n• Unused credits within 14 days of purchase\n• Full refund minus payment processing fees\n\nNot refundable:\n• Credits already used for operations\n• Credits beyond 14 days of purchase'**
  String get refundS3Body;

  /// No description provided for @refundS4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Lifetime Purchase'**
  String get refundS4Title;

  /// No description provided for @refundS4Body.
  ///
  /// In en, this message translates to:
  /// **'Lifetime purchases are refundable within 14 days if unused.\n\nAfter 14 days, refunds are provided only in cases of:\n• Technical failure preventing use\n• Accidental duplicate purchase\n• Verified unauthorized transaction'**
  String get refundS4Body;

  /// No description provided for @refundS5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Chargeback Policy'**
  String get refundS5Title;

  /// No description provided for @refundS5Body.
  ///
  /// In en, this message translates to:
  /// **'If you initiate a chargeback (dispute) with your bank:\n• Your Pro access will be suspended immediately\n• Your account will be flagged\n• Any remaining credits may be forfeited\n• Re-purchase will be required to restore access\n\nWe encourage contacting us first at toufik.bendjeddah@gmail.com'**
  String get refundS5Body;

  /// No description provided for @refundS6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Free Trial'**
  String get refundS6Title;

  /// No description provided for @refundS6Body.
  ///
  /// In en, this message translates to:
  /// **'A 7-day free trial is available once per user.\n\nTrial:\n• Grants full Pro access\n• Converts to the free tier (no charge) if you do not subscribe\n• Cannot be repeated on the same account'**
  String get refundS6Body;

  /// No description provided for @refundS7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Contact'**
  String get refundS7Title;

  /// No description provided for @refundS7Body.
  ///
  /// In en, this message translates to:
  /// **'For refund requests:\nEmail: toufik.bendjeddah@gmail.com\nResponse time: within 48 hours\n\nPlease include:\n• Your order ID\n• Reason for the refund\n• Screenshots if applicable'**
  String get refundS7Body;

  /// No description provided for @onboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get onboardTitle;

  /// No description provided for @onboardHeading.
  ///
  /// In en, this message translates to:
  /// **'Create better product photos locally'**
  String get onboardHeading;

  /// No description provided for @onboardBody.
  ///
  /// In en, this message translates to:
  /// **'Choose an image, remove its background or improve its light, and review every result before export. Local operations do not upload your images.'**
  String get onboardBody;

  /// No description provided for @onboardStart.
  ///
  /// In en, this message translates to:
  /// **'Start editing'**
  String get onboardStart;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version} ({build})'**
  String aboutVersion(String version, String build);


  /// No description provided for @aboutContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get aboutContact;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get aboutTerms;


  /// No description provided for @aboutModelLicenses.
  ///
  /// In en, this message translates to:
  /// **'Model Licenses'**
  String get aboutModelLicenses;

  /// No description provided for @aboutView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get aboutView;

  /// No description provided for @aboutMadeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with care by the ProductChat Team'**
  String get aboutMadeWith;

  /// No description provided for @routePageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routePageNotFound;

  /// No description provided for @routeGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get routeGoHome;

  /// No description provided for @routeUnableToOpen.
  ///
  /// In en, this message translates to:
  /// **'Unable to open'**
  String get routeUnableToOpen;

  /// No description provided for @routeImageRequired.
  ///
  /// In en, this message translates to:
  /// **'An image is required.'**
  String get routeImageRequired;

  /// No description provided for @routeComparisonRequired.
  ///
  /// In en, this message translates to:
  /// **'Two images are required for comparison.'**
  String get routeComparisonRequired;

  /// No description provided for @historyClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get historyClearTooltip;

  /// No description provided for @historyEmptyEdits.
  ///
  /// In en, this message translates to:
  /// **'No successful edits yet.'**
  String get historyEmptyEdits;

  /// No description provided for @historyDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete history item'**
  String get historyDeleteTooltip;

  /// No description provided for @historyFreeLimit.
  ///
  /// In en, this message translates to:
  /// **'Free shows the latest {count} successful edits. Pro and Lifetime unlock full history.'**
  String historyFreeLimit(int count);

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @timelineAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get timelineAll;

  /// No description provided for @timelineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get timelineEmptyTitle;

  /// No description provided for @timelineEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Your edits will appear here in chronological order'**
  String get timelineEmptySub;

  /// No description provided for @timelineToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get timelineToday;

  /// No description provided for @timelineYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timelineYesterday;

  /// No description provided for @timelineUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get timelineUnknownDate;

  /// No description provided for @recipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesTitle;

  /// No description provided for @recipeCleanTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean background'**
  String get recipeCleanTitle;

  /// No description provided for @recipeCleanBody.
  ///
  /// In en, this message translates to:
  /// **'Remove the background locally, then review the transparent output.'**
  String get recipeCleanBody;

  /// No description provided for @recipeShadowTitle.
  ///
  /// In en, this message translates to:
  /// **'Product shadow'**
  String get recipeShadowTitle;

  /// No description provided for @recipeShadowBody.
  ///
  /// In en, this message translates to:
  /// **'Ground the product with a shadow derived from its own depth. Pro or Lifetime required.'**
  String get recipeShadowBody;

  /// No description provided for @recipeExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare for export'**
  String get recipeExportTitle;

  /// No description provided for @recipeExportBody.
  ///
  /// In en, this message translates to:
  /// **'Choose output format and size after reviewing the edit.'**
  String get recipeExportBody;

  /// No description provided for @presetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Editor Presets'**
  String get presetsTitle;

  /// No description provided for @presetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No presets yet'**
  String get presetsEmptyTitle;

  /// No description provided for @presetsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Save your favourite combinations of operations'**
  String get presetsEmptySub;

  /// No description provided for @presetsNew.
  ///
  /// In en, this message translates to:
  /// **'New Preset'**
  String get presetsNew;

  /// No description provided for @presetsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetsNameHint;

  /// No description provided for @presetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} operations'**
  String presetsCount(int count);

  /// No description provided for @brandPrimaryColor.
  ///
  /// In en, this message translates to:
  /// **'Primary Color'**
  String get brandPrimaryColor;

  /// No description provided for @brandSecondaryColor.
  ///
  /// In en, this message translates to:
  /// **'Secondary Color'**
  String get brandSecondaryColor;

  /// No description provided for @brandSaved.
  ///
  /// In en, this message translates to:
  /// **'Brand saved'**
  String get brandSaved;

  /// No description provided for @brandUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get brandUpload;

  /// No description provided for @complianceReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Checklist'**
  String get complianceReviewTitle;

  /// No description provided for @complianceGuidelinesOnly.
  ///
  /// In en, this message translates to:
  /// **'Guidelines only — not legal certification'**
  String get complianceGuidelinesOnly;

  /// No description provided for @complianceReviewBeforeUse.
  ///
  /// In en, this message translates to:
  /// **'Review before commercial use'**
  String get complianceReviewBeforeUse;

  /// No description provided for @complianceItemOwnership.
  ///
  /// In en, this message translates to:
  /// **'Confirm you own or may edit the source image.'**
  String get complianceItemOwnership;

  /// No description provided for @complianceItemEdges.
  ///
  /// In en, this message translates to:
  /// **'Review edges, text, logos, and generated shadows.'**
  String get complianceItemEdges;

  /// No description provided for @complianceItemLicence.
  ///
  /// In en, this message translates to:
  /// **'Confirm the selected model and output are permitted for your use.'**
  String get complianceItemLicence;

  /// No description provided for @complianceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This checklist is guidance, not legal advice. The app does not certify rights, licenses, or regulatory compliance.'**
  String get complianceDisclaimer;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsTotalEvents.
  ///
  /// In en, this message translates to:
  /// **'Total events'**
  String get analyticsTotalEvents;

  /// No description provided for @analyticsEventTypes.
  ///
  /// In en, this message translates to:
  /// **'Event types'**
  String get analyticsEventTypes;

  /// No description provided for @analyticsTopEvents.
  ///
  /// In en, this message translates to:
  /// **'Top events'**
  String get analyticsTopEvents;

  /// No description provided for @analyticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get analyticsEmptyTitle;

  /// No description provided for @analyticsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics will appear here'**
  String get analyticsEmptySub;

  /// No description provided for @roadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Roadmap'**
  String get roadmapTitle;

  /// No description provided for @roadmapComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get roadmapComingSoon;

  /// No description provided for @roadmapComingSoonSub.
  ///
  /// In en, this message translates to:
  /// **'Features we are working on for future releases'**
  String get roadmapComingSoonSub;

  /// No description provided for @roadmapPhase.
  ///
  /// In en, this message translates to:
  /// **'Phase {count}'**
  String roadmapPhase(int count);

  /// No description provided for @roadmapPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get roadmapPlanned;

  /// No description provided for @roadmapVirtualModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Virtual Models'**
  String get roadmapVirtualModelsTitle;

  /// No description provided for @roadmapVirtualModelsBody.
  ///
  /// In en, this message translates to:
  /// **'Replace mannequin with AI-generated human model'**
  String get roadmapVirtualModelsBody;

  /// No description provided for @roadmapImageToVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Image to Video'**
  String get roadmapImageToVideoTitle;

  /// No description provided for @roadmapImageToVideoBody.
  ///
  /// In en, this message translates to:
  /// **'Turn a product photo into a short video'**
  String get roadmapImageToVideoBody;

  /// No description provided for @roadmapColorChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Color Change'**
  String get roadmapColorChangeTitle;

  /// No description provided for @roadmapColorChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Change product colors without re-shooting'**
  String get roadmapColorChangeBody;

  /// No description provided for @roadmapLifestyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle Scenes'**
  String get roadmapLifestyleTitle;

  /// No description provided for @roadmapLifestyleBody.
  ///
  /// In en, this message translates to:
  /// **'Place the product on a wooden table, marble and more'**
  String get roadmapLifestyleBody;

  /// No description provided for @roadmapAbTestingTitle.
  ///
  /// In en, this message translates to:
  /// **'A/B Testing'**
  String get roadmapAbTestingTitle;

  /// No description provided for @roadmapAbTestingBody.
  ///
  /// In en, this message translates to:
  /// **'Compare two images to find the better one'**
  String get roadmapAbTestingBody;

  /// No description provided for @roadmapCompetitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Competitor Analysis'**
  String get roadmapCompetitorTitle;

  /// No description provided for @roadmapCompetitorBody.
  ///
  /// In en, this message translates to:
  /// **'See how your images compare to competitors'**
  String get roadmapCompetitorBody;

  /// No description provided for @roadmap3dTitle.
  ///
  /// In en, this message translates to:
  /// **'3D Product Visualization'**
  String get roadmap3dTitle;

  /// No description provided for @roadmap3dBody.
  ///
  /// In en, this message translates to:
  /// **'Convert a photo into a 3D model'**
  String get roadmap3dBody;

  /// No description provided for @roadmapArTitle.
  ///
  /// In en, this message translates to:
  /// **'AR Preview'**
  String get roadmapArTitle;

  /// No description provided for @roadmapArBody.
  ///
  /// In en, this message translates to:
  /// **'Preview the product in a real space'**
  String get roadmapArBody;

  /// No description provided for @roadmapB2bTitle.
  ///
  /// In en, this message translates to:
  /// **'B2B API'**
  String get roadmapB2bTitle;

  /// No description provided for @roadmapB2bBody.
  ///
  /// In en, this message translates to:
  /// **'Connect with Shopify or WooCommerce'**
  String get roadmapB2bBody;

  /// No description provided for @roadmapCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get roadmapCloudTitle;

  /// No description provided for @roadmapCloudBody.
  ///
  /// In en, this message translates to:
  /// **'Sync between your devices'**
  String get roadmapCloudBody;

  /// No description provided for @voiceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search... e.g. \"background today\"'**
  String get voiceSearchHint;

  /// No description provided for @voiceListeningWith.
  ///
  /// In en, this message translates to:
  /// **'Listening: \"{text}\"'**
  String voiceListeningWith(String text);

  /// No description provided for @voiceNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results — try a different search'**
  String get voiceNoResults;

  /// No description provided for @aiDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Description'**
  String get aiDescriptionTitle;

  /// No description provided for @aiDescriptionError.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String aiDescriptionError(String message);

  /// No description provided for @aiDescTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get aiDescTitleLabel;

  /// No description provided for @aiDescBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get aiDescBodyLabel;

  /// No description provided for @aiDescTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get aiDescTagsLabel;

  /// No description provided for @aiDescSwitchToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Switch to English'**
  String get aiDescSwitchToEnglish;

  /// No description provided for @aiDescSwitchToArabic.
  ///
  /// In en, this message translates to:
  /// **'Switch to Arabic'**
  String get aiDescSwitchToArabic;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon to save your best images'**
  String get favoritesEmptySub;

  /// No description provided for @voicePresetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No presets yet'**
  String get voicePresetsEmptyTitle;

  /// No description provided for @voicePresetsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Save your common voice commands'**
  String get voicePresetsEmptySub;

  /// No description provided for @voicePresetsLoadDefaults.
  ///
  /// In en, this message translates to:
  /// **'Load Defaults'**
  String get voicePresetsLoadDefaults;

  /// No description provided for @voicePresetNew.
  ///
  /// In en, this message translates to:
  /// **'New Voice Preset'**
  String get voicePresetNew;

  /// No description provided for @voicePresetPhrase.
  ///
  /// In en, this message translates to:
  /// **'Voice phrase'**
  String get voicePresetPhrase;

  /// No description provided for @voicePresetPhraseHint.
  ///
  /// In en, this message translates to:
  /// **'remove background'**
  String get voicePresetPhraseHint;

  /// No description provided for @voicePresetOperation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get voicePresetOperation;

  /// No description provided for @voiceFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Confirm operations with voice'**
  String get voiceFeedbackSub;

  /// No description provided for @voiceAutoSpeak.
  ///
  /// In en, this message translates to:
  /// **'Auto-speak results'**
  String get voiceAutoSpeak;

  /// No description provided for @voiceAutoSpeakSub.
  ///
  /// In en, this message translates to:
  /// **'Read results out loud'**
  String get voiceAutoSpeakSub;

  /// No description provided for @voiceWakeWord.
  ///
  /// In en, this message translates to:
  /// **'Wake word'**
  String get voiceWakeWord;

  /// No description provided for @voiceWakeWordSub.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get voiceWakeWordSub;

  /// No description provided for @voiceSectionFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get voiceSectionFeatures;

  /// No description provided for @voiceSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get voiceSectionLanguage;

  /// No description provided for @voiceSectionSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get voiceSectionSpeech;

  /// No description provided for @voiceSectionTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get voiceSectionTest;

  /// No description provided for @voiceSectionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available Voices'**
  String get voiceSectionAvailable;

  /// No description provided for @voiceTestText.
  ///
  /// In en, this message translates to:
  /// **'Test text'**
  String get voiceTestText;

  /// No description provided for @voiceTestHint.
  ///
  /// In en, this message translates to:
  /// **'Type something to speak'**
  String get voiceTestHint;

  /// No description provided for @tipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips & Tricks'**
  String get tipsTitle;

  /// No description provided for @tipsGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get tipsGetStarted;

  /// No description provided for @tipsChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with your image'**
  String get tipsChatTitle;

  /// No description provided for @tipsChatBody.
  ///
  /// In en, this message translates to:
  /// **'Type \"remove background\" or \"add shadow\" and the AI does the rest.'**
  String get tipsChatBody;

  /// No description provided for @tipsAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Let AI suggest improvements'**
  String get tipsAnalysisTitle;

  /// No description provided for @tipsAnalysisBody.
  ///
  /// In en, this message translates to:
  /// **'Upload an image and it is analyzed automatically with up to 5 suggestions.'**
  String get tipsAnalysisBody;

  /// No description provided for @tipsVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Use voice commands'**
  String get tipsVoiceTitle;

  /// No description provided for @tipsVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak your command in 17 languages.'**
  String get tipsVoiceBody;

  /// No description provided for @tipsBatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Process 100 images at once'**
  String get tipsBatchTitle;

  /// No description provided for @tipsBatchBody.
  ///
  /// In en, this message translates to:
  /// **'Process many images in one go with automatic background removal.'**
  String get tipsBatchBody;

  /// No description provided for @tipsBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your brand'**
  String get tipsBrandTitle;

  /// No description provided for @tipsBrandBody.
  ///
  /// In en, this message translates to:
  /// **'Apply your logo, colors, and fonts to every export.'**
  String get tipsBrandBody;

  /// No description provided for @tipsComplianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Check marketplace compliance'**
  String get tipsComplianceTitle;

  /// No description provided for @tipsComplianceBody.
  ///
  /// In en, this message translates to:
  /// **'Review your image against Amazon, Etsy, and Shopify requirements.'**
  String get tipsComplianceBody;

  /// No description provided for @tipsModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Download AI models'**
  String get tipsModelsTitle;

  /// No description provided for @tipsModelsBody.
  ///
  /// In en, this message translates to:
  /// **'Install the packs you need, from background removal to text recognition.'**
  String get tipsModelsBody;

  /// No description provided for @tipsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your photos stay private'**
  String get tipsPrivacyTitle;

  /// No description provided for @tipsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'All processing happens on your device. Nothing is uploaded.'**
  String get tipsPrivacyBody;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'Before contacting support'**
  String get supportBeforeTitle;

  /// No description provided for @supportBeforeBody.
  ///
  /// In en, this message translates to:
  /// **'Note the app version, Android version, device model, the operation you ran, and whether the issue still happens with a smaller image.'**
  String get supportBeforeBody;

  /// No description provided for @supportPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy note'**
  String get supportPrivacyTitle;

  /// No description provided for @supportPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Do not send product images or purchase tokens in a support request unless you have reviewed the privacy implications.'**
  String get supportPrivacyBody;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// No description provided for @faqWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are images processed?'**
  String get faqWhereTitle;

  /// No description provided for @faqWhereBody.
  ///
  /// In en, this message translates to:
  /// **'Local editing operations run on the device. Images are not uploaded by the local pipeline.'**
  String get faqWhereBody;

  /// No description provided for @faqFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'What does Free include?'**
  String get faqFreeTitle;

  /// No description provided for @faqFreeBody.
  ///
  /// In en, this message translates to:
  /// **'Free includes any tool except the two Pro-only ones, for {count} images per UTC month, with a Free watermark.'**
  String faqFreeBody(int count);

  /// No description provided for @faqRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'What does Restore purchases do?'**
  String get faqRestoreTitle;

  /// No description provided for @faqRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Restore asks Google Play to resend eligible subscription or Lifetime purchase events. Consumable Credits are not restored.'**
  String get faqRestoreBody;

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and Terms'**
  String get legalTitle;

  /// No description provided for @legalPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyPolicy;

  /// No description provided for @legalPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'ProductChat Studio processes the product images you select on the device itself when you use local AI features. The local editing pipeline does not upload images. Model downloads use the configured model repository.'**
  String get legalPrivacyBody;

  /// No description provided for @legalPublicPolicy.
  ///
  /// In en, this message translates to:
  /// **'Public policy: {url}'**
  String legalPublicPolicy(String url);

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTerms;

  /// No description provided for @legalTermsBody.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for the images you edit and export. AI results are provided as editing assistance and should be reviewed before commercial use. Billing and store terms apply when purchases are enabled.'**
  String get legalTermsBody;

  /// No description provided for @legalRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data retention'**
  String get legalRetentionTitle;

  /// No description provided for @legalRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'Selected images and local AI outputs stay on the device unless you explicitly share or export them. Durable settings and a bounded local History are stored on-device with versioned metadata. Deleting a History item deletes its recorded output when the file is still available; clearing History removes recorded outputs. The operating system may also remove cache files.'**
  String get legalRetentionBody;

  /// No description provided for @legalOpenPolicy.
  ///
  /// In en, this message translates to:
  /// **'Open public privacy policy'**
  String get legalOpenPolicy;

  /// No description provided for @legalOpenTerms.
  ///
  /// In en, this message translates to:
  /// **'Open full terms of use'**
  String get legalOpenTerms;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get updateTitle;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get updateChecking;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update Available!'**
  String get updateAvailable;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date'**
  String get updateUpToDate;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Version {latest} is available. Current: {current}'**
  String updateAvailableBody(String latest, String current);

  /// No description provided for @updateCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version: {current}'**
  String updateCurrentVersion(String current);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// No description provided for @updateCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check Again'**
  String get updateCheckAgain;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us improve'**
  String get feedbackIntro;

  /// No description provided for @feedbackCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategory;

  /// No description provided for @feedbackBug.
  ///
  /// In en, this message translates to:
  /// **'Bug Report'**
  String get feedbackBug;

  /// No description provided for @feedbackSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Feature Suggestion'**
  String get feedbackSuggestion;

  /// No description provided for @feedbackUi.
  ///
  /// In en, this message translates to:
  /// **'UI/UX Feedback'**
  String get feedbackUi;

  /// No description provided for @feedbackPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance Issue'**
  String get feedbackPerformance;

  /// No description provided for @feedbackOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackOther;

  /// No description provided for @feedbackRate.
  ///
  /// In en, this message translates to:
  /// **'Rate your experience'**
  String get feedbackRate;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackMessage;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your feedback in detail...'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get feedbackEmail;

  /// No description provided for @feedbackEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get feedbackEmailHint;

  /// No description provided for @feedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get feedbackSubmit;

  /// No description provided for @feedbackEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter your feedback'**
  String get feedbackEmptyMessage;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get feedbackThanks;

  /// No description provided for @referralTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite Friends'**
  String get referralTitle;

  /// No description provided for @referralYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your personal code'**
  String get referralYourCode;

  /// No description provided for @referralShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get referralShare;

  /// No description provided for @referralSuccesses.
  ///
  /// In en, this message translates to:
  /// **'Successful invites: {count}'**
  String referralSuccesses(int count);

  /// No description provided for @referralApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get referralApply;

  /// No description provided for @referralShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Try ProductChat Studio! {link}'**
  String referralShareMessage(String link);

  /// No description provided for @marketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace Integration'**
  String get marketplaceTitle;

  /// No description provided for @marketplaceStoreUrl.
  ///
  /// In en, this message translates to:
  /// **'Store URL'**
  String get marketplaceStoreUrl;

  /// No description provided for @marketplaceAccessToken.
  ///
  /// In en, this message translates to:
  /// **'Access Token'**
  String get marketplaceAccessToken;

  /// No description provided for @marketplaceConsumerKey.
  ///
  /// In en, this message translates to:
  /// **'Consumer Key'**
  String get marketplaceConsumerKey;

  /// No description provided for @marketplaceConsumerSecret.
  ///
  /// In en, this message translates to:
  /// **'Consumer Secret'**
  String get marketplaceConsumerSecret;

  /// No description provided for @marketplaceConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get marketplaceConnect;

  /// No description provided for @marketplaceDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get marketplaceDisconnect;

  /// No description provided for @marketplaceConnected.
  ///
  /// In en, this message translates to:
  /// **'{name} connected'**
  String marketplaceConnected(String name);

  /// No description provided for @referralStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code applied. {count} credits added.'**
  String referralStatusSuccess(int count);

  /// No description provided for @referralStatusInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid.'**
  String get referralStatusInvalid;

  /// No description provided for @referralStatusAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'You have already used that code.'**
  String get referralStatusAlreadyUsed;

  /// No description provided for @referralStatusOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That is your own code.'**
  String get referralStatusOwnCode;

  /// No description provided for @referralStatusLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the referral limit.'**
  String get referralStatusLimitReached;

  /// No description provided for @marketplaceConnectedState.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get marketplaceConnectedState;

  /// No description provided for @marketplaceNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get marketplaceNotConnected;

  /// No description provided for @marketplaceNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get marketplaceNote;

  /// No description provided for @marketplaceNoteBody.
  ///
  /// In en, this message translates to:
  /// **'After connecting, you can upload images directly from the editor. All credentials are stored locally on your device only.'**
  String get marketplaceNoteBody;

  /// No description provided for @marketplaceSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get marketplaceSave;

  /// No description provided for @permPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo access'**
  String get permPhotoTitle;

  /// No description provided for @permPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'ProductChat Studio needs access to your photos so you can select a product image for editing. You can change this permission later in Android Settings.'**
  String get permPhotoBody;

  /// No description provided for @permNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permNotNow;

  /// No description provided for @permContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permContinue;

  /// No description provided for @permDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo access is disabled'**
  String get permDisabledTitle;

  /// No description provided for @permDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'Enable Photos permission in Android Settings to choose product images.'**
  String get permDisabledBody;

  /// No description provided for @permOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permOpenSettings;

  /// No description provided for @smartStepRemoveBg.
  ///
  /// In en, this message translates to:
  /// **'Removing background'**
  String get smartStepRemoveBg;

  /// No description provided for @smartStepReplaceBg.
  ///
  /// In en, this message translates to:
  /// **'Replacing background'**
  String get smartStepReplaceBg;

  /// No description provided for @smartStepInpaint.
  ///
  /// In en, this message translates to:
  /// **'Filling the masked area'**
  String get smartStepInpaint;

  /// No description provided for @smartStepRelight.
  ///
  /// In en, this message translates to:
  /// **'Correcting lighting'**
  String get smartStepRelight;

  /// No description provided for @smartStepShadow.
  ///
  /// In en, this message translates to:
  /// **'Creating product shadow'**
  String get smartStepShadow;

  /// No description provided for @smartStepCrop.
  ///
  /// In en, this message translates to:
  /// **'Framing the product'**
  String get smartStepCrop;

  /// No description provided for @smartStepEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhancing detail'**
  String get smartStepEnhance;

  /// No description provided for @smartStepFidelity.
  ///
  /// In en, this message translates to:
  /// **'Checking the product still looks right'**
  String get smartStepFidelity;

  /// No description provided for @smartStepCompliance.
  ///
  /// In en, this message translates to:
  /// **'Checking marketplace requirements'**
  String get smartStepCompliance;

  /// No description provided for @smartStepExport.
  ///
  /// In en, this message translates to:
  /// **'Exporting the result'**
  String get smartStepExport;

  /// No description provided for @smartErrCancelled.
  ///
  /// In en, this message translates to:
  /// **'The run was cancelled.'**
  String get smartErrCancelled;

  /// No description provided for @smartErrNoInput.
  ///
  /// In en, this message translates to:
  /// **'That image could not be opened. Pick it again.'**
  String get smartErrNoInput;

  /// No description provided for @smartErrAnalysis.
  ///
  /// In en, this message translates to:
  /// **'The image could not be analysed.'**
  String get smartErrAnalysis;

  /// No description provided for @smartErrFidelity.
  ///
  /// In en, this message translates to:
  /// **'The result changed the product too much, so it was not saved. Try a smaller edit.'**
  String get smartErrFidelity;

  /// No description provided for @smartErrExport.
  ///
  /// In en, this message translates to:
  /// **'The export did not produce a file.'**
  String get smartErrExport;

  /// No description provided for @smartErrStep.
  ///
  /// In en, this message translates to:
  /// **'A step in the pipeline failed: {step}'**
  String smartErrStep(String step);

  /// No description provided for @fidelityColor.
  ///
  /// In en, this message translates to:
  /// **'Colour shifted by {percent}%'**
  String fidelityColor(int percent);

  /// No description provided for @fidelitySilhouette.
  ///
  /// In en, this message translates to:
  /// **'Product outline changed by {percent}%'**
  String fidelitySilhouette(int percent);

  /// No description provided for @fidelityAspect.
  ///
  /// In en, this message translates to:
  /// **'Product proportions changed by {percent}%'**
  String fidelityAspect(int percent);

  /// No description provided for @fidelityEdges.
  ///
  /// In en, this message translates to:
  /// **'Edge detail changed by {percent}%'**
  String fidelityEdges(int percent);

  /// No description provided for @fidelityLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting shifted by {percent}%'**
  String fidelityLighting(int percent);

  /// No description provided for @fidelityDecode.
  ///
  /// In en, this message translates to:
  /// **'The edited image could not be read back.'**
  String get fidelityDecode;

  /// No description provided for @fidelityFailed.
  ///
  /// In en, this message translates to:
  /// **'The product check could not run.'**
  String get fidelityFailed;

  /// No description provided for @fidelityOk.
  ///
  /// In en, this message translates to:
  /// **'The product looks unchanged.'**
  String get fidelityOk;

  /// No description provided for @fidelityChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'The edit changed the product'**
  String get fidelityChangedTitle;

  /// No description provided for @complianceIssueDecode.
  ///
  /// In en, this message translates to:
  /// **'The image could not be read.'**
  String get complianceIssueDecode;

  /// No description provided for @complianceIssueDimensions.
  ///
  /// In en, this message translates to:
  /// **'Current {width}×{height}. At least {minSize}px is required.'**
  String complianceIssueDimensions(int width, int height, int minSize);

  /// No description provided for @complianceIssueDimensionsSuboptimal.
  ///
  /// In en, this message translates to:
  /// **'Recommended: {recommended}px.'**
  String complianceIssueDimensionsSuboptimal(int recommended);

  /// No description provided for @complianceIssueNotSquare.
  ///
  /// In en, this message translates to:
  /// **'A square (1:1) image is preferred.'**
  String get complianceIssueNotSquare;

  /// No description provided for @complianceIssueBgNotWhite.
  ///
  /// In en, this message translates to:
  /// **'The background is not pure white (255,255,255).'**
  String get complianceIssueBgNotWhite;

  /// No description provided for @complianceIssueLowCoverage.
  ///
  /// In en, this message translates to:
  /// **'The product fills {percent}%. Amazon requires {required}%+.'**
  String complianceIssueLowCoverage(int percent, int required);

  /// No description provided for @complianceIssueFileSize.
  ///
  /// In en, this message translates to:
  /// **'The file is {mb} MB. Under {limit} MB is recommended.'**
  String complianceIssueFileSize(String mb, int limit);

  /// No description provided for @complianceIssueFormat.
  ///
  /// In en, this message translates to:
  /// **'Expected {expected}, got {got}.'**
  String complianceIssueFormat(String expected, String got);

  /// No description provided for @complianceIssueTransparentBg.
  ///
  /// In en, this message translates to:
  /// **'The PNG has transparent areas, which a white background does not allow.'**
  String get complianceIssueTransparentBg;

  /// No description provided for @complianceFixResize.
  ///
  /// In en, this message translates to:
  /// **'Resize to {size}×{size}'**
  String complianceFixResize(int size);

  /// No description provided for @complianceFixUpscale.
  ///
  /// In en, this message translates to:
  /// **'Upscale to {size}×{size}'**
  String complianceFixUpscale(int size);

  /// No description provided for @complianceFixCropSquare.
  ///
  /// In en, this message translates to:
  /// **'Crop to a square'**
  String get complianceFixCropSquare;

  /// No description provided for @complianceFixReplaceBg.
  ///
  /// In en, this message translates to:
  /// **'Remove or replace the background'**
  String get complianceFixReplaceBg;

  /// No description provided for @complianceFixCropCloser.
  ///
  /// In en, this message translates to:
  /// **'Crop closer or enlarge the product'**
  String get complianceFixCropCloser;

  /// No description provided for @complianceFixCompress.
  ///
  /// In en, this message translates to:
  /// **'Compress the image'**
  String get complianceFixCompress;

  /// No description provided for @complianceFixReformat.
  ///
  /// In en, this message translates to:
  /// **'Export as {format}'**
  String complianceFixReformat(String format);

  /// No description provided for @complianceFixFlattenWhite.
  ///
  /// In en, this message translates to:
  /// **'Flatten onto a white background'**
  String get complianceFixFlattenWhite;

  /// No description provided for @fidelityTitle.
  ///
  /// In en, this message translates to:
  /// **'Product check'**
  String get fidelityTitle;

  /// No description provided for @fidelityShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get fidelityShowDetails;

  /// No description provided for @complianceNeedsWork.
  ///
  /// In en, this message translates to:
  /// **'Some things to fix for {platform}'**
  String complianceNeedsWork(String platform);

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareTitle;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @filtersIntensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get filtersIntensity;

  /// No description provided for @actionRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Erase text'**
  String get actionRemoveText;

  /// No description provided for @actionSearchableExport.
  ///
  /// In en, this message translates to:
  /// **'Searchable image'**
  String get actionSearchableExport;

  /// No description provided for @homeSectionClean.
  ///
  /// In en, this message translates to:
  /// **'Cut and clean'**
  String get homeSectionClean;

  /// No description provided for @homeSectionLight.
  ///
  /// In en, this message translates to:
  /// **'Light and shape'**
  String get homeSectionLight;

  /// No description provided for @homeSectionDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail and sharpness'**
  String get homeSectionDetail;

  /// No description provided for @homeSectionText.
  ///
  /// In en, this message translates to:
  /// **'Text and checks'**
  String get homeSectionText;

  /// No description provided for @actionPortraitCutout.
  ///
  /// In en, this message translates to:
  /// **'Person cut-out'**
  String get actionPortraitCutout;

  /// No description provided for @actionBeautyLight.
  ///
  /// In en, this message translates to:
  /// **'Face light'**
  String get actionBeautyLight;

  /// No description provided for @actionTapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap to select'**
  String get actionTapToSelect;

  /// No description provided for @tapToSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the object you want to keep. Only what you touch is cut out.'**
  String get tapToSelectHint;

  /// No description provided for @actionReplaceBg.
  ///
  /// In en, this message translates to:
  /// **'Replace background'**
  String get actionReplaceBg;

  /// No description provided for @backdropWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get backdropWhite;

  /// No description provided for @backdropLightGrey.
  ///
  /// In en, this message translates to:
  /// **'Light grey'**
  String get backdropLightGrey;

  /// No description provided for @backdropWarmGrey.
  ///
  /// In en, this message translates to:
  /// **'Warm grey'**
  String get backdropWarmGrey;

  /// No description provided for @backdropCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get backdropCream;

  /// No description provided for @backdropCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get backdropCharcoal;

  /// No description provided for @backdropContactShadow.
  ///
  /// In en, this message translates to:
  /// **'Contact shadow'**
  String get backdropContactShadow;

  /// No description provided for @backdropContactShadowHint.
  ///
  /// In en, this message translates to:
  /// **'Makes the product look like it stands on a surface'**
  String get backdropContactShadowHint;

  /// No description provided for @actionPublish.
  ///
  /// In en, this message translates to:
  /// **'Prepare for sale'**
  String get actionPublish;

  /// No description provided for @publishChoosePlatform.
  ///
  /// In en, this message translates to:
  /// **'Which marketplace are you listing on?'**
  String get publishChoosePlatform;

  /// No description provided for @publishPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare the image'**
  String get publishPrepare;

  /// No description provided for @publishWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get publishWorking;

  /// No description provided for @publishRuleSize.
  ///
  /// In en, this message translates to:
  /// **'At least {size}px on the long edge'**
  String publishRuleSize(int size);

  /// No description provided for @publishRuleSquare.
  ///
  /// In en, this message translates to:
  /// **'Square (1:1) preferred'**
  String get publishRuleSquare;

  /// No description provided for @publishRuleAnyShape.
  ///
  /// In en, this message translates to:
  /// **'Any shape accepted'**
  String get publishRuleAnyShape;

  /// No description provided for @publishRuleBackground.
  ///
  /// In en, this message translates to:
  /// **'Background {hex}'**
  String publishRuleBackground(String hex);

  /// No description provided for @publishRuleFileSize.
  ///
  /// In en, this message translates to:
  /// **'Under {limit} MB'**
  String publishRuleFileSize(int limit);

  /// No description provided for @publishOpenInEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in editor'**
  String get publishOpenInEditor;

  /// No description provided for @actionExtend.
  ///
  /// In en, this message translates to:
  /// **'Extend canvas'**
  String get actionExtend;

  /// No description provided for @extendSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get extendSquare;

  /// No description provided for @extendPortrait45.
  ///
  /// In en, this message translates to:
  /// **'Portrait 4:5'**
  String get extendPortrait45;

  /// No description provided for @extendStory.
  ///
  /// In en, this message translates to:
  /// **'Story 9:16'**
  String get extendStory;

  /// No description provided for @extendWide.
  ///
  /// In en, this message translates to:
  /// **'Wide 16:9'**
  String get extendWide;

  /// No description provided for @extendChooseShape.
  ///
  /// In en, this message translates to:
  /// **'Choose the shape you need'**
  String get extendChooseShape;

  /// No description provided for @extendGenerated.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the result is generated'**
  String extendGenerated(int percent);

  /// No description provided for @extendAlreadyThisShape.
  ///
  /// In en, this message translates to:
  /// **'This photo already has this shape'**
  String get extendAlreadyThisShape;

  /// No description provided for @extendSize.
  ///
  /// In en, this message translates to:
  /// **'Result: {width} × {height}'**
  String extendSize(int width, int height);

  /// No description provided for @obSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get obSkip;

  /// No description provided for @obNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get obNext;

  /// No description provided for @obBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get obBack;

  /// No description provided for @obStart.
  ///
  /// In en, this message translates to:
  /// **'Start creating'**
  String get obStart;

  /// No description provided for @obP1Title.
  ///
  /// In en, this message translates to:
  /// **'Your product photos, done properly'**
  String get obP1Title;

  /// No description provided for @obP1Body.
  ///
  /// In en, this message translates to:
  /// **'Twenty tools in one app: cut out a subject, clean up the background, fix the light, read a label, or resize for a marketplace — all without editing skills.'**
  String get obP1Body;

  /// No description provided for @obP2Title.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo, then tap a tool'**
  String get obP2Title;

  /// No description provided for @obP2Body.
  ///
  /// In en, this message translates to:
  /// **'Start from the home screen. Each tile runs one job, shows the result, and keeps the original safe, so you can compare before and after and undo anything you dislike.'**
  String get obP2Body;

  /// No description provided for @obP3Title.
  ///
  /// In en, this message translates to:
  /// **'It works without internet'**
  String get obP3Title;

  /// No description provided for @obP3Body.
  ///
  /// In en, this message translates to:
  /// **'The AI models run on this phone. After the one-time download, editing works on a plane, in a shop basement, anywhere. Your batch of photos will not stall because the signal dropped.'**
  String get obP3Body;

  /// No description provided for @obP4Title.
  ///
  /// In en, this message translates to:
  /// **'Real results, not filters'**
  String get obP4Title;

  /// No description provided for @obP4Body.
  ///
  /// In en, this message translates to:
  /// **'Cut-outs are separated from the background by a segmentation model, the background blur follows real depth, and photos can be upscaled with detail restored. Nothing here is a colour overlay.'**
  String get obP4Body;

  /// No description provided for @obP5Title.
  ///
  /// In en, this message translates to:
  /// **'Your photos never leave your phone'**
  String get obP5Title;

  /// No description provided for @obP5Body.
  ///
  /// In en, this message translates to:
  /// **'No account, no upload, no server. We do not collect, store or sell your images or your data. Everything stays on this device, and you can delete it all by clearing the app.'**
  String get obP5Body;

  /// No description provided for @obPrivB1.
  ///
  /// In en, this message translates to:
  /// **'No image ever leaves this device'**
  String get obPrivB1;

  /// No description provided for @obPrivB2.
  ///
  /// In en, this message translates to:
  /// **'No account and no sign-in required'**
  String get obPrivB2;

  /// No description provided for @obPrivB3.
  ///
  /// In en, this message translates to:
  /// **'We do not sell or share your data'**
  String get obPrivB3;

  /// No description provided for @obPrivB4.
  ///
  /// In en, this message translates to:
  /// **'You can delete everything at any time'**
  String get obPrivB4;

  /// No description provided for @obPrivReadFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy policy'**
  String get obPrivReadFull;

  /// No description provided for @chatNeedImage.
  ///
  /// In en, this message translates to:
  /// **'Upload an image first'**
  String get chatNeedImage;

  /// No description provided for @chatQuotaExhausted.
  ///
  /// In en, this message translates to:
  /// **'Free monthly quota is exhausted. Upgrade to Pro to continue.'**
  String get chatQuotaExhausted;

  /// No description provided for @chatNeedCredits.
  ///
  /// In en, this message translates to:
  /// **'This edit needs {cost} credits. You have {have}.'**
  String chatNeedCredits(int cost, int have);
  String chatDoneIn(int ms);
  String get chatEditFailed;
  String get chatConversationUnsupported;
  String get chatMaskRequired;
  String get chatBatchUnsupported;

  /// Settings subtitle under the Free tier title: any tool, limited to N images per month.
  ///
  /// In en, this message translates to:
  /// **'Any tool, with {count} monthly images.'**
  String settingsFreeTierSub(int count);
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
        'ar',
        'de',
        'en',
        'es',
        'fa',
        'fr',
        'hi',
        'id',
        'it',
        'ja',
        'ko',
        'pt',
        'ru',
        'tr',
        'ur',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
