// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'AI percakapan untuk foto produk';

  @override
  String get navHome => 'Beranda';

  @override
  String get navChat => 'Obrolan';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Batch';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get actionRemoveBg => 'Hapus latar';

  @override
  String get actionEnhance => 'Tingkatkan';

  @override
  String get actionShadow => 'Bayangan';

  @override
  String get actionRecipes => 'Resep';

  @override
  String get actionCheck => 'Periksa';

  @override
  String get actionRelight => 'Pencahayaan';

  @override
  String get actionWhiteBalance => 'Keseimbangan putih';

  @override
  String get actionFaceBrighten => 'Cerahkan wajah';

  @override
  String get actionInpaint => 'Hapus objek';

  @override
  String get actionExport => 'Ekspor';

  @override
  String get actionPortraitBlur => 'Blur potret';

  @override
  String get actionDeblur => 'Pertajam';

  @override
  String get actionLowLight => 'Cahaya redup';

  @override
  String get actionUpscaleFaithful => 'Perbesar akurat';

  @override
  String get actionUpscaleCrisp => 'Perbesar tajam';

  @override
  String get actionModelPacks => 'Paket model';

  @override
  String get homePickHint => 'Pilih foto dan aksi akan dijalankan padanya.';

  @override
  String get homeWorking => 'Memproses…';

  @override
  String get homeWelcome => 'Selamat datang';

  @override
  String get homeQuickActions => 'Aksi cepat';

  @override
  String get homeRecent => 'Terbaru';

  @override
  String get homeSeeAll => 'Lihat semua';

  @override
  String get homeRemoveBg => 'Hapus latar';

  @override
  String get homeEnhance => 'Tingkatkan';

  @override
  String get homeShadow => 'Bayangan';

  @override
  String get emptyChat => 'Unggah foto produk untuk memulai';

  @override
  String get emptyChatHint => 'Atau ketik perintah Anda langsung';

  @override
  String get uploadImage => 'Unggah gambar';

  @override
  String get takePhoto => 'Ambil foto';

  @override
  String get fromGallery => 'Dari galeri';

  @override
  String get voiceInput => 'Input suara';

  @override
  String get send => 'Kirim';

  @override
  String get typeMessage => 'Ketik perintah Anda...';

  @override
  String get chatStudioTitle => 'Studio obrolan';

  @override
  String get chatStudioWelcome =>
      'Selamat datang! Unggah gambar dan ketik perintah Anda.';

  @override
  String get chatStudioType => 'Ketik perintah Anda...';

  @override
  String get processing => 'Memproses...';

  @override
  String get done => 'Selesai!';

  @override
  String get success => 'Berhasil';

  @override
  String get error => 'Kesalahan';

  @override
  String get loading => 'Memuat...';

  @override
  String get retry => 'Coba lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Terapkan';

  @override
  String get clear => 'Bersihkan';

  @override
  String get undo => 'Batalkan';

  @override
  String get redo => 'Ulangi';

  @override
  String get close => 'Tutup';

  @override
  String get back => 'Kembali';

  @override
  String get next => 'Berikutnya';

  @override
  String get skip => 'Lewati';

  @override
  String get start => 'Mulai';

  @override
  String get outOfCredits => 'Kredit habis. Ketuk untuk meningkatkan.';

  @override
  String get featureProOnly =>
      'Fitur ini memerlukan Pro. Ketuk untuk meningkatkan.';

  @override
  String get featureDisabled => 'Fitur ini sedang dikembangkan';

  @override
  String get modelNotReady => 'Model tidak dimuat. Unduh dari Pengaturan.';

  @override
  String get downloadModel => 'Unduh model';

  @override
  String get creditsRefunded => 'Kredit dikembalikan';

  @override
  String get voiceTitle => 'Perintah suara';

  @override
  String get voiceStart => 'Mulai mendengarkan';

  @override
  String get voiceStop => 'Berhenti mendengarkan';

  @override
  String get voiceSpeak => 'Bicara';

  @override
  String get voiceStopSpeak => 'Berhenti bicara';

  @override
  String get voiceListening => 'Mendengarkan...';

  @override
  String get voiceError => 'Kesalahan suara';

  @override
  String get voiceSettings => 'Pengaturan suara';

  @override
  String get voiceFeedback => 'Umpan balik suara';

  @override
  String get voiceLanguage => 'Bahasa suara';

  @override
  String get voiceSpeed => 'Kecepatan bicara';

  @override
  String get voicePitch => 'Nada';

  @override
  String get voicePresets => 'Preset suara';

  @override
  String get voiceSearch => 'Pencarian suara';

  @override
  String get modelsTitle => 'Model AI';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready dari $total siap';
  }

  @override
  String get modelsDownloadHint => 'Unduh hanya yang Anda butuhkan';

  @override
  String get modelsDownload => 'Unduh';

  @override
  String get modelsCancel => 'Batal';

  @override
  String get modelsDelete => 'Hapus';

  @override
  String get modelsReady => 'Siap';

  @override
  String get modelsFailed => 'Gagal';

  @override
  String get modelsDownloading => 'Mengunduh...';

  @override
  String get modelsVerifying => 'Memverifikasi...';

  @override
  String get maskPainterTitle => 'Gambar topeng';

  @override
  String get maskPainterApply => 'Terapkan';

  @override
  String get maskPainterClear => 'Bersihkan';

  @override
  String get maskPainterUndo => 'Batalkan';

  @override
  String get maskPainterBrushSize => 'Ukuran kuas';

  @override
  String get settingsAccount => 'Akun';

  @override
  String get settingsPro => 'Tingkatkan ke Pro';

  @override
  String get settingsProSub => 'Mulai \$4.99/bulan';

  @override
  String get settingsCredits => 'Beli kredit';

  @override
  String get settingsCreditsSub => 'Tambahkan kredit ke akun Anda';

  @override
  String get settingsModels => 'Model AI';

  @override
  String get settingsModelsSub => 'Unduh/hapus model';

  @override
  String get settingsBrand => 'Identitas merek';

  @override
  String get settingsBrandColor => 'Warna merek';

  @override
  String get settingsBrandFont => 'Font pilihan';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Gelap';

  @override
  String get settingsThemeLight => 'Terang';

  @override
  String get settingsThemeAuto => 'Otomatis';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsSound => 'Efek suara';

  @override
  String get settingsHaptics => 'Getaran';

  @override
  String get settingsGeneral => 'Umum';

  @override
  String get settingsClearCache => 'Bersihkan cache';

  @override
  String get settingsClearHistory => 'Hapus riwayat';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsSupport => 'Dukungan';

  @override
  String get settingsFAQ => 'FAQ';

  @override
  String get settingsContact => 'Hubungi kami';

  @override
  String get settingsRate => 'Beri nilai aplikasi';

  @override
  String get settingsShare => 'Bagikan aplikasi';

  @override
  String get settingsPrivacy => 'Kebijakan privasi';

  @override
  String get settingsTerms => 'Ketentuan layanan';

  @override
  String get settingsDeveloper => 'Opsi pengembang';

  @override
  String get settingsMarketplace => 'Integrasi marketplace';

  @override
  String get settingsFavorites => 'Favorit';

  @override
  String get settingsFeedback => 'Kirim masukan';

  @override
  String get settingsUpdate => 'Periksa pembaruan';

  @override
  String get settingsAnalytics => 'Statistik';

  @override
  String get settingsRoadmap => 'Peta jalan';

  @override
  String get billingTitle => 'Tingkatkan';

  @override
  String get billingUnlock => 'Buka semuanya';

  @override
  String get billingSubtitle =>
      'Gambar tak terbatas • Semua model • Tanpa tanda air';

  @override
  String get billingLifetime => 'Seumur hidup';

  @override
  String get billingLifetimeDesc => 'Pembayaran sekali, milik Anda selamanya';

  @override
  String get billingMonthly => 'Pro bulanan';

  @override
  String get billingYearly => 'Pro tahunan';

  @override
  String get billingYearlySave => 'Hemat 50%';

  @override
  String get billingCredits => 'Kredit';

  @override
  String get billingRestore => 'Pulihkan pembelian';

  @override
  String get billingTrial => 'Coba Pro gratis 7 hari';

  @override
  String get billingTrialSub => 'Tanpa kartu kredit';

  @override
  String get billingStart => 'Mulai';

  @override
  String get billingPromoCode => 'Punya kode promo?';

  @override
  String get billingSubscription => 'Status langganan';

  @override
  String get billingPaymentHistory => 'Riwayat pembayaran';

  @override
  String get billingNoPayments => 'Belum ada pembayaran';

  @override
  String get billingCancel => 'Batalkan langganan';

  @override
  String get batchTitle => 'Pemrosesan batch';

  @override
  String get batchSelect => 'Pilih';

  @override
  String get batchProcess => 'Proses semua';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total diproses';
  }

  @override
  String get batchProOnly => 'Pemrosesan batch adalah Pro';

  @override
  String get complianceTitle => 'Pemeriksaan kepatuhan';

  @override
  String get complianceSelectPlatform => 'Pilih platform';

  @override
  String get complianceCheck => 'Periksa';

  @override
  String compliancePassed(String platform) {
    return 'Siap untuk $platform';
  }

  @override
  String get complianceIssues => 'Masalah ditemukan';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get historyEmpty => 'Belum ada riwayat';

  @override
  String get historyEmptySub => 'Hasil edit Anda akan muncul di sini';

  @override
  String get brandTitle => 'Identitas merek';

  @override
  String get brandLogo => 'Logo Anda';

  @override
  String get brandColor => 'Warna merek';

  @override
  String get brandFont => 'Font';

  @override
  String get brandTagline => 'Tagline (opsional)';

  @override
  String get brandWatermark => 'Tampilkan tanda air';

  @override
  String get brandPreview => 'Pratinjau';

  @override
  String get brandSave => 'Simpan merek';

  @override
  String get errorNetwork => 'Tidak ada koneksi internet';

  @override
  String get errorGeneric => 'Terjadi kesalahan';

  @override
  String get errorDecode => 'Gagal mendekode gambar';

  @override
  String get errorModelMissing => 'Model tidak diunduh';

  @override
  String get errorPermissionDenied => 'Izin ditolak';

  @override
  String get errorStorageFull => 'Penyimpanan penuh';

  @override
  String get confirmDelete => 'Hapus?';

  @override
  String get confirmDeleteMessage => 'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get confirmClear => 'Bersihkan?';

  @override
  String get confirmClearMessage => 'Semua item akan dihapus.';

  @override
  String get actionText => 'Teks';

  @override
  String get actionLayers => 'Lapisan';

  @override
  String get actionStraighten => 'Luruskan';

  @override
  String get actionFixAngle => 'Perbaiki sudut';

  @override
  String get actionQuality => 'Kualitas';

  @override
  String get actionAutoFrame => 'Bingkai otomatis';

  @override
  String get actionReadLabel => 'Baca label';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Atur ulang';

  @override
  String get editorDone => 'Selesai';

  @override
  String get editorNoImage => 'Unggah gambar dari chat dulu';

  @override
  String get editorNoText => 'Tidak ada teks di gambar ini.';

  @override
  String get editorExportFailed => 'Ekspor gagal. Coba lagi.';

  @override
  String get editorExported => 'Diekspor';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsTierLifetime => 'Lifetime aktif';

  @override
  String get settingsTierPro => 'Pro aktif';

  @override
  String get settingsTierFree => 'Gratis';

  @override
  String get settingsTierLifetimeSub => 'Lisensi lokal permanen.';

  @override
  String get settingsRestorePurchases => 'Pulihkan pembelian';

  @override
  String get settingsViewPlans => 'Lihat paket Pro dan Lifetime';

  @override
  String get settingsSubscriptionStatus => 'Status langganan';

  @override
  String get settingsManagePlan => 'Kelola paket Anda';

  @override
  String get settingsPromoCode => 'Kode promo';

  @override
  String get settingsRedeemCode => 'Tukarkan kode';

  @override
  String get settingsLocalUsage => 'Statistik penggunaan lokal';

  @override
  String get settingsInviteFriends => 'Undang teman';

  @override
  String get settingsEarnCredits => 'Dapatkan kredit lewat referal';

  @override
  String get settingsSeeUpcoming => 'Lihat fitur mendatang';

  @override
  String get settingsBatchProcessing => 'Pemrosesan batch';

  @override
  String get settingsModelsAndCapabilities => 'Model dan kemampuan';

  @override
  String get settingsPrivacyAndTerms => 'Privasi dan ketentuan';

  @override
  String get settingsReviewChecklist => 'Daftar periksa';

  @override
  String get settingsGettingStarted => 'Memulai';

  @override
  String get settingsAboutSub => 'Versi, tautan, kredit';

  @override
  String get settingsGetLatest => 'Dapatkan versi terbaru';

  @override
  String get settingsYourSavedImages => 'Gambar tersimpan Anda';

  @override
  String get settingsHelpUsImprove => 'Bantu kami berkembang';

  @override
  String get settingsEditorPresets => 'Preset editor';

  @override
  String get settingsSaveCombinations => 'Simpan kombinasi operasi';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Suara dan audio';

  @override
  String get settingsVoiceSettings => 'Pengaturan suara';

  @override
  String get settingsLanguageSpeedPitch => 'Bahasa, kecepatan, nada';

  @override
  String get settingsVoicePresets => 'Preset suara';

  @override
  String get settingsSavedVoiceCommands => 'Perintah suara tersimpan';

  @override
  String get settingsVoiceSearch => 'Pencarian suara';

  @override
  String get settingsSearchByVoice => 'Cari riwayat lewat suara';

  @override
  String get settingsConfigureLocally => 'Atur secara lokal';

  @override
  String get settingsProRequired => 'Perlu Pro atau Lifetime';

  @override
  String get settingsFullHistory => 'Riwayat sunting lengkap';

  @override
  String get settingsLatestFive => '5 suntingan terakhir';

  @override
  String get settingsUpTo100 => 'Hingga 100 gambar';

  @override
  String get settingsManagedByPlay => 'dikelola Google Play';

  @override
  String get chatSelectImage => 'Pilih gambar produk';

  @override
  String get chatChangeImage => 'Ganti gambar';

  @override
  String get chatSmartSuggestions => 'Saran pintar';

  @override
  String get chatProEnabled => 'Pro aktif';

  @override
  String get chatProEnabledSub => 'Semua operasi lokal tersedia aktif.';

  @override
  String chatFreeSub(int count) {
    return 'Semua alat, $count foto per bulan • tanda air';
  }

  @override
  String get chatRemoveBg => 'Hapus latar';

  @override
  String get chatSmartProductPhoto => 'Foto produk pintar';

  @override
  String get chatOpenEditor => 'Buka editor';

  @override
  String get chatSelectToBegin => 'Pilih gambar produk untuk mulai';

  @override
  String get homeNoProjects => 'Belum ada proyek';

  @override
  String get homeCreateFirst => 'Buat foto produk pertama Anda';

  @override
  String get homeWelcomeBack => 'Selamat datang';

  @override
  String get chatRemoveBgHint => 'Hapus latar foto ini';

  @override
  String get chatSmartPhotoHint => 'Buat foto produk pintar di perangkat ini';

  @override
  String get chatBgFailed => 'Gagal menghapus latar.';

  @override
  String get chatSmartFailed => 'Foto produk pintar gagal.';

  @override
  String get chatPickFailed => 'Gagal membuka gambar itu.';

  @override
  String get suggestDarkTitle => 'Gambar terlalu gelap';

  @override
  String get suggestDarkBody => 'Kecerahan rendah. Perbaiki pencahayaan?';

  @override
  String get suggestBrightTitle => 'Gambar terlalu terang';

  @override
  String get suggestBrightBody => 'Terlalu terang. Kurangi sorotan?';

  @override
  String get suggestLowResTitle => 'Resolusi rendah';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Perbesar gambar?';
  }

  @override
  String get suggestBusyBgTitle => 'Latar terlalu ramai';

  @override
  String get suggestBusyBgBody => 'Hapus latar agar lebih bersih?';

  @override
  String get suggestFlatBgTitle => 'Latar polos';

  @override
  String get suggestFlatBgBody => 'Potongan bersih tersedia untuk foto ini';

  @override
  String get suggestNoShadowTitle => 'Tanpa bayangan';

  @override
  String get suggestNoShadowBody => 'Tambahkan bayangan nyata untuk kedalaman?';

  @override
  String get suggestSmallTitle => 'Produk terlihat kecil';

  @override
  String suggestSmallBody(String percent) {
    return 'Produk mengisi $percent% bingkai. Pangkas lebih dekat?';
  }

  @override
  String get suggestAspectTitle => 'Tidak persegi';

  @override
  String get suggestAspectBody => 'Marketplace lebih suka 1:1';

  @override
  String get splashTagline => 'AI di perangkat untuk foto produk';

  @override
  String get batchUnderDevelopment => 'Pemrosesan batch belum tersedia';

  @override
  String get batchEnabled => 'Batch aktif';

  @override
  String get batchRequiresPro => 'Batch memerlukan Pro atau Lifetime';

  @override
  String get batchUpTo100 => 'Hingga 100 gambar per operasi.';

  @override
  String get batchChooseOperation => 'Pilih operasi';

  @override
  String get batchSameOperation =>
      'Operasi lokal yang sama diterapkan ke setiap gambar.';

  @override
  String get batchSelectImages => 'Pilih gambar';

  @override
  String batchRetryFailed(int count) {
    return 'Coba lagi yang gagal ($count)';
  }

  @override
  String get batchRetryItem => 'Coba lagi gambar ini';

  @override
  String get batchPause => 'Jeda';

  @override
  String get batchResume => 'Lanjutkan';

  @override
  String get batchAddShadow => 'Tambah bayangan';

  @override
  String get paywallTitle => 'Buka ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Kredit tersedia';

  @override
  String get paywallFreeMonthly => 'Gambar gratis per bulan';

  @override
  String get paywallFreeAnyTool => 'Semua alat, dengan tanda air';

  @override
  String get paywallTrialTitle => 'Coba Pro gratis 7 hari';

  @override
  String get paywallTrialSub => 'Tanpa kartu kredit';

  @override
  String get paywallStart => 'Mulai';

  @override
  String get paywallHavePromo => 'Punya kode promo?';

  @override
  String get paywallSectionLifetime => 'Seumur hidup';

  @override
  String get paywallSectionSubscriptions => 'Langganan';

  @override
  String get paywallSectionCredits => 'Kredit';

  @override
  String get paywallNotConfigured => 'Produk belum tersedia di Google Play.';

  @override
  String get paywallRetryPlay => 'Coba lagi koneksi Google Play';

  @override
  String get paywallFinePrint =>
      'Harga Google Play ditampilkan bila tersedia. Kredit tidak ditambahkan untuk pembelian tertunda, gagal, atau dipulihkan. Akses Pro memerlukan hak yang terverifikasi.';

  @override
  String get paywallLifetimeTitle => 'Pro seumur hidup';

  @override
  String get paywallLifetimeSub => 'Semua fitur Pro, selamanya';

  @override
  String paywallSubTitle(String name) {
    return '$name — langganan Pro';
  }

  @override
  String get paywallSubSub => 'Akses Pro; diverifikasi terpisah';

  @override
  String paywallCreditsCount(int count) {
    return '$count kredit';
  }

  @override
  String get modelsPrivacy =>
      'Peningkatan berjalan di ponsel ini. Tidak ada yang diunggah.';

  @override
  String get modelsAllOffline => 'Semua fitur tersedia offline';

  @override
  String modelsMbLeft(int mb) {
    return '$mb MB tersisa · unduh sekali, lalu offline';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count fitur · $mb MB';
  }

  @override
  String get modelsInstalled => 'Terpasang';

  @override
  String get modelsInstalling => 'Memasang…';

  @override
  String modelsInstallMb(int mb) {
    return 'Pasang $mb MB';
  }

  @override
  String get modelsRetry => 'Coba lagi';

  @override
  String get modelsInstall => 'Pasang';

  @override
  String modelsRemoveHint(String name) {
    return 'Hapus $name';
  }

  @override
  String get modelsDownloadFailed => 'Unduhan gagal';

  @override
  String get modelsCorrupt => 'Unduhan rusak. Ketuk pasang lagi.';

  @override
  String get modelsDownloadFailedHint =>
      'Unduhan gagal. Periksa koneksi lalu coba lagi.';

  @override
  String get modelsPackCutClean =>
      'Hapus latar, hapus objek, pilih produk dengan sentuhan';

  @override
  String get modelsPackLightDepth =>
      'Kedalaman nyata, bayangan, cahaya studio, skor kualitas';

  @override
  String get modelsPackDetail =>
      'Perbesar setia, perbaiki detail, kurangi noise';

  @override
  String get modelsPackText =>
      'Baca label, hapus teks tercetak, pisahkan orang dari produk';

  @override
  String get modelsPackNameCutClean => 'Potong & Bersihkan';

  @override
  String get modelsPackNameLightDepth => 'Cahaya & Bentuk';

  @override
  String get modelsPackNameDetail => 'Detail & Ketajaman';

  @override
  String get modelsPackNameText => 'Teks & Deteksi';

  @override
  String errModelMissingPack(String pack) {
    return 'Perlu satu unduhan lagi — $pack di Setelan → Paket model.';
  }

  @override
  String get errModelMissingGeneric =>
      'Alat ini memerlukan paket model. Setelan → Paket model.';

  @override
  String get errShadow => 'Bayangan tidak dapat ditambahkan ke foto ini.';

  @override
  String get errRelight => 'Pencahayaan tidak dapat diubah pada foto ini.';

  @override
  String get errPortraitBlur => 'Buram latar tidak dapat diterapkan.';

  @override
  String get errRestore => 'Foto tidak dapat diperbaiki.';

  @override
  String get errUpscale => 'Foto tidak dapat diperbesar.';

  @override
  String get errInference => 'Model tidak dapat memproses foto ini.';

  @override
  String get errInpaint => 'Area yang dihapus tidak dapat diisi.';

  @override
  String get errDepth => 'Kedalaman foto ini tidak dapat dibaca.';

  @override
  String get errOutputInvalid => 'Hasilnya kosong. Coba lagi.';

  @override
  String get errOutputUnreadable => 'Hasilnya tidak dapat dibuka. Coba lagi.';

  @override
  String get errRestoreOutputUnreadable =>
      'Gambar yang diperbaiki tidak dapat dibuka.';

  @override
  String get errDecode => 'Format gambar ini tidak dapat dibuka.';

  @override
  String get errEncode => 'Hasilnya tidak dapat disimpan.';

  @override
  String get errNoStraightLines =>
      'Foto ini tidak punya tepi lurus yang jelas. Coba foto dengan tepi meja, dinding, atau kertas.';

  @override
  String get errAlreadyLevel => 'Foto ini sudah lurus.';

  @override
  String get errNoQuadrilateral =>
      'Tidak ditemukan empat sudut. Bingkai seluruh lembar atau kotak lalu coba lagi.';

  @override
  String get errSaliencyFailed =>
      'Tidak dapat menentukan posisi subjek di foto ini.';

  @override
  String get errSaliencyUnreadable =>
      'Posisi subjek tidak dapat dibaca. Coba lagi.';

  @override
  String get errNoSalientRegion =>
      'Tidak ada yang menonjol di foto ini. Coba foto dengan subjek jelas.';

  @override
  String get errNoColorCast =>
      'Warna foto ini sudah terlihat benar, jadi tidak ada yang diubah.';

  @override
  String get errNoFaceFound =>
      'Tidak ada wajah di foto ini. Alat ini untuk foto orang.';

  @override
  String get errFaceFailed => 'Wajah tidak dapat dicerahkan di foto ini.';

  @override
  String get errOutOfMemory =>
      'Foto ini terlalu besar untuk ponsel ini. Coba yang lebih kecil.';

  @override
  String get errDelegate =>
      'Ponsel ini tidak dapat menjalankan model. Foto lebih kecil mungkin berhasil.';

  @override
  String get errPermission => 'Aplikasi perlu izin untuk membuka file ini.';

  @override
  String get errNoSpace => 'Tidak ada ruang kosong untuk menyimpan hasil.';

  @override
  String get errFileGone => 'Foto itu tidak lagi tersedia. Pilih lagi.';

  @override
  String get errFallback => 'Itu tidak berhasil.';

  @override
  String get errGatePro =>
      'Alat ini memerlukan Pro. Ketuk lencana untuk meningkatkan.';

  @override
  String errGateQuota(int count) {
    return '$count gambar gratis bulan ini sudah habis. Tingkatkan ke Pro untuk lanjut.';
  }

  @override
  String get errGateCredits =>
      'Kredit tidak cukup untuk alat ini. Buka layar Kredit.';

  @override
  String get errWatermark =>
      'Tanda air gratis tidak dapat diterapkan, jadi tidak ada yang disimpan.';

  @override
  String get errCreditsMoved =>
      'Kredit Anda berubah sebelum selesai. Coba lagi.';

  @override
  String get errQuotaRace =>
      'Gambar gratis habis sebelum selesai. Tingkatkan ke Pro.';

  @override
  String get chatHistoryTitle => 'Riwayat Chat';

  @override
  String get chatHistoryClearTitle => 'Hapus riwayat?';

  @override
  String get chatHistoryClearBody => 'Tidak dapat dibatalkan';

  @override
  String get chatHistoryEmptyTitle => 'Belum ada riwayat';

  @override
  String get chatHistoryEmptySub => 'Hasil edit Anda akan muncul di sini';

  @override
  String get historyOpRemoveBg => 'Latar dihapus';

  @override
  String get historyOpEnhance => 'Ditingkatkan';

  @override
  String get historyOpShadow => 'Bayangan ditambahkan';

  @override
  String get historyOpRelight => 'Pencahayaan diubah';

  @override
  String get historyOpWhiteBalance => 'Warna diseimbangkan';

  @override
  String get historyOpInpaint => 'Objek dihapus';

  @override
  String get historyOpDeblur => 'Dipertajam';

  @override
  String get historyOpLowLight => 'Dicerahkan';

  @override
  String get historyOpUpscale => 'Diperbesar';

  @override
  String get historyOpPortraitBlur => 'Latar diburamkan';

  @override
  String get historyOpFaceBrighten => 'Wajah dicerahkan';

  @override
  String get historyOpStraighten => 'Diluruskan';

  @override
  String get historyOpPerspectiveFix => 'Perspektif diperbaiki';

  @override
  String get historyOpAiEdit => 'Edit AI';

  @override
  String get timeJustNow => 'Baru saja';

  @override
  String timeMinutesAgo(int count) {
    return '$count mnt lalu';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count jam lalu';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count hr lalu';
  }

  @override
  String get smartAnalysisTitle => 'Analisis Cerdas';

  @override
  String get ratingTitle => 'Menikmati ProductChat?';

  @override
  String get ratingRateNow => 'Beri nilai sekarang';

  @override
  String get errorBoundaryTitle => 'Terjadi kesalahan';

  @override
  String get errorBoundaryBody =>
      'Kesalahan telah dicatat. Coba lagi atau mulai ulang aplikasi.';

  @override
  String get betaGotIt => 'Mengerti';

  @override
  String get later => 'Nanti';

  @override
  String get ratingBody =>
      'Penilaian Anda membantu kami berkembang dan menjangkau lebih banyak penjual.';

  @override
  String get errorDetails => 'Detail Kesalahan';

  @override
  String get debugDetails => 'Detail';

  @override
  String get errorUnknown => 'Tidak diketahui';

  @override
  String get errorNoStack => 'Tidak ada jejak tumpukan';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'SEGERA';

  @override
  String get betaFeatureTitle => 'Fitur Beta';

  @override
  String get betaFeatureBody =>
      'Fitur ini masih beta. Masukan Anda membantu kami memperbaikinya.';

  @override
  String get betaMiGan => 'Pemakaian pertama mengunduh model ~30MB';

  @override
  String get betaRealEsrgan => 'Pemakaian pertama mengunduh model ~67MB';

  @override
  String get betaBatch => 'Beta: disarankan batch maksimal 50 gambar';

  @override
  String get betaBrand => 'Beta — masukan Anda membantu kami berkembang';

  @override
  String get betaRecipes => 'Resep sekali ketuk — kualitas beta';

  @override
  String get betaRelight => 'Pencahayaan lanjutan — masukan sangat diharapkan';

  @override
  String get subTitle => 'Langganan';

  @override
  String get subLifetimePro => 'Pro Seumur Hidup';

  @override
  String get subProActive => 'Pro Aktif';

  @override
  String get subFreeTrial => 'Uji Coba Gratis';

  @override
  String get subFreeTier => 'Paket Gratis';

  @override
  String get subForeverYours => 'Milik Anda selamanya';

  @override
  String subRenewsIn(int count) {
    return 'Diperpanjang dalam $count hari';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Sisa $count hari';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining dari $total gambar gratis bulan ini';
  }

  @override
  String get subFreeQuota => 'Kuota Gratis';

  @override
  String get subUsed => 'Terpakai';

  @override
  String get subRemaining => 'Tersisa';

  @override
  String get subNextReset => 'Reset berikutnya';

  @override
  String get subCreditsBalance => 'Saldo Kredit';

  @override
  String subCreditsCount(int count) {
    return '$count kredit';
  }

  @override
  String get subBuyMore => 'Beli Lagi';

  @override
  String get subUpgradeToPro => 'Tingkatkan ke Pro';

  @override
  String get subPaymentHistory => 'Riwayat Pembayaran';

  @override
  String get subNoPayments => 'Belum ada pembayaran';

  @override
  String get subManage => 'Kelola';

  @override
  String get subRestorePurchases => 'Pulihkan Pembelian';

  @override
  String get subPurchasesRestored => 'Pembelian dipulihkan';

  @override
  String get subRefundPolicy => 'Kebijakan Pengembalian';

  @override
  String get subCancelSubscription => 'Batalkan Langganan';

  @override
  String get subCancelTitle => 'Batalkan langganan?';

  @override
  String get subCancelBody =>
      'Untuk membatalkan, buka pengaturan toko aplikasi Anda:\n\n• Google Play: Langganan\n• App Store: Langganan';

  @override
  String get promoTitle => 'Kode Promo';

  @override
  String get promoHeading => 'Punya kode promo?';

  @override
  String get promoSubheading => 'Masukkan di bawah untuk membuka hadiah';

  @override
  String get promoRedeem => 'Tukarkan';

  @override
  String get promoDebugExamples => 'Contoh kode (hanya build debug):';

  @override
  String promoCreditsAdded(int count) {
    return '$count kredit ditambahkan';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro aktif selama $count hari';
  }

  @override
  String promoDiscountApplied(int count) {
    return 'Diskon $count% diterapkan';
  }

  @override
  String get promoApplied => 'Kode diterapkan';

  @override
  String get promoEnterCode => 'Masukkan kode';

  @override
  String get promoAlreadyUsed => 'Kode sudah dipakai';

  @override
  String get promoInvalid => 'Kode tidak valid';

  @override
  String get promoExpired => 'Kode kedaluwarsa';

  @override
  String get refundTitle => 'Kebijakan Pengembalian Dana';

  @override
  String get refundUpdated => 'Terakhir diperbarui: 15 September 2026';

  @override
  String get refundPrecedence =>
      'Terjemahan ini hanya untuk kemudahan. Jika berbeda dari versi bahasa Inggris, versi bahasa Inggris yang berlaku.';

  @override
  String get refundS1Title => '1. Ringkasan';

  @override
  String get refundS1Body =>
      'Kami ingin Anda sepenuhnya puas dengan ProductChat Studio. Jika tidak, kebijakan ini menjelaskan pilihan Anda.';

  @override
  String get refundS2Title => '2. Langganan';

  @override
  String get refundS2Body =>
      'Langganan dikelola oleh Google Play atau App Store.\n\nPengembalian dana langganan:\n• Dalam 48 jam: hubungi toko aplikasi langsung\n• Setelah 48 jam: pengembalian sesuai kebijakan toko\n• Pembatalan: Pro tetap aktif hingga akhir periode penagihan';

  @override
  String get refundS3Title => '3. Kredit';

  @override
  String get refundS3Body =>
      'Kredit terpakai saat pertama digunakan.\n\nDapat dikembalikan:\n• Kredit yang belum terpakai dalam 14 hari setelah pembelian\n• Pengembalian penuh dikurangi biaya pemrosesan pembayaran\n\nTidak dapat dikembalikan:\n• Kredit yang sudah dipakai untuk operasi\n• Kredit setelah 14 hari sejak pembelian';

  @override
  String get refundS4Title => '4. Pembelian Seumur Hidup';

  @override
  String get refundS4Body =>
      'Pembelian seumur hidup dapat dikembalikan dalam 14 hari jika belum dipakai.\n\nSetelah 14 hari, pengembalian hanya diberikan jika:\n• kegagalan teknis yang menghalangi penggunaan\n• pembelian ganda tanpa sengaja\n• transaksi tidak sah yang terverifikasi';

  @override
  String get refundS5Title => '5. Kebijakan Chargeback';

  @override
  String get refundS5Body =>
      'Jika Anda mengajukan chargeback (sengketa) ke bank:\n• Akses Pro Anda langsung ditangguhkan\n• Akun Anda akan ditandai\n• Sisa kredit dapat hangus\n• Pembelian ulang diperlukan untuk memulihkan akses\n\nKami sarankan menghubungi kami dulu di support@productchat.app';

  @override
  String get refundS6Title => '6. Uji Coba Gratis';

  @override
  String get refundS6Body =>
      'Uji coba gratis 7 hari tersedia sekali per pengguna.\n\nUji coba:\n• Memberi akses Pro penuh\n• Berubah ke paket gratis (tanpa biaya) jika tidak berlangganan\n• Tidak dapat diulang pada akun yang sama';

  @override
  String get refundS7Title => '7. Kontak';

  @override
  String get refundS7Body =>
      'Untuk permintaan pengembalian dana:\nEmail: refunds@productchat.app\nWaktu tanggapan: dalam 48 jam\n\nSertakan:\n• ID pesanan Anda\n• Alasan pengembalian\n• Tangkapan layar jika ada';

  @override
  String get onboardTitle => 'Memulai';

  @override
  String get onboardHeading => 'Buat foto produk lebih baik di perangkat Anda';

  @override
  String get onboardBody =>
      'Pilih gambar, hapus latarnya atau perbaiki pencahayaannya, lalu tinjau setiap hasil sebelum ekspor. Operasi lokal tidak mengunggah gambar Anda.';

  @override
  String get onboardStart => 'Mulai mengedit';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Situs web';

  @override
  String get aboutContact => 'Kontak';

  @override
  String get aboutPrivacy => 'Kebijakan Privasi';

  @override
  String get aboutTerms => 'Ketentuan Layanan';

  @override
  String get aboutOpenSource => 'Sumber Terbuka';

  @override
  String get aboutModelLicenses => 'Lisensi Model';

  @override
  String get aboutView => 'Lihat';

  @override
  String get aboutMadeWith => 'Dibuat dengan teliti oleh Tim ProductChat';

  @override
  String get routePageNotFound => 'Halaman tidak ditemukan';

  @override
  String get routeGoHome => 'Ke Beranda';

  @override
  String get routeUnableToOpen => 'Tidak dapat dibuka';

  @override
  String get routeImageRequired => 'Gambar diperlukan.';

  @override
  String get routeComparisonRequired =>
      'Dua gambar diperlukan untuk perbandingan.';

  @override
  String get historyClearTooltip => 'Hapus riwayat';

  @override
  String get historyEmptyEdits => 'Belum ada suntingan yang berhasil.';

  @override
  String get historyDeleteTooltip => 'Hapus item riwayat';

  @override
  String historyFreeLimit(int count) {
    return 'Versi gratis menampilkan $count suntingan berhasil terakhir. Pro dan Seumur Hidup membuka seluruh riwayat.';
  }

  @override
  String get timelineTitle => 'Lini Masa';

  @override
  String get timelineAll => 'Semua';

  @override
  String get timelineEmptyTitle => 'Belum ada aktivitas';

  @override
  String get timelineEmptySub =>
      'Suntingan Anda akan muncul di sini secara kronologis';

  @override
  String get timelineToday => 'Hari ini';

  @override
  String get timelineYesterday => 'Kemarin';

  @override
  String get timelineUnknownDate => 'Tanggal tidak diketahui';

  @override
  String get recipesTitle => 'Resep';

  @override
  String get recipeCleanTitle => 'Latar bersih';

  @override
  String get recipeCleanBody =>
      'Hapus latar di perangkat, lalu tinjau hasil transparannya.';

  @override
  String get recipeShadowTitle => 'Bayangan produk';

  @override
  String get recipeShadowBody =>
      'Letakkan produk dengan bayangan dari kedalamannya sendiri. Perlu Pro atau Seumur Hidup.';

  @override
  String get recipeExportTitle => 'Siapkan untuk ekspor';

  @override
  String get recipeExportBody =>
      'Pilih format dan ukuran keluaran setelah meninjau suntingan.';

  @override
  String get presetsTitle => 'Preset Editor';

  @override
  String get presetsEmptyTitle => 'Belum ada preset';

  @override
  String get presetsEmptySub => 'Simpan kombinasi operasi favorit Anda';

  @override
  String get presetsNew => 'Preset Baru';

  @override
  String get presetsNameHint => 'Nama preset';

  @override
  String presetsCount(int count) {
    return '$count operasi';
  }

  @override
  String get brandPrimaryColor => 'Warna Utama';

  @override
  String get brandSecondaryColor => 'Warna Sekunder';

  @override
  String get brandSaved => 'Merek disimpan';

  @override
  String get brandUpload => 'Unggah';

  @override
  String get complianceReviewTitle => 'Daftar Periksa';

  @override
  String get complianceGuidelinesOnly =>
      'Hanya panduan — bukan sertifikasi hukum';

  @override
  String get complianceReviewBeforeUse => 'Tinjau sebelum penggunaan komersial';

  @override
  String get complianceItemOwnership =>
      'Pastikan Anda memiliki gambar asli atau berhak menyuntingnya.';

  @override
  String get complianceItemEdges =>
      'Periksa tepi, teks, logo, dan bayangan yang dihasilkan.';

  @override
  String get complianceItemLicence =>
      'Pastikan model yang dipilih dan hasilnya diizinkan untuk penggunaan Anda.';

  @override
  String get complianceDisclaimer =>
      'Daftar ini hanya panduan, bukan nasihat hukum. Aplikasi tidak mensertifikasi hak, lisensi, atau kepatuhan regulasi.';

  @override
  String get analyticsTitle => 'Statistik';

  @override
  String get analyticsTotalEvents => 'Total peristiwa';

  @override
  String get analyticsEventTypes => 'Jenis peristiwa';

  @override
  String get analyticsTopEvents => 'Peristiwa teratas';

  @override
  String get analyticsEmptyTitle => 'Belum ada peristiwa';

  @override
  String get analyticsEmptySub => 'Statistik penggunaan akan muncul di sini';

  @override
  String get roadmapTitle => 'Peta Jalan Produk';

  @override
  String get roadmapComingSoon => 'Segera Hadir';

  @override
  String get roadmapComingSoonSub =>
      'Fitur yang sedang kami kerjakan untuk rilis mendatang';

  @override
  String roadmapPhase(int count) {
    return 'Fase $count';
  }

  @override
  String get roadmapPlanned => 'Direncanakan';

  @override
  String get roadmapVirtualModelsTitle => 'Model Virtual AI';

  @override
  String get roadmapVirtualModelsBody =>
      'Ganti manekin dengan model manusia hasil AI';

  @override
  String get roadmapImageToVideoTitle => 'Gambar ke Video';

  @override
  String get roadmapImageToVideoBody => 'Ubah foto produk menjadi video pendek';

  @override
  String get roadmapColorChangeTitle => 'Ubah Warna Produk';

  @override
  String get roadmapColorChangeBody => 'Ubah warna produk tanpa memotret ulang';

  @override
  String get roadmapLifestyleTitle => 'Adegan Gaya Hidup';

  @override
  String get roadmapLifestyleBody =>
      'Letakkan produk di kayu, marmer, dan lainnya';

  @override
  String get roadmapAbTestingTitle => 'Pengujian A/B';

  @override
  String get roadmapAbTestingBody =>
      'Bandingkan dua gambar untuk memilih yang lebih baik';

  @override
  String get roadmapCompetitorTitle => 'Analisis Pesaing';

  @override
  String get roadmapCompetitorBody =>
      'Lihat bagaimana gambar Anda dibanding pesaing';

  @override
  String get roadmap3dTitle => 'Visualisasi Produk 3D';

  @override
  String get roadmap3dBody => 'Ubah foto menjadi model 3D';

  @override
  String get roadmapArTitle => 'Pratinjau AR';

  @override
  String get roadmapArBody => 'Pratinjau produk di ruang nyata';

  @override
  String get roadmapB2bTitle => 'API B2B';

  @override
  String get roadmapB2bBody => 'Terhubung dengan Shopify atau WooCommerce';

  @override
  String get roadmapCloudTitle => 'Sinkronisasi Cloud';

  @override
  String get roadmapCloudBody => 'Sinkronkan antar perangkat Anda';

  @override
  String get voiceSearchHint => 'Cari... mis. \"latar hari ini\"';

  @override
  String voiceListeningWith(String text) {
    return 'Mendengarkan: \"$text\"';
  }

  @override
  String get voiceNoResults => 'Tidak ada hasil — coba pencarian lain';

  @override
  String get aiDescriptionTitle => 'Deskripsi AI';

  @override
  String aiDescriptionError(String message) {
    return 'Galat: $message';
  }

  @override
  String get aiDescTitleLabel => 'Judul';

  @override
  String get aiDescBodyLabel => 'Deskripsi';

  @override
  String get aiDescTagsLabel => 'Tag';

  @override
  String get aiDescSwitchToEnglish => 'Ganti ke Inggris';

  @override
  String get aiDescSwitchToArabic => 'Ganti ke Arab';

  @override
  String get copied => 'Disalin';

  @override
  String get favoritesTitle => 'Favorit';

  @override
  String get favoritesEmptyTitle => 'Belum ada favorit';

  @override
  String get favoritesEmptySub =>
      'Ketuk ikon hati untuk menyimpan gambar terbaik Anda';

  @override
  String get voicePresetsEmptyTitle => 'Belum ada preset';

  @override
  String get voicePresetsEmptySub =>
      'Simpan perintah suara yang sering Anda pakai';

  @override
  String get voicePresetsLoadDefaults => 'Muat Bawaan';

  @override
  String get voicePresetNew => 'Preset Suara Baru';

  @override
  String get voicePresetPhrase => 'Frasa suara';

  @override
  String get voicePresetPhraseHint => 'hapus latar';

  @override
  String get voicePresetOperation => 'Operasi';

  @override
  String get voiceFeedbackSub => 'Konfirmasi operasi dengan suara';

  @override
  String get voiceAutoSpeak => 'Bacakan hasil otomatis';

  @override
  String get voiceAutoSpeakSub => 'Bacakan hasil dengan suara';

  @override
  String get voiceWakeWord => 'Kata bangun';

  @override
  String get voiceWakeWordSub => 'Segera hadir';

  @override
  String get voiceSectionFeatures => 'Fitur';

  @override
  String get voiceSectionLanguage => 'Bahasa';

  @override
  String get voiceSectionSpeech => 'Ucapan';

  @override
  String get voiceSectionTest => 'Uji';

  @override
  String get voiceSectionAvailable => 'Suara Tersedia';

  @override
  String get voiceTestText => 'Teks uji';

  @override
  String get voiceTestHint => 'Ketik sesuatu untuk dibacakan';

  @override
  String get tipsTitle => 'Tips & Trik';

  @override
  String get tipsGetStarted => 'Mulai';

  @override
  String get tipsChatTitle => 'Mengobrol dengan gambar Anda';

  @override
  String get tipsChatBody =>
      'Ketik \"hapus latar\" atau \"tambah bayangan\" dan AI mengerjakan sisanya.';

  @override
  String get tipsAnalysisTitle => 'Biarkan AI menyarankan perbaikan';

  @override
  String get tipsAnalysisBody =>
      'Unggah gambar dan gambar dianalisis otomatis dengan hingga 5 saran.';

  @override
  String get tipsVoiceTitle => 'Gunakan perintah suara';

  @override
  String get tipsVoiceBody =>
      'Ketuk mikrofon dan ucapkan perintah dalam 17 bahasa.';

  @override
  String get tipsBatchTitle => 'Proses 100 gambar sekaligus';

  @override
  String get tipsBatchBody =>
      'Proses banyak gambar sekaligus dengan penghapusan latar otomatis.';

  @override
  String get tipsBrandTitle => 'Simpan merek Anda';

  @override
  String get tipsBrandBody =>
      'Terapkan logo, warna, dan font Anda ke setiap ekspor.';

  @override
  String get tipsComplianceTitle => 'Periksa kepatuhan marketplace';

  @override
  String get tipsComplianceBody =>
      'Tinjau gambar Anda terhadap persyaratan Amazon, Etsy, dan Shopify.';

  @override
  String get tipsModelsTitle => 'Unduh model AI';

  @override
  String get tipsModelsBody =>
      'Pasang paket yang Anda butuhkan, dari hapus latar hingga pengenalan teks.';

  @override
  String get tipsPrivacyTitle => 'Foto Anda tetap privat';

  @override
  String get tipsPrivacyBody =>
      'Semua pemrosesan terjadi di perangkat Anda. Tidak ada yang diunggah.';

  @override
  String get supportTitle => 'Dukungan';

  @override
  String get supportBeforeTitle => 'Sebelum menghubungi dukungan';

  @override
  String get supportBeforeBody =>
      'Catat versi aplikasi, versi Android, model perangkat, operasi yang dijalankan, dan apakah masalah muncul lagi dengan gambar lebih kecil.';

  @override
  String get supportPrivacyTitle => 'Catatan privasi';

  @override
  String get supportPrivacyBody =>
      'Jangan kirim gambar produk atau token pembelian dalam permintaan dukungan sebelum Anda meninjau dampak privasinya.';

  @override
  String get faqTitle => 'Tanya Jawab';

  @override
  String get faqWhereTitle => 'Di mana gambar diproses?';

  @override
  String get faqWhereBody =>
      'Operasi penyuntingan lokal berjalan di perangkat. Alur lokal tidak mengunggah gambar.';

  @override
  String get faqFreeTitle => 'Apa saja yang termasuk gratis?';

  @override
  String faqFreeBody(int count) {
    return 'Gratis mencakup semua alat kecuali dua khusus Pro, untuk $count gambar per bulan UTC, dengan tanda air.';
  }

  @override
  String get faqRestoreTitle => 'Apa fungsi \"Pulihkan pembelian\"?';

  @override
  String get faqRestoreBody =>
      'Pulihkan meminta Google Play mengirim ulang peristiwa langganan atau pembelian Seumur Hidup yang memenuhi syarat. Kredit habis pakai tidak dipulihkan.';

  @override
  String get legalTitle => 'Privasi dan Ketentuan';

  @override
  String get legalPrivacyPolicy => 'Kebijakan Privasi';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio memproses gambar produk yang Anda pilih di perangkat itu sendiri saat Anda memakai fitur AI lokal. Alur penyuntingan lokal tidak mengunggah gambar. Unduhan model memakai repositori model yang dikonfigurasi.';

  @override
  String legalPublicPolicy(String url) {
    return 'Kebijakan publik: $url';
  }

  @override
  String get legalTerms => 'Ketentuan Penggunaan';

  @override
  String get legalTermsBody =>
      'Anda bertanggung jawab atas gambar yang Anda sunting dan ekspor. Hasil AI adalah bantuan penyuntingan dan harus ditinjau sebelum penggunaan komersial. Ketentuan penagihan dan toko berlaku saat pembelian diaktifkan.';

  @override
  String get legalRetentionTitle => 'Penyimpanan data';

  @override
  String get legalRetentionBody =>
      'Gambar yang dipilih dan hasil AI lokal tetap di perangkat kecuali Anda membagikan atau mengekspornya secara eksplisit. Pengaturan tetap dan Riwayat lokal yang terbatas disimpan di perangkat dengan metadata berversi. Menghapus item Riwayat menghapus hasil yang tercatat jika berkasnya masih ada; menghapus seluruh Riwayat menghapus hasil yang tercatat. Sistem operasi juga dapat menghapus berkas cache.';

  @override
  String get legalOpenPolicy => 'Buka kebijakan privasi publik';

  @override
  String get updateTitle => 'Periksa Pembaruan';

  @override
  String get updateChecking => 'Memeriksa pembaruan...';

  @override
  String get updateAvailable => 'Pembaruan Tersedia!';

  @override
  String get updateUpToDate => 'Anda sudah terbaru';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'Versi $latest tersedia. Saat ini: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Versi saat ini: $current';
  }

  @override
  String get updateNow => 'Perbarui Sekarang';

  @override
  String get updateCheckAgain => 'Periksa Lagi';

  @override
  String get feedbackTitle => 'Kirim Masukan';

  @override
  String get feedbackIntro => 'Masukan Anda membantu kami berkembang';

  @override
  String get feedbackCategory => 'Kategori';

  @override
  String get feedbackBug => 'Laporan Bug';

  @override
  String get feedbackSuggestion => 'Saran Fitur';

  @override
  String get feedbackUi => 'Masukan UI/UX';

  @override
  String get feedbackPerformance => 'Masalah Kinerja';

  @override
  String get feedbackOther => 'Lainnya';

  @override
  String get feedbackRate => 'Nilai pengalaman Anda';

  @override
  String get feedbackMessage => 'Pesan Anda';

  @override
  String get feedbackMessageHint => 'Jelaskan masukan Anda secara rinci...';

  @override
  String get feedbackEmail => 'Email (opsional)';

  @override
  String get feedbackEmailHint => 'anda@contoh.com';

  @override
  String get feedbackSubmit => 'Kirim';

  @override
  String get feedbackEmptyMessage => 'Silakan tulis masukan Anda';

  @override
  String get feedbackThanks => 'Terima kasih atas masukan Anda!';

  @override
  String get referralTitle => 'Undang Teman';

  @override
  String get referralYourCode => 'Kode pribadi Anda';

  @override
  String get referralShare => 'Bagikan';

  @override
  String referralSuccesses(int count) {
    return 'Undangan berhasil: $count';
  }

  @override
  String get referralApply => 'Terapkan';

  @override
  String referralShareMessage(String link) {
    return 'Coba ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Integrasi Marketplace';

  @override
  String get marketplaceStoreUrl => 'URL Toko';

  @override
  String get marketplaceAccessToken => 'Token Akses';

  @override
  String get marketplaceConsumerKey => 'Kunci Konsumen';

  @override
  String get marketplaceConsumerSecret => 'Rahasia Konsumen';

  @override
  String get marketplaceConnect => 'Hubungkan';

  @override
  String get marketplaceDisconnect => 'Putuskan';

  @override
  String marketplaceConnected(String name) {
    return '$name terhubung';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Kode diterapkan. $count kredit ditambahkan.';
  }

  @override
  String get referralStatusInvalid => 'Kode itu tidak valid.';

  @override
  String get referralStatusAlreadyUsed => 'Anda sudah memakai kode itu.';

  @override
  String get referralStatusOwnCode => 'Itu kode Anda sendiri.';

  @override
  String get referralStatusLimitReached => 'Anda telah mencapai batas rujukan.';

  @override
  String get marketplaceConnectedState => 'Terhubung';

  @override
  String get marketplaceNotConnected => 'Belum terhubung';

  @override
  String get marketplaceNote => 'Catatan';

  @override
  String get marketplaceNoteBody =>
      'Setelah terhubung, Anda dapat mengunggah gambar langsung dari editor. Semua kredensial hanya disimpan secara lokal di perangkat Anda.';

  @override
  String get marketplaceSave => 'Simpan';

  @override
  String get permPhotoTitle => 'Akses foto';

  @override
  String get permPhotoBody =>
      'ProductChat Studio memerlukan akses ke foto Anda agar Anda dapat memilih gambar produk untuk disunting. Anda dapat mengubah izin ini nanti di Setelan Android.';

  @override
  String get permNotNow => 'Nanti saja';

  @override
  String get permContinue => 'Lanjutkan';

  @override
  String get permDisabledTitle => 'Akses foto dinonaktifkan';

  @override
  String get permDisabledBody =>
      'Aktifkan izin Foto di Setelan Android untuk memilih gambar produk.';

  @override
  String get permOpenSettings => 'Buka setelan';

  @override
  String get smartStepRemoveBg => 'Menghapus latar';

  @override
  String get smartStepReplaceBg => 'Mengganti latar';

  @override
  String get smartStepInpaint => 'Mengisi area bertopeng';

  @override
  String get smartStepRelight => 'Memperbaiki pencahayaan';

  @override
  String get smartStepShadow => 'Membuat bayangan produk';

  @override
  String get smartStepCrop => 'Membingkai produk';

  @override
  String get smartStepEnhance => 'Meningkatkan detail';

  @override
  String get smartStepFidelity => 'Memeriksa produk masih tampak sama';

  @override
  String get smartStepCompliance => 'Memeriksa persyaratan marketplace';

  @override
  String get smartStepExport => 'Mengekspor hasil';

  @override
  String get smartErrCancelled => 'Proses dibatalkan.';

  @override
  String get smartErrNoInput => 'Gambar tidak dapat dibuka. Pilih lagi.';

  @override
  String get smartErrAnalysis => 'Gambar tidak dapat dianalisis.';

  @override
  String get smartErrFidelity =>
      'Hasil terlalu mengubah produk, jadi tidak disimpan. Coba suntingan lebih kecil.';

  @override
  String get smartErrExport => 'Ekspor tidak menghasilkan berkas.';

  @override
  String smartErrStep(String step) {
    return 'Satu langkah pemrosesan gagal: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Warna bergeser $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Garis luar produk berubah $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Proporsi produk berubah $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Detail tepi berubah $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Pencahayaan bergeser $percent%';
  }

  @override
  String get fidelityDecode => 'Gambar hasil suntingan tidak dapat dibaca.';

  @override
  String get fidelityFailed => 'Pemeriksaan produk tidak dapat dijalankan.';

  @override
  String get fidelityOk => 'Produk tampak tidak berubah.';

  @override
  String get fidelityChangedTitle => 'Suntingan mengubah produk';

  @override
  String get complianceIssueDecode => 'Gambar tidak dapat dibaca.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Saat ini $width×$height. Minimal ${minSize}px diperlukan.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Disarankan: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Gambar persegi (1:1) lebih disarankan.';

  @override
  String get complianceIssueBgNotWhite =>
      'Latar bukan putih murni (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Produk mengisi $percent%. Amazon meminta $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Berkas $mb MB. Disarankan di bawah $limit MB.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Diharapkan $expected, didapat $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'PNG memiliki area transparan, yang tidak diperbolehkan latar putih.';

  @override
  String complianceFixResize(int size) {
    return 'Ubah ukuran ke $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Perbesar ke $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Pangkas menjadi persegi';

  @override
  String get complianceFixReplaceBg => 'Hapus atau ganti latar';

  @override
  String get complianceFixCropCloser =>
      'Pangkas lebih dekat atau perbesar produk';

  @override
  String get complianceFixCompress => 'Kompres gambar';

  @override
  String complianceFixReformat(String format) {
    return 'Ekspor sebagai $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Ratakan ke latar putih';

  @override
  String get fidelityTitle => 'Pemeriksaan produk';

  @override
  String get fidelityShowDetails => 'Tampilkan detail';

  @override
  String complianceNeedsWork(String platform) {
    return 'Ada yang perlu diperbaiki untuk $platform';
  }

  @override
  String get compareTitle => 'Bandingkan';

  @override
  String get filtersTitle => 'Filter';

  @override
  String get filtersIntensity => 'Intensitas';

  @override
  String get actionRemoveText => 'Hapus teks';

  @override
  String get actionSearchableExport => 'Gambar dapat dicari';

  @override
  String get homeSectionClean => 'Potong dan bersihkan';

  @override
  String get homeSectionLight => 'Cahaya dan bentuk';

  @override
  String get homeSectionDetail => 'Detail dan ketajaman';

  @override
  String get homeSectionText => 'Teks dan pemeriksaan';

  @override
  String get actionPortraitCutout => 'Potong orang';

  @override
  String get actionBeautyLight => 'Cahaya wajah';

  @override
  String get actionTapToSelect => 'Ketuk untuk memilih';

  @override
  String get tapToSelectHint =>
      'Ketuk objek yang ingin dipertahankan. Hanya yang Anda sentuh yang dipotong.';

  @override
  String get actionReplaceBg => 'Ganti latar';

  @override
  String get backdropWhite => 'Putih';

  @override
  String get backdropLightGrey => 'Abu muda';

  @override
  String get backdropWarmGrey => 'Abu hangat';

  @override
  String get backdropCream => 'Krem';

  @override
  String get backdropCharcoal => 'Arang';

  @override
  String get backdropContactShadow => 'Bayangan kontak';

  @override
  String get backdropContactShadowHint =>
      'Membuat produk tampak berdiri di atas permukaan';

  @override
  String get actionPublish => 'Siapkan untuk dijual';

  @override
  String get publishChoosePlatform => 'Di marketplace mana kamu akan menjual?';

  @override
  String get publishPrepare => 'Siapkan gambar';

  @override
  String get publishWorking => 'Menyiapkan…';

  @override
  String publishRuleSize(int size) {
    return 'Minimal ${size}px di sisi terpanjang';
  }

  @override
  String get publishRuleSquare => 'Lebih baik persegi (1:1)';

  @override
  String get publishRuleAnyShape => 'Bentuk apa pun diterima';

  @override
  String publishRuleBackground(String hex) {
    return 'Latar $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Di bawah $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Buka di editor';

  @override
  String get actionExtend => 'Perluas kanvas';

  @override
  String get extendSquare => 'Persegi';

  @override
  String get extendPortrait45 => 'Potret 4:5';

  @override
  String get extendStory => 'Story 9:16';

  @override
  String get extendWide => 'Lebar 16:9';

  @override
  String get extendChooseShape => 'Pilih bentuk yang kamu butuhkan';

  @override
  String extendGenerated(int percent) {
    return '$percent% hasil dibuat oleh AI';
  }

  @override
  String get extendAlreadyThisShape => 'Foto ini sudah berbentuk seperti ini';

  @override
  String extendSize(int width, int height) {
    return 'Hasil: $width × $height';
  }

  @override
  String get obSkip => 'Lewati';

  @override
  String get obNext => 'Lanjut';

  @override
  String get obBack => 'Kembali';

  @override
  String get obStart => 'Mulai';

  @override
  String get obP1Title => 'Foto produk Anda, dibuat rapi';

  @override
  String get obP1Body =>
      'Dua puluh alat dalam satu aplikasi: potong produk, bersihkan latar, perbaiki cahaya, baca label, atau sesuaikan ukuran untuk marketplace — tanpa perlu keahlian desain.';

  @override
  String get obP2Title => 'Pilih foto, lalu ketuk alat';

  @override
  String get obP2Body =>
      'Mulai dari layar utama. Setiap tombol mengerjakan satu tugas, menampilkan hasil, dan menjaga aslinya, jadi Anda bisa membandingkan dan membatalkan.';

  @override
  String get obP3Title => 'Bekerja tanpa internet';

  @override
  String get obP3Body =>
      'Model AI berjalan di ponsel ini. Setelah unduhan sekali, pengeditan bekerja di pesawat, di basement toko, di mana saja — tanpa terhenti karena sinyal hilang.';

  @override
  String get obP4Title => 'Hasil nyata, bukan filter';

  @override
  String get obP4Body =>
      'Potongan dipisahkan model segmentasi, buram latar mengikuti kedalaman nyata, dan foto bisa diperbesar dengan detail kembali. Tidak ada yang hanya lapisan warna.';

  @override
  String get obP5Title => 'Foto Anda tidak pernah keluar dari ponsel';

  @override
  String get obP5Body =>
      'Tanpa akun, tanpa unggah, tanpa server. Kami tidak mengumpulkan, menyimpan, atau menjual gambar atau data Anda. Semua tetap di perangkat ini dan bisa dihapus dengan menghapus data aplikasi.';

  @override
  String get obPrivB1 => 'Tidak ada gambar yang keluar dari perangkat ini';

  @override
  String get obPrivB2 => 'Tanpa akun dan tanpa masuk';

  @override
  String get obPrivB3 => 'Kami tidak menjual atau membagikan data Anda';

  @override
  String get obPrivB4 => 'Anda bisa menghapus semuanya kapan saja';

  @override
  String get obPrivReadFull => 'Baca kebijakan privasi lengkap';

  @override
  String settingsFreeTierSub(int count) {
    return 'Semua alat, dengan $count gambar per bulan.';
  }

  @override
  String get chatNeedImage => 'Unggah gambar terlebih dahulu';

  @override
  String get chatQuotaExhausted => 'Kuota gratis bulanan habis. Tingkatkan ke Pro untuk melanjutkan.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Edit ini butuh $cost kredit. Kamu punya $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Selesai dalam $ms ms';
  }

  @override
  String get chatEditFailed => 'Edit itu tidak selesai.';

  @override
  String get chatConversationUnsupported => 'Pengeditan percakapan tidak tersedia offline. Gunakan alat editor lokal.';

  @override
  String get chatMaskRequired => 'Tandai dulu area yang ingin diubah.';

  @override
  String get chatBatchUnsupported => 'Pengeditan massal tidak tersedia di sini. Buka Batch dari menu.';
}
