// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'IA conversazionale per foto di prodotti';

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Batch';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get actionRemoveBg => 'Rimuovi sfondo';

  @override
  String get actionEnhance => 'Migliora';

  @override
  String get actionShadow => 'Ombra';

  @override
  String get actionRecipes => 'Ricette';

  @override
  String get actionCheck => 'Verifica';

  @override
  String get actionRelight => 'Illumina';

  @override
  String get actionWhiteBalance => 'Bilanciamento del bianco';

  @override
  String get actionFaceBrighten => 'Schiarisci il viso';

  @override
  String get actionInpaint => 'Rimuovi oggetto';

  @override
  String get actionExport => 'Esporta';

  @override
  String get actionPortraitBlur => 'Sfocatura ritratto';

  @override
  String get actionDeblur => 'Nitidezza';

  @override
  String get actionLowLight => 'Poca luce';

  @override
  String get actionUpscaleFaithful => 'Ingrandisci fedele';

  @override
  String get actionUpscaleCrisp => 'Ingrandisci nitido';

  @override
  String get actionModelPacks => 'Pacchetti modelli';

  @override
  String get homePickHint => 'Scegli una foto e l’azione verrà applicata.';

  @override
  String get homeWorking => 'In corso…';

  @override
  String get homeWelcome => 'Benvenuto';

  @override
  String get homeQuickActions => 'Azioni rapide';

  @override
  String get homeRecent => 'Recenti';

  @override
  String get homeSeeAll => 'Vedi tutto';

  @override
  String get homeRemoveBg => 'Rimuovi sfondo';

  @override
  String get homeEnhance => 'Migliora';

  @override
  String get homeShadow => 'Ombra';

  @override
  String get emptyChat => 'Carica una foto prodotto per iniziare';

  @override
  String get emptyChatHint => 'O digita il tuo comando direttamente';

  @override
  String get uploadImage => 'Carica immagine';

  @override
  String get takePhoto => 'Scatta foto';

  @override
  String get fromGallery => 'Dalla galleria';

  @override
  String get voiceInput => 'Input vocale';

  @override
  String get send => 'Invia';

  @override
  String get typeMessage => 'Digita il tuo comando...';

  @override
  String get chatStudioTitle => 'Studio chat';

  @override
  String get chatStudioWelcome =>
      'Benvenuto! Carica un\'immagine e digita il tuo comando.';

  @override
  String get chatStudioType => 'Digita il tuo comando...';

  @override
  String get processing => 'Elaborazione...';

  @override
  String get done => 'Fatto!';

  @override
  String get success => 'Successo';

  @override
  String get error => 'Errore';

  @override
  String get loading => 'Caricamento...';

  @override
  String get retry => 'Riprova';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get confirm => 'Conferma';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Applica';

  @override
  String get clear => 'Cancella';

  @override
  String get undo => 'Annulla';

  @override
  String get redo => 'Ripristina';

  @override
  String get close => 'Chiudi';

  @override
  String get back => 'Indietro';

  @override
  String get next => 'Avanti';

  @override
  String get skip => 'Salta';

  @override
  String get start => 'Inizia';

  @override
  String get outOfCredits => 'Crediti esauriti. Tocca per aggiornare.';

  @override
  String get featureProOnly =>
      'Questa funzione richiede Pro. Tocca per aggiornare.';

  @override
  String get featureDisabled => 'Questa funzione è in sviluppo';

  @override
  String get modelNotReady =>
      'Modello non caricato. Scaricalo dalle Impostazioni.';

  @override
  String get downloadModel => 'Scarica modello';

  @override
  String get creditsRefunded => 'Crediti rimborsati';

  @override
  String get voiceTitle => 'Comandi vocali';

  @override
  String get voiceStart => 'Avvia ascolto';

  @override
  String get voiceStop => 'Ferma ascolto';

  @override
  String get voiceSpeak => 'Parla';

  @override
  String get voiceStopSpeak => 'Smetti di parlare';

  @override
  String get voiceListening => 'Ascolto...';

  @override
  String get voiceError => 'Errore vocale';

  @override
  String get voiceSettings => 'Impostazioni vocali';

  @override
  String get voiceFeedback => 'Feedback vocale';

  @override
  String get voiceLanguage => 'Lingua vocale';

  @override
  String get voiceSpeed => 'Velocità del parlato';

  @override
  String get voicePitch => 'Tono';

  @override
  String get voicePresets => 'Preset vocali';

  @override
  String get voiceSearch => 'Ricerca vocale';

  @override
  String get modelsTitle => 'Modelli IA';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready di $total pronti';
  }

  @override
  String get modelsDownloadHint => 'Scarica solo ciò che ti serve';

  @override
  String get modelsDownload => 'Scarica';

  @override
  String get modelsCancel => 'Annulla';

  @override
  String get modelsDelete => 'Elimina';

  @override
  String get modelsReady => 'Pronto';

  @override
  String get modelsFailed => 'Fallito';

  @override
  String get modelsDownloading => 'Scaricamento...';

  @override
  String get modelsVerifying => 'Verifica...';

  @override
  String get maskPainterTitle => 'Disegna maschera';

  @override
  String get maskPainterApply => 'Applica';

  @override
  String get maskPainterClear => 'Cancella';

  @override
  String get maskPainterUndo => 'Annulla';

  @override
  String get maskPainterBrushSize => 'Dimensione pennello';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPro => 'Passa a Pro';

  @override
  String get settingsProSub => 'Da 4,99 \$/mese';

  @override
  String get settingsCredits => 'Acquista crediti';

  @override
  String get settingsCreditsSub => 'Aggiungi crediti al tuo account';

  @override
  String get settingsModels => 'Modelli IA';

  @override
  String get settingsModelsSub => 'Scarica/elimina modelli';

  @override
  String get settingsBrand => 'Identità del marchio';

  @override
  String get settingsBrandColor => 'Colore del marchio';

  @override
  String get settingsBrandFont => 'Font preferito';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsSound => 'Effetti sonori';

  @override
  String get settingsHaptics => 'Feedback aptico';

  @override
  String get settingsGeneral => 'Generale';

  @override
  String get settingsClearCache => 'Cancella cache';

  @override
  String get settingsClearHistory => 'Cancella cronologia';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get settingsSupport => 'Supporto';

  @override
  String get settingsFAQ => 'FAQ';

  @override
  String get settingsContact => 'Contattaci';

  @override
  String get settingsRate => 'Valuta l\'app';

  @override
  String get settingsShare => 'Condividi l\'app';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get settingsDeveloper => 'Opzioni sviluppatore';

  @override
  String get settingsMarketplace => 'Integrazione marketplace';

  @override
  String get settingsFavorites => 'Preferiti';

  @override
  String get settingsFeedback => 'Invia feedback';

  @override
  String get settingsUpdate => 'Controlla aggiornamenti';

  @override
  String get settingsAnalytics => 'Statistiche';

  @override
  String get settingsRoadmap => 'Roadmap';

  @override
  String get billingTitle => 'Aggiorna';

  @override
  String get billingUnlock => 'Sblocca tutto';

  @override
  String get billingSubtitle =>
      'Immagini illimitate • Tutti i modelli • Senza filigrana';

  @override
  String get billingLifetime => 'A vita';

  @override
  String get billingLifetimeDesc => 'Pagamento unico, per sempre tuo';

  @override
  String get billingMonthly => 'Pro mensile';

  @override
  String get billingYearly => 'Pro annuale';

  @override
  String get billingYearlySave => 'Risparmia 50%';

  @override
  String get billingCredits => 'Crediti';

  @override
  String get billingRestore => 'Ripristina acquisti';

  @override
  String get billingTrial => 'Prova Pro gratis per 7 giorni';

  @override
  String get billingTrialSub => 'Nessuna carta di credito richiesta';

  @override
  String get billingStart => 'Inizia';

  @override
  String get billingPromoCode => 'Hai un codice promozionale?';

  @override
  String get billingSubscription => 'Stato abbonamento';

  @override
  String get billingPaymentHistory => 'Cronologia pagamenti';

  @override
  String get billingNoPayments => 'Nessun pagamento ancora';

  @override
  String get billingCancel => 'Annulla abbonamento';

  @override
  String get batchTitle => 'Elaborazione batch';

  @override
  String get batchSelect => 'Seleziona';

  @override
  String get batchProcess => 'Elabora tutto';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total elaborati';
  }

  @override
  String get batchProOnly => 'L\'elaborazione batch è Pro';

  @override
  String get complianceTitle => 'Verifica conformità';

  @override
  String get complianceSelectPlatform => 'Seleziona piattaforma';

  @override
  String get complianceCheck => 'Verifica';

  @override
  String compliancePassed(String platform) {
    return 'Pronta per $platform';
  }

  @override
  String get complianceIssues => 'Problemi trovati';

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyEmpty => 'Nessuna cronologia';

  @override
  String get historyEmptySub => 'Le tue modifiche appariranno qui';

  @override
  String get brandTitle => 'Identità del marchio';

  @override
  String get brandLogo => 'Il tuo logo';

  @override
  String get brandColor => 'Colore del marchio';

  @override
  String get brandFont => 'Font';

  @override
  String get brandTagline => 'Slogan (opzionale)';

  @override
  String get brandWatermark => 'Mostra filigrana';

  @override
  String get brandPreview => 'Anteprima';

  @override
  String get brandSave => 'Salva marchio';

  @override
  String get errorNetwork => 'Nessuna connessione internet';

  @override
  String get errorGeneric => 'Qualcosa è andato storto';

  @override
  String get errorDecode => 'Impossibile decodificare l\'immagine';

  @override
  String get errorModelMissing => 'Modello non scaricato';

  @override
  String get errorPermissionDenied => 'Permesso negato';

  @override
  String get errorStorageFull => 'Archiviazione piena';

  @override
  String get confirmDelete => 'Eliminare?';

  @override
  String get confirmDeleteMessage => 'Questa azione non può essere annullata.';

  @override
  String get confirmClear => 'Cancellare?';

  @override
  String get confirmClearMessage => 'Tutti gli elementi saranno rimossi.';

  @override
  String get actionText => 'Testo';

  @override
  String get actionLayers => 'Livelli';

  @override
  String get actionStraighten => 'Raddrizza';

  @override
  String get actionFixAngle => 'Correggi l\'angolo';

  @override
  String get actionQuality => 'Qualità';

  @override
  String get actionAutoFrame => 'Cornice auto';

  @override
  String get actionReadLabel => 'Leggi etichetta';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Reimposta';

  @override
  String get editorDone => 'Fatto';

  @override
  String get editorNoImage => 'Prima carica un\'immagine dalla chat';

  @override
  String get editorNoText => 'Nessun testo trovato in questa foto.';

  @override
  String get editorExportFailed => 'Esportazione non riuscita. Riprova.';

  @override
  String get editorExported => 'Esportato';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsTierLifetime => 'Lifetime attivo';

  @override
  String get settingsTierPro => 'Pro attivo';

  @override
  String get settingsTierFree => 'Gratuito';

  @override
  String get settingsTierLifetimeSub => 'Licenza locale permanente.';

  @override
  String get settingsRestorePurchases => 'Ripristina acquisti';

  @override
  String get settingsViewPlans => 'Vedi i piani Pro e Lifetime';

  @override
  String get settingsSubscriptionStatus => 'Stato abbonamento';

  @override
  String get settingsManagePlan => 'Gestisci il tuo piano';

  @override
  String get settingsPromoCode => 'Codice promozionale';

  @override
  String get settingsRedeemCode => 'Riscatta un codice';

  @override
  String get settingsLocalUsage => 'Statistiche di utilizzo locali';

  @override
  String get settingsInviteFriends => 'Invita amici';

  @override
  String get settingsEarnCredits => 'Guadagna crediti con i referral';

  @override
  String get settingsSeeUpcoming => 'Vedi le funzioni in arrivo';

  @override
  String get settingsBatchProcessing => 'Elaborazione in batch';

  @override
  String get settingsModelsAndCapabilities => 'Modelli e capacità';

  @override
  String get settingsPrivacyAndTerms => 'Privacy e termini';

  @override
  String get settingsReviewChecklist => 'Lista di controllo';

  @override
  String get settingsGettingStarted => 'Per iniziare';

  @override
  String get settingsAboutSub => 'Versione, link, crediti';

  @override
  String get settingsGetLatest => 'Ottieni l\'ultima versione';

  @override
  String get settingsYourSavedImages => 'Le tue immagini salvate';

  @override
  String get settingsHelpUsImprove => 'Aiutaci a migliorare';

  @override
  String get settingsEditorPresets => 'Preset editor';

  @override
  String get settingsSaveCombinations => 'Salva combinazioni di operazioni';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Voce e audio';

  @override
  String get settingsVoiceSettings => 'Impostazioni voce';

  @override
  String get settingsLanguageSpeedPitch => 'Lingua, velocità, tono';

  @override
  String get settingsVoicePresets => 'Preset vocali';

  @override
  String get settingsSavedVoiceCommands => 'Comandi vocali salvati';

  @override
  String get settingsVoiceSearch => 'Ricerca vocale';

  @override
  String get settingsSearchByVoice => 'Cerca la cronologia a voce';

  @override
  String get settingsConfigureLocally => 'Configura localmente';

  @override
  String get settingsProRequired => 'Richiede Pro o Lifetime';

  @override
  String get settingsFullHistory => 'Cronologia completa delle modifiche';

  @override
  String get settingsLatestFive => 'Ultime 5 modifiche riuscite';

  @override
  String get settingsUpTo100 => 'Fino a 100 immagini';

  @override
  String get settingsManagedByPlay => 'gestito da Google Play';

  @override
  String get chatSelectImage => 'Scegli immagine prodotto';

  @override
  String get chatChangeImage => 'Cambia immagine';

  @override
  String get chatSmartSuggestions => 'Suggerimenti intelligenti';

  @override
  String get chatProEnabled => 'Pro attivo';

  @override
  String get chatProEnabledSub => 'Tutte le operazioni locali sono attive.';

  @override
  String chatFreeSub(int count) {
    return 'Tutti gli strumenti, $count foto al mese • filigrana';
  }

  @override
  String get chatRemoveBg => 'Rimuovi sfondo';

  @override
  String get chatSmartProductPhoto => 'Foto prodotto intelligente';

  @override
  String get chatOpenEditor => 'Apri l\'editor';

  @override
  String get chatSelectToBegin => 'Scegli un’immagine prodotto per iniziare';

  @override
  String get homeNoProjects => 'Nessun progetto';

  @override
  String get homeCreateFirst => 'Crea la tua prima foto prodotto';

  @override
  String get homeWelcomeBack => 'Benvenuto';

  @override
  String get chatRemoveBgHint => 'Rimuovi lo sfondo da questa foto';

  @override
  String get chatSmartPhotoHint =>
      'Crea una foto prodotto intelligente su questo dispositivo';

  @override
  String get chatBgFailed => 'Rimozione dello sfondo non riuscita.';

  @override
  String get chatSmartFailed => 'Foto prodotto intelligente non riuscita.';

  @override
  String get chatPickFailed => 'Impossibile aprire questa immagine.';

  @override
  String get suggestDarkTitle => 'L\'immagine è scura';

  @override
  String get suggestDarkBody =>
      'La luminosità è bassa. Migliorare l\'illuminazione?';

  @override
  String get suggestBrightTitle => 'L\'immagine è sovraesposta';

  @override
  String get suggestBrightBody => 'Troppo luminosa. Ridurre le alte luci?';

  @override
  String get suggestLowResTitle => 'Risoluzione bassa';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Ingrandire l\'immagine?';
  }

  @override
  String get suggestBusyBgTitle => 'Sfondo complesso';

  @override
  String get suggestBusyBgBody =>
      'Rimuovere lo sfondo per un aspetto più pulito?';

  @override
  String get suggestFlatBgTitle => 'Sfondo uniforme';

  @override
  String get suggestFlatBgBody => 'Ritaglio pulito disponibile per questa foto';

  @override
  String get suggestNoShadowTitle => 'Nessuna ombra';

  @override
  String get suggestNoShadowBody =>
      'Aggiungere un\'ombra realistica per la profondità?';

  @override
  String get suggestSmallTitle => 'Il prodotto sembra piccolo';

  @override
  String suggestSmallBody(String percent) {
    return 'Il prodotto occupa il $percent% dell\'inquadratura. Ritagliare più vicino?';
  }

  @override
  String get suggestAspectTitle => 'Non quadrata';

  @override
  String get suggestAspectBody => 'I marketplace preferiscono 1:1';

  @override
  String get splashTagline => 'IA sul dispositivo per le foto prodotto';

  @override
  String get batchUnderDevelopment =>
      'L\'elaborazione in batch non è ancora disponibile';

  @override
  String get batchEnabled => 'Batch attivo';

  @override
  String get batchRequiresPro => 'Il batch richiede Pro o Lifetime';

  @override
  String get batchUpTo100 => 'Fino a 100 immagini per operazione.';

  @override
  String get batchChooseOperation => 'Scegli un\'operazione';

  @override
  String get batchSameOperation =>
      'La stessa operazione locale viene applicata a ogni immagine.';

  @override
  String get batchSelectImages => 'Scegli immagini';

  @override
  String batchRetryFailed(int count) {
    return 'Riprova i falliti ($count)';
  }

  @override
  String get batchRetryItem => 'Riprova questa immagine';

  @override
  String get batchPause => 'Sospendi';

  @override
  String get batchResume => 'Riprendi';

  @override
  String get batchAddShadow => 'Aggiungi ombra';

  @override
  String get paywallTitle => 'Sblocca ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Crediti disponibili';

  @override
  String get paywallFreeMonthly => 'Immagini gratuite al mese';

  @override
  String get paywallFreeAnyTool => 'Tutti gli strumenti, con filigrana';

  @override
  String get paywallTrialTitle => 'Prova Pro gratis per 7 giorni';

  @override
  String get paywallTrialSub => 'Nessuna carta di credito richiesta';

  @override
  String get paywallStart => 'Inizia';

  @override
  String get paywallHavePromo => 'Hai un codice promozionale?';

  @override
  String get paywallSectionLifetime => 'A vita';

  @override
  String get paywallSectionSubscriptions => 'Abbonamenti';

  @override
  String get paywallSectionCredits => 'Crediti';

  @override
  String get paywallNotConfigured =>
      'I prodotti non sono ancora disponibili su Google Play.';

  @override
  String get paywallRetryPlay => 'Riprova la connessione a Google Play';

  @override
  String get paywallFinePrint =>
      'I prezzi di Google Play vengono mostrati quando disponibili. I crediti non vengono aggiunti per acquisti in sospeso, non riusciti o ripristinati. L\'accesso Pro richiede un diritto verificato.';

  @override
  String get paywallLifetimeTitle => 'Pro a vita';

  @override
  String get paywallLifetimeSub => 'Tutte le funzioni Pro, per sempre';

  @override
  String paywallSubTitle(String name) {
    return '$name — abbonamento Pro';
  }

  @override
  String get paywallSubSub => 'Accesso Pro; verificato separatamente';

  @override
  String paywallCreditsCount(int count) {
    return '$count crediti';
  }

  @override
  String get modelsPrivacy =>
      'I miglioramenti girano su questo telefono. Nulla viene caricato.';

  @override
  String get modelsAllOffline => 'Tutte le funzioni sono disponibili offline';

  @override
  String modelsMbLeft(int mb) {
    return '$mb MB da installare · scarica una volta, poi offline';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count funzioni · $mb MB';
  }

  @override
  String get modelsInstalled => 'Installato';

  @override
  String get modelsInstalling => 'Installazione…';

  @override
  String modelsInstallMb(int mb) {
    return 'Installa $mb MB';
  }

  @override
  String get modelsRetry => 'Riprova';

  @override
  String get modelsInstall => 'Installa';

  @override
  String modelsRemoveHint(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get modelsDownloadFailed => 'Download non riuscito';

  @override
  String get modelsCorrupt => 'Il download è corrotto. Tocca installa.';

  @override
  String get modelsDownloadFailedHint =>
      'Download non riuscito. Controlla la connessione e riprova.';

  @override
  String get modelsPackCutClean =>
      'Rimuovi sfondi, cancella oggetti, seleziona toccando';

  @override
  String get modelsPackLightDepth =>
      'Profondità reale, ombre, luce da studio, punteggio qualità';

  @override
  String get modelsPackDetail =>
      'Ingrandimento fedele, riparazione dettaglio, denoise';

  @override
  String get modelsPackText =>
      'Leggi l\'etichetta, cancella il testo, separa persone e prodotti';

  @override
  String get modelsPackNameCutClean => 'Ritaglia e pulisci';

  @override
  String get modelsPackNameLightDepth => 'Luce e forma';

  @override
  String get modelsPackNameDetail => 'Dettaglio e nitidezza';

  @override
  String get modelsPackNameText => 'Testo e rilevamento';

  @override
  String errModelMissingPack(String pack) {
    return 'Serve un altro download — $pack in Impostazioni → Pacchetti modelli.';
  }

  @override
  String get errModelMissingGeneric =>
      'Questo strumento richiede un pacchetto modelli. Impostazioni → Pacchetti modelli.';

  @override
  String get errShadow => 'Non è stato possibile aggiungere l\'ombra.';

  @override
  String get errRelight => 'Non è stato possibile cambiare l\'illuminazione.';

  @override
  String get errPortraitBlur => 'Non è stato possibile applicare la sfocatura.';

  @override
  String get errRestore => 'Non è stato possibile riparare la foto.';

  @override
  String get errUpscale => 'Non è stato possibile ingrandire la foto.';

  @override
  String get errInference => 'Il modello non ha potuto elaborare questa foto.';

  @override
  String get errInpaint => 'Non è stato possibile riempire l\'area cancellata.';

  @override
  String get errDepth => 'Non è stato possibile leggere la profondità.';

  @override
  String get errOutputInvalid => 'Il risultato era vuoto. Riprova.';

  @override
  String get errOutputUnreadable =>
      'Non è stato possibile aprire il risultato. Riprova.';

  @override
  String get errRestoreOutputUnreadable =>
      'Non è stato possibile aprire l\'immagine riparata.';

  @override
  String get errDecode => 'Non è stato possibile aprire questo formato.';

  @override
  String get errEncode => 'Non è stato possibile salvare il risultato.';

  @override
  String get errNoStraightLines =>
      'Questa foto non ha bordi dritti netti. Prova con un tavolo, una parete o il bordo di un foglio.';

  @override
  String get errAlreadyLevel => 'Questa foto è già dritta.';

  @override
  String get errNoQuadrilateral =>
      'Non sono stati trovati quattro angoli. Inquadra tutto il foglio o la scatola e riprova.';

  @override
  String get errSaliencyFailed =>
      'Non è stato possibile capire dov\'è il soggetto.';

  @override
  String get errSaliencyUnreadable =>
      'Non è stato possibile leggere dov\'è il soggetto. Riprova.';

  @override
  String get errNoSalientRegion =>
      'In questa foto non risalta nulla. Prova con un soggetto chiaro.';

  @override
  String get errNoColorCast =>
      'I colori di questa foto sembrano già corretti, quindi non è cambiato nulla.';

  @override
  String get errNoFaceFound =>
      'Nessun volto trovato. Questo strumento serve per le foto di persone.';

  @override
  String get errFaceFailed => 'Non è stato possibile schiarire il volto.';

  @override
  String get errOutOfMemory =>
      'Questa foto è troppo grande per questo telefono. Provane una più piccola.';

  @override
  String get errDelegate =>
      'Questo telefono non ha potuto eseguire il modello. Una foto più piccola può funzionare.';

  @override
  String get errPermission =>
      'L\'app ha bisogno del permesso per aprire questo file.';

  @override
  String get errNoSpace => 'Non c\'è spazio libero per salvare il risultato.';

  @override
  String get errFileGone =>
      'Quella foto non è più disponibile. Sceglila di nuovo.';

  @override
  String get errFallback => 'Non ha funzionato.';

  @override
  String get errGatePro =>
      'Questo strumento richiede Pro. Tocca il badge per aggiornare.';

  @override
  String errGateQuota(int count) {
    return 'Le tue $count immagini gratuite del mese sono finite. Passa a Pro per continuare.';
  }

  @override
  String get errGateCredits =>
      'Crediti insufficienti per questo strumento. Apri la schermata Crediti.';

  @override
  String get errWatermark =>
      'Non è stato possibile applicare la filigrana gratuita, quindi non è stato salvato nulla.';

  @override
  String get errCreditsMoved =>
      'I crediti sono cambiati prima della fine. Riprova.';

  @override
  String get errQuotaRace =>
      'Le immagini gratuite sono finite prima della fine. Passa a Pro.';

  @override
  String get chatHistoryTitle => 'Cronologia chat';

  @override
  String get chatHistoryClearTitle => 'Cancellare la cronologia?';

  @override
  String get chatHistoryClearBody => 'Non può essere annullato';

  @override
  String get chatHistoryEmptyTitle => 'Ancora nessuna cronologia';

  @override
  String get chatHistoryEmptySub => 'Le tue modifiche appariranno qui';

  @override
  String get historyOpRemoveBg => 'Sfondo rimosso';

  @override
  String get historyOpEnhance => 'Migliorata';

  @override
  String get historyOpShadow => 'Ombra aggiunta';

  @override
  String get historyOpRelight => 'Illuminazione cambiata';

  @override
  String get historyOpWhiteBalance => 'Colori bilanciati';

  @override
  String get historyOpInpaint => 'Oggetto rimosso';

  @override
  String get historyOpDeblur => 'Nitidezza';

  @override
  String get historyOpLowLight => 'Schiarita';

  @override
  String get historyOpUpscale => 'Ingrandita';

  @override
  String get historyOpPortraitBlur => 'Sfondo sfocato';

  @override
  String get historyOpFaceBrighten => 'Volto schiarito';

  @override
  String get historyOpStraighten => 'Raddrizzata';

  @override
  String get historyOpPerspectiveFix => 'Prospettiva corretta';

  @override
  String get historyOpAiEdit => 'Modifica IA';

  @override
  String get timeJustNow => 'Proprio ora';

  @override
  String timeMinutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h fa';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count g fa';
  }

  @override
  String get smartAnalysisTitle => 'Analisi intelligente';

  @override
  String get ratingTitle => 'Ti piace ProductChat?';

  @override
  String get ratingRateNow => 'Valuta ora';

  @override
  String get errorBoundaryTitle => 'Qualcosa è andato storto';

  @override
  String get errorBoundaryBody =>
      'Abbiamo registrato l\'errore. Riprova o riavvia l\'app.';

  @override
  String get betaGotIt => 'Ho capito';

  @override
  String get later => 'Più tardi';

  @override
  String get ratingBody =>
      'La tua valutazione ci aiuta a migliorare e a raggiungere più venditori.';

  @override
  String get errorDetails => 'Dettagli errore';

  @override
  String get debugDetails => 'Dettagli';

  @override
  String get errorUnknown => 'Sconosciuto';

  @override
  String get errorNoStack => 'Nessuna traccia dello stack';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'PRESTO';

  @override
  String get betaFeatureTitle => 'Funzione in beta';

  @override
  String get betaFeatureBody =>
      'Questa funzione è in beta. Il tuo parere ci aiuta a migliorarla.';

  @override
  String get betaMiGan => 'Il primo uso scarica un modello di ~30 MB';

  @override
  String get betaRealEsrgan => 'Il primo uso scarica un modello di ~67 MB';

  @override
  String get betaBatch => 'Beta: consigliati lotti fino a 50 immagini';

  @override
  String get betaBrand => 'Beta: il tuo parere ci aiuta a migliorare';

  @override
  String get betaRecipes => 'Ricette con un tocco — qualità beta';

  @override
  String get betaRelight => 'Illuminazione avanzata: il tuo parere è benvenuto';

  @override
  String get subTitle => 'Abbonamento';

  @override
  String get subLifetimePro => 'Pro a vita';

  @override
  String get subProActive => 'Pro attivo';

  @override
  String get subFreeTrial => 'Prova gratuita';

  @override
  String get subFreeTier => 'Piano gratuito';

  @override
  String get subForeverYours => 'Tuo per sempre';

  @override
  String subRenewsIn(int count) {
    return 'Si rinnova tra $count giorni';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Restano $count giorni';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining di $total immagini gratuite questo mese';
  }

  @override
  String get subFreeQuota => 'Quota gratuita';

  @override
  String get subUsed => 'Usate';

  @override
  String get subRemaining => 'Rimanenti';

  @override
  String get subNextReset => 'Prossimo azzeramento';

  @override
  String get subCreditsBalance => 'Saldo crediti';

  @override
  String subCreditsCount(int count) {
    return '$count crediti';
  }

  @override
  String get subBuyMore => 'Acquista altri';

  @override
  String get subUpgradeToPro => 'Passa a Pro';

  @override
  String get subPaymentHistory => 'Cronologia pagamenti';

  @override
  String get subNoPayments => 'Ancora nessun pagamento';

  @override
  String get subManage => 'Gestisci';

  @override
  String get subRestorePurchases => 'Ripristina acquisti';

  @override
  String get subPurchasesRestored => 'Acquisti ripristinati';

  @override
  String get subRefundPolicy => 'Politica di rimborso';

  @override
  String get subCancelSubscription => 'Annulla abbonamento';

  @override
  String get subCancelTitle => 'Annullare l’abbonamento?';

  @override
  String get subCancelBody =>
      'Per annullare, vai nelle impostazioni del tuo store:\n\n• Google Play: Abbonamenti\n• App Store: Abbonamenti';

  @override
  String get promoTitle => 'Codice promo';

  @override
  String get promoHeading => 'Hai un codice promo?';

  @override
  String get promoSubheading => 'Inseriscilo sotto per sbloccare i premi';

  @override
  String get promoRedeem => 'Riscatta';

  @override
  String get promoDebugExamples => 'Codici di esempio (solo build di debug):';

  @override
  String promoCreditsAdded(int count) {
    return 'Aggiunti $count crediti';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro attivato per $count giorni';
  }

  @override
  String promoDiscountApplied(int count) {
    return 'Sconto del $count% applicato';
  }

  @override
  String get promoApplied => 'Codice applicato';

  @override
  String get promoEnterCode => 'Inserisci un codice';

  @override
  String get promoAlreadyUsed => 'Codice già utilizzato';

  @override
  String get promoInvalid => 'Codice non valido';

  @override
  String get promoExpired => 'Codice scaduto';

  @override
  String get refundTitle => 'Politica di rimborso';

  @override
  String get refundUpdated => 'Ultimo aggiornamento: 15 settembre 2026';

  @override
  String get refundPrecedence =>
      'Questa traduzione è fornita per comodità. In caso di difformità prevale la versione inglese.';

  @override
  String get refundS1Title => '1. Panoramica';

  @override
  String get refundS1Body =>
      'Vogliamo che tu sia pienamente soddisfatto di ProductChat Studio. In caso contrario, questa politica spiega le tue opzioni.';

  @override
  String get refundS2Title => '2. Abbonamenti';

  @override
  String get refundS2Body =>
      'Gli abbonamenti sono gestiti da Google Play o dall’App Store.\n\nRimborsi per gli abbonamenti:\n• Entro 48 ore: contatta direttamente lo store\n• Dopo 48 ore: il rimborso è a discrezione dello store\n• Disdetta: mantieni Pro fino alla fine del periodo fatturato';

  @override
  String get refundS3Title => '3. Crediti';

  @override
  String get refundS3Body =>
      'I crediti si consumano al primo utilizzo.\n\nRimborsabili:\n• Crediti non utilizzati entro 14 giorni dall’acquisto\n• Rimborso completo meno le commissioni di elaborazione del pagamento\n\nNon rimborsabili:\n• Crediti già utilizzati per operazioni\n• Crediti oltre 14 giorni dall’acquisto';

  @override
  String get refundS4Title => '4. Acquisto a vita';

  @override
  String get refundS4Body =>
      'Gli acquisti a vita sono rimborsabili entro 14 giorni se non utilizzati.\n\nDopo 14 giorni il rimborso è previsto solo in caso di:\n• guasto tecnico che impedisce l’uso\n• acquisto duplicato accidentale\n• transazione non autorizzata verificata';

  @override
  String get refundS5Title => '5. Storni di pagamento';

  @override
  String get refundS5Body =>
      'Se avvii uno storno (contestazione) presso la tua banca:\n• il tuo accesso Pro sarà sospeso immediatamente\n• il tuo account sarà segnalato\n• i crediti residui potrebbero essere annullati\n• sarà necessario un nuovo acquisto per ripristinare l’accesso\n\nTi invitiamo a contattarci prima a support@productchat.app';

  @override
  String get refundS6Title => '6. Prova gratuita';

  @override
  String get refundS6Body =>
      'La prova gratuita di 7 giorni è disponibile una volta per utente.\n\nProva:\n• Concede pieno accesso Pro\n• Passa al piano gratuito (senza addebiti) se non ti abboni\n• Non può essere ripetuta sullo stesso account';

  @override
  String get refundS7Title => '7. Contatti';

  @override
  String get refundS7Body =>
      'Per richieste di rimborso:\nEmail: refunds@productchat.app\nTempo di risposta: entro 48 ore\n\nIncludi:\n• il tuo ID ordine\n• il motivo del rimborso\n• screenshot se applicabile';

  @override
  String get onboardTitle => 'Per iniziare';

  @override
  String get onboardHeading =>
      'Crea foto prodotto migliori sul tuo dispositivo';

  @override
  String get onboardBody =>
      'Scegli un’immagine, rimuovi lo sfondo o migliora la luce e controlla ogni risultato prima dell’esportazione. Le operazioni locali non caricano le tue immagini.';

  @override
  String get onboardStart => 'Inizia a modificare';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Sito web';

  @override
  String get aboutContact => 'Contatti';

  @override
  String get aboutPrivacy => 'Informativa sulla privacy';

  @override
  String get aboutTerms => 'Termini di servizio';

  @override
  String get aboutOpenSource => 'Open source';

  @override
  String get aboutModelLicenses => 'Licenze dei modelli';

  @override
  String get aboutView => 'Apri';

  @override
  String get aboutMadeWith => 'Realizzato con cura dal team ProductChat';

  @override
  String get routePageNotFound => 'Pagina non trovata';

  @override
  String get routeGoHome => 'Vai alla home';

  @override
  String get routeUnableToOpen => 'Impossibile aprire';

  @override
  String get routeImageRequired => 'È necessaria un’immagine.';

  @override
  String get routeComparisonRequired =>
      'Sono necessarie due immagini per il confronto.';

  @override
  String get historyClearTooltip => 'Cancella cronologia';

  @override
  String get historyEmptyEdits => 'Nessuna modifica riuscita finora.';

  @override
  String get historyDeleteTooltip => 'Elimina voce';

  @override
  String historyFreeLimit(int count) {
    return 'La versione gratuita mostra le ultime $count modifiche riuscite. Pro e A vita sbloccano tutta la cronologia.';
  }

  @override
  String get timelineTitle => 'Cronologia';

  @override
  String get timelineAll => 'Tutti';

  @override
  String get timelineEmptyTitle => 'Nessuna attività';

  @override
  String get timelineEmptySub =>
      'Le tue modifiche appariranno qui in ordine cronologico';

  @override
  String get timelineToday => 'Oggi';

  @override
  String get timelineYesterday => 'Ieri';

  @override
  String get timelineUnknownDate => 'Data sconosciuta';

  @override
  String get recipesTitle => 'Ricette';

  @override
  String get recipeCleanTitle => 'Sfondo pulito';

  @override
  String get recipeCleanBody =>
      'Rimuovi lo sfondo sul dispositivo, poi controlla il risultato trasparente.';

  @override
  String get recipeShadowTitle => 'Ombra del prodotto';

  @override
  String get recipeShadowBody =>
      'Ancora il prodotto con un’ombra ricavata dalla sua profondità. Richiede Pro o A vita.';

  @override
  String get recipeExportTitle => 'Prepara per l\'esportazione';

  @override
  String get recipeExportBody =>
      'Scegli formato e dimensione di output dopo aver controllato la modifica.';

  @override
  String get presetsTitle => 'Preimpostazioni editor';

  @override
  String get presetsEmptyTitle => 'Nessuna preimpostazione';

  @override
  String get presetsEmptySub =>
      'Salva le tue combinazioni di operazioni preferite';

  @override
  String get presetsNew => 'Nuova preimpostazione';

  @override
  String get presetsNameHint => 'Nome della preimpostazione';

  @override
  String presetsCount(int count) {
    return '$count operazioni';
  }

  @override
  String get brandPrimaryColor => 'Colore primario';

  @override
  String get brandSecondaryColor => 'Colore secondario';

  @override
  String get brandSaved => 'Marchio salvato';

  @override
  String get brandUpload => 'Carica';

  @override
  String get complianceReviewTitle => 'Lista di controllo';

  @override
  String get complianceGuidelinesOnly =>
      'Solo linee guida: non è una certificazione legale';

  @override
  String get complianceReviewBeforeUse => 'Verifica prima dell’uso commerciale';

  @override
  String get complianceItemOwnership =>
      'Conferma di possedere l’immagine originale o di poterla modificare.';

  @override
  String get complianceItemEdges =>
      'Controlla bordi, testo, loghi e ombre generate.';

  @override
  String get complianceItemLicence =>
      'Conferma che il modello scelto e il risultato siano consentiti per il tuo uso.';

  @override
  String get complianceDisclaimer =>
      'Questa lista è indicativa e non è consulenza legale. L’app non certifica diritti, licenze o conformità normativa.';

  @override
  String get analyticsTitle => 'Statistiche';

  @override
  String get analyticsTotalEvents => 'Eventi totali';

  @override
  String get analyticsEventTypes => 'Tipi di evento';

  @override
  String get analyticsTopEvents => 'Eventi principali';

  @override
  String get analyticsEmptyTitle => 'Nessun evento';

  @override
  String get analyticsEmptySub => 'Le statistiche d’uso appariranno qui';

  @override
  String get roadmapTitle => 'Roadmap del prodotto';

  @override
  String get roadmapComingSoon => 'In arrivo';

  @override
  String get roadmapComingSoonSub =>
      'Funzioni su cui stiamo lavorando per le prossime versioni';

  @override
  String roadmapPhase(int count) {
    return 'Fase $count';
  }

  @override
  String get roadmapPlanned => 'Pianificato';

  @override
  String get roadmapVirtualModelsTitle => 'Modelli virtuali IA';

  @override
  String get roadmapVirtualModelsBody =>
      'Sostituisci il manichino con un modello umano generato';

  @override
  String get roadmapImageToVideoTitle => 'Immagine in video';

  @override
  String get roadmapImageToVideoBody =>
      'Trasforma una foto prodotto in un breve video';

  @override
  String get roadmapColorChangeTitle => 'Cambia il colore del prodotto';

  @override
  String get roadmapColorChangeBody =>
      'Cambia i colori del prodotto senza rifare le foto';

  @override
  String get roadmapLifestyleTitle => 'Scene lifestyle';

  @override
  String get roadmapLifestyleBody =>
      'Colloca il prodotto su legno, marmo e altro';

  @override
  String get roadmapAbTestingTitle => 'Test A/B';

  @override
  String get roadmapAbTestingBody =>
      'Confronta due immagini per trovare la migliore';

  @override
  String get roadmapCompetitorTitle => 'Analisi dei concorrenti';

  @override
  String get roadmapCompetitorBody =>
      'Scopri come le tue immagini si confrontano con i concorrenti';

  @override
  String get roadmap3dTitle => 'Visualizzazione 3D del prodotto';

  @override
  String get roadmap3dBody => 'Converti una foto in un modello 3D';

  @override
  String get roadmapArTitle => 'Anteprima AR';

  @override
  String get roadmapArBody => 'Anteprima il prodotto in uno spazio reale';

  @override
  String get roadmapB2bTitle => 'API B2B';

  @override
  String get roadmapB2bBody => 'Collegati a Shopify o WooCommerce';

  @override
  String get roadmapCloudTitle => 'Sincronizzazione cloud';

  @override
  String get roadmapCloudBody => 'Sincronizza tra i tuoi dispositivi';

  @override
  String get voiceSearchHint => 'Cerca... es. «sfondo oggi»';

  @override
  String voiceListeningWith(String text) {
    return 'In ascolto: «$text»';
  }

  @override
  String get voiceNoResults => 'Nessun risultato: prova un’altra ricerca';

  @override
  String get aiDescriptionTitle => 'Descrizione IA';

  @override
  String aiDescriptionError(String message) {
    return 'Errore: $message';
  }

  @override
  String get aiDescTitleLabel => 'Titolo';

  @override
  String get aiDescBodyLabel => 'Descrizione';

  @override
  String get aiDescTagsLabel => 'Tag';

  @override
  String get aiDescSwitchToEnglish => 'Passa all’inglese';

  @override
  String get aiDescSwitchToArabic => 'Passa all’arabo';

  @override
  String get copied => 'Copiato';

  @override
  String get favoritesTitle => 'Preferiti';

  @override
  String get favoritesEmptyTitle => 'Nessun preferito';

  @override
  String get favoritesEmptySub =>
      'Tocca il cuore per salvare le tue immagini migliori';

  @override
  String get voicePresetsEmptyTitle => 'Nessun preset';

  @override
  String get voicePresetsEmptySub => 'Salva i tuoi comandi vocali più usati';

  @override
  String get voicePresetsLoadDefaults => 'Carica predefiniti';

  @override
  String get voicePresetNew => 'Nuovo preset vocale';

  @override
  String get voicePresetPhrase => 'Frase vocale';

  @override
  String get voicePresetPhraseHint => 'rimuovi sfondo';

  @override
  String get voicePresetOperation => 'Operazione';

  @override
  String get voiceFeedbackSub => 'Conferma le operazioni a voce';

  @override
  String get voiceAutoSpeak => 'Leggi i risultati ad alta voce';

  @override
  String get voiceAutoSpeakSub => 'Leggi i risultati a voce alta';

  @override
  String get voiceWakeWord => 'Parola di attivazione';

  @override
  String get voiceWakeWordSub => 'In arrivo';

  @override
  String get voiceSectionFeatures => 'Funzioni';

  @override
  String get voiceSectionLanguage => 'Lingua';

  @override
  String get voiceSectionSpeech => 'Voce';

  @override
  String get voiceSectionTest => 'Prova';

  @override
  String get voiceSectionAvailable => 'Voci disponibili';

  @override
  String get voiceTestText => 'Testo di prova';

  @override
  String get voiceTestHint => 'Scrivi qualcosa da leggere';

  @override
  String get tipsTitle => 'Consigli e trucchi';

  @override
  String get tipsGetStarted => 'Inizia';

  @override
  String get tipsChatTitle => 'Parla con la tua immagine';

  @override
  String get tipsChatBody =>
      'Scrivi «rimuovi sfondo» o «aggiungi ombra» e l’IA fa il resto.';

  @override
  String get tipsAnalysisTitle => 'Lascia che l’IA suggerisca miglioramenti';

  @override
  String get tipsAnalysisBody =>
      'Carica un’immagine: viene analizzata automaticamente con fino a 5 suggerimenti.';

  @override
  String get tipsVoiceTitle => 'Usa i comandi vocali';

  @override
  String get tipsVoiceBody =>
      'Tocca il microfono e pronuncia il comando in 17 lingue.';

  @override
  String get tipsBatchTitle => 'Elabora 100 immagini alla volta';

  @override
  String get tipsBatchBody =>
      'Elabora molte immagini insieme con rimozione automatica dello sfondo.';

  @override
  String get tipsBrandTitle => 'Salva il tuo marchio';

  @override
  String get tipsBrandBody =>
      'Applica logo, colori e font a ogni esportazione.';

  @override
  String get tipsComplianceTitle => 'Verifica la conformità ai marketplace';

  @override
  String get tipsComplianceBody =>
      'Verifica la tua immagine rispetto ai requisiti di Amazon, Etsy e Shopify.';

  @override
  String get tipsModelsTitle => 'Scarica i modelli IA';

  @override
  String get tipsModelsBody =>
      'Installa i pacchetti che ti servono, dalla rimozione dello sfondo al riconoscimento del testo.';

  @override
  String get tipsPrivacyTitle => 'Le tue foto restano private';

  @override
  String get tipsPrivacyBody =>
      'Tutta l’elaborazione avviene sul tuo dispositivo. Niente viene caricato.';

  @override
  String get supportTitle => 'Assistenza';

  @override
  String get supportBeforeTitle => 'Prima di contattare l’assistenza';

  @override
  String get supportBeforeBody =>
      'Annota la versione dell’app, quella di Android, il modello del dispositivo, l’operazione eseguita e se il problema persiste con un’immagine più piccola.';

  @override
  String get supportPrivacyTitle => 'Nota sulla privacy';

  @override
  String get supportPrivacyBody =>
      'Non inviare immagini di prodotto o token di acquisto in una richiesta di assistenza senza aver valutato le implicazioni sulla privacy.';

  @override
  String get faqTitle => 'Domande frequenti';

  @override
  String get faqWhereTitle => 'Dove vengono elaborate le immagini?';

  @override
  String get faqWhereBody =>
      'Le operazioni di modifica locale girano sul dispositivo. La pipeline locale non carica immagini.';

  @override
  String get faqFreeTitle => 'Cosa include il piano gratuito?';

  @override
  String faqFreeBody(int count) {
    return 'Il piano gratuito include ogni strumento tranne i due riservati a Pro, per $count immagini al mese UTC, con filigrana.';
  }

  @override
  String get faqRestoreTitle => 'Cosa fa «Ripristina acquisti»?';

  @override
  String get faqRestoreBody =>
      'Ripristina chiede a Google Play di reinviare gli acquisti di abbonamento o a vita idonei. I crediti consumabili non vengono ripristinati.';

  @override
  String get legalTitle => 'Privacy e condizioni';

  @override
  String get legalPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio elabora sul dispositivo stesso le immagini di prodotto che selezioni quando usi le funzioni IA locale. La pipeline di modifica locale non carica immagini. I download dei modelli usano il repository di modelli configurato.';

  @override
  String legalPublicPolicy(String url) {
    return 'Informativa pubblica: $url';
  }

  @override
  String get legalTerms => 'Condizioni d’uso';

  @override
  String get legalTermsBody =>
      'Sei responsabile delle immagini che modifichi ed esporti. I risultati IA sono un aiuto alla modifica e vanno verificati prima dell’uso commerciale. Si applicano i termini di fatturazione e dello store quando gli acquisti sono attivi.';

  @override
  String get legalRetentionTitle => 'Conservazione dei dati';

  @override
  String get legalRetentionBody =>
      'Le immagini selezionate e i risultati IA locali restano sul dispositivo a meno che tu non li condivida o esporti esplicitamente. Impostazioni durevoli e una Cronologia locale limitata sono salvate sul dispositivo con metadati con versione. Eliminare un elemento della Cronologia elimina il risultato registrato se il file è ancora disponibile; svuotare la Cronologia rimuove i risultati registrati. Il sistema operativo può anche rimuovere file di cache.';

  @override
  String get legalOpenPolicy => 'Apri l’informativa sulla privacy pubblica';

  @override
  String get updateTitle => 'Controlla aggiornamenti';

  @override
  String get updateChecking => 'Controllo aggiornamenti...';

  @override
  String get updateAvailable => 'Aggiornamento disponibile!';

  @override
  String get updateUpToDate => 'Sei aggiornato';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'La versione $latest è disponibile. Attuale: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Versione attuale: $current';
  }

  @override
  String get updateNow => 'Aggiorna ora';

  @override
  String get updateCheckAgain => 'Controlla di nuovo';

  @override
  String get feedbackTitle => 'Invia un feedback';

  @override
  String get feedbackIntro => 'Il tuo feedback ci aiuta a migliorare';

  @override
  String get feedbackCategory => 'Categoria';

  @override
  String get feedbackBug => 'Segnala un bug';

  @override
  String get feedbackSuggestion => 'Suggerisci una funzione';

  @override
  String get feedbackUi => 'Feedback su UI/UX';

  @override
  String get feedbackPerformance => 'Problema di prestazioni';

  @override
  String get feedbackOther => 'Altro';

  @override
  String get feedbackRate => 'Valuta la tua esperienza';

  @override
  String get feedbackMessage => 'Il tuo messaggio';

  @override
  String get feedbackMessageHint => 'Descrivi il tuo feedback in dettaglio...';

  @override
  String get feedbackEmail => 'Email (facoltativa)';

  @override
  String get feedbackEmailHint => 'tu@esempio.it';

  @override
  String get feedbackSubmit => 'Invia';

  @override
  String get feedbackEmptyMessage => 'Inserisci il tuo feedback';

  @override
  String get feedbackThanks => 'Grazie per il tuo feedback!';

  @override
  String get referralTitle => 'Invita amici';

  @override
  String get referralYourCode => 'Il tuo codice personale';

  @override
  String get referralShare => 'Condividi';

  @override
  String referralSuccesses(int count) {
    return 'Inviti riusciti: $count';
  }

  @override
  String get referralApply => 'Applica';

  @override
  String referralShareMessage(String link) {
    return 'Prova ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Integrazione marketplace';

  @override
  String get marketplaceStoreUrl => 'URL del negozio';

  @override
  String get marketplaceAccessToken => 'Token di accesso';

  @override
  String get marketplaceConsumerKey => 'Chiave consumer';

  @override
  String get marketplaceConsumerSecret => 'Segreto consumer';

  @override
  String get marketplaceConnect => 'Connetti';

  @override
  String get marketplaceDisconnect => 'Disconnetti';

  @override
  String marketplaceConnected(String name) {
    return '$name connesso';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Codice applicato. Aggiunti $count crediti.';
  }

  @override
  String get referralStatusInvalid => 'Questo codice non è valido.';

  @override
  String get referralStatusAlreadyUsed => 'Hai già usato questo codice.';

  @override
  String get referralStatusOwnCode => 'È il tuo codice.';

  @override
  String get referralStatusLimitReached => 'Hai raggiunto il limite di inviti.';

  @override
  String get marketplaceConnectedState => 'Connesso';

  @override
  String get marketplaceNotConnected => 'Non connesso';

  @override
  String get marketplaceNote => 'Nota';

  @override
  String get marketplaceNoteBody =>
      'Dopo la connessione puoi caricare immagini direttamente dall’editor. Tutte le credenziali sono salvate solo localmente sul dispositivo.';

  @override
  String get marketplaceSave => 'Salva';

  @override
  String get permPhotoTitle => 'Accesso alle foto';

  @override
  String get permPhotoBody =>
      'ProductChat Studio ha bisogno di accedere alle tue foto per farti scegliere un’immagine di prodotto da modificare. Puoi cambiare questa autorizzazione in seguito nelle Impostazioni di Android.';

  @override
  String get permNotNow => 'Non ora';

  @override
  String get permContinue => 'Continua';

  @override
  String get permDisabledTitle => 'L’accesso alle foto è disattivato';

  @override
  String get permDisabledBody =>
      'Attiva l’autorizzazione Foto nelle Impostazioni di Android per scegliere immagini di prodotto.';

  @override
  String get permOpenSettings => 'Apri impostazioni';

  @override
  String get smartStepRemoveBg => 'Rimozione dello sfondo';

  @override
  String get smartStepReplaceBg => 'Sostituzione dello sfondo';

  @override
  String get smartStepInpaint => 'Riempimento dell’area mascherata';

  @override
  String get smartStepRelight => 'Correzione dell’illuminazione';

  @override
  String get smartStepShadow => 'Creazione dell’ombra del prodotto';

  @override
  String get smartStepCrop => 'Inquadratura del prodotto';

  @override
  String get smartStepEnhance => 'Miglioramento dei dettagli';

  @override
  String get smartStepFidelity => 'Verifica che il prodotto sia invariato';

  @override
  String get smartStepCompliance => 'Verifica dei requisiti del marketplace';

  @override
  String get smartStepExport => 'Esportazione del risultato';

  @override
  String get smartErrCancelled => 'Elaborazione annullata.';

  @override
  String get smartErrNoInput =>
      'Impossibile aprire l’immagine. Sceglila di nuovo.';

  @override
  String get smartErrAnalysis => 'Impossibile analizzare l’immagine.';

  @override
  String get smartErrFidelity =>
      'Il risultato ha modificato troppo il prodotto, quindi non è stato salvato. Prova una modifica più lieve.';

  @override
  String get smartErrExport => 'L’esportazione non ha prodotto alcun file.';

  @override
  String smartErrStep(String step) {
    return 'Un passaggio dell’elaborazione non è riuscito: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Colore variato del $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Contorno del prodotto variato del $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Proporzioni del prodotto variate del $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Dettaglio dei bordi variato del $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Illuminazione variata del $percent%';
  }

  @override
  String get fidelityDecode => 'Impossibile rileggere l’immagine modificata.';

  @override
  String get fidelityFailed =>
      'Impossibile eseguire il controllo del prodotto.';

  @override
  String get fidelityOk => 'Il prodotto sembra invariato.';

  @override
  String get fidelityChangedTitle => 'La modifica ha cambiato il prodotto';

  @override
  String get complianceIssueDecode => 'Impossibile leggere l’immagine.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Attuale $width×$height. Richiesti almeno ${minSize}px.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Consigliato: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'È preferibile un’immagine quadrata (1:1).';

  @override
  String get complianceIssueBgNotWhite =>
      'Lo sfondo non è bianco puro (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Il prodotto occupa il $percent%. Amazon richiede $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Il file è $mb MB. Si consiglia meno di $limit MB.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Atteso $expected, ottenuto $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'Il PNG ha aree trasparenti, cosa che uno sfondo bianco non consente.';

  @override
  String complianceFixResize(int size) {
    return 'Ridimensiona a $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Ingrandisci a $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Ritaglia in un quadrato';

  @override
  String get complianceFixReplaceBg => 'Rimuovi o sostituisci lo sfondo';

  @override
  String get complianceFixCropCloser =>
      'Ritaglia più vicino o ingrandisci il prodotto';

  @override
  String get complianceFixCompress => 'Comprimi l’immagine';

  @override
  String complianceFixReformat(String format) {
    return 'Esporta come $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Appiattisci su uno sfondo bianco';

  @override
  String get fidelityTitle => 'Controllo del prodotto';

  @override
  String get fidelityShowDetails => 'Mostra dettagli';

  @override
  String complianceNeedsWork(String platform) {
    return 'Qualcosa da correggere per $platform';
  }

  @override
  String get compareTitle => 'Confronta';

  @override
  String get filtersTitle => 'Filtri';

  @override
  String get filtersIntensity => 'Intensità';

  @override
  String get actionRemoveText => 'Cancella testo';

  @override
  String get actionSearchableExport => 'Immagine ricercabile';

  @override
  String get homeSectionClean => 'Ritaglia e pulisci';

  @override
  String get homeSectionLight => 'Luce e forma';

  @override
  String get homeSectionDetail => 'Dettaglio e nitidezza';

  @override
  String get homeSectionText => 'Testo e controlli';

  @override
  String get actionPortraitCutout => 'Ritaglia persona';

  @override
  String get actionBeautyLight => 'Luce viso';

  @override
  String get actionTapToSelect => 'Tocca per selezionare';

  @override
  String get tapToSelectHint =>
      'Tocca l’oggetto da tenere. Viene ritagliato solo ciò che tocchi.';

  @override
  String get actionReplaceBg => 'Sostituisci sfondo';

  @override
  String get backdropWhite => 'Bianco';

  @override
  String get backdropLightGrey => 'Grigio chiaro';

  @override
  String get backdropWarmGrey => 'Grigio caldo';

  @override
  String get backdropCream => 'Crema';

  @override
  String get backdropCharcoal => 'Antracite';

  @override
  String get backdropContactShadow => 'Ombra di contatto';

  @override
  String get backdropContactShadowHint =>
      'Fa sembrare che il prodotto sia appoggiato su una superficie';

  @override
  String get actionPublish => 'Prepara per la vendita';

  @override
  String get publishChoosePlatform => 'Su quale marketplace pubblichi?';

  @override
  String get publishPrepare => 'Prepara l’immagine';

  @override
  String get publishWorking => 'Preparazione…';

  @override
  String publishRuleSize(int size) {
    return 'Almeno ${size}px sul lato lungo';
  }

  @override
  String get publishRuleSquare => 'Preferibile quadrato (1:1)';

  @override
  String get publishRuleAnyShape => 'Qualsiasi forma è accettata';

  @override
  String publishRuleBackground(String hex) {
    return 'Sfondo $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Sotto $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Apri nell’editor';

  @override
  String get actionExtend => 'Espandi tela';

  @override
  String get extendSquare => 'Quadrato';

  @override
  String get extendPortrait45 => 'Verticale 4:5';

  @override
  String get extendStory => 'Storia 9:16';

  @override
  String get extendWide => 'Largo 16:9';

  @override
  String get extendChooseShape => 'Scegli la forma che ti serve';

  @override
  String extendGenerated(int percent) {
    return 'Il $percent% del risultato è generato';
  }

  @override
  String get extendAlreadyThisShape => 'Questa foto ha già questa forma';

  @override
  String extendSize(int width, int height) {
    return 'Risultato: $width × $height';
  }

  @override
  String get obSkip => 'Salta';

  @override
  String get obNext => 'Avanti';

  @override
  String get obBack => 'Indietro';

  @override
  String get obStart => 'Inizia';

  @override
  String get obP1Title => 'Le tue foto prodotto, fatte bene';

  @override
  String get obP1Body =>
      'Venti strumenti in una sola app: ritaglia il prodotto, pulisci lo sfondo, correggi la luce, leggi un\'etichetta o adatta la misura per un marketplace — senza saper progettare.';

  @override
  String get obP2Title => 'Scegli una foto, poi tocca uno strumento';

  @override
  String get obP2Body =>
      'Parti dalla schermata iniziale. Ogni pulsante fa un lavoro, mostra il risultato e tiene l\'originale intatto, così puoi confrontare e annullare.';

  @override
  String get obP3Title => 'Funziona senza internet';

  @override
  String get obP3Body =>
      'I modelli AI girano su questo telefono. Dopo il download una tantum, modifichi in aereo, in un seminterrato, ovunque — senza che la perdita di segnale blocchi il lavoro.';

  @override
  String get obP4Title => 'Risultati veri, non filtri';

  @override
  String get obP4Body =>
      'Il ritaglio è separato da un modello di segmentazione, lo sfocato segue la profondità reale e le foto si ingrandiscono recuperando dettaglio. Niente qui è un livello di colore.';

  @override
  String get obP5Title => 'Le tue foto non lasciano mai il telefono';

  @override
  String get obP5Body =>
      'Niente account, niente upload, niente server. Non raccogliamo, conserviamo né vendiamo le tue immagini o i tuoi dati. Tutto resta su questo dispositivo e si cancella azzerando i dati dell\'app.';

  @override
  String get obPrivB1 => 'Nessuna immagine lascia questo dispositivo';

  @override
  String get obPrivB2 => 'Nessun account e nessun accesso richiesto';

  @override
  String get obPrivB3 => 'Non vendiamo né condividiamo i tuoi dati';

  @override
  String get obPrivB4 => 'Puoi cancellare tutto in qualsiasi momento';

  @override
  String get obPrivReadFull => 'Leggi l\'informativa completa';

  @override
  String settingsFreeTierSub(int count) {
    return 'Tutti gli strumenti, con $count immagini al mese.';
  }

  @override
  String get chatNeedImage => 'Carica prima un\'immagine';

  @override
  String get chatQuotaExhausted => 'La quota mensile gratuita è esaurita. Passa a Pro per continuare.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Questa modifica richiede $cost crediti. Ne hai $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Fatto in $ms ms';
  }

  @override
  String get chatEditFailed => 'Impossibile completare la modifica.';

  @override
  String get chatConversationUnsupported => 'La modifica conversazionale non è disponibile offline. Usa gli strumenti dell\'editor locale.';

  @override
  String get chatMaskRequired => 'Seleziona prima l\'area che vuoi modificare.';

  @override
  String get chatBatchUnsupported => 'La modifica in blocco non è disponibile qui. Apri Blocco dal menu.';
}
