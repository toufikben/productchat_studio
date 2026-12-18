// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'Ürün fotoğrafları için konuşma yapay zekası';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navChat => 'Sohbet';

  @override
  String get navEditor => 'Düzenleyici';

  @override
  String get navBatch => 'Toplu';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get actionRemoveBg => 'Arka planı sil';

  @override
  String get actionEnhance => 'İyileştir';

  @override
  String get actionShadow => 'Gölge';

  @override
  String get actionRecipes => 'Tarifler';

  @override
  String get actionCheck => 'Kontrol et';

  @override
  String get actionRelight => 'Işıklandır';

  @override
  String get actionWhiteBalance => 'Beyaz dengesi';

  @override
  String get actionFaceBrighten => 'Yüzü aydınlat';

  @override
  String get actionInpaint => 'Nesneyi sil';

  @override
  String get actionExport => 'Dışa aktar';

  @override
  String get actionPortraitBlur => 'Portre bulanıklığı';

  @override
  String get actionDeblur => 'Netleştir';

  @override
  String get actionLowLight => 'Az ışık';

  @override
  String get actionUpscaleFaithful => 'Sadık büyüt';

  @override
  String get actionUpscaleCrisp => 'Keskin büyüt';

  @override
  String get actionModelPacks => 'Model paketleri';

  @override
  String get homePickHint => 'Bir fotoğraf seçin, işlem ona uygulanır.';

  @override
  String get homeWorking => 'İşleniyor…';

  @override
  String get homeWelcome => 'Hoş geldiniz';

  @override
  String get homeQuickActions => 'Hızlı işlemler';

  @override
  String get homeRecent => 'Son kullanılanlar';

  @override
  String get homeSeeAll => 'Tümünü gör';

  @override
  String get homeRemoveBg => 'Arka planı sil';

  @override
  String get homeEnhance => 'İyileştir';

  @override
  String get homeShadow => 'Gölge';

  @override
  String get emptyChat => 'Başlamak için bir ürün fotoğrafı yükleyin';

  @override
  String get emptyChatHint => 'Veya komutunuzu doğrudan yazın';

  @override
  String get uploadImage => 'Resim yükle';

  @override
  String get takePhoto => 'Fotoğraf çek';

  @override
  String get fromGallery => 'Galeriden';

  @override
  String get voiceInput => 'Sesli giriş';

  @override
  String get send => 'Gönder';

  @override
  String get typeMessage => 'Komutunuzu yazın...';

  @override
  String get chatStudioTitle => 'Sohbet stüdyosu';

  @override
  String get chatStudioWelcome =>
      'Hoş geldiniz! Bir resim yükleyin ve komutunuzu yazın.';

  @override
  String get chatStudioType => 'Komutunuzu yazın...';

  @override
  String get processing => 'İşleniyor...';

  @override
  String get done => 'Tamamlandı!';

  @override
  String get success => 'Başarılı';

  @override
  String get error => 'Hata';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get confirm => 'Onayla';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get ok => 'Tamam';

  @override
  String get apply => 'Uygula';

  @override
  String get clear => 'Temizle';

  @override
  String get undo => 'Geri al';

  @override
  String get redo => 'Yinele';

  @override
  String get close => 'Kapat';

  @override
  String get back => 'Geri';

  @override
  String get next => 'İleri';

  @override
  String get skip => 'Atla';

  @override
  String get start => 'Başla';

  @override
  String get outOfCredits => 'Kredi bitti. Yükseltmek için dokunun.';

  @override
  String get featureProOnly =>
      'Bu özellik Pro gerektirir. Yükseltmek için dokunun.';

  @override
  String get featureDisabled => 'Bu özellik geliştiriliyor';

  @override
  String get modelNotReady => 'Model yüklenmedi. Ayarlardan indirin.';

  @override
  String get downloadModel => 'Modeli indir';

  @override
  String get creditsRefunded => 'Krediler iade edildi';

  @override
  String get voiceTitle => 'Sesli komutlar';

  @override
  String get voiceStart => 'Dinlemeyi başlat';

  @override
  String get voiceStop => 'Dinlemeyi durdur';

  @override
  String get voiceSpeak => 'Konuş';

  @override
  String get voiceStopSpeak => 'Konuşmayı durdur';

  @override
  String get voiceListening => 'Dinliyorum...';

  @override
  String get voiceError => 'Ses hatası';

  @override
  String get voiceSettings => 'Ses ayarları';

  @override
  String get voiceFeedback => 'Sesli geri bildirim';

  @override
  String get voiceLanguage => 'Ses dili';

  @override
  String get voiceSpeed => 'Konuşma hızı';

  @override
  String get voicePitch => 'Ses tonu';

  @override
  String get voicePresets => 'Ses ön ayarları';

  @override
  String get voiceSearch => 'Sesli arama';

  @override
  String get modelsTitle => 'Yapay Zeka Modelleri';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$total modelden $ready hazır';
  }

  @override
  String get modelsDownloadHint => 'Sadece ihtiyacınız olanı indirin';

  @override
  String get modelsDownload => 'İndir';

  @override
  String get modelsCancel => 'İptal';

  @override
  String get modelsDelete => 'Sil';

  @override
  String get modelsReady => 'Hazır';

  @override
  String get modelsFailed => 'Başarısız';

  @override
  String get modelsDownloading => 'İndiriliyor...';

  @override
  String get modelsVerifying => 'Doğrulanıyor...';

  @override
  String get maskPainterTitle => 'Maske çiz';

  @override
  String get maskPainterApply => 'Uygula';

  @override
  String get maskPainterClear => 'Temizle';

  @override
  String get maskPainterUndo => 'Geri al';

  @override
  String get maskPainterBrushSize => 'Fırça boyutu';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsPro => 'Pro\'ya yükselt';

  @override
  String get settingsProSub => 'Aylık \$4.99\'dan başlayan';

  @override
  String get settingsCredits => 'Kredi satın al';

  @override
  String get settingsCreditsSub => 'Hesabınıza kredi ekleyin';

  @override
  String get settingsModels => 'Yapay Zeka Modelleri';

  @override
  String get settingsModelsSub => 'Modelleri indir/sil';

  @override
  String get settingsBrand => 'Marka Kimliği';

  @override
  String get settingsBrandColor => 'Marka rengi';

  @override
  String get settingsBrandFont => 'Tercih edilen yazı tipi';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeAuto => 'Otomatik';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsSound => 'Ses efektleri';

  @override
  String get settingsHaptics => 'Titreşim';

  @override
  String get settingsGeneral => 'Genel';

  @override
  String get settingsClearCache => 'Önbelleği temizle';

  @override
  String get settingsClearHistory => 'Geçmişi temizle';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsSupport => 'Destek';

  @override
  String get settingsFAQ => 'SSS';

  @override
  String get settingsContact => 'İletişime geç';

  @override
  String get settingsRate => 'Uygulamayı değerlendir';

  @override
  String get settingsShare => 'Uygulamayı paylaş';

  @override
  String get settingsPrivacy => 'Gizlilik Politikası';

  @override
  String get settingsTerms => 'Hizmet Şartları';

  @override
  String get settingsDeveloper => 'Geliştirici seçenekleri';

  @override
  String get settingsMarketplace => 'Marketplace entegrasyonu';

  @override
  String get settingsFavorites => 'Favoriler';

  @override
  String get settingsFeedback => 'Geri bildirim gönder';

  @override
  String get settingsUpdate => 'Güncellemeleri kontrol et';

  @override
  String get settingsAnalytics => 'İstatistikler';

  @override
  String get settingsRoadmap => 'Yol haritası';

  @override
  String get billingTitle => 'Yükselt';

  @override
  String get billingUnlock => 'Her şeyi aç';

  @override
  String get billingSubtitle => 'Sınırsız resim • Tüm modeller • Filigran yok';

  @override
  String get billingLifetime => 'Ömür boyu';

  @override
  String get billingLifetimeDesc => 'Tek seferlik ödeme, sonsuza dek sizin';

  @override
  String get billingMonthly => 'Pro Aylık';

  @override
  String get billingYearly => 'Pro Yıllık';

  @override
  String get billingYearlySave => '%50 tasarruf';

  @override
  String get billingCredits => 'Krediler';

  @override
  String get billingRestore => 'Satın alımları geri yükle';

  @override
  String get billingTrial => 'Pro\'yu 7 gün ücretsiz deneyin';

  @override
  String get billingTrialSub => 'Kredi kartı gerekmez';

  @override
  String get billingStart => 'Başla';

  @override
  String get billingPromoCode => 'Promosyon kodunuz var mı?';

  @override
  String get billingSubscription => 'Abonelik durumu';

  @override
  String get billingPaymentHistory => 'Ödeme geçmişi';

  @override
  String get billingNoPayments => 'Henüz ödeme yok';

  @override
  String get billingCancel => 'Aboneliği iptal et';

  @override
  String get batchTitle => 'Toplu işleme';

  @override
  String get batchSelect => 'Seç';

  @override
  String get batchProcess => 'Tümünü işle';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total işlendi';
  }

  @override
  String get batchProOnly => 'Toplu işleme Pro özelliğidir';

  @override
  String get complianceTitle => 'Uyumluluk kontrolü';

  @override
  String get complianceSelectPlatform => 'Platform seçin';

  @override
  String get complianceCheck => 'Kontrol et';

  @override
  String compliancePassed(String platform) {
    return '$platform için hazır';
  }

  @override
  String get complianceIssues => 'Sorunlar bulundu';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get historyEmpty => 'Henüz geçmiş yok';

  @override
  String get historyEmptySub => 'Düzenlemeleriniz burada görünecek';

  @override
  String get brandTitle => 'Marka Kimliği';

  @override
  String get brandLogo => 'Logonuz';

  @override
  String get brandColor => 'Marka rengi';

  @override
  String get brandFont => 'Yazı tipi';

  @override
  String get brandTagline => 'Slogan (isteğe bağlı)';

  @override
  String get brandWatermark => 'Filigranı göster';

  @override
  String get brandPreview => 'Önizleme';

  @override
  String get brandSave => 'Markayı kaydet';

  @override
  String get errorNetwork => 'İnternet bağlantısı yok';

  @override
  String get errorGeneric => 'Bir şeyler yanlış gitti';

  @override
  String get errorDecode => 'Resim çözülemedi';

  @override
  String get errorModelMissing => 'Model indirilmedi';

  @override
  String get errorPermissionDenied => 'İzin reddedildi';

  @override
  String get errorStorageFull => 'Depolama alanı dolu';

  @override
  String get confirmDelete => 'Silinsin mi?';

  @override
  String get confirmDeleteMessage => 'Bu işlem geri alınamaz.';

  @override
  String get confirmClear => 'Temizlensin mi?';

  @override
  String get confirmClearMessage => 'Tüm öğeler kaldırılacak.';

  @override
  String get actionText => 'Metin';

  @override
  String get actionLayers => 'Katmanlar';

  @override
  String get actionStraighten => 'Düzelt';

  @override
  String get actionFixAngle => 'Açıyı düzelt';

  @override
  String get actionQuality => 'Kalite';

  @override
  String get actionAutoFrame => 'Otomatik çerçeve';

  @override
  String get actionReadLabel => 'Etiketi oku';

  @override
  String get editorTitle => 'Düzenleyici';

  @override
  String get editorReset => 'Sıfırla';

  @override
  String get editorDone => 'Tamam';

  @override
  String get editorNoImage => 'Önce sohbetten bir görsel yükleyin';

  @override
  String get editorNoText => 'Bu fotoğrafta metin bulunamadı.';

  @override
  String get editorExportFailed => 'Dışa aktarma başarısız. Tekrar deneyin.';

  @override
  String get editorExported => 'Dışa aktarıldı';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsTierLifetime => 'Ömür boyu etkin';

  @override
  String get settingsTierPro => 'Pro etkin';

  @override
  String get settingsTierFree => 'Ücretsiz';

  @override
  String get settingsTierLifetimeSub => 'Kalıcı yerel lisans.';

  @override
  String get settingsRestorePurchases => 'Satın alımları geri yükle';

  @override
  String get settingsViewPlans => 'Pro ve ömür boyu planları gör';

  @override
  String get settingsSubscriptionStatus => 'Abonelik durumu';

  @override
  String get settingsManagePlan => 'Planınızı yönetin';

  @override
  String get settingsPromoCode => 'Promosyon kodu';

  @override
  String get settingsRedeemCode => 'Kod kullan';

  @override
  String get settingsLocalUsage => 'Yerel kullanım istatistikleri';

  @override
  String get settingsInviteFriends => 'Arkadaşlarını davet et';

  @override
  String get settingsEarnCredits => 'Davetlerle kredi kazan';

  @override
  String get settingsSeeUpcoming => 'Yaklaşan özellikleri gör';

  @override
  String get settingsBatchProcessing => 'Toplu işleme';

  @override
  String get settingsModelsAndCapabilities => 'Modeller ve yetenekler';

  @override
  String get settingsPrivacyAndTerms => 'Gizlilik ve koşullar';

  @override
  String get settingsReviewChecklist => 'Kontrol listesi';

  @override
  String get settingsGettingStarted => 'Başlangıç';

  @override
  String get settingsAboutSub => 'Sürüm, bağlantılar, krediler';

  @override
  String get settingsGetLatest => 'En son sürümü al';

  @override
  String get settingsYourSavedImages => 'Kaydedilen görselleriniz';

  @override
  String get settingsHelpUsImprove => 'Geliştirmemize yardım edin';

  @override
  String get settingsEditorPresets => 'Düzenleyici ön ayarları';

  @override
  String get settingsSaveCombinations => 'İşlem kombinasyonlarını kaydet';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Ses ve ses';

  @override
  String get settingsVoiceSettings => 'Ses ayarları';

  @override
  String get settingsLanguageSpeedPitch => 'Dil, hız, perde';

  @override
  String get settingsVoicePresets => 'Ses ön ayarları';

  @override
  String get settingsSavedVoiceCommands => 'Kaydedilen sesli komutlar';

  @override
  String get settingsVoiceSearch => 'Sesli arama';

  @override
  String get settingsSearchByVoice => 'Geçmişte sesle ara';

  @override
  String get settingsConfigureLocally => 'Yerel olarak ayarla';

  @override
  String get settingsProRequired => 'Pro veya ömür boyu gerekli';

  @override
  String get settingsFullHistory => 'Tam düzenleme geçmişi';

  @override
  String get settingsLatestFive => 'Son 5 başarılı düzenleme';

  @override
  String get settingsUpTo100 => '100 görsele kadar';

  @override
  String get settingsManagedByPlay => 'Google Play tarafından yönetilir';

  @override
  String get chatSelectImage => 'Ürün görseli seç';

  @override
  String get chatChangeImage => 'Görseli değiştir';

  @override
  String get chatSmartSuggestions => 'Akıllı öneriler';

  @override
  String get chatProEnabled => 'Pro etkin';

  @override
  String get chatProEnabledSub => 'Kullanılabilir tüm yerel işlemler etkin.';

  @override
  String chatFreeSub(int count) {
    return 'Tüm araçlar, ayda $count fotoğraf • filigran';
  }

  @override
  String get chatRemoveBg => 'Arka planı kaldır';

  @override
  String get chatSmartProductPhoto => 'Akıllı ürün fotoğrafı';

  @override
  String get chatOpenEditor => 'Düzenleyiciyi aç';

  @override
  String get chatSelectToBegin => 'Başlamak için bir ürün görseli seçin';

  @override
  String get homeNoProjects => 'Henüz proje yok';

  @override
  String get homeCreateFirst => 'İlk ürün fotoğrafını oluştur';

  @override
  String get homeWelcomeBack => 'Hoş geldiniz';

  @override
  String get chatRemoveBgHint => 'Bu fotoğrafın arka planını kaldır';

  @override
  String get chatSmartPhotoHint => 'Bu cihazda akıllı ürün fotoğrafı oluştur';

  @override
  String get chatBgFailed => 'Arka plan kaldırılamadı.';

  @override
  String get chatSmartFailed => 'Akıllı ürün fotoğrafı başarısız oldu.';

  @override
  String get chatPickFailed => 'Bu görsel açılamadı.';

  @override
  String get suggestDarkTitle => 'Görsel karanlık';

  @override
  String get suggestDarkBody => 'Parlaklık düşük. Işık iyileştirilsin mi?';

  @override
  String get suggestBrightTitle => 'Görsel aşırı parlak';

  @override
  String get suggestBrightBody => 'Çok parlak. Parlak alanlar azaltılsın mı?';

  @override
  String get suggestLowResTitle => 'Düşük çözünürlük';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Görsel büyütülsün mü?';
  }

  @override
  String get suggestBusyBgTitle => 'Karmaşık arka plan';

  @override
  String get suggestBusyBgBody =>
      'Daha temiz görünüm için arka plan kaldırılsın mı?';

  @override
  String get suggestFlatBgTitle => 'Düz arka plan';

  @override
  String get suggestFlatBgBody => 'Bu fotoğraf için temiz kesim yapılabilir';

  @override
  String get suggestNoShadowTitle => 'Gölge yok';

  @override
  String get suggestNoShadowBody => 'Derinlik için gerçekçi gölge eklensin mi?';

  @override
  String get suggestSmallTitle => 'Ürün küçük görünüyor';

  @override
  String suggestSmallBody(String percent) {
    return 'Ürün karenin %$percent kadarını dolduruyor. Daha yakın kırpılsın mı?';
  }

  @override
  String get suggestAspectTitle => 'Kare değil';

  @override
  String get suggestAspectBody => 'Pazaryerleri 1:1 tercih eder';

  @override
  String get splashTagline => 'Ürün fotoğrafları için cihaz içi yapay zekâ';

  @override
  String get batchUnderDevelopment => 'Toplu işleme henüz kullanılamıyor';

  @override
  String get batchEnabled => 'Toplu işleme etkin';

  @override
  String get batchRequiresPro => 'Toplu işleme Pro veya Ömürlük gerektirir';

  @override
  String get batchUpTo100 => 'İşlem başına 100 görsele kadar.';

  @override
  String get batchChooseOperation => 'İşlem seç';

  @override
  String get batchSameOperation =>
      'Seçilen her görsele aynı yerel işlem uygulanır.';

  @override
  String get batchSelectImages => 'Görsel seç';

  @override
  String batchRetryFailed(int count) {
    return 'Başarısızları yeniden dene ($count)';
  }

  @override
  String get batchRetryItem => 'Bu görseli yeniden dene';

  @override
  String get batchPause => 'Duraklat';

  @override
  String get batchResume => 'Sürdür';

  @override
  String get batchAddShadow => 'Gölge ekle';

  @override
  String get paywallTitle => 'ProductChat Studio\'nun kilidini aç';

  @override
  String get paywallAvailableCredits => 'Kullanılabilir kredi';

  @override
  String get paywallFreeMonthly => 'Aylık ücretsiz görsel';

  @override
  String get paywallFreeAnyTool => 'Tüm araçlar, filigranlı';

  @override
  String get paywallTrialTitle => 'Pro\'yu 7 gün ücretsiz dene';

  @override
  String get paywallTrialSub => 'Kredi kartı gerekmez';

  @override
  String get paywallStart => 'Başla';

  @override
  String get paywallHavePromo => 'Promosyon kodunuz var mı?';

  @override
  String get paywallSectionLifetime => 'Ömürlük';

  @override
  String get paywallSectionSubscriptions => 'Abonelikler';

  @override
  String get paywallSectionCredits => 'Kredi';

  @override
  String get paywallNotConfigured =>
      'Ürünler henüz Google Play\'de mevcut değil.';

  @override
  String get paywallRetryPlay => 'Google Play bağlantısını yeniden dene';

  @override
  String get paywallFinePrint =>
      'Google Play fiyatları mevcut olduğunda gösterilir. Bekleyen, başarısız veya geri yüklenen tüketilebilir alımlar için kredi eklenmez. Pro erişimi doğrulanmış bir hak gerektirir.';

  @override
  String get paywallLifetimeTitle => 'Ömürlük Pro';

  @override
  String get paywallLifetimeSub => 'Tüm Pro özellikleri, sonsuza dek';

  @override
  String paywallSubTitle(String name) {
    return '$name — Pro aboneliği';
  }

  @override
  String get paywallSubSub => 'Pro erişimi; ayrıca doğrulanır';

  @override
  String paywallCreditsCount(int count) {
    return '$count kredi';
  }

  @override
  String get modelsPrivacy =>
      'İyileştirmeler bu telefonda çalışır. Hiçbir şey yüklenmez.';

  @override
  String get modelsAllOffline => 'Tüm özellikler çevrimdışı kullanılabilir';

  @override
  String modelsMbLeft(int mb) {
    return 'Kurulacak $mb MB kaldı · bir kez indir, sonra çevrimdışı';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count özellik · $mb MB';
  }

  @override
  String get modelsInstalled => 'Kurulu';

  @override
  String get modelsInstalling => 'Kuruluyor…';

  @override
  String modelsInstallMb(int mb) {
    return '$mb MB kur';
  }

  @override
  String get modelsRetry => 'Yeniden dene';

  @override
  String get modelsInstall => 'Kur';

  @override
  String modelsRemoveHint(String name) {
    return '$name kaldır';
  }

  @override
  String get modelsDownloadFailed => 'İndirme başarısız';

  @override
  String get modelsCorrupt => 'İndirme bozuk. Kur\'a dokunun.';

  @override
  String get modelsDownloadFailedHint =>
      'İndirme başarısız. Bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get modelsPackCutClean =>
      'Arka planı kaldır, nesne sil, dokunarak seç';

  @override
  String get modelsPackLightDepth =>
      'Gerçek derinlik, gölge, stüdyo ışığı, kalite puanı';

  @override
  String get modelsPackDetail =>
      'Sadık büyütme, detay onarımı, gürültü azaltma';

  @override
  String get modelsPackText =>
      'Etiketi oku, basılı metni sil, kişiyi üründen ayır';

  @override
  String get modelsPackNameCutClean => 'Kes ve Temizle';

  @override
  String get modelsPackNameLightDepth => 'Işık ve Form';

  @override
  String get modelsPackNameDetail => 'Detay ve Keskinlik';

  @override
  String get modelsPackNameText => 'Metin ve Algılama';

  @override
  String errModelMissingPack(String pack) {
    return 'Bir indirme daha gerekli — Ayarlar → Model paketleri içinde $pack.';
  }

  @override
  String get errModelMissingGeneric =>
      'Bu araç bir model paketi gerektiriyor. Ayarlar → Model paketleri.';

  @override
  String get errShadow => 'Bu fotoğrafa gölge eklenemedi.';

  @override
  String get errRelight => 'Bu fotoğrafın ışığı değiştirilemedi.';

  @override
  String get errPortraitBlur => 'Arka plan bulanıklığı uygulanamadı.';

  @override
  String get errRestore => 'Fotoğraf onarılamadı.';

  @override
  String get errUpscale => 'Fotoğraf büyütülemedi.';

  @override
  String get errInference => 'Model bu fotoğrafı işleyemedi.';

  @override
  String get errInpaint => 'Silinen alan doldurulamadı.';

  @override
  String get errDepth => 'Bu fotoğrafın derinliği okunamadı.';

  @override
  String get errOutputInvalid => 'Sonuç boştu. Tekrar deneyin.';

  @override
  String get errOutputUnreadable => 'Sonuç açılamadı. Tekrar deneyin.';

  @override
  String get errRestoreOutputUnreadable => 'Onarılan görsel açılamadı.';

  @override
  String get errDecode => 'Bu görsel biçimi açılamadı.';

  @override
  String get errEncode => 'Sonuç kaydedilemedi.';

  @override
  String get errNoStraightLines =>
      'Bu fotoğrafta hizalanacak net düz kenar yok. Masa, duvar veya kâğıt kenarı olan bir fotoğraf deneyin.';

  @override
  String get errAlreadyLevel => 'Bu fotoğraf zaten düz.';

  @override
  String get errNoQuadrilateral =>
      'Dört köşe bulunamadı. Kâğıdın veya kutunun tamamını çerçeveye alıp tekrar deneyin.';

  @override
  String get errSaliencyFailed =>
      'Bu fotoğrafta konunun nerede olduğu belirlenemedi.';

  @override
  String get errSaliencyUnreadable => 'Konunun yeri okunamadı. Tekrar deneyin.';

  @override
  String get errNoSalientRegion =>
      'Bu fotoğrafta öne çıkan bir şey yok. Konusu net bir fotoğraf deneyin.';

  @override
  String get errNoColorCast =>
      'Bu fotoğrafın renkleri zaten doğru görünüyor, bu yüzden bir şey değiştirilmedi.';

  @override
  String get errNoFaceFound =>
      'Bu fotoğrafta yüz bulunamadı. Bu araç kişi fotoğrafları içindir.';

  @override
  String get errFaceFailed => 'Bu fotoğrafta yüz aydınlatılamadı.';

  @override
  String get errOutOfMemory =>
      'Bu fotoğraf bu telefon için çok büyük. Daha küçüğünü deneyin.';

  @override
  String get errDelegate =>
      'Bu telefon modeli çalıştıramadı. Daha küçük bir fotoğrafta işe yarayabilir.';

  @override
  String get errPermission =>
      'Uygulamanın bu dosyayı açmak için izne ihtiyacı var.';

  @override
  String get errNoSpace => 'Sonucu kaydetmek için boş alan yok.';

  @override
  String get errFileGone => 'O fotoğraf artık kullanılamıyor. Yeniden seçin.';

  @override
  String get errFallback => 'Bu işe yaramadı.';

  @override
  String get errGatePro =>
      'Bu araç Pro gerektiriyor. Yükseltmek için rozete dokunun.';

  @override
  String errGateQuota(int count) {
    return 'Bu ayki $count ücretsiz görseliniz bitti. Devam etmek için Pro\'ya geçin.';
  }

  @override
  String get errGateCredits =>
      'Bu araç için yeterli kredi yok. Kredi ekranını açın.';

  @override
  String get errWatermark =>
      'Ücretsiz filigran uygulanamadı, bu yüzden hiçbir şey kaydedilmedi.';

  @override
  String get errCreditsMoved =>
      'Krediniz işlem bitmeden değişti. Tekrar deneyin.';

  @override
  String get errQuotaRace =>
      'Ücretsiz görseller işlem bitmeden bitti. Pro\'ya geçin.';

  @override
  String get chatHistoryTitle => 'Sohbet Geçmişi';

  @override
  String get chatHistoryClearTitle => 'Geçmiş temizlensin mi?';

  @override
  String get chatHistoryClearBody => 'Geri alınamaz';

  @override
  String get chatHistoryEmptyTitle => 'Henüz geçmiş yok';

  @override
  String get chatHistoryEmptySub => 'Düzenlemeleriniz burada görünecek';

  @override
  String get historyOpRemoveBg => 'Arka plan kaldırıldı';

  @override
  String get historyOpEnhance => 'İyileştirildi';

  @override
  String get historyOpShadow => 'Gölge eklendi';

  @override
  String get historyOpRelight => 'Işık değiştirildi';

  @override
  String get historyOpWhiteBalance => 'Renk dengelendi';

  @override
  String get historyOpInpaint => 'Nesne kaldırıldı';

  @override
  String get historyOpDeblur => 'Keskinleştirildi';

  @override
  String get historyOpLowLight => 'Aydınlatıldı';

  @override
  String get historyOpUpscale => 'Büyütüldü';

  @override
  String get historyOpPortraitBlur => 'Arka plan bulanıklaştırıldı';

  @override
  String get historyOpFaceBrighten => 'Yüz aydınlatıldı';

  @override
  String get historyOpStraighten => 'Düzleştirildi';

  @override
  String get historyOpPerspectiveFix => 'Perspektif düzeltildi';

  @override
  String get historyOpAiEdit => 'AI düzenleme';

  @override
  String get timeJustNow => 'Az önce';

  @override
  String timeMinutesAgo(int count) {
    return '$count dk önce';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count sa önce';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String get smartAnalysisTitle => 'Akıllı Analiz';

  @override
  String get ratingTitle => 'ProductChat hoşuna gidiyor mu?';

  @override
  String get ratingRateNow => 'Şimdi puanla';

  @override
  String get errorBoundaryTitle => 'Bir şeyler ters gitti';

  @override
  String get errorBoundaryBody =>
      'Hatayı kaydettik. Tekrar deneyin veya uygulamayı yeniden başlatın.';

  @override
  String get betaGotIt => 'Anladım';

  @override
  String get later => 'Sonra';

  @override
  String get ratingBody =>
      'Değerlendirmeniz daha iyi olmamıza ve daha çok satıcıya ulaşmamıza yardımcı olur.';

  @override
  String get errorDetails => 'Hata Ayrıntıları';

  @override
  String get debugDetails => 'Ayrıntılar';

  @override
  String get errorUnknown => 'Bilinmiyor';

  @override
  String get errorNoStack => 'Yığın izi yok';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'YAKINDA';

  @override
  String get betaFeatureTitle => 'Beta Özellik';

  @override
  String get betaFeatureBody =>
      'Bu özellik beta aşamasında. Geri bildiriminiz geliştirmemize yardımcı olur.';

  @override
  String get betaMiGan => 'İlk kullanımda ~30MB model indirilir';

  @override
  String get betaRealEsrgan => 'İlk kullanımda ~67MB model indirilir';

  @override
  String get betaBatch => 'Beta: 50 görsele kadar parti önerilir';

  @override
  String get betaBrand => 'Beta — geri bildiriminiz gelişmemize yardımcı olur';

  @override
  String get betaRecipes => 'Tek dokunuşla tarifler — beta kalitesi';

  @override
  String get betaRelight => 'Gelişmiş ışıklandırma — geri bildiriminiz değerli';

  @override
  String get subTitle => 'Abonelik';

  @override
  String get subLifetimePro => 'Ömür Boyu Pro';

  @override
  String get subProActive => 'Pro Etkin';

  @override
  String get subFreeTrial => 'Ücretsiz Deneme';

  @override
  String get subFreeTier => 'Ücretsiz Plan';

  @override
  String get subForeverYours => 'Sonsuza dek senin';

  @override
  String subRenewsIn(int count) {
    return '$count gün içinde yenilenecek';
  }

  @override
  String subDaysRemaining(int count) {
    return '$count gün kaldı';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return 'Bu ay $total ücretsiz görselden $remaining tanesi';
  }

  @override
  String get subFreeQuota => 'Ücretsiz Kota';

  @override
  String get subUsed => 'Kullanılan';

  @override
  String get subRemaining => 'Kalan';

  @override
  String get subNextReset => 'Sonraki sıfırlama';

  @override
  String get subCreditsBalance => 'Kredi Bakiyesi';

  @override
  String subCreditsCount(int count) {
    return '$count kredi';
  }

  @override
  String get subBuyMore => 'Daha Fazla Al';

  @override
  String get subUpgradeToPro => 'Pro\'ya Yükselt';

  @override
  String get subPaymentHistory => 'Ödeme Geçmişi';

  @override
  String get subNoPayments => 'Henüz ödeme yok';

  @override
  String get subManage => 'Yönet';

  @override
  String get subRestorePurchases => 'Satın Alımları Geri Yükle';

  @override
  String get subPurchasesRestored => 'Satın alımlar geri yüklendi';

  @override
  String get subRefundPolicy => 'İade Politikası';

  @override
  String get subCancelSubscription => 'Aboneliği İptal Et';

  @override
  String get subCancelTitle => 'Abonelik iptal edilsin mi?';

  @override
  String get subCancelBody =>
      'İptal etmek için uygulama mağazası ayarlarına gidin:\n\n• Google Play: Abonelikler\n• App Store: Abonelikler';

  @override
  String get promoTitle => 'Promosyon Kodu';

  @override
  String get promoHeading => 'Promosyon kodun var mı?';

  @override
  String get promoSubheading => 'Ödülleri açmak için aşağıya girin';

  @override
  String get promoRedeem => 'Kullan';

  @override
  String get promoDebugExamples =>
      'Örnek kodlar (yalnızca hata ayıklama derlemeleri):';

  @override
  String promoCreditsAdded(int count) {
    return '$count kredi eklendi';
  }

  @override
  String promoProActivated(int count) {
    return '$count gün için Pro etkinleştirildi';
  }

  @override
  String promoDiscountApplied(int count) {
    return '%$count indirim uygulandı';
  }

  @override
  String get promoApplied => 'Kod uygulandı';

  @override
  String get promoEnterCode => 'Bir kod girin';

  @override
  String get promoAlreadyUsed => 'Kod zaten kullanılmış';

  @override
  String get promoInvalid => 'Geçersiz kod';

  @override
  String get promoExpired => 'Kodun süresi dolmuş';

  @override
  String get refundTitle => 'İade Politikası';

  @override
  String get refundUpdated => 'Son güncelleme: 15 Eylül 2026';

  @override
  String get refundPrecedence =>
      'Bu çeviri kolaylık için sağlanmıştır. İngilizce sürümden farklıysa İngilizce sürüm geçerlidir.';

  @override
  String get refundS1Title => '1. Genel Bakış';

  @override
  String get refundS1Body =>
      'ProductChat Studio’dan tamamen memnun kalmanızı istiyoruz. Memnun kalmazsanız bu politika seçeneklerinizi açıklar.';

  @override
  String get refundS2Title => '2. Abonelikler';

  @override
  String get refundS2Body =>
      'Abonelikler Google Play veya App Store tarafından yönetilir.\n\nAbonelik iadeleri:\n• 48 saat içinde: doğrudan uygulama mağazasına başvurun\n• 48 saatten sonra: iade mağazanın takdirindedir\n• İptal: fatura döneminin sonuna kadar Pro erişiminiz sürer';

  @override
  String get refundS3Title => '3. Krediler';

  @override
  String get refundS3Body =>
      'Krediler ilk kullanımda tüketilir.\n\nİade edilebilir:\n• Satın alımdan sonraki 14 gün içinde kullanılmamış krediler\n• Ödeme işlem ücretleri düşülerek tam iade\n\nİade edilemez:\n• İşlemlerde zaten kullanılmış krediler\n• Satın alımdan 14 gün sonraki krediler';

  @override
  String get refundS4Title => '4. Ömür Boyu Satın Alma';

  @override
  String get refundS4Body =>
      'Ömür boyu satın alımlar, kullanılmamışsa 14 gün içinde iade edilebilir.\n\n14 gün sonra iade yalnızca şu durumlarda yapılır:\n• kullanımı engelleyen teknik arıza\n• kazara mükerrer satın alma\n• doğrulanmış yetkisiz işlem';

  @override
  String get refundS5Title => '5. Ters İbraz Politikası';

  @override
  String get refundS5Body =>
      'Bankanızda ters ibraz (itiraz) başlatırsanız:\n• Pro erişiminiz derhal askıya alınır\n• Hesabınız işaretlenir\n• Kalan krediler geçersiz sayılabilir\n• Erişimi geri kazanmak için yeniden satın alma gerekir\n\nÖnce support@productchat.app adresinden bize ulaşmanızı öneririz';

  @override
  String get refundS6Title => '6. Ücretsiz Deneme';

  @override
  String get refundS6Body =>
      '7 günlük ücretsiz deneme, kullanıcı başına bir kez sunulur.\n\nDeneme:\n• Tam Pro erişimi sağlar\n• Abone olmazsanız ücretsiz plana geçer (ücret alınmaz)\n• Aynı hesapta tekrarlanamaz';

  @override
  String get refundS7Title => '7. İletişim';

  @override
  String get refundS7Body =>
      'İade talepleri için:\nE-posta: refunds@productchat.app\nYanıt süresi: 48 saat içinde\n\nLütfen ekleyin:\n• Sipariş kimliğiniz\n• İade nedeni\n• Varsa ekran görüntüleri';

  @override
  String get onboardTitle => 'Başlarken';

  @override
  String get onboardHeading =>
      'Cihazınızda daha iyi ürün fotoğrafları oluşturun';

  @override
  String get onboardBody =>
      'Bir görsel seçin, arka planını kaldırın veya ışığını iyileştirin ve dışa aktarmadan önce her sonucu gözden geçirin. Yerel işlemler görsellerinizi yüklemez.';

  @override
  String get onboardStart => 'Düzenlemeye başla';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Web sitesi';

  @override
  String get aboutContact => 'İletişim';

  @override
  String get aboutPrivacy => 'Gizlilik Politikası';

  @override
  String get aboutTerms => 'Hizmet Şartları';

  @override
  String get aboutOpenSource => 'Açık Kaynak';

  @override
  String get aboutModelLicenses => 'Model Lisansları';

  @override
  String get aboutView => 'Görüntüle';

  @override
  String get aboutMadeWith => 'ProductChat ekibi tarafından özenle yapıldı';

  @override
  String get routePageNotFound => 'Sayfa bulunamadı';

  @override
  String get routeGoHome => 'Ana Sayfaya Dön';

  @override
  String get routeUnableToOpen => 'Açılamadı';

  @override
  String get routeImageRequired => 'Bir görsel gerekli.';

  @override
  String get routeComparisonRequired =>
      'Karşılaştırma için iki görsel gerekli.';

  @override
  String get historyClearTooltip => 'Geçmişi temizle';

  @override
  String get historyEmptyEdits => 'Henüz başarılı düzenleme yok.';

  @override
  String get historyDeleteTooltip => 'Geçmiş öğesini sil';

  @override
  String historyFreeLimit(int count) {
    return 'Ücretsiz sürüm son $count başarılı düzenlemeyi gösterir. Pro ve Ömür Boyu tüm geçmişi açar.';
  }

  @override
  String get timelineTitle => 'Zaman Çizelgesi';

  @override
  String get timelineAll => 'Tümü';

  @override
  String get timelineEmptyTitle => 'Henüz etkinlik yok';

  @override
  String get timelineEmptySub =>
      'Düzenlemeleriniz burada kronolojik sırayla görünecek';

  @override
  String get timelineToday => 'Bugün';

  @override
  String get timelineYesterday => 'Dün';

  @override
  String get timelineUnknownDate => 'Bilinmeyen tarih';

  @override
  String get recipesTitle => 'Tarifler';

  @override
  String get recipeCleanTitle => 'Temiz arka plan';

  @override
  String get recipeCleanBody =>
      'Arka planı cihazınızda kaldırın, ardından saydam sonucu inceleyin.';

  @override
  String get recipeShadowTitle => 'Ürün gölgesi';

  @override
  String get recipeShadowBody =>
      'Ürünü kendi derinliğinden türetilen bir gölgeyle zemine oturtun. Pro veya Ömür Boyu gerekir.';

  @override
  String get recipeExportTitle => 'Dışa aktarmaya hazırla';

  @override
  String get recipeExportBody =>
      'Düzenlemeyi inceledikten sonra çıktı biçimini ve boyutunu seçin.';

  @override
  String get presetsTitle => 'Düzenleyici Ön Ayarları';

  @override
  String get presetsEmptyTitle => 'Henüz ön ayar yok';

  @override
  String get presetsEmptySub =>
      'En sevdiğiniz işlem kombinasyonlarını kaydedin';

  @override
  String get presetsNew => 'Yeni Ön Ayar';

  @override
  String get presetsNameHint => 'Ön ayar adı';

  @override
  String presetsCount(int count) {
    return '$count işlem';
  }

  @override
  String get brandPrimaryColor => 'Ana Renk';

  @override
  String get brandSecondaryColor => 'İkincil Renk';

  @override
  String get brandSaved => 'Marka kaydedildi';

  @override
  String get brandUpload => 'Yükle';

  @override
  String get complianceReviewTitle => 'İnceleme Listesi';

  @override
  String get complianceGuidelinesOnly =>
      'Yalnızca yönergeler — hukuki sertifika değildir';

  @override
  String get complianceReviewBeforeUse => 'Ticari kullanımdan önce inceleyin';

  @override
  String get complianceItemOwnership =>
      'Kaynak görsele sahip olduğunuzu veya düzenleme hakkınız olduğunu doğrulayın.';

  @override
  String get complianceItemEdges =>
      'Kenarları, metni, logoları ve oluşturulan gölgeleri inceleyin.';

  @override
  String get complianceItemLicence =>
      'Seçilen modelin ve çıktının kullanımınıza uygun olduğunu doğrulayın.';

  @override
  String get complianceDisclaimer =>
      'Bu liste yol göstericidir, hukuki tavsiye değildir. Uygulama hakları, lisansları veya mevzuata uygunluğu belgelemez.';

  @override
  String get analyticsTitle => 'İstatistikler';

  @override
  String get analyticsTotalEvents => 'Toplam olay';

  @override
  String get analyticsEventTypes => 'Olay türleri';

  @override
  String get analyticsTopEvents => 'En sık olaylar';

  @override
  String get analyticsEmptyTitle => 'Henüz olay yok';

  @override
  String get analyticsEmptySub => 'Kullanım istatistikleri burada görünecek';

  @override
  String get roadmapTitle => 'Ürün Yol Haritası';

  @override
  String get roadmapComingSoon => 'Yakında';

  @override
  String get roadmapComingSoonSub =>
      'Gelecek sürümler için üzerinde çalıştığımız özellikler';

  @override
  String roadmapPhase(int count) {
    return 'Aşama $count';
  }

  @override
  String get roadmapPlanned => 'Planlandı';

  @override
  String get roadmapVirtualModelsTitle => 'Yapay Zekâ Sanal Modeller';

  @override
  String get roadmapVirtualModelsBody =>
      'Mankenin yerine yapay zekâ ile üretilmiş insan modeli koyun';

  @override
  String get roadmapImageToVideoTitle => 'Görselden Video';

  @override
  String get roadmapImageToVideoBody =>
      'Ürün fotoğrafını kısa videoya dönüştürün';

  @override
  String get roadmapColorChangeTitle => 'Ürün Rengini Değiştir';

  @override
  String get roadmapColorChangeBody =>
      'Yeniden çekim yapmadan ürün renklerini değiştirin';

  @override
  String get roadmapLifestyleTitle => 'Yaşam Tarzı Sahneleri';

  @override
  String get roadmapLifestyleBody =>
      'Ürünü ahşap, mermer ve daha fazlasının üzerine yerleştirin';

  @override
  String get roadmapAbTestingTitle => 'A/B Testi';

  @override
  String get roadmapAbTestingBody =>
      'İki görseli karşılaştırıp daha iyisini bulun';

  @override
  String get roadmapCompetitorTitle => 'Rakip Analizi';

  @override
  String get roadmapCompetitorBody =>
      'Görsellerinizin rakiplerle nasıl kıyaslandığını görün';

  @override
  String get roadmap3dTitle => '3D Ürün Görselleştirme';

  @override
  String get roadmap3dBody => 'Bir fotoğrafı 3D modele dönüştürün';

  @override
  String get roadmapArTitle => 'AR Önizleme';

  @override
  String get roadmapArBody => 'Ürünü gerçek bir mekânda önizleyin';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => 'Shopify veya WooCommerce ile bağlanın';

  @override
  String get roadmapCloudTitle => 'Bulut Eşitleme';

  @override
  String get roadmapCloudBody => 'Cihazlarınız arasında eşitleyin';

  @override
  String get voiceSearchHint => 'Ara... ör. \"bugünün arka planı\"';

  @override
  String voiceListeningWith(String text) {
    return 'Dinleniyor: \"$text\"';
  }

  @override
  String get voiceNoResults => 'Sonuç yok — başka bir arama deneyin';

  @override
  String get aiDescriptionTitle => 'Yapay Zekâ Açıklaması';

  @override
  String aiDescriptionError(String message) {
    return 'Hata: $message';
  }

  @override
  String get aiDescTitleLabel => 'Başlık';

  @override
  String get aiDescBodyLabel => 'Açıklama';

  @override
  String get aiDescTagsLabel => 'Etiketler';

  @override
  String get aiDescSwitchToEnglish => 'İngilizceye geç';

  @override
  String get aiDescSwitchToArabic => 'Arapçaya geç';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get favoritesTitle => 'Favoriler';

  @override
  String get favoritesEmptyTitle => 'Henüz favori yok';

  @override
  String get favoritesEmptySub =>
      'En iyi görsellerinizi kaydetmek için kalbe dokunun';

  @override
  String get voicePresetsEmptyTitle => 'Henüz ön ayar yok';

  @override
  String get voicePresetsEmptySub =>
      'Sık kullandığınız sesli komutları kaydedin';

  @override
  String get voicePresetsLoadDefaults => 'Varsayılanları Yükle';

  @override
  String get voicePresetNew => 'Yeni Ses Ön Ayarı';

  @override
  String get voicePresetPhrase => 'Sesli ifade';

  @override
  String get voicePresetPhraseHint => 'arka planı kaldır';

  @override
  String get voicePresetOperation => 'İşlem';

  @override
  String get voiceFeedbackSub => 'İşlemleri sesle onaylayın';

  @override
  String get voiceAutoSpeak => 'Sonuçları sesli oku';

  @override
  String get voiceAutoSpeakSub => 'Sonuçları yüksek sesle oku';

  @override
  String get voiceWakeWord => 'Uyandırma sözcüğü';

  @override
  String get voiceWakeWordSub => 'Yakında';

  @override
  String get voiceSectionFeatures => 'Özellikler';

  @override
  String get voiceSectionLanguage => 'Dil';

  @override
  String get voiceSectionSpeech => 'Konuşma';

  @override
  String get voiceSectionTest => 'Test';

  @override
  String get voiceSectionAvailable => 'Kullanılabilir Sesler';

  @override
  String get voiceTestText => 'Test metni';

  @override
  String get voiceTestHint => 'Okunacak bir şey yazın';

  @override
  String get tipsTitle => 'İpuçları';

  @override
  String get tipsGetStarted => 'Başla';

  @override
  String get tipsChatTitle => 'Görselinizle konuşun';

  @override
  String get tipsChatBody =>
      '\"arka planı kaldır\" veya \"gölge ekle\" yazın, gerisini yapay zekâ yapar.';

  @override
  String get tipsAnalysisTitle => 'Yapay zekâ iyileştirme önersin';

  @override
  String get tipsAnalysisBody =>
      'Bir görsel yükleyin; 5 öneriye kadar otomatik analiz edilir.';

  @override
  String get tipsVoiceTitle => 'Sesli komutları kullanın';

  @override
  String get tipsVoiceBody =>
      'Mikrofona dokunun ve komutunuzu 17 dilde söyleyin.';

  @override
  String get tipsBatchTitle => 'Tek seferde 100 görsel işleyin';

  @override
  String get tipsBatchBody =>
      'Otomatik arka plan kaldırma ile çok sayıda görseli tek seferde işleyin.';

  @override
  String get tipsBrandTitle => 'Markanızı kaydedin';

  @override
  String get tipsBrandBody =>
      'Logonuzu, renklerinizi ve yazı tiplerinizi her dışa aktarıma uygulayın.';

  @override
  String get tipsComplianceTitle => 'Pazar yeri uyumluluğunu denetleyin';

  @override
  String get tipsComplianceBody =>
      'Görselinizi Amazon, Etsy ve Shopify gereksinimlerine göre denetleyin.';

  @override
  String get tipsModelsTitle => 'Yapay zekâ modellerini indirin';

  @override
  String get tipsModelsBody =>
      'Arka plan kaldırmadan metin tanımaya kadar ihtiyacınız olan paketleri kurun.';

  @override
  String get tipsPrivacyTitle => 'Fotoğraflarınız gizli kalır';

  @override
  String get tipsPrivacyBody =>
      'Tüm işleme cihazınızda yapılır. Hiçbir şey yüklenmez.';

  @override
  String get supportTitle => 'Destek';

  @override
  String get supportBeforeTitle => 'Destekle iletişime geçmeden önce';

  @override
  String get supportBeforeBody =>
      'Uygulama sürümünü, Android sürümünü, cihaz modelini, yaptığınız işlemi ve sorunun daha küçük bir görselde sürüp sürmediğini not edin.';

  @override
  String get supportPrivacyTitle => 'Gizlilik notu';

  @override
  String get supportPrivacyBody =>
      'Gizlilik sonuçlarını değerlendirmeden destek talebine ürün görseli veya satın alma jetonu eklemeyin.';

  @override
  String get faqTitle => 'Sık Sorulan Sorular';

  @override
  String get faqWhereTitle => 'Görseller nerede işlenir?';

  @override
  String get faqWhereBody =>
      'Yerel düzenleme işlemleri cihazda çalışır. Yerel akış görsel yüklemez.';

  @override
  String get faqFreeTitle => 'Ücretsiz planda neler var?';

  @override
  String faqFreeBody(int count) {
    return 'Ücretsiz, iki Pro özel aracı hariç tüm araçları UTC ayında $count görsele kadar filigranla sunar.';
  }

  @override
  String get faqRestoreTitle => '\"Satın alımları geri yükle\" ne yapar?';

  @override
  String get faqRestoreBody =>
      'Geri yükle, Google Play’den uygun abonelik veya ömür boyu satın alma olaylarını yeniden göndermesini ister. Tüketilebilir krediler geri yüklenmez.';

  @override
  String get legalTitle => 'Gizlilik ve Koşullar';

  @override
  String get legalPrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio, yerel yapay zekâ özelliklerini kullandığınızda seçtiğiniz ürün görsellerini cihazın kendisinde işler. Yerel düzenleme akışı görsel yüklemez. Model indirmeleri yapılandırılmış model deposunu kullanır.';

  @override
  String legalPublicPolicy(String url) {
    return 'Genel politika: $url';
  }

  @override
  String get legalTerms => 'Kullanım Koşulları';

  @override
  String get legalTermsBody =>
      'Düzenlediğiniz ve dışa aktardığınız görsellerden siz sorumlusunuz. Yapay zekâ sonuçları düzenleme yardımıdır ve ticari kullanımdan önce incelenmelidir. Satın alımlar etkinleştirildiğinde faturalama ve mağaza koşulları geçerlidir.';

  @override
  String get legalRetentionTitle => 'Veri saklama';

  @override
  String get legalRetentionBody =>
      'Seçilen görseller ve yerel yapay zekâ çıktıları, açıkça paylaşmadığınız veya dışa aktarmadığınız sürece cihazda kalır. Kalıcı ayarlar ve sınırlı yerel Geçmiş, sürümlenmiş üst verilerle cihazda saklanır. Bir Geçmiş öğesini silmek, dosya hâlâ mevcutsa kayıtlı çıktısını da siler; Geçmişi temizlemek kayıtlı çıktıları kaldırır. İşletim sistemi önbellek dosyalarını da silebilir.';

  @override
  String get legalOpenPolicy => 'Genel gizlilik politikasını aç';

  @override
  String get updateTitle => 'Güncellemeleri Denetle';

  @override
  String get updateChecking => 'Güncellemeler denetleniyor...';

  @override
  String get updateAvailable => 'Güncelleme var!';

  @override
  String get updateUpToDate => 'Güncelsiniz';

  @override
  String updateAvailableBody(String latest, String current) {
    return '$latest sürümü mevcut. Geçerli: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Geçerli sürüm: $current';
  }

  @override
  String get updateNow => 'Şimdi Güncelle';

  @override
  String get updateCheckAgain => 'Yeniden Denetle';

  @override
  String get feedbackTitle => 'Geri Bildirim Gönder';

  @override
  String get feedbackIntro => 'Geri bildiriminiz gelişmemize yardımcı olur';

  @override
  String get feedbackCategory => 'Kategori';

  @override
  String get feedbackBug => 'Hata Bildirimi';

  @override
  String get feedbackSuggestion => 'Özellik Önerisi';

  @override
  String get feedbackUi => 'Arayüz Geri Bildirimi';

  @override
  String get feedbackPerformance => 'Performans Sorunu';

  @override
  String get feedbackOther => 'Diğer';

  @override
  String get feedbackRate => 'Deneyiminizi puanlayın';

  @override
  String get feedbackMessage => 'Mesajınız';

  @override
  String get feedbackMessageHint => 'Geri bildiriminizi ayrıntılı yazın...';

  @override
  String get feedbackEmail => 'E-posta (isteğe bağlı)';

  @override
  String get feedbackEmailHint => 'siz@ornek.com';

  @override
  String get feedbackSubmit => 'Gönder';

  @override
  String get feedbackEmptyMessage => 'Lütfen geri bildiriminizi yazın';

  @override
  String get feedbackThanks => 'Geri bildiriminiz için teşekkürler!';

  @override
  String get referralTitle => 'Arkadaşlarınızı Davet Edin';

  @override
  String get referralYourCode => 'Kişisel kodunuz';

  @override
  String get referralShare => 'Paylaş';

  @override
  String referralSuccesses(int count) {
    return 'Başarılı davetler: $count';
  }

  @override
  String get referralApply => 'Uygula';

  @override
  String referralShareMessage(String link) {
    return 'ProductChat Studio’yu deneyin! $link';
  }

  @override
  String get marketplaceTitle => 'Pazar Yeri Entegrasyonu';

  @override
  String get marketplaceStoreUrl => 'Mağaza URL’si';

  @override
  String get marketplaceAccessToken => 'Erişim Jetonu';

  @override
  String get marketplaceConsumerKey => 'Tüketici Anahtarı';

  @override
  String get marketplaceConsumerSecret => 'Tüketici Gizli Anahtarı';

  @override
  String get marketplaceConnect => 'Bağlan';

  @override
  String get marketplaceDisconnect => 'Bağlantıyı Kes';

  @override
  String marketplaceConnected(String name) {
    return '$name bağlandı';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Kod uygulandı. $count kredi eklendi.';
  }

  @override
  String get referralStatusInvalid => 'Bu kod geçerli değil.';

  @override
  String get referralStatusAlreadyUsed => 'Bu kodu zaten kullandınız.';

  @override
  String get referralStatusOwnCode => 'Bu sizin kendi kodunuz.';

  @override
  String get referralStatusLimitReached => 'Davet sınırına ulaştınız.';

  @override
  String get marketplaceConnectedState => 'Bağlı';

  @override
  String get marketplaceNotConnected => 'Bağlı değil';

  @override
  String get marketplaceNote => 'Not';

  @override
  String get marketplaceNoteBody =>
      'Bağlandıktan sonra görselleri doğrudan düzenleyiciden yükleyebilirsiniz. Tüm kimlik bilgileri yalnızca cihazınızda yerel olarak saklanır.';

  @override
  String get marketplaceSave => 'Kaydet';

  @override
  String get permPhotoTitle => 'Fotoğraf erişimi';

  @override
  String get permPhotoBody =>
      'ProductChat Studio, düzenlemek üzere ürün görseli seçebilmeniz için fotoğraflarınıza erişmesi gerekir. Bu izni daha sonra Android Ayarları’ndan değiştirebilirsiniz.';

  @override
  String get permNotNow => 'Şimdi değil';

  @override
  String get permContinue => 'Devam';

  @override
  String get permDisabledTitle => 'Fotoğraf erişimi kapalı';

  @override
  String get permDisabledBody =>
      'Ürün görselleri seçmek için Android Ayarları’nda Fotoğraflar iznini açın.';

  @override
  String get permOpenSettings => 'Ayarları aç';

  @override
  String get smartStepRemoveBg => 'Arka plan kaldırılıyor';

  @override
  String get smartStepReplaceBg => 'Arka plan değiştiriliyor';

  @override
  String get smartStepInpaint => 'Maskelenen alan dolduruluyor';

  @override
  String get smartStepRelight => 'Aydınlatma düzeltiliyor';

  @override
  String get smartStepShadow => 'Ürün gölgesi oluşturuluyor';

  @override
  String get smartStepCrop => 'Ürün çerçeveleniyor';

  @override
  String get smartStepEnhance => 'Ayrıntılar iyileştiriliyor';

  @override
  String get smartStepFidelity => 'Ürünün aynı göründüğü denetleniyor';

  @override
  String get smartStepCompliance => 'Pazar yeri gereksinimleri denetleniyor';

  @override
  String get smartStepExport => 'Sonuç dışa aktarılıyor';

  @override
  String get smartErrCancelled => 'İşlem iptal edildi.';

  @override
  String get smartErrNoInput => 'Görsel açılamadı. Yeniden seçin.';

  @override
  String get smartErrAnalysis => 'Görsel analiz edilemedi.';

  @override
  String get smartErrFidelity =>
      'Sonuç ürünü fazla değiştirdiği için kaydedilmedi. Daha küçük bir düzenleme deneyin.';

  @override
  String get smartErrExport => 'Dışa aktarma bir dosya oluşturmadı.';

  @override
  String smartErrStep(String step) {
    return 'İşlemin bir adımı başarısız oldu: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Renk %$percent kaydı';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Ürün dış hattı %$percent değişti';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Ürün oranları %$percent değişti';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Kenar ayrıntısı %$percent değişti';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Aydınlatma %$percent kaydı';
  }

  @override
  String get fidelityDecode => 'Düzenlenen görsel okunamadı.';

  @override
  String get fidelityFailed => 'Ürün denetimi çalıştırılamadı.';

  @override
  String get fidelityOk => 'Ürün değişmemiş görünüyor.';

  @override
  String get fidelityChangedTitle => 'Düzenleme ürünü değiştirdi';

  @override
  String get complianceIssueDecode => 'Görsel okunamadı.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Geçerli $width×$height. En az ${minSize}px gerekir.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Önerilen: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare => 'Kare (1:1) görsel tercih edilir.';

  @override
  String get complianceIssueBgNotWhite =>
      'Arka plan saf beyaz (255,255,255) değil.';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Ürün %$percent dolduruyor. Amazon %$required+ ister.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Dosya $mb MB. $limit MB altı önerilir.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return '$expected beklendi, $got alındı.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'PNG’de saydam alanlar var; beyaz arka plan buna izin vermez.';

  @override
  String complianceFixResize(int size) {
    return '$size×$size olarak yeniden boyutlandır';
  }

  @override
  String complianceFixUpscale(int size) {
    return '$size×$size olarak büyüt';
  }

  @override
  String get complianceFixCropSquare => 'Kare olarak kırp';

  @override
  String get complianceFixReplaceBg => 'Arka planı kaldır veya değiştir';

  @override
  String get complianceFixCropCloser => 'Daha yakın kırp veya ürünü büyüt';

  @override
  String get complianceFixCompress => 'Görseli sıkıştır';

  @override
  String complianceFixReformat(String format) {
    return '$format olarak dışa aktar';
  }

  @override
  String get complianceFixFlattenWhite => 'Beyaz arka plana düzleştir';

  @override
  String get fidelityTitle => 'Ürün denetimi';

  @override
  String get fidelityShowDetails => 'Ayrıntıları göster';

  @override
  String complianceNeedsWork(String platform) {
    return '$platform için düzeltilecekler var';
  }

  @override
  String get compareTitle => 'Karşılaştır';

  @override
  String get filtersTitle => 'Filtreler';

  @override
  String get filtersIntensity => 'Yoğunluk';

  @override
  String get actionRemoveText => 'Metni sil';

  @override
  String get actionSearchableExport => 'Aranabilir görsel';

  @override
  String get homeSectionClean => 'Kes ve temizle';

  @override
  String get homeSectionLight => 'Işık ve biçim';

  @override
  String get homeSectionDetail => 'Ayrıntı ve keskinlik';

  @override
  String get homeSectionText => 'Metin ve denetim';

  @override
  String get actionPortraitCutout => 'Kişiyi kes';

  @override
  String get actionBeautyLight => 'Yüz ışığı';

  @override
  String get actionTapToSelect => 'Seçmek için dokun';

  @override
  String get tapToSelectHint =>
      'Korumak istediğiniz nesneye dokunun. Yalnızca dokunduğunuz kısım kesilir.';

  @override
  String get actionReplaceBg => 'Arka planı değiştir';

  @override
  String get backdropWhite => 'Beyaz';

  @override
  String get backdropLightGrey => 'Açık gri';

  @override
  String get backdropWarmGrey => 'Sıcak gri';

  @override
  String get backdropCream => 'Krem';

  @override
  String get backdropCharcoal => 'Antrasit';

  @override
  String get backdropContactShadow => 'Temas gölgesi';

  @override
  String get backdropContactShadowHint =>
      'Ürünü bir yüzeyin üzerinde duruyormuş gibi gösterir';

  @override
  String get actionPublish => 'Satışa hazırla';

  @override
  String get publishChoosePlatform => 'Hangi pazaryerinde listeliyorsunuz?';

  @override
  String get publishPrepare => 'Görseli hazırla';

  @override
  String get publishWorking => 'Hazırlanıyor…';

  @override
  String publishRuleSize(int size) {
    return 'Uzun kenarda en az ${size}px';
  }

  @override
  String get publishRuleSquare => 'Kare (1:1) tercih edilir';

  @override
  String get publishRuleAnyShape => 'Her şekil kabul edilir';

  @override
  String publishRuleBackground(String hex) {
    return 'Arka plan $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return '$limit MB altında';
  }

  @override
  String get publishOpenInEditor => 'Düzenleyicide aç';

  @override
  String get actionExtend => 'Tuvali genişlet';

  @override
  String get extendSquare => 'Kare';

  @override
  String get extendPortrait45 => 'Dikey 4:5';

  @override
  String get extendStory => 'Hikâye 9:16';

  @override
  String get extendWide => 'Geniş 16:9';

  @override
  String get extendChooseShape => 'İhtiyacın olan şekli seç';

  @override
  String extendGenerated(int percent) {
    return 'Sonucun %$percent kadarı üretildi';
  }

  @override
  String get extendAlreadyThisShape => 'Bu fotoğraf zaten bu şekilde';

  @override
  String extendSize(int width, int height) {
    return 'Sonuç: $width × $height';
  }

  @override
  String get obSkip => 'Atla';

  @override
  String get obNext => 'İleri';

  @override
  String get obBack => 'Geri';

  @override
  String get obStart => 'Başla';

  @override
  String get obP1Title => 'Ürün fotoğrafların, hakkıyla';

  @override
  String get obP1Body =>
      'Tek uygulamada yirmi araç: ürünü kes, arka planı temizle, ışığı düzelt, etiketi oku veya pazaryeri için boyutlandır — tasarım bilgisi olmadan.';

  @override
  String get obP2Title => 'Fotoğraf seç, sonra bir araca dokun';

  @override
  String get obP2Body =>
      'Ana ekrandan başla. Her düğme tek bir iş yapar, sonucu gösterir ve orijinali korur; böylece karşılaştırıp geri alabilirsin.';

  @override
  String get obP3Title => 'İnternet olmadan çalışır';

  @override
  String get obP3Body =>
      'Yapay zekâ modelleri bu telefonda çalışır. Tek seferlik indirmeden sonra uçakta, dükkânın bodrumunda, her yerde düzenleme yapılır; sinyal gidince iş durmaz.';

  @override
  String get obP4Title => 'Filtre değil, gerçek sonuç';

  @override
  String get obP4Body =>
      'Kesme işini segmentasyon modeli yapar, arka plan bulanıklığı gerçek derinliği izler ve fotoğraflar detay geri kazanılarak büyütülür. Burada hiçbir şey renk katmanı değil.';

  @override
  String get obP5Title => 'Fotoğrafların telefondan asla çıkmaz';

  @override
  String get obP5Body =>
      'Hesap yok, yükleme yok, sunucu yok. Görsellerini veya verilerini toplamıyor, saklamıyor, satmıyoruz. Her şey bu cihazda kalır ve uygulama verisini temizleyince silinir.';

  @override
  String get obPrivB1 => 'Hiçbir görsel bu cihazdan çıkmaz';

  @override
  String get obPrivB2 => 'Hesap ve giriş gerekmez';

  @override
  String get obPrivB3 => 'Verilerini satmıyor veya paylaşmıyoruz';

  @override
  String get obPrivB4 => 'Her şeyi istediğin zaman silebilirsin';

  @override
  String get obPrivReadFull => 'Gizlilik politikasının tamamını oku';

  @override
  String settingsFreeTierSub(int count) {
    return 'Tüm araçlar, ayda $count görsel.';
  }

  @override
  String get chatNeedImage => 'Önce bir görsel yükleyin';

  @override
  String get chatQuotaExhausted => 'Aylık ücretsiz kota doldu. Devam etmek için Pro’ya geçin.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Bu düzenleme $cost kredi gerektiriyor. Elinizde $have var.';
  }

  @override
  String chatDoneIn(int ms) {
    return '$ms ms içinde tamamlandı';
  }

  @override
  String get chatEditFailed => 'Bu düzenleme tamamlanamadı.';

  @override
  String get chatConversationUnsupported => 'Sohbetle düzenleme çevrimdışı kullanılamaz. Yerel düzenleyici araçlarını kullanın.';

  @override
  String get chatMaskRequired => 'Önce değiştirmek istediğiniz alanı işaretleyin.';

  @override
  String get chatBatchUnsupported => 'Toplu düzenleme burada kullanılamaz. Menüden Toplu\'yu açın.';
}
