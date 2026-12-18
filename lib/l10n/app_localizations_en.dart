// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'Conversational AI for Product Photos';

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Batch';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionRemoveBg => 'Remove BG';

  @override
  String get actionEnhance => 'Enhance';

  @override
  String get actionShadow => 'Shadow';

  @override
  String get actionRecipes => 'Recipes';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionRelight => 'Relight';

  @override
  String get actionWhiteBalance => 'White balance';

  @override
  String get actionFaceBrighten => 'Brighten face';

  @override
  String get actionInpaint => 'Remove Object';

  @override
  String get actionExport => 'Export';

  @override
  String get actionPortraitBlur => 'Portrait blur';

  @override
  String get actionDeblur => 'Deblur';

  @override
  String get actionLowLight => 'Low light';

  @override
  String get actionUpscaleFaithful => 'Upscale true';

  @override
  String get actionUpscaleCrisp => 'Upscale crisp';

  @override
  String get actionModelPacks => 'Model packs';

  @override
  String get homePickHint => 'Pick a photo and the action runs on it.';

  @override
  String get homeWorking => 'Working…';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeRemoveBg => 'Remove BG';

  @override
  String get homeEnhance => 'Enhance';

  @override
  String get homeShadow => 'Shadow';

  @override
  String get emptyChat => 'Upload a product photo to begin';

  @override
  String get emptyChatHint => 'Or type your command directly';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get fromGallery => 'From Gallery';

  @override
  String get voiceInput => 'Voice Input';

  @override
  String get send => 'Send';

  @override
  String get typeMessage => 'Type your command...';

  @override
  String get chatStudioTitle => 'Chat Studio';

  @override
  String get chatStudioWelcome =>
      'Welcome! Upload an image and type your command.';

  @override
  String get chatStudioType => 'Type your command...';

  @override
  String get processing => 'Processing...';

  @override
  String get done => 'Done!';

  @override
  String get success => 'Success';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Apply';

  @override
  String get clear => 'Clear';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Get Started';

  @override
  String get outOfCredits => 'Out of credits. Tap to upgrade.';

  @override
  String get featureProOnly => 'This feature requires Pro. Tap to upgrade.';

  @override
  String get featureDisabled => 'This feature is under development';

  @override
  String get modelNotReady => 'Model not loaded. Download it from Settings.';

  @override
  String get downloadModel => 'Download Model';

  @override
  String get creditsRefunded => 'Credits refunded';

  @override
  String get voiceTitle => 'Voice Commands';

  @override
  String get voiceStart => 'Start listening';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get voiceSpeak => 'Speak';

  @override
  String get voiceStopSpeak => 'Stop speaking';

  @override
  String get voiceListening => 'Listening...';

  @override
  String get voiceError => 'Voice error';

  @override
  String get voiceSettings => 'Voice Settings';

  @override
  String get voiceFeedback => 'Voice Feedback';

  @override
  String get voiceLanguage => 'Voice Language';

  @override
  String get voiceSpeed => 'Speech Rate';

  @override
  String get voicePitch => 'Pitch';

  @override
  String get voicePresets => 'Voice Presets';

  @override
  String get voiceSearch => 'Voice Search';

  @override
  String get modelsTitle => 'AI Models';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready of $total ready';
  }

  @override
  String get modelsDownloadHint => 'Download only what you need';

  @override
  String get modelsDownload => 'Download';

  @override
  String get modelsCancel => 'Cancel';

  @override
  String get modelsDelete => 'Delete';

  @override
  String get modelsReady => 'Ready';

  @override
  String get modelsFailed => 'Failed';

  @override
  String get modelsDownloading => 'Downloading...';

  @override
  String get modelsVerifying => 'Verifying...';

  @override
  String get maskPainterTitle => 'Draw Mask';

  @override
  String get maskPainterApply => 'Apply';

  @override
  String get maskPainterClear => 'Clear';

  @override
  String get maskPainterUndo => 'Undo';

  @override
  String get maskPainterBrushSize => 'Brush Size';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPro => 'Upgrade to Pro';

  @override
  String get settingsProSub => 'From \$4.99/month';

  @override
  String get settingsCredits => 'Buy Credits';

  @override
  String get settingsCreditsSub => 'Add credits to your account';

  @override
  String get settingsModels => 'AI Models';

  @override
  String get settingsModelsSub => 'Download/delete on-device models';

  @override
  String get settingsBrand => 'Brand Identity';

  @override
  String get settingsBrandColor => 'Brand Color';

  @override
  String get settingsBrandFont => 'Preferred Font';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsSound => 'Sound Effects';

  @override
  String get settingsHaptics => 'Haptic Feedback';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearHistory => 'Clear History';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsFAQ => 'FAQ';

  @override
  String get settingsContact => 'Contact Us';

  @override
  String get settingsRate => 'Rate App';

  @override
  String get settingsShare => 'Share App';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsTerms => 'Terms of Service';

  @override
  String get settingsDeveloper => 'Developer Options';

  @override
  String get settingsMarketplace => 'Marketplace Integration';

  @override
  String get settingsFavorites => 'Favorites';

  @override
  String get settingsFeedback => 'Send Feedback';

  @override
  String get settingsUpdate => 'Check for Updates';

  @override
  String get settingsAnalytics => 'Analytics';

  @override
  String get settingsRoadmap => 'Roadmap';

  @override
  String get billingTitle => 'Upgrade';

  @override
  String get billingUnlock => 'Unlock Everything';

  @override
  String get billingSubtitle => 'Unlimited images • All models • No watermark';

  @override
  String get billingLifetime => 'Lifetime Access';

  @override
  String get billingLifetimeDesc => 'One-time payment, forever yours';

  @override
  String get billingMonthly => 'Pro Monthly';

  @override
  String get billingYearly => 'Pro Yearly';

  @override
  String get billingYearlySave => 'Save 50%';

  @override
  String get billingCredits => 'Credits';

  @override
  String get billingRestore => 'Restore Purchases';

  @override
  String get billingTrial => 'Try Pro Free for 7 Days';

  @override
  String get billingTrialSub => 'No credit card required';

  @override
  String get billingStart => 'Start';

  @override
  String get billingPromoCode => 'Have a promo code?';

  @override
  String get billingSubscription => 'Subscription Status';

  @override
  String get billingPaymentHistory => 'Payment History';

  @override
  String get billingNoPayments => 'No payments yet';

  @override
  String get billingCancel => 'Cancel Subscription';

  @override
  String get batchTitle => 'Batch Processing';

  @override
  String get batchSelect => 'Select';

  @override
  String get batchProcess => 'Process All';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total processed';
  }

  @override
  String get batchProOnly => 'Batch Processing is Pro';

  @override
  String get complianceTitle => 'Compliance Check';

  @override
  String get complianceSelectPlatform => 'Select platform';

  @override
  String get complianceCheck => 'Check';

  @override
  String compliancePassed(String platform) {
    return 'Ready for $platform';
  }

  @override
  String get complianceIssues => 'Issues found';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No history yet';

  @override
  String get historyEmptySub => 'Your edits will appear here';

  @override
  String get brandTitle => 'Brand Identity';

  @override
  String get brandLogo => 'Your Logo';

  @override
  String get brandColor => 'Brand Color';

  @override
  String get brandFont => 'Font Family';

  @override
  String get brandTagline => 'Tagline (optional)';

  @override
  String get brandWatermark => 'Show watermark';

  @override
  String get brandPreview => 'Preview';

  @override
  String get brandSave => 'Save Brand';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get errorDecode => 'Failed to decode image';

  @override
  String get errorModelMissing => 'Model not downloaded';

  @override
  String get errorPermissionDenied => 'Permission denied';

  @override
  String get errorStorageFull => 'Storage full';

  @override
  String get confirmDelete => 'Delete?';

  @override
  String get confirmDeleteMessage => 'This action cannot be undone.';

  @override
  String get confirmClear => 'Clear?';

  @override
  String get confirmClearMessage => 'All items will be removed.';

  @override
  String get actionText => 'Text';

  @override
  String get actionLayers => 'Layers';

  @override
  String get actionStraighten => 'Straighten';

  @override
  String get actionFixAngle => 'Fix angle';

  @override
  String get actionQuality => 'Quality';

  @override
  String get actionAutoFrame => 'Auto frame';

  @override
  String get actionReadLabel => 'Read label';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Reset';

  @override
  String get editorDone => 'Done';

  @override
  String get editorNoImage => 'Upload an image from chat first';

  @override
  String get editorNoText => 'No text was found in this photo.';

  @override
  String get editorExportFailed => 'Export failed. Please try again.';

  @override
  String get editorExported => 'Exported';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTierLifetime => 'Lifetime active';

  @override
  String get settingsTierPro => 'Pro active';

  @override
  String get settingsTierFree => 'Free tier';

  @override
  String get settingsTierLifetimeSub => 'Permanent local entitlement.';

  @override
  String get settingsRestorePurchases => 'Restore purchases';

  @override
  String get settingsViewPlans => 'View Pro and Lifetime plans';

  @override
  String get settingsSubscriptionStatus => 'Subscription Status';

  @override
  String get settingsManagePlan => 'Manage your plan';

  @override
  String get settingsPromoCode => 'Promo Code';

  @override
  String get settingsRedeemCode => 'Redeem a code';

  @override
  String get settingsLocalUsage => 'Local usage statistics';

  @override
  String get settingsInviteFriends => 'Invite friends';

  @override
  String get settingsEarnCredits => 'Earn credits with referrals';

  @override
  String get settingsSeeUpcoming => 'See upcoming features';

  @override
  String get settingsBatchProcessing => 'Batch processing';

  @override
  String get settingsModelsAndCapabilities => 'Models and capabilities';

  @override
  String get settingsPrivacyAndTerms => 'Privacy and Terms';

  @override
  String get settingsReviewChecklist => 'Review checklist';

  @override
  String get settingsGettingStarted => 'Getting started';

  @override
  String get settingsAboutSub => 'Version, links, credits';

  @override
  String get settingsGetLatest => 'Get the latest version';

  @override
  String get settingsYourSavedImages => 'Your saved images';

  @override
  String get settingsHelpUsImprove => 'Help us improve';

  @override
  String get settingsEditorPresets => 'Editor Presets';

  @override
  String get settingsSaveCombinations => 'Save operation combinations';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Voice & Audio';

  @override
  String get settingsVoiceSettings => 'Voice Settings';

  @override
  String get settingsLanguageSpeedPitch => 'Language, speed, pitch';

  @override
  String get settingsVoicePresets => 'Voice Presets';

  @override
  String get settingsSavedVoiceCommands => 'Saved voice commands';

  @override
  String get settingsVoiceSearch => 'Voice Search';

  @override
  String get settingsSearchByVoice => 'Search history by voice';

  @override
  String get settingsConfigureLocally => 'Configure locally';

  @override
  String get settingsProRequired => 'Pro or Lifetime required';

  @override
  String get settingsFullHistory => 'Full successful edit history';

  @override
  String get settingsLatestFive => 'Latest 5 successful edits';

  @override
  String get settingsUpTo100 => 'Up to 100 images';

  @override
  String get settingsManagedByPlay => 'managed by Google Play';

  @override
  String get chatSelectImage => 'Select product image';

  @override
  String get chatChangeImage => 'Change image';

  @override
  String get chatSmartSuggestions => 'Smart suggestions';

  @override
  String get chatProEnabled => 'Pro enabled';

  @override
  String get chatProEnabledSub => 'All available local operations are enabled.';

  @override
  String chatFreeSub(int count) {
    return 'Any tool, $count photos a month • watermark';
  }

  @override
  String get chatRemoveBg => 'Remove background';

  @override
  String get chatSmartProductPhoto => 'Smart Product Photo';

  @override
  String get chatOpenEditor => 'Open editor';

  @override
  String get chatSelectToBegin => 'Select a product image to begin';

  @override
  String get homeNoProjects => 'No projects yet';

  @override
  String get homeCreateFirst => 'Create your first product photo';

  @override
  String get homeWelcomeBack => 'Welcome';

  @override
  String get chatRemoveBgHint => 'Remove the background from this photo';

  @override
  String get chatSmartPhotoHint =>
      'Create a smart product photo on this device';

  @override
  String get chatBgFailed => 'Background removal failed.';

  @override
  String get chatSmartFailed => 'Smart Product Photo failed.';

  @override
  String get chatPickFailed => 'Unable to open that image.';

  @override
  String get suggestDarkTitle => 'Image is dark';

  @override
  String get suggestDarkBody => 'Brightness is low. Improve the lighting?';

  @override
  String get suggestBrightTitle => 'Image is overexposed';

  @override
  String get suggestBrightBody => 'Too bright. Reduce the highlights?';

  @override
  String get suggestLowResTitle => 'Low resolution';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Enlarge it?';
  }

  @override
  String get suggestBusyBgTitle => 'Complex background';

  @override
  String get suggestBusyBgBody => 'Remove the background for a cleaner look?';

  @override
  String get suggestFlatBgTitle => 'Plain background';

  @override
  String get suggestFlatBgBody => 'Clean cut-out available for this photo';

  @override
  String get suggestNoShadowTitle => 'No shadow';

  @override
  String get suggestNoShadowBody => 'Add a realistic shadow for depth?';

  @override
  String get suggestSmallTitle => 'Product looks small';

  @override
  String suggestSmallBody(String percent) {
    return 'Product fills $percent% of the frame. Crop closer?';
  }

  @override
  String get suggestAspectTitle => 'Not square';

  @override
  String get suggestAspectBody => 'Marketplaces prefer a 1:1 square';

  @override
  String get splashTagline => 'On-device AI for product photos';

  @override
  String get batchUnderDevelopment => 'Batch processing is not available yet';

  @override
  String get batchEnabled => 'Batch enabled';

  @override
  String get batchRequiresPro => 'Batch requires Pro or Lifetime';

  @override
  String get batchUpTo100 => 'Up to 100 images per operation.';

  @override
  String get batchChooseOperation => 'Choose an operation';

  @override
  String get batchSameOperation =>
      'The same local operation is applied to every chosen image.';

  @override
  String get batchSelectImages => 'Select images';

  @override
  String batchRetryFailed(int count) {
    return 'Retry failed ($count)';
  }

  @override
  String get batchRetryItem => 'Retry this image';

  @override
  String get batchPause => 'Pause';

  @override
  String get batchResume => 'Resume';

  @override
  String get batchAddShadow => 'Add shadow';

  @override
  String get paywallTitle => 'Unlock ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Available credits';

  @override
  String get paywallFreeMonthly => 'Free monthly images';

  @override
  String get paywallFreeAnyTool => 'Any tool, with a Free watermark';

  @override
  String get paywallTrialTitle => 'Try Pro free for 7 days';

  @override
  String get paywallTrialSub => 'No credit card required';

  @override
  String get paywallStart => 'Start';

  @override
  String get paywallHavePromo => 'Have a promo code?';

  @override
  String get paywallSectionLifetime => 'Lifetime';

  @override
  String get paywallSectionSubscriptions => 'Subscriptions';

  @override
  String get paywallSectionCredits => 'Credits';

  @override
  String get paywallNotConfigured =>
      'Products are not available in Google Play yet.';

  @override
  String get paywallRetryPlay => 'Retry Google Play connection';

  @override
  String get paywallFinePrint =>
      'Google Play prices are shown when available. Credits are not added for pending, failed or restored consumable purchases. Pro access requires a verified entitlement.';

  @override
  String get paywallLifetimeTitle => 'Lifetime Pro';

  @override
  String get paywallLifetimeSub => 'Every Pro feature, forever';

  @override
  String paywallSubTitle(String name) {
    return '$name — Pro subscription';
  }

  @override
  String get paywallSubSub => 'Pro access; verified separately';

  @override
  String paywallCreditsCount(int count) {
    return '$count credits';
  }

  @override
  String get modelsPrivacy =>
      'Enhancements run on this phone. Nothing you edit is uploaded.';

  @override
  String get modelsAllOffline => 'Every feature is available offline';

  @override
  String modelsMbLeft(int mb) {
    return '$mb MB left to install · download once, then offline';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count features · $mb MB';
  }

  @override
  String get modelsInstalled => 'Installed';

  @override
  String get modelsInstalling => 'Installing…';

  @override
  String modelsInstallMb(int mb) {
    return 'Install $mb MB';
  }

  @override
  String get modelsRetry => 'Retry';

  @override
  String get modelsInstall => 'Install';

  @override
  String modelsRemoveHint(String name) {
    return 'Remove $name';
  }

  @override
  String get modelsDownloadFailed => 'Download failed';

  @override
  String get modelsCorrupt =>
      'The download was corrupted. Tap install to try again.';

  @override
  String get modelsDownloadFailedHint =>
      'Download failed. Check your connection and try again.';

  @override
  String get modelsPackCutClean =>
      'Remove backgrounds, erase objects, and select any product by touch';

  @override
  String get modelsPackLightDepth =>
      'Real depth, grounding shadows, studio lighting, quality scoring';

  @override
  String get modelsPackDetail =>
      'Faithful upscaling, detail repair, and denoising';

  @override
  String get modelsPackText =>
      'Read the label, erase printed text, separate people from products';

  @override
  String get modelsPackNameCutClean => 'Cut & Clean';

  @override
  String get modelsPackNameLightDepth => 'Light & Shape';

  @override
  String get modelsPackNameDetail => 'Detail & Sharpness';

  @override
  String get modelsPackNameText => 'Text & Detection';

  @override
  String errModelMissingPack(String pack) {
    return 'One more download needed — $pack in Settings → Model packs.';
  }

  @override
  String get errModelMissingGeneric =>
      'This tool needs a model pack. Open Settings → Model packs.';

  @override
  String get errShadow => 'The shadow could not be added to this photo.';

  @override
  String get errRelight => 'The lighting could not be changed on this photo.';

  @override
  String get errPortraitBlur => 'The background blur could not be applied.';

  @override
  String get errRestore => 'The photo could not be repaired.';

  @override
  String get errUpscale => 'The photo could not be enlarged.';

  @override
  String get errInference => 'The model could not process this photo.';

  @override
  String get errInpaint => 'The erased area could not be filled.';

  @override
  String get errDepth => 'The depth of this photo could not be read.';

  @override
  String get errOutputInvalid => 'The result was empty. Try again.';

  @override
  String get errOutputUnreadable =>
      'The result could not be opened. Try again.';

  @override
  String get errRestoreOutputUnreadable =>
      'The repaired image could not be opened.';

  @override
  String get errDecode => 'This image format could not be opened.';

  @override
  String get errEncode => 'The result could not be saved.';

  @override
  String get errNoStraightLines =>
      'This photo has no clear straight edges to line up. Try a photo with a table, wall or paper edge in it.';

  @override
  String get errAlreadyLevel => 'This photo is already straight.';

  @override
  String get errNoQuadrilateral =>
      'Could not find four corners in this photo. Frame the whole sheet or box and try again.';

  @override
  String get errSaliencyFailed =>
      'Could not work out where the subject is in this photo.';

  @override
  String get errSaliencyUnreadable =>
      'Could not read where the subject is. Try again.';

  @override
  String get errNoSalientRegion =>
      'This photo has nothing standing out to frame. Try a photo with a clear subject.';

  @override
  String get errNoColorCast =>
      'The colours in this photo already look correct, so nothing was changed.';

  @override
  String get errNoFaceFound =>
      'No face was found in this photo. This tool is for photos of people.';

  @override
  String get errFaceFailed => 'The face could not be brightened in this photo.';

  @override
  String get errOutOfMemory =>
      'This photo is too large for this phone. Try a smaller one.';

  @override
  String get errDelegate =>
      'This phone could not run the model. The result may still work on a smaller photo.';

  @override
  String get errPermission => 'The app needs permission to open this file.';

  @override
  String get errNoSpace => 'There is no free space to save the result.';

  @override
  String get errFileGone => 'That photo is no longer available. Pick it again.';

  @override
  String get errFallback => 'That did not work.';

  @override
  String get errGatePro => 'This tool needs Pro. Tap the pill to upgrade.';

  @override
  String errGateQuota(int count) {
    return 'Your $count free images this month are used up. Upgrade to Pro to keep editing.';
  }

  @override
  String get errGateCredits =>
      'Not enough credits for this tool. Open the Credits screen.';

  @override
  String get errWatermark =>
      'The Free watermark could not be applied, so nothing was saved.';

  @override
  String get errCreditsMoved =>
      'Your credits changed before the edit finished. Try again.';

  @override
  String get errQuotaRace =>
      'Your free images ran out before the edit finished. Upgrade to Pro to continue.';

  @override
  String get chatHistoryTitle => 'Chat History';

  @override
  String get chatHistoryClearTitle => 'Clear history?';

  @override
  String get chatHistoryClearBody => 'Cannot be undone';

  @override
  String get chatHistoryEmptyTitle => 'No history yet';

  @override
  String get chatHistoryEmptySub => 'Your edits will appear here';

  @override
  String get historyOpRemoveBg => 'Background removed';

  @override
  String get historyOpEnhance => 'Enhanced';

  @override
  String get historyOpShadow => 'Shadow added';

  @override
  String get historyOpRelight => 'Lighting changed';

  @override
  String get historyOpWhiteBalance => 'Colour balanced';

  @override
  String get historyOpInpaint => 'Object removed';

  @override
  String get historyOpDeblur => 'Sharpened';

  @override
  String get historyOpLowLight => 'Brightened';

  @override
  String get historyOpUpscale => 'Enlarged';

  @override
  String get historyOpPortraitBlur => 'Background blurred';

  @override
  String get historyOpFaceBrighten => 'Face brightened';

  @override
  String get historyOpStraighten => 'Straightened';

  @override
  String get historyOpPerspectiveFix => 'Perspective fixed';

  @override
  String get historyOpAiEdit => 'AI edit';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get smartAnalysisTitle => 'Smart Analysis';

  @override
  String get ratingTitle => 'Enjoying ProductChat?';

  @override
  String get ratingRateNow => 'Rate Now';

  @override
  String get errorBoundaryTitle => 'Something went wrong';

  @override
  String get errorBoundaryBody =>
      'We recorded the error. You can try again or restart the app.';

  @override
  String get betaGotIt => 'Got it';

  @override
  String get later => 'Later';

  @override
  String get ratingBody =>
      'Your rating helps us improve and reach more sellers.';

  @override
  String get errorDetails => 'Error Details';

  @override
  String get debugDetails => 'Details';

  @override
  String get errorUnknown => 'Unknown';

  @override
  String get errorNoStack => 'No stack trace';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'SOON';

  @override
  String get betaFeatureTitle => 'Beta Feature';

  @override
  String get betaFeatureBody =>
      'This feature is in beta. Your feedback helps us improve it.';

  @override
  String get betaMiGan => 'First use requires a ~30MB model download';

  @override
  String get betaRealEsrgan => 'First use requires a ~67MB model download';

  @override
  String get betaBatch => 'Beta: batches up to 50 images recommended';

  @override
  String get betaBrand => 'Beta — your feedback helps us improve';

  @override
  String get betaRecipes => 'One-tap recipes — beta quality';

  @override
  String get betaRelight => 'Advanced lighting — feedback appreciated';

  @override
  String get subTitle => 'Subscription';

  @override
  String get subLifetimePro => 'Lifetime Pro';

  @override
  String get subProActive => 'Pro Active';

  @override
  String get subFreeTrial => 'Free Trial';

  @override
  String get subFreeTier => 'Free Tier';

  @override
  String get subForeverYours => 'Forever yours';

  @override
  String subRenewsIn(int count) {
    return 'Renews in $count days';
  }

  @override
  String subDaysRemaining(int count) {
    return '$count days remaining';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining of $total free images this month';
  }

  @override
  String get subFreeQuota => 'Free Quota';

  @override
  String get subUsed => 'Used';

  @override
  String get subRemaining => 'Remaining';

  @override
  String get subNextReset => 'Next reset';

  @override
  String get subCreditsBalance => 'Credits Balance';

  @override
  String subCreditsCount(int count) {
    return '$count credits';
  }

  @override
  String get subBuyMore => 'Buy More';

  @override
  String get subUpgradeToPro => 'Upgrade to Pro';

  @override
  String get subPaymentHistory => 'Payment History';

  @override
  String get subNoPayments => 'No payments yet';

  @override
  String get subManage => 'Manage';

  @override
  String get subRestorePurchases => 'Restore Purchases';

  @override
  String get subPurchasesRestored => 'Purchases restored';

  @override
  String get subRefundPolicy => 'Refund Policy';

  @override
  String get subCancelSubscription => 'Cancel Subscription';

  @override
  String get subCancelTitle => 'Cancel Subscription?';

  @override
  String get subCancelBody =>
      'To cancel, go through your app store settings:\n\n• Google Play: Subscriptions\n• App Store: Subscriptions';

  @override
  String get promoTitle => 'Promo Code';

  @override
  String get promoHeading => 'Have a promo code?';

  @override
  String get promoSubheading => 'Enter it below to unlock rewards';

  @override
  String get promoRedeem => 'Redeem';

  @override
  String get promoDebugExamples => 'Example codes (debug builds only):';

  @override
  String promoCreditsAdded(int count) {
    return '+$count credits added';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro activated for $count days';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count% discount applied';
  }

  @override
  String get promoApplied => 'Code applied';

  @override
  String get promoEnterCode => 'Enter a code';

  @override
  String get promoAlreadyUsed => 'Code already used';

  @override
  String get promoInvalid => 'Invalid code';

  @override
  String get promoExpired => 'Code expired';

  @override
  String get refundTitle => 'Refund Policy';

  @override
  String get refundUpdated => 'Last updated: September 15, 2026';

  @override
  String get refundPrecedence =>
      'This translation is provided for convenience. If it differs from the English version, the English version governs.';

  @override
  String get refundS1Title => '1. Overview';

  @override
  String get refundS1Body =>
      'We want you to be completely satisfied with ProductChat Studio. If you are not satisfied, this policy explains your options.';

  @override
  String get refundS2Title => '2. Subscriptions';

  @override
  String get refundS2Body =>
      'Subscriptions are managed by Google Play or the App Store.\n\nRefunds for subscriptions:\n• Within 48 hours: contact the app store directly\n• After 48 hours: refunds are at the store\'s discretion\n• Cancellations: you keep Pro until the end of the billing period';

  @override
  String get refundS3Title => '3. Credits';

  @override
  String get refundS3Body =>
      'Credits are consumed on first use.\n\nRefundable:\n• Unused credits within 14 days of purchase\n• Full refund minus payment processing fees\n\nNot refundable:\n• Credits already used for operations\n• Credits beyond 14 days of purchase';

  @override
  String get refundS4Title => '4. Lifetime Purchase';

  @override
  String get refundS4Body =>
      'Lifetime purchases are refundable within 14 days if unused.\n\nAfter 14 days, refunds are provided only in cases of:\n• Technical failure preventing use\n• Accidental duplicate purchase\n• Verified unauthorized transaction';

  @override
  String get refundS5Title => '5. Chargeback Policy';

  @override
  String get refundS5Body =>
      'If you initiate a chargeback (dispute) with your bank:\n• Your Pro access will be suspended immediately\n• Your account will be flagged\n• Any remaining credits may be forfeited\n• Re-purchase will be required to restore access\n\nWe encourage contacting us first at support@productchat.app';

  @override
  String get refundS6Title => '6. Free Trial';

  @override
  String get refundS6Body =>
      'A 7-day free trial is available once per user.\n\nTrial:\n• Grants full Pro access\n• Converts to the free tier (no charge) if you do not subscribe\n• Cannot be repeated on the same account';

  @override
  String get refundS7Title => '7. Contact';

  @override
  String get refundS7Body =>
      'For refund requests:\nEmail: refunds@productchat.app\nResponse time: within 48 hours\n\nPlease include:\n• Your order ID\n• Reason for the refund\n• Screenshots if applicable';

  @override
  String get onboardTitle => 'Getting started';

  @override
  String get onboardHeading => 'Create better product photos locally';

  @override
  String get onboardBody =>
      'Choose an image, remove its background or improve its light, and review every result before export. Local operations do not upload your images.';

  @override
  String get onboardStart => 'Start editing';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutContact => 'Contact';

  @override
  String get aboutPrivacy => 'Privacy Policy';

  @override
  String get aboutTerms => 'Terms of Service';

  @override
  String get aboutOpenSource => 'Open Source';

  @override
  String get aboutModelLicenses => 'Model Licenses';

  @override
  String get aboutView => 'View';

  @override
  String get aboutMadeWith => 'Made with care by the ProductChat Team';

  @override
  String get routePageNotFound => 'Page not found';

  @override
  String get routeGoHome => 'Go Home';

  @override
  String get routeUnableToOpen => 'Unable to open';

  @override
  String get routeImageRequired => 'An image is required.';

  @override
  String get routeComparisonRequired =>
      'Two images are required for comparison.';

  @override
  String get historyClearTooltip => 'Clear history';

  @override
  String get historyEmptyEdits => 'No successful edits yet.';

  @override
  String get historyDeleteTooltip => 'Delete history item';

  @override
  String historyFreeLimit(int count) {
    return 'Free shows the latest $count successful edits. Pro and Lifetime unlock full history.';
  }

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get timelineAll => 'All';

  @override
  String get timelineEmptyTitle => 'No activity yet';

  @override
  String get timelineEmptySub =>
      'Your edits will appear here in chronological order';

  @override
  String get timelineToday => 'Today';

  @override
  String get timelineYesterday => 'Yesterday';

  @override
  String get timelineUnknownDate => 'Unknown date';

  @override
  String get recipesTitle => 'Recipes';

  @override
  String get recipeCleanTitle => 'Clean background';

  @override
  String get recipeCleanBody =>
      'Remove the background locally, then review the transparent output.';

  @override
  String get recipeShadowTitle => 'Product shadow';

  @override
  String get recipeShadowBody =>
      'Ground the product with a shadow derived from its own depth. Pro or Lifetime required.';

  @override
  String get recipeExportTitle => 'Prepare for export';

  @override
  String get recipeExportBody =>
      'Choose output format and size after reviewing the edit.';

  @override
  String get presetsTitle => 'Editor Presets';

  @override
  String get presetsEmptyTitle => 'No presets yet';

  @override
  String get presetsEmptySub =>
      'Save your favourite combinations of operations';

  @override
  String get presetsNew => 'New Preset';

  @override
  String get presetsNameHint => 'Preset name';

  @override
  String presetsCount(int count) {
    return '$count operations';
  }

  @override
  String get brandPrimaryColor => 'Primary Color';

  @override
  String get brandSecondaryColor => 'Secondary Color';

  @override
  String get brandSaved => 'Brand saved';

  @override
  String get brandUpload => 'Upload';

  @override
  String get complianceReviewTitle => 'Review Checklist';

  @override
  String get complianceGuidelinesOnly =>
      'Guidelines only — not legal certification';

  @override
  String get complianceReviewBeforeUse => 'Review before commercial use';

  @override
  String get complianceItemOwnership =>
      'Confirm you own or may edit the source image.';

  @override
  String get complianceItemEdges =>
      'Review edges, text, logos, and generated shadows.';

  @override
  String get complianceItemLicence =>
      'Confirm the selected model and output are permitted for your use.';

  @override
  String get complianceDisclaimer =>
      'This checklist is guidance, not legal advice. The app does not certify rights, licenses, or regulatory compliance.';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsTotalEvents => 'Total events';

  @override
  String get analyticsEventTypes => 'Event types';

  @override
  String get analyticsTopEvents => 'Top events';

  @override
  String get analyticsEmptyTitle => 'No events yet';

  @override
  String get analyticsEmptySub => 'Usage statistics will appear here';

  @override
  String get roadmapTitle => 'Product Roadmap';

  @override
  String get roadmapComingSoon => 'Coming Soon';

  @override
  String get roadmapComingSoonSub =>
      'Features we are working on for future releases';

  @override
  String roadmapPhase(int count) {
    return 'Phase $count';
  }

  @override
  String get roadmapPlanned => 'Planned';

  @override
  String get roadmapVirtualModelsTitle => 'AI Virtual Models';

  @override
  String get roadmapVirtualModelsBody =>
      'Replace mannequin with AI-generated human model';

  @override
  String get roadmapImageToVideoTitle => 'Image to Video';

  @override
  String get roadmapImageToVideoBody =>
      'Turn a product photo into a short video';

  @override
  String get roadmapColorChangeTitle => 'Product Color Change';

  @override
  String get roadmapColorChangeBody =>
      'Change product colors without re-shooting';

  @override
  String get roadmapLifestyleTitle => 'Lifestyle Scenes';

  @override
  String get roadmapLifestyleBody =>
      'Place the product on a wooden table, marble and more';

  @override
  String get roadmapAbTestingTitle => 'A/B Testing';

  @override
  String get roadmapAbTestingBody =>
      'Compare two images to find the better one';

  @override
  String get roadmapCompetitorTitle => 'Competitor Analysis';

  @override
  String get roadmapCompetitorBody =>
      'See how your images compare to competitors';

  @override
  String get roadmap3dTitle => '3D Product Visualization';

  @override
  String get roadmap3dBody => 'Convert a photo into a 3D model';

  @override
  String get roadmapArTitle => 'AR Preview';

  @override
  String get roadmapArBody => 'Preview the product in a real space';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => 'Connect with Shopify or WooCommerce';

  @override
  String get roadmapCloudTitle => 'Cloud Sync';

  @override
  String get roadmapCloudBody => 'Sync between your devices';

  @override
  String get voiceSearchHint => 'Search... e.g. \"background today\"';

  @override
  String voiceListeningWith(String text) {
    return 'Listening: \"$text\"';
  }

  @override
  String get voiceNoResults => 'No results — try a different search';

  @override
  String get aiDescriptionTitle => 'AI Description';

  @override
  String aiDescriptionError(String message) {
    return 'Error: $message';
  }

  @override
  String get aiDescTitleLabel => 'Title';

  @override
  String get aiDescBodyLabel => 'Description';

  @override
  String get aiDescTagsLabel => 'Tags';

  @override
  String get aiDescSwitchToEnglish => 'Switch to English';

  @override
  String get aiDescSwitchToArabic => 'Switch to Arabic';

  @override
  String get copied => 'Copied';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptySub => 'Tap the heart icon to save your best images';

  @override
  String get voicePresetsEmptyTitle => 'No presets yet';

  @override
  String get voicePresetsEmptySub => 'Save your common voice commands';

  @override
  String get voicePresetsLoadDefaults => 'Load Defaults';

  @override
  String get voicePresetNew => 'New Voice Preset';

  @override
  String get voicePresetPhrase => 'Voice phrase';

  @override
  String get voicePresetPhraseHint => 'remove background';

  @override
  String get voicePresetOperation => 'Operation';

  @override
  String get voiceFeedbackSub => 'Confirm operations with voice';

  @override
  String get voiceAutoSpeak => 'Auto-speak results';

  @override
  String get voiceAutoSpeakSub => 'Read results out loud';

  @override
  String get voiceWakeWord => 'Wake word';

  @override
  String get voiceWakeWordSub => 'Coming soon';

  @override
  String get voiceSectionFeatures => 'Features';

  @override
  String get voiceSectionLanguage => 'Language';

  @override
  String get voiceSectionSpeech => 'Speech';

  @override
  String get voiceSectionTest => 'Test';

  @override
  String get voiceSectionAvailable => 'Available Voices';

  @override
  String get voiceTestText => 'Test text';

  @override
  String get voiceTestHint => 'Type something to speak';

  @override
  String get tipsTitle => 'Tips & Tricks';

  @override
  String get tipsGetStarted => 'Get Started';

  @override
  String get tipsChatTitle => 'Chat with your image';

  @override
  String get tipsChatBody =>
      'Type \"remove background\" or \"add shadow\" and the AI does the rest.';

  @override
  String get tipsAnalysisTitle => 'Let AI suggest improvements';

  @override
  String get tipsAnalysisBody =>
      'Upload an image and it is analyzed automatically with up to 5 suggestions.';

  @override
  String get tipsVoiceTitle => 'Use voice commands';

  @override
  String get tipsVoiceBody =>
      'Tap the mic and speak your command in 17 languages.';

  @override
  String get tipsBatchTitle => 'Process 100 images at once';

  @override
  String get tipsBatchBody =>
      'Process many images in one go with automatic background removal.';

  @override
  String get tipsBrandTitle => 'Save your brand';

  @override
  String get tipsBrandBody =>
      'Apply your logo, colors, and fonts to every export.';

  @override
  String get tipsComplianceTitle => 'Check marketplace compliance';

  @override
  String get tipsComplianceBody =>
      'Review your image against Amazon, Etsy, and Shopify requirements.';

  @override
  String get tipsModelsTitle => 'Download AI models';

  @override
  String get tipsModelsBody =>
      'Install the packs you need, from background removal to text recognition.';

  @override
  String get tipsPrivacyTitle => 'Your photos stay private';

  @override
  String get tipsPrivacyBody =>
      'All processing happens on your device. Nothing is uploaded.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBeforeTitle => 'Before contacting support';

  @override
  String get supportBeforeBody =>
      'Note the app version, Android version, device model, the operation you ran, and whether the issue still happens with a smaller image.';

  @override
  String get supportPrivacyTitle => 'Privacy note';

  @override
  String get supportPrivacyBody =>
      'Do not send product images or purchase tokens in a support request unless you have reviewed the privacy implications.';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqWhereTitle => 'Where are images processed?';

  @override
  String get faqWhereBody =>
      'Local editing operations run on the device. Images are not uploaded by the local pipeline.';

  @override
  String get faqFreeTitle => 'What does Free include?';

  @override
  String faqFreeBody(int count) {
    return 'Free includes any tool except the two Pro-only ones, for $count images per UTC month, with a Free watermark.';
  }

  @override
  String get faqRestoreTitle => 'What does Restore purchases do?';

  @override
  String get faqRestoreBody =>
      'Restore asks Google Play to resend eligible subscription or Lifetime purchase events. Consumable Credits are not restored.';

  @override
  String get legalTitle => 'Privacy and Terms';

  @override
  String get legalPrivacyPolicy => 'Privacy Policy';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio processes the product images you select on the device itself when you use local AI features. The local editing pipeline does not upload images. Model downloads use the configured model repository.';

  @override
  String legalPublicPolicy(String url) {
    return 'Public policy: $url';
  }

  @override
  String get legalTerms => 'Terms of Use';

  @override
  String get legalTermsBody =>
      'You are responsible for the images you edit and export. AI results are provided as editing assistance and should be reviewed before commercial use. Billing and store terms apply when purchases are enabled.';

  @override
  String get legalRetentionTitle => 'Data retention';

  @override
  String get legalRetentionBody =>
      'Selected images and local AI outputs stay on the device unless you explicitly share or export them. Durable settings and a bounded local History are stored on-device with versioned metadata. Deleting a History item deletes its recorded output when the file is still available; clearing History removes recorded outputs. The operating system may also remove cache files.';

  @override
  String get legalOpenPolicy => 'Open public privacy policy';

  @override
  String get updateTitle => 'Check for Updates';

  @override
  String get updateChecking => 'Checking for updates...';

  @override
  String get updateAvailable => 'Update Available!';

  @override
  String get updateUpToDate => 'You are up to date';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'Version $latest is available. Current: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Current version: $current';
  }

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateCheckAgain => 'Check Again';

  @override
  String get feedbackTitle => 'Send Feedback';

  @override
  String get feedbackIntro => 'Your feedback helps us improve';

  @override
  String get feedbackCategory => 'Category';

  @override
  String get feedbackBug => 'Bug Report';

  @override
  String get feedbackSuggestion => 'Feature Suggestion';

  @override
  String get feedbackUi => 'UI/UX Feedback';

  @override
  String get feedbackPerformance => 'Performance Issue';

  @override
  String get feedbackOther => 'Other';

  @override
  String get feedbackRate => 'Rate your experience';

  @override
  String get feedbackMessage => 'Your message';

  @override
  String get feedbackMessageHint => 'Describe your feedback in detail...';

  @override
  String get feedbackEmail => 'Email (optional)';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackSubmit => 'Submit';

  @override
  String get feedbackEmptyMessage => 'Please enter your feedback';

  @override
  String get feedbackThanks => 'Thank you for your feedback!';

  @override
  String get referralTitle => 'Invite Friends';

  @override
  String get referralYourCode => 'Your personal code';

  @override
  String get referralShare => 'Share';

  @override
  String referralSuccesses(int count) {
    return 'Successful invites: $count';
  }

  @override
  String get referralApply => 'Apply';

  @override
  String referralShareMessage(String link) {
    return 'Try ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Marketplace Integration';

  @override
  String get marketplaceStoreUrl => 'Store URL';

  @override
  String get marketplaceAccessToken => 'Access Token';

  @override
  String get marketplaceConsumerKey => 'Consumer Key';

  @override
  String get marketplaceConsumerSecret => 'Consumer Secret';

  @override
  String get marketplaceConnect => 'Connect';

  @override
  String get marketplaceDisconnect => 'Disconnect';

  @override
  String marketplaceConnected(String name) {
    return '$name connected';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Code applied. $count credits added.';
  }

  @override
  String get referralStatusInvalid => 'That code is not valid.';

  @override
  String get referralStatusAlreadyUsed => 'You have already used that code.';

  @override
  String get referralStatusOwnCode => 'That is your own code.';

  @override
  String get referralStatusLimitReached =>
      'You have reached the referral limit.';

  @override
  String get marketplaceConnectedState => 'Connected';

  @override
  String get marketplaceNotConnected => 'Not connected';

  @override
  String get marketplaceNote => 'Note';

  @override
  String get marketplaceNoteBody =>
      'After connecting, you can upload images directly from the editor. All credentials are stored locally on your device only.';

  @override
  String get marketplaceSave => 'Save';

  @override
  String get permPhotoTitle => 'Photo access';

  @override
  String get permPhotoBody =>
      'ProductChat Studio needs access to your photos so you can select a product image for editing. You can change this permission later in Android Settings.';

  @override
  String get permNotNow => 'Not now';

  @override
  String get permContinue => 'Continue';

  @override
  String get permDisabledTitle => 'Photo access is disabled';

  @override
  String get permDisabledBody =>
      'Enable Photos permission in Android Settings to choose product images.';

  @override
  String get permOpenSettings => 'Open settings';

  @override
  String get smartStepRemoveBg => 'Removing background';

  @override
  String get smartStepReplaceBg => 'Replacing background';

  @override
  String get smartStepInpaint => 'Filling the masked area';

  @override
  String get smartStepRelight => 'Correcting lighting';

  @override
  String get smartStepShadow => 'Creating product shadow';

  @override
  String get smartStepCrop => 'Framing the product';

  @override
  String get smartStepEnhance => 'Enhancing detail';

  @override
  String get smartStepFidelity => 'Checking the product still looks right';

  @override
  String get smartStepCompliance => 'Checking marketplace requirements';

  @override
  String get smartStepExport => 'Exporting the result';

  @override
  String get smartErrCancelled => 'The run was cancelled.';

  @override
  String get smartErrNoInput =>
      'That image could not be opened. Pick it again.';

  @override
  String get smartErrAnalysis => 'The image could not be analysed.';

  @override
  String get smartErrFidelity =>
      'The result changed the product too much, so it was not saved. Try a smaller edit.';

  @override
  String get smartErrExport => 'The export did not produce a file.';

  @override
  String smartErrStep(String step) {
    return 'A step in the pipeline failed: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Colour shifted by $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Product outline changed by $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Product proportions changed by $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Edge detail changed by $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Lighting shifted by $percent%';
  }

  @override
  String get fidelityDecode => 'The edited image could not be read back.';

  @override
  String get fidelityFailed => 'The product check could not run.';

  @override
  String get fidelityOk => 'The product looks unchanged.';

  @override
  String get fidelityChangedTitle => 'The edit changed the product';

  @override
  String get complianceIssueDecode => 'The image could not be read.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Current $width×$height. At least ${minSize}px is required.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Recommended: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare => 'A square (1:1) image is preferred.';

  @override
  String get complianceIssueBgNotWhite =>
      'The background is not pure white (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'The product fills $percent%. Amazon requires $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'The file is $mb MB. Under $limit MB is recommended.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Expected $expected, got $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'The PNG has transparent areas, which a white background does not allow.';

  @override
  String complianceFixResize(int size) {
    return 'Resize to $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Upscale to $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Crop to a square';

  @override
  String get complianceFixReplaceBg => 'Remove or replace the background';

  @override
  String get complianceFixCropCloser => 'Crop closer or enlarge the product';

  @override
  String get complianceFixCompress => 'Compress the image';

  @override
  String complianceFixReformat(String format) {
    return 'Export as $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Flatten onto a white background';

  @override
  String get fidelityTitle => 'Product check';

  @override
  String get fidelityShowDetails => 'Show details';

  @override
  String complianceNeedsWork(String platform) {
    return 'Some things to fix for $platform';
  }

  @override
  String get compareTitle => 'Compare';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filtersIntensity => 'Intensity';

  @override
  String get actionRemoveText => 'Erase text';

  @override
  String get actionSearchableExport => 'Searchable image';

  @override
  String get homeSectionClean => 'Cut and clean';

  @override
  String get homeSectionLight => 'Light and shape';

  @override
  String get homeSectionDetail => 'Detail and sharpness';

  @override
  String get homeSectionText => 'Text and checks';

  @override
  String get actionPortraitCutout => 'Person cut-out';

  @override
  String get actionBeautyLight => 'Face light';

  @override
  String get actionTapToSelect => 'Tap to select';

  @override
  String get tapToSelectHint =>
      'Tap the object you want to keep. Only what you touch is cut out.';

  @override
  String get actionReplaceBg => 'Replace background';

  @override
  String get backdropWhite => 'White';

  @override
  String get backdropLightGrey => 'Light grey';

  @override
  String get backdropWarmGrey => 'Warm grey';

  @override
  String get backdropCream => 'Cream';

  @override
  String get backdropCharcoal => 'Charcoal';

  @override
  String get backdropContactShadow => 'Contact shadow';

  @override
  String get backdropContactShadowHint =>
      'Makes the product look like it stands on a surface';

  @override
  String get actionPublish => 'Prepare for sale';

  @override
  String get publishChoosePlatform => 'Which marketplace are you listing on?';

  @override
  String get publishPrepare => 'Prepare the image';

  @override
  String get publishWorking => 'Preparing…';

  @override
  String publishRuleSize(int size) {
    return 'At least ${size}px on the long edge';
  }

  @override
  String get publishRuleSquare => 'Square (1:1) preferred';

  @override
  String get publishRuleAnyShape => 'Any shape accepted';

  @override
  String publishRuleBackground(String hex) {
    return 'Background $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Under $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Open in editor';

  @override
  String get actionExtend => 'Extend canvas';

  @override
  String get extendSquare => 'Square';

  @override
  String get extendPortrait45 => 'Portrait 4:5';

  @override
  String get extendStory => 'Story 9:16';

  @override
  String get extendWide => 'Wide 16:9';

  @override
  String get extendChooseShape => 'Choose the shape you need';

  @override
  String extendGenerated(int percent) {
    return '$percent% of the result is generated';
  }

  @override
  String get extendAlreadyThisShape => 'This photo already has this shape';

  @override
  String extendSize(int width, int height) {
    return 'Result: $width × $height';
  }

  @override
  String get obSkip => 'Skip';

  @override
  String get obNext => 'Next';

  @override
  String get obBack => 'Back';

  @override
  String get obStart => 'Start creating';

  @override
  String get obP1Title => 'Your product photos, done properly';

  @override
  String get obP1Body =>
      'Twenty tools in one app: cut out a subject, clean up the background, fix the light, read a label, or resize for a marketplace — all without editing skills.';

  @override
  String get obP2Title => 'Pick a photo, then tap a tool';

  @override
  String get obP2Body =>
      'Start from the home screen. Each tile runs one job, shows the result, and keeps the original safe, so you can compare before and after and undo anything you dislike.';

  @override
  String get obP3Title => 'It works without internet';

  @override
  String get obP3Body =>
      'The AI models run on this phone. After the one-time download, editing works on a plane, in a shop basement, anywhere. Your batch of photos will not stall because the signal dropped.';

  @override
  String get obP4Title => 'Real results, not filters';

  @override
  String get obP4Body =>
      'Cut-outs are separated from the background by a segmentation model, the background blur follows real depth, and photos can be upscaled with detail restored. Nothing here is a colour overlay.';

  @override
  String get obP5Title => 'Your photos never leave your phone';

  @override
  String get obP5Body =>
      'No account, no upload, no server. We do not collect, store or sell your images or your data. Everything stays on this device, and you can delete it all by clearing the app.';

  @override
  String get obPrivB1 => 'No image ever leaves this device';

  @override
  String get obPrivB2 => 'No account and no sign-in required';

  @override
  String get obPrivB3 => 'We do not sell or share your data';

  @override
  String get obPrivB4 => 'You can delete everything at any time';

  @override
  String get obPrivReadFull => 'Read the full privacy policy';

  @override
  String settingsFreeTierSub(int count) {
    return 'Any tool, with $count monthly images.';
  }

  @override
  String get chatNeedImage => 'Upload an image first';

  @override
  String get chatQuotaExhausted => 'Free monthly quota is exhausted. Upgrade to Pro to continue.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'This edit needs $cost credits. You have $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Done in $ms ms';
  }

  @override
  String get chatEditFailed => 'Could not finish that edit.';

  @override
  String get chatConversationUnsupported => 'Conversational editing is not available offline. Use the local editor tools instead.';

  @override
  String get chatMaskRequired => 'Draw over the area you want to change first.';

  @override
  String get chatBatchUnsupported => 'Batch editing is not available here. Open Batch from the menu instead.';
}
