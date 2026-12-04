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
  String modelsReadyCount(Object ready, Object total) {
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
  String batchProgress(Object done, Object total) {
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
  String get compliancePassed => 'Superato';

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
}
