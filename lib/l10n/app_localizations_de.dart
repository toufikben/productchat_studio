// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'Konversationelle KI für Produktfotos';

  @override
  String get navHome => 'Start';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Stapel';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get actionRemoveBg => 'Hintergrund entfernen';

  @override
  String get actionEnhance => 'Verbessern';

  @override
  String get actionShadow => 'Schatten';

  @override
  String get actionRecipes => 'Rezepte';

  @override
  String get actionCheck => 'Prüfen';

  @override
  String get actionRelight => 'Beleuchten';

  @override
  String get actionWhiteBalance => 'Weißabgleich';

  @override
  String get actionFaceBrighten => 'Gesicht aufhellen';

  @override
  String get actionInpaint => 'Objekt entfernen';

  @override
  String get actionExport => 'Exportieren';

  @override
  String get actionPortraitBlur => 'Porträt-Unschärfe';

  @override
  String get actionDeblur => 'Schärfen';

  @override
  String get actionLowLight => 'Schwaches Licht';

  @override
  String get actionUpscaleFaithful => 'Treu hochskal.';

  @override
  String get actionUpscaleCrisp => 'Scharf hochskal.';

  @override
  String get actionModelPacks => 'Modellpakete';

  @override
  String get homePickHint => 'Bild wählen – die Aktion wird darauf ausgeführt.';

  @override
  String get homeWorking => 'Arbeitet…';

  @override
  String get homeWelcome => 'Willkommen';

  @override
  String get homeQuickActions => 'Schnellaktionen';

  @override
  String get homeRecent => 'Kürzlich';

  @override
  String get homeSeeAll => 'Alle anzeigen';

  @override
  String get homeRemoveBg => 'Hintergrund entfernen';

  @override
  String get homeEnhance => 'Verbessern';

  @override
  String get homeShadow => 'Schatten';

  @override
  String get emptyChat => 'Laden Sie ein Produktfoto hoch, um zu beginnen';

  @override
  String get emptyChatHint => 'Oder geben Sie Ihren Befehl direkt ein';

  @override
  String get uploadImage => 'Bild hochladen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get fromGallery => 'Aus Galerie';

  @override
  String get voiceInput => 'Spracheingabe';

  @override
  String get send => 'Senden';

  @override
  String get typeMessage => 'Befehl eingeben...';

  @override
  String get chatStudioTitle => 'Chat-Studio';

  @override
  String get chatStudioWelcome =>
      'Willkommen! Laden Sie ein Bild hoch und geben Sie Ihren Befehl ein.';

  @override
  String get chatStudioType => 'Befehl eingeben...';

  @override
  String get processing => 'Verarbeitung...';

  @override
  String get done => 'Fertig!';

  @override
  String get success => 'Erfolg';

  @override
  String get error => 'Fehler';

  @override
  String get loading => 'Laden...';

  @override
  String get retry => 'Wiederholen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Anwenden';

  @override
  String get clear => 'Löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get redo => 'Wiederholen';

  @override
  String get close => 'Schließen';

  @override
  String get back => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String get start => 'Starten';

  @override
  String get outOfCredits => 'Keine Credits mehr. Zum Upgrade tippen.';

  @override
  String get featureProOnly =>
      'Diese Funktion erfordert Pro. Zum Upgrade tippen.';

  @override
  String get featureDisabled => 'Diese Funktion ist in Entwicklung';

  @override
  String get modelNotReady =>
      'Modell nicht geladen. Aus Einstellungen herunterladen.';

  @override
  String get downloadModel => 'Modell herunterladen';

  @override
  String get creditsRefunded => 'Credits erstattet';

  @override
  String get voiceTitle => 'Sprachbefehle';

  @override
  String get voiceStart => 'Zuhören starten';

  @override
  String get voiceStop => 'Zuhören stoppen';

  @override
  String get voiceSpeak => 'Sprechen';

  @override
  String get voiceStopSpeak => 'Sprechen stoppen';

  @override
  String get voiceListening => 'Zuhören...';

  @override
  String get voiceError => 'Sprachfehler';

  @override
  String get voiceSettings => 'Spracheinstellungen';

  @override
  String get voiceFeedback => 'Sprachfeedback';

  @override
  String get voiceLanguage => 'Sprache';

  @override
  String get voiceSpeed => 'Sprechgeschwindigkeit';

  @override
  String get voicePitch => 'Tonhöhe';

  @override
  String get voicePresets => 'Sprachvoreinstellungen';

  @override
  String get voiceSearch => 'Sprachsuche';

  @override
  String get modelsTitle => 'KI-Modelle';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready von $total bereit';
  }

  @override
  String get modelsDownloadHint => 'Laden Sie nur herunter, was Sie brauchen';

  @override
  String get modelsDownload => 'Herunterladen';

  @override
  String get modelsCancel => 'Abbrechen';

  @override
  String get modelsDelete => 'Löschen';

  @override
  String get modelsReady => 'Bereit';

  @override
  String get modelsFailed => 'Fehlgeschlagen';

  @override
  String get modelsDownloading => 'Wird heruntergeladen...';

  @override
  String get modelsVerifying => 'Überprüfung...';

  @override
  String get maskPainterTitle => 'Maske zeichnen';

  @override
  String get maskPainterApply => 'Anwenden';

  @override
  String get maskPainterClear => 'Löschen';

  @override
  String get maskPainterUndo => 'Rückgängig';

  @override
  String get maskPainterBrushSize => 'Pinselgröße';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsPro => 'Auf Pro upgraden';

  @override
  String get settingsProSub => 'Ab 4,99 \$/Monat';

  @override
  String get settingsCredits => 'Credits kaufen';

  @override
  String get settingsCreditsSub => 'Fügen Sie Credits zu Ihrem Konto hinzu';

  @override
  String get settingsModels => 'KI-Modelle';

  @override
  String get settingsModelsSub => 'Modelle herunterladen/löschen';

  @override
  String get settingsBrand => 'Markenidentität';

  @override
  String get settingsBrandColor => 'Markenfarbe';

  @override
  String get settingsBrandFont => 'Bevorzugte Schriftart';

  @override
  String get settingsAppearance => 'Aussehen';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsSound => 'Soundeffekte';

  @override
  String get settingsHaptics => 'Haptisches Feedback';

  @override
  String get settingsGeneral => 'Allgemein';

  @override
  String get settingsClearCache => 'Cache leeren';

  @override
  String get settingsClearHistory => 'Verlauf löschen';

  @override
  String get settingsAbout => 'Über';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsFAQ => 'FAQ';

  @override
  String get settingsContact => 'Kontakt';

  @override
  String get settingsRate => 'App bewerten';

  @override
  String get settingsShare => 'App teilen';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get settingsDeveloper => 'Entwickleroptionen';

  @override
  String get settingsMarketplace => 'Marktplatz-Integration';

  @override
  String get settingsFavorites => 'Favoriten';

  @override
  String get settingsFeedback => 'Feedback senden';

  @override
  String get settingsUpdate => 'Nach Updates suchen';

  @override
  String get settingsAnalytics => 'Statistiken';

  @override
  String get settingsRoadmap => 'Roadmap';

  @override
  String get billingTitle => 'Upgrade';

  @override
  String get billingUnlock => 'Alles freischalten';

  @override
  String get billingSubtitle =>
      'Unbegrenzte Bilder • Alle Modelle • Kein Wasserzeichen';

  @override
  String get billingLifetime => 'Lebenslang';

  @override
  String get billingLifetimeDesc => 'Einmalzahlung, für immer';

  @override
  String get billingMonthly => 'Pro monatlich';

  @override
  String get billingYearly => 'Pro jährlich';

  @override
  String get billingYearlySave => '50% sparen';

  @override
  String get billingCredits => 'Credits';

  @override
  String get billingRestore => 'Käufe wiederherstellen';

  @override
  String get billingTrial => 'Pro 7 Tage kostenlos testen';

  @override
  String get billingTrialSub => 'Keine Kreditkarte erforderlich';

  @override
  String get billingStart => 'Starten';

  @override
  String get billingPromoCode => 'Haben Sie einen Promo-Code?';

  @override
  String get billingSubscription => 'Abonnementstatus';

  @override
  String get billingPaymentHistory => 'Zahlungsverlauf';

  @override
  String get billingNoPayments => 'Noch keine Zahlungen';

  @override
  String get billingCancel => 'Abonnement kündigen';

  @override
  String get batchTitle => 'Stapelverarbeitung';

  @override
  String get batchSelect => 'Auswählen';

  @override
  String get batchProcess => 'Alle verarbeiten';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total verarbeitet';
  }

  @override
  String get batchProOnly => 'Stapelverarbeitung ist Pro';

  @override
  String get complianceTitle => 'Compliance-Prüfung';

  @override
  String get complianceSelectPlatform => 'Plattform auswählen';

  @override
  String get complianceCheck => 'Prüfen';

  @override
  String compliancePassed(String platform) {
    return 'Bereit für $platform';
  }

  @override
  String get complianceIssues => 'Probleme gefunden';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get historyEmpty => 'Noch kein Verlauf';

  @override
  String get historyEmptySub => 'Ihre Bearbeitungen erscheinen hier';

  @override
  String get brandTitle => 'Markenidentität';

  @override
  String get brandLogo => 'Ihr Logo';

  @override
  String get brandColor => 'Markenfarbe';

  @override
  String get brandFont => 'Schriftart';

  @override
  String get brandTagline => 'Slogan (optional)';

  @override
  String get brandWatermark => 'Wasserzeichen anzeigen';

  @override
  String get brandPreview => 'Vorschau';

  @override
  String get brandSave => 'Marke speichern';

  @override
  String get errorNetwork => 'Keine Internetverbindung';

  @override
  String get errorGeneric => 'Etwas ist schief gelaufen';

  @override
  String get errorDecode => 'Bild konnte nicht dekodiert werden';

  @override
  String get errorModelMissing => 'Modell nicht heruntergeladen';

  @override
  String get errorPermissionDenied => 'Berechtigung verweigert';

  @override
  String get errorStorageFull => 'Speicher voll';

  @override
  String get confirmDelete => 'Löschen?';

  @override
  String get confirmDeleteMessage =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get confirmClear => 'Leeren?';

  @override
  String get confirmClearMessage => 'Alle Elemente werden entfernt.';

  @override
  String get actionText => 'Text';

  @override
  String get actionLayers => 'Ebenen';

  @override
  String get actionStraighten => 'Begradigen';

  @override
  String get actionFixAngle => 'Winkel korrigieren';

  @override
  String get actionQuality => 'Qualität';

  @override
  String get actionAutoFrame => 'Auto-Zuschnitt';

  @override
  String get actionReadLabel => 'Etikett lesen';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Zurücksetzen';

  @override
  String get editorDone => 'Fertig';

  @override
  String get editorNoImage => 'Lade zuerst ein Bild aus dem Chat';

  @override
  String get editorNoText => 'In diesem Bild wurde kein Text gefunden.';

  @override
  String get editorExportFailed =>
      'Export fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get editorExported => 'Exportiert';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsTierLifetime => 'Lifetime aktiv';

  @override
  String get settingsTierPro => 'Pro aktiv';

  @override
  String get settingsTierFree => 'Kostenlos';

  @override
  String get settingsTierLifetimeSub => 'Dauerhafte lokale Lizenz.';

  @override
  String get settingsRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get settingsViewPlans => 'Pro- und Lifetime-Tarife ansehen';

  @override
  String get settingsSubscriptionStatus => 'Abonnementstatus';

  @override
  String get settingsManagePlan => 'Tarif verwalten';

  @override
  String get settingsPromoCode => 'Aktionscode';

  @override
  String get settingsRedeemCode => 'Code einlösen';

  @override
  String get settingsLocalUsage => 'Lokale Nutzungsstatistik';

  @override
  String get settingsInviteFriends => 'Freunde einladen';

  @override
  String get settingsEarnCredits => 'Credits durch Empfehlungen verdienen';

  @override
  String get settingsSeeUpcoming => 'Kommende Funktionen ansehen';

  @override
  String get settingsBatchProcessing => 'Stapelverarbeitung';

  @override
  String get settingsModelsAndCapabilities => 'Modelle und Funktionen';

  @override
  String get settingsPrivacyAndTerms => 'Datenschutz und AGB';

  @override
  String get settingsReviewChecklist => 'Prüfliste';

  @override
  String get settingsGettingStarted => 'Erste Schritte';

  @override
  String get settingsAboutSub => 'Version, Links, Credits';

  @override
  String get settingsGetLatest => 'Neueste Version holen';

  @override
  String get settingsYourSavedImages => 'Deine gespeicherten Bilder';

  @override
  String get settingsHelpUsImprove => 'Hilf uns, besser zu werden';

  @override
  String get settingsEditorPresets => 'Editor-Voreinstellungen';

  @override
  String get settingsSaveCombinations => 'Operationskombinationen speichern';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Sprache & Audio';

  @override
  String get settingsVoiceSettings => 'Spracheinstellungen';

  @override
  String get settingsLanguageSpeedPitch => 'Sprache, Tempo, Tonhöhe';

  @override
  String get settingsVoicePresets => 'Sprach-Voreinstellungen';

  @override
  String get settingsSavedVoiceCommands => 'Gespeicherte Sprachbefehle';

  @override
  String get settingsVoiceSearch => 'Sprachsuche';

  @override
  String get settingsSearchByVoice => 'Verlauf per Sprache durchsuchen';

  @override
  String get settingsConfigureLocally => 'Lokal einrichten';

  @override
  String get settingsProRequired => 'Pro oder Lifetime erforderlich';

  @override
  String get settingsFullHistory => 'Vollständiger Verlauf';

  @override
  String get settingsLatestFive => 'Letzte 5 erfolgreiche Bearbeitungen';

  @override
  String get settingsUpTo100 => 'Bis zu 100 Bilder';

  @override
  String get settingsManagedByPlay => 'von Google Play verwaltet';

  @override
  String get chatSelectImage => 'Produktbild wählen';

  @override
  String get chatChangeImage => 'Bild ändern';

  @override
  String get chatSmartSuggestions => 'Intelligente Vorschläge';

  @override
  String get chatProEnabled => 'Pro aktiv';

  @override
  String get chatProEnabledSub =>
      'Alle verfügbaren lokalen Funktionen sind aktiv.';

  @override
  String chatFreeSub(int count) {
    return 'Alle Werkzeuge, $count Bilder im Monat • Wasserzeichen';
  }

  @override
  String get chatRemoveBg => 'Hintergrund entfernen';

  @override
  String get chatSmartProductPhoto => 'Intelligentes Produktfoto';

  @override
  String get chatOpenEditor => 'Editor öffnen';

  @override
  String get chatSelectToBegin => 'Wähle ein Produktbild zum Starten';

  @override
  String get homeNoProjects => 'Noch keine Projekte';

  @override
  String get homeCreateFirst => 'Erstes Produktfoto erstellen';

  @override
  String get homeWelcomeBack => 'Willkommen';

  @override
  String get chatRemoveBgHint => 'Hintergrund dieses Fotos entfernen';

  @override
  String get chatSmartPhotoHint =>
      'Intelligentes Produktfoto auf diesem Gerät erstellen';

  @override
  String get chatBgFailed => 'Hintergrund konnte nicht entfernt werden.';

  @override
  String get chatSmartFailed => 'Intelligentes Produktfoto fehlgeschlagen.';

  @override
  String get chatPickFailed => 'Dieses Bild konnte nicht geöffnet werden.';

  @override
  String get suggestDarkTitle => 'Bild ist zu dunkel';

  @override
  String get suggestDarkBody =>
      'Die Helligkeit ist niedrig. Beleuchtung verbessern?';

  @override
  String get suggestBrightTitle => 'Bild ist überbelichtet';

  @override
  String get suggestBrightBody => 'Zu hell. Lichter reduzieren?';

  @override
  String get suggestLowResTitle => 'Geringe Auflösung';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Vergrößern?';
  }

  @override
  String get suggestBusyBgTitle => 'Unruhiger Hintergrund';

  @override
  String get suggestBusyBgBody =>
      'Hintergrund entfernen für einen klareren Look?';

  @override
  String get suggestFlatBgTitle => 'Einfarbiger Hintergrund';

  @override
  String get suggestFlatBgBody =>
      'Sauberes Freistellen für dieses Foto möglich';

  @override
  String get suggestNoShadowTitle => 'Kein Schatten';

  @override
  String get suggestNoShadowBody =>
      'Realistischen Schatten für Tiefe hinzufügen?';

  @override
  String get suggestSmallTitle => 'Produkt wirkt klein';

  @override
  String suggestSmallBody(String percent) {
    return 'Produkt füllt $percent% des Bildes. Näher zuschneiden?';
  }

  @override
  String get suggestAspectTitle => 'Nicht quadratisch';

  @override
  String get suggestAspectBody => 'Marktplätze bevorzugen 1:1';

  @override
  String get splashTagline => 'KI direkt auf dem Gerät für Produktfotos';

  @override
  String get batchUnderDevelopment =>
      'Stapelverarbeitung ist noch nicht verfügbar';

  @override
  String get batchEnabled => 'Stapelverarbeitung aktiv';

  @override
  String get batchRequiresPro =>
      'Stapelverarbeitung erfordert Pro oder Lifetime';

  @override
  String get batchUpTo100 => 'Bis zu 100 Bilder pro Vorgang.';

  @override
  String get batchChooseOperation => 'Vorgang wählen';

  @override
  String get batchSameOperation =>
      'Derselbe lokale Vorgang wird auf alle Bilder angewandt.';

  @override
  String get batchSelectImages => 'Bilder wählen';

  @override
  String batchRetryFailed(int count) {
    return 'Fehlgeschlagene wiederholen ($count)';
  }

  @override
  String get batchRetryItem => 'Dieses Bild wiederholen';

  @override
  String get batchPause => 'Pausieren';

  @override
  String get batchResume => 'Fortsetzen';

  @override
  String get batchAddShadow => 'Schatten hinzufügen';

  @override
  String get paywallTitle => 'ProductChat Studio freischalten';

  @override
  String get paywallAvailableCredits => 'Verfügbare Credits';

  @override
  String get paywallFreeMonthly => 'Kostenlose Bilder pro Monat';

  @override
  String get paywallFreeAnyTool => 'Alle Werkzeuge, mit Wasserzeichen';

  @override
  String get paywallTrialTitle => 'Pro 7 Tage kostenlos testen';

  @override
  String get paywallTrialSub => 'Keine Kreditkarte nötig';

  @override
  String get paywallStart => 'Starten';

  @override
  String get paywallHavePromo => 'Gutscheincode vorhanden?';

  @override
  String get paywallSectionLifetime => 'Lebenslang';

  @override
  String get paywallSectionSubscriptions => 'Abonnements';

  @override
  String get paywallSectionCredits => 'Credits';

  @override
  String get paywallNotConfigured =>
      'Produkte sind noch nicht in Google Play verfügbar.';

  @override
  String get paywallRetryPlay => 'Google Play-Verbindung wiederholen';

  @override
  String get paywallFinePrint =>
      'Google Play-Preise werden angezeigt, sobald verfügbar. Credits werden für ausstehende, fehlgeschlagene oder wiederhergestellte Verbrauchskäufe nicht gutgeschrieben. Pro-Zugang erfordert eine bestätigte Berechtigung.';

  @override
  String get paywallLifetimeTitle => 'Pro lebenslang';

  @override
  String get paywallLifetimeSub => 'Alle Pro-Funktionen, für immer';

  @override
  String paywallSubTitle(String name) {
    return '$name — Pro-Abo';
  }

  @override
  String get paywallSubSub => 'Pro-Zugang; separat bestätigt';

  @override
  String paywallCreditsCount(int count) {
    return '$count Credits';
  }

  @override
  String get modelsPrivacy =>
      'Die Erweiterungen laufen auf diesem Telefon. Nichts wird hochgeladen.';

  @override
  String get modelsAllOffline => 'Alle Funktionen sind offline verfügbar';

  @override
  String modelsMbLeft(int mb) {
    return 'Noch $mb MB zu installieren · einmal laden, dann offline';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count Funktionen · $mb MB';
  }

  @override
  String get modelsInstalled => 'Installiert';

  @override
  String get modelsInstalling => 'Wird installiert…';

  @override
  String modelsInstallMb(int mb) {
    return '$mb MB installieren';
  }

  @override
  String get modelsRetry => 'Erneut versuchen';

  @override
  String get modelsInstall => 'Installieren';

  @override
  String modelsRemoveHint(String name) {
    return '$name entfernen';
  }

  @override
  String get modelsDownloadFailed => 'Download fehlgeschlagen';

  @override
  String get modelsCorrupt =>
      'Der Download war beschädigt. Tippe auf Installieren.';

  @override
  String get modelsDownloadFailedHint =>
      'Download fehlgeschlagen. Verbindung prüfen und erneut versuchen.';

  @override
  String get modelsPackCutClean =>
      'Hintergründe entfernen, Objekte löschen, Produkte antippen';

  @override
  String get modelsPackLightDepth =>
      'Echte Tiefe, Standschatten, Studiolicht, Qualitätsbewertung';

  @override
  String get modelsPackDetail =>
      'Treues Vergrößern, Detailreparatur, Entrauschen';

  @override
  String get modelsPackText =>
      'Etikett lesen, Text entfernen, Personen von Produkten trennen';

  @override
  String get modelsPackNameCutClean => 'Freistellen & Reinigen';

  @override
  String get modelsPackNameLightDepth => 'Licht & Form';

  @override
  String get modelsPackNameDetail => 'Detail & Schärfe';

  @override
  String get modelsPackNameText => 'Text & Erkennung';

  @override
  String errModelMissingPack(String pack) {
    return 'Noch ein Download nötig — $pack unter Einstellungen → Modellpakete.';
  }

  @override
  String get errModelMissingGeneric =>
      'Dieses Werkzeug braucht ein Modellpaket. Einstellungen → Modellpakete.';

  @override
  String get errShadow => 'Der Schatten konnte nicht hinzugefügt werden.';

  @override
  String get errRelight => 'Die Beleuchtung konnte nicht geändert werden.';

  @override
  String get errPortraitBlur =>
      'Die Hintergrundunschärfe konnte nicht angewandt werden.';

  @override
  String get errRestore => 'Das Foto konnte nicht repariert werden.';

  @override
  String get errUpscale => 'Das Foto konnte nicht vergrößert werden.';

  @override
  String get errInference => 'Das Modell konnte dieses Foto nicht verarbeiten.';

  @override
  String get errInpaint => 'Die gelöschte Fläche konnte nicht gefüllt werden.';

  @override
  String get errDepth => 'Die Tiefe dieses Fotos konnte nicht gelesen werden.';

  @override
  String get errOutputInvalid =>
      'Das Ergebnis war leer. Bitte erneut versuchen.';

  @override
  String get errOutputUnreadable =>
      'Das Ergebnis konnte nicht geöffnet werden. Bitte erneut versuchen.';

  @override
  String get errRestoreOutputUnreadable =>
      'Das reparierte Bild konnte nicht geöffnet werden.';

  @override
  String get errDecode => 'Dieses Bildformat konnte nicht geöffnet werden.';

  @override
  String get errEncode => 'Das Ergebnis konnte nicht gespeichert werden.';

  @override
  String get errNoStraightLines =>
      'Dieses Foto hat keine klaren geraden Kanten. Versuche es mit einem Tisch, einer Wand oder einer Papierkante.';

  @override
  String get errAlreadyLevel => 'Dieses Foto ist bereits gerade.';

  @override
  String get errNoQuadrilateral =>
      'Es wurden keine vier Ecken gefunden. Fotografiere das ganze Blatt oder die Schachtel.';

  @override
  String get errSaliencyFailed =>
      'Das Motiv konnte in diesem Foto nicht gefunden werden.';

  @override
  String get errSaliencyUnreadable =>
      'Die Motivlage konnte nicht gelesen werden. Bitte erneut versuchen.';

  @override
  String get errNoSalientRegion =>
      'In diesem Foto hebt sich nichts ab. Versuche es mit einem klaren Motiv.';

  @override
  String get errNoColorCast =>
      'Die Farben dieses Fotos wirken bereits korrekt, daher wurde nichts geändert.';

  @override
  String get errNoFaceFound =>
      'In diesem Foto wurde kein Gesicht gefunden. Dieses Werkzeug ist für Personenaufnahmen.';

  @override
  String get errFaceFailed =>
      'Das Gesicht konnte in diesem Foto nicht aufgehellt werden.';

  @override
  String get errOutOfMemory =>
      'Dieses Foto ist zu groß für dieses Telefon. Versuche ein kleineres.';

  @override
  String get errDelegate =>
      'Dieses Telefon konnte das Modell nicht ausführen. Ein kleineres Foto klappt vielleicht.';

  @override
  String get errPermission =>
      'Die App braucht eine Berechtigung, um diese Datei zu öffnen.';

  @override
  String get errNoSpace =>
      'Es ist kein freier Speicher zum Speichern des Ergebnisses.';

  @override
  String get errFileGone =>
      'Dieses Foto ist nicht mehr verfügbar. Wähle es erneut.';

  @override
  String get errFallback => 'Das hat nicht funktioniert.';

  @override
  String get errGatePro =>
      'Dieses Werkzeug braucht Pro. Tippe zum Upgraden auf die Plakette.';

  @override
  String errGateQuota(int count) {
    return 'Deine $count kostenlosen Bilder diesen Monat sind aufgebraucht. Upgrade auf Pro.';
  }

  @override
  String get errGateCredits =>
      'Nicht genug Credits für dieses Werkzeug. Öffne den Credits-Bildschirm.';

  @override
  String get errWatermark =>
      'Das kostenlose Wasserzeichen konnte nicht angewandt werden, daher wurde nichts gespeichert.';

  @override
  String get errCreditsMoved =>
      'Deine Credits haben sich vor Abschluss geändert. Bitte erneut versuchen.';

  @override
  String get errQuotaRace =>
      'Deine kostenlosen Bilder waren vor Abschluss aufgebraucht. Upgrade auf Pro.';

  @override
  String get chatHistoryTitle => 'Chat-Verlauf';

  @override
  String get chatHistoryClearTitle => 'Verlauf löschen?';

  @override
  String get chatHistoryClearBody => 'Das lässt sich nicht rückgängig machen';

  @override
  String get chatHistoryEmptyTitle => 'Noch kein Verlauf';

  @override
  String get chatHistoryEmptySub => 'Deine Bearbeitungen erscheinen hier';

  @override
  String get historyOpRemoveBg => 'Hintergrund entfernt';

  @override
  String get historyOpEnhance => 'Verbessert';

  @override
  String get historyOpShadow => 'Schatten hinzugefügt';

  @override
  String get historyOpRelight => 'Beleuchtung geändert';

  @override
  String get historyOpWhiteBalance => 'Farben ausgeglichen';

  @override
  String get historyOpInpaint => 'Objekt entfernt';

  @override
  String get historyOpDeblur => 'Geschärft';

  @override
  String get historyOpLowLight => 'Aufgehellt';

  @override
  String get historyOpUpscale => 'Vergrößert';

  @override
  String get historyOpPortraitBlur => 'Hintergrund unscharf';

  @override
  String get historyOpFaceBrighten => 'Gesicht aufgehellt';

  @override
  String get historyOpStraighten => 'Ausgerichtet';

  @override
  String get historyOpPerspectiveFix => 'Perspektive korrigiert';

  @override
  String get historyOpAiEdit => 'KI-Bearbeitung';

  @override
  String get timeJustNow => 'Gerade eben';

  @override
  String timeMinutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String timeHoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String timeDaysAgo(int count) {
    return 'vor $count T.';
  }

  @override
  String get smartAnalysisTitle => 'Intelligente Analyse';

  @override
  String get ratingTitle => 'Gefällt dir ProductChat?';

  @override
  String get ratingRateNow => 'Jetzt bewerten';

  @override
  String get errorBoundaryTitle => 'Etwas ist schiefgelaufen';

  @override
  String get errorBoundaryBody =>
      'Wir haben den Fehler erfasst. Versuche es erneut oder starte die App neu.';

  @override
  String get betaGotIt => 'Verstanden';

  @override
  String get later => 'Später';

  @override
  String get ratingBody =>
      'Deine Bewertung hilft uns, besser zu werden und mehr Verkäufer zu erreichen.';

  @override
  String get errorDetails => 'Fehlerdetails';

  @override
  String get debugDetails => 'Details';

  @override
  String get errorUnknown => 'Unbekannt';

  @override
  String get errorNoStack => 'Kein Stack-Trace';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'BALD';

  @override
  String get betaFeatureTitle => 'Beta-Funktion';

  @override
  String get betaFeatureBody =>
      'Diese Funktion ist in der Beta. Dein Feedback hilft uns, sie zu verbessern.';

  @override
  String get betaMiGan =>
      'Die erste Nutzung lädt ein Modell von ~30 MB herunter';

  @override
  String get betaRealEsrgan =>
      'Die erste Nutzung lädt ein Modell von ~67 MB herunter';

  @override
  String get betaBatch => 'Beta: Stapel bis 50 Bilder empfohlen';

  @override
  String get betaBrand => 'Beta — dein Feedback hilft uns, besser zu werden';

  @override
  String get betaRecipes => 'Rezepte mit einem Tipp — Beta-Qualität';

  @override
  String get betaRelight => 'Erweiterte Beleuchtung — Feedback willkommen';

  @override
  String get subTitle => 'Abo';

  @override
  String get subLifetimePro => 'Pro auf Lebenszeit';

  @override
  String get subProActive => 'Pro aktiv';

  @override
  String get subFreeTrial => 'Kostenlos testen';

  @override
  String get subFreeTier => 'Kostenlos';

  @override
  String get subForeverYours => 'Für immer deins';

  @override
  String subRenewsIn(int count) {
    return 'Verlängert sich in $count Tagen';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Noch $count Tage';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining von $total kostenlosen Bildern diesen Monat';
  }

  @override
  String get subFreeQuota => 'Kostenloses Kontingent';

  @override
  String get subUsed => 'Verbraucht';

  @override
  String get subRemaining => 'Übrig';

  @override
  String get subNextReset => 'Nächste Zurücksetzung';

  @override
  String get subCreditsBalance => 'Guthaben';

  @override
  String subCreditsCount(int count) {
    return '$count Guthaben';
  }

  @override
  String get subBuyMore => 'Mehr kaufen';

  @override
  String get subUpgradeToPro => 'Auf Pro upgraden';

  @override
  String get subPaymentHistory => 'Zahlungsverlauf';

  @override
  String get subNoPayments => 'Noch keine Zahlungen';

  @override
  String get subManage => 'Verwalten';

  @override
  String get subRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get subPurchasesRestored => 'Käufe wiederhergestellt';

  @override
  String get subRefundPolicy => 'Rückerstattung';

  @override
  String get subCancelSubscription => 'Abo kündigen';

  @override
  String get subCancelTitle => 'Abo kündigen?';

  @override
  String get subCancelBody =>
      'Zum Kündigen gehe in die Einstellungen deines App-Stores:\n\n• Google Play: Abos\n• App Store: Abos';

  @override
  String get promoTitle => 'Aktionscode';

  @override
  String get promoHeading => 'Hast du einen Aktionscode?';

  @override
  String get promoSubheading => 'Gib ihn unten ein, um Prämien freizuschalten';

  @override
  String get promoRedeem => 'Einlösen';

  @override
  String get promoDebugExamples => 'Beispielcodes (nur Debug-Builds):';

  @override
  String promoCreditsAdded(int count) {
    return '$count Guthaben hinzugefügt';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro für $count Tage aktiviert';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count% Rabatt angewendet';
  }

  @override
  String get promoApplied => 'Code eingelöst';

  @override
  String get promoEnterCode => 'Gib einen Code ein';

  @override
  String get promoAlreadyUsed => 'Code wurde bereits verwendet';

  @override
  String get promoInvalid => 'Ungültiger Code';

  @override
  String get promoExpired => 'Code abgelaufen';

  @override
  String get refundTitle => 'Rückerstattungsrichtlinie';

  @override
  String get refundUpdated => 'Zuletzt aktualisiert: 15. September 2026';

  @override
  String get refundPrecedence =>
      'Diese Übersetzung dient nur der Orientierung. Bei Abweichungen ist die englische Fassung maßgeblich.';

  @override
  String get refundS1Title => '1. Überblick';

  @override
  String get refundS1Body =>
      'Wir möchten, dass du mit ProductChat Studio vollständig zufrieden bist. Falls nicht, erklärt diese Richtlinie deine Möglichkeiten.';

  @override
  String get refundS2Title => '2. Abos';

  @override
  String get refundS2Body =>
      'Abos werden über Google Play oder den App Store verwaltet.\n\nRückerstattung für Abos:\n• Innerhalb von 48 Stunden: wende dich direkt an den App-Store\n• Nach 48 Stunden: Rückerstattung liegt im Ermessen des Stores\n• Kündigung: Pro bleibt bis zum Ende des Abrechnungszeitraums aktiv';

  @override
  String get refundS3Title => '3. Guthaben';

  @override
  String get refundS3Body =>
      'Guthaben wird bei der ersten Nutzung verbraucht.\n\nErstattungsfähig:\n• Ungenutztes Guthaben innerhalb von 14 Tagen nach dem Kauf\n• Vollständige Erstattung abzüglich Zahlungsbearbeitungsgebühren\n\nNicht erstattungsfähig:\n• Bereits für Vorgänge verbrauchtes Guthaben\n• Guthaben nach 14 Tagen nach dem Kauf';

  @override
  String get refundS4Title => '4. Kauf auf Lebenszeit';

  @override
  String get refundS4Body =>
      'Käufe auf Lebenszeit sind innerhalb von 14 Tagen erstattungsfähig, sofern ungenutzt.\n\nNach 14 Tagen erfolgt eine Erstattung nur bei:\n• technischem Fehler, der die Nutzung verhindert\n• versehentlichem Doppelkauf\n• bestätigter unbefugter Transaktion';

  @override
  String get refundS5Title => '5. Rückbuchungen';

  @override
  String get refundS5Body =>
      'Wenn du bei deiner Bank eine Rückbuchung (Streitfall) einleitest:\n• Dein Pro-Zugang wird sofort ausgesetzt\n• Dein Konto wird markiert\n• Verbleibendes Guthaben kann verfallen\n• Für die Wiederherstellung ist ein erneuter Kauf nötig\n\nWir empfehlen, uns zuerst unter support@productchat.app zu kontaktieren';

  @override
  String get refundS6Title => '6. Kostenlose Testphase';

  @override
  String get refundS6Body =>
      'Eine 7-tägige kostenlose Testphase ist einmal pro Nutzer verfügbar.\n\nTestphase:\n• Gewährt vollen Pro-Zugang\n• Geht ohne Berechnung in die kostenlose Stufe über, wenn du nicht abonnierst\n• Kann nicht auf demselben Konto wiederholt werden';

  @override
  String get refundS7Title => '7. Kontakt';

  @override
  String get refundS7Body =>
      'Für Erstattungsanfragen:\nE-Mail: refunds@productchat.app\nAntwortzeit: innerhalb von 48 Stunden\n\nBitte angeben:\n• Deine Bestellnummer\n• Grund der Erstattung\n• Screenshots, falls zutreffend';

  @override
  String get onboardTitle => 'Erste Schritte';

  @override
  String get onboardHeading => 'Bessere Produktfotos direkt auf dem Gerät';

  @override
  String get onboardBody =>
      'Wähle ein Bild, entferne den Hintergrund oder verbessere das Licht und prüfe jedes Ergebnis vor dem Export. Lokale Vorgänge laden deine Bilder nicht hoch.';

  @override
  String get onboardStart => 'Jetzt bearbeiten';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutContact => 'Kontakt';

  @override
  String get aboutPrivacy => 'Datenschutz';

  @override
  String get aboutTerms => 'Nutzungsbedingungen';

  @override
  String get aboutOpenSource => 'Open Source';

  @override
  String get aboutModelLicenses => 'Modelllizenzen';

  @override
  String get aboutView => 'Ansehen';

  @override
  String get aboutMadeWith => 'Mit Sorgfalt vom ProductChat-Team';

  @override
  String get routePageNotFound => 'Seite nicht gefunden';

  @override
  String get routeGoHome => 'Zur Startseite';

  @override
  String get routeUnableToOpen => 'Öffnen nicht möglich';

  @override
  String get routeImageRequired => 'Ein Bild ist erforderlich.';

  @override
  String get routeComparisonRequired =>
      'Für den Vergleich sind zwei Bilder erforderlich.';

  @override
  String get historyClearTooltip => 'Verlauf löschen';

  @override
  String get historyEmptyEdits => 'Noch keine erfolgreichen Bearbeitungen.';

  @override
  String get historyDeleteTooltip => 'Eintrag löschen';

  @override
  String historyFreeLimit(int count) {
    return 'Kostenlos zeigt die letzten $count erfolgreichen Bearbeitungen. Pro und Lifetime schalten den vollen Verlauf frei.';
  }

  @override
  String get timelineTitle => 'Zeitleiste';

  @override
  String get timelineAll => 'Alle';

  @override
  String get timelineEmptyTitle => 'Noch keine Aktivität';

  @override
  String get timelineEmptySub =>
      'Deine Bearbeitungen erscheinen hier chronologisch';

  @override
  String get timelineToday => 'Heute';

  @override
  String get timelineYesterday => 'Gestern';

  @override
  String get timelineUnknownDate => 'Unbekanntes Datum';

  @override
  String get recipesTitle => 'Rezepte';

  @override
  String get recipeCleanTitle => 'Sauberer Hintergrund';

  @override
  String get recipeCleanBody =>
      'Entferne den Hintergrund lokal und prüfe dann das transparente Ergebnis.';

  @override
  String get recipeShadowTitle => 'Produktschatten';

  @override
  String get recipeShadowBody =>
      'Verankere das Produkt mit einem aus seiner Tiefe abgeleiteten Schatten. Pro oder Lifetime erforderlich.';

  @override
  String get recipeExportTitle => 'Für den Export vorbereiten';

  @override
  String get recipeExportBody =>
      'Wähle Format und Größe der Ausgabe, nachdem du die Bearbeitung geprüft hast.';

  @override
  String get presetsTitle => 'Editor-Voreinstellungen';

  @override
  String get presetsEmptyTitle => 'Noch keine Voreinstellungen';

  @override
  String get presetsEmptySub =>
      'Speichere deine liebsten Kombinationen von Vorgängen';

  @override
  String get presetsNew => 'Neue Voreinstellung';

  @override
  String get presetsNameHint => 'Name der Voreinstellung';

  @override
  String presetsCount(int count) {
    return '$count Vorgänge';
  }

  @override
  String get brandPrimaryColor => 'Primärfarbe';

  @override
  String get brandSecondaryColor => 'Sekundärfarbe';

  @override
  String get brandSaved => 'Marke gespeichert';

  @override
  String get brandUpload => 'Hochladen';

  @override
  String get complianceReviewTitle => 'Prüfliste';

  @override
  String get complianceGuidelinesOnly =>
      'Nur Richtlinien — keine rechtliche Zertifizierung';

  @override
  String get complianceReviewBeforeUse => 'Vor kommerzieller Nutzung prüfen';

  @override
  String get complianceItemOwnership =>
      'Bestätige, dass du das Ausgangsbild besitzt oder bearbeiten darfst.';

  @override
  String get complianceItemEdges =>
      'Prüfe Kanten, Text, Logos und erzeugte Schatten.';

  @override
  String get complianceItemLicence =>
      'Bestätige, dass Modell und Ergebnis für deine Nutzung zulässig sind.';

  @override
  String get complianceDisclaimer =>
      'Diese Prüfliste ist eine Orientierung, keine Rechtsberatung. Die App bescheinigt keine Rechte, Lizenzen oder behördliche Konformität.';

  @override
  String get analyticsTitle => 'Statistiken';

  @override
  String get analyticsTotalEvents => 'Ereignisse gesamt';

  @override
  String get analyticsEventTypes => 'Ereignistypen';

  @override
  String get analyticsTopEvents => 'Häufigste Ereignisse';

  @override
  String get analyticsEmptyTitle => 'Noch keine Ereignisse';

  @override
  String get analyticsEmptySub => 'Nutzungsstatistiken erscheinen hier';

  @override
  String get roadmapTitle => 'Produkt-Roadmap';

  @override
  String get roadmapComingSoon => 'Demnächst';

  @override
  String get roadmapComingSoonSub =>
      'Funktionen, an denen wir für kommende Versionen arbeiten';

  @override
  String roadmapPhase(int count) {
    return 'Phase $count';
  }

  @override
  String get roadmapPlanned => 'Geplant';

  @override
  String get roadmapVirtualModelsTitle => 'KI-Models';

  @override
  String get roadmapVirtualModelsBody =>
      'Ersetze die Schaufensterpuppe durch ein KI-generiertes Modell';

  @override
  String get roadmapImageToVideoTitle => 'Bild zu Video';

  @override
  String get roadmapImageToVideoBody =>
      'Mach aus einem Produktfoto ein kurzes Video';

  @override
  String get roadmapColorChangeTitle => 'Produktfarbe ändern';

  @override
  String get roadmapColorChangeBody =>
      'Ändere Produktfarben, ohne neu zu fotografieren';

  @override
  String get roadmapLifestyleTitle => 'Lifestyle-Szenen';

  @override
  String get roadmapLifestyleBody =>
      'Platziere das Produkt auf Holz, Marmor und mehr';

  @override
  String get roadmapAbTestingTitle => 'A/B-Tests';

  @override
  String get roadmapAbTestingBody =>
      'Vergleiche zwei Bilder und finde das bessere';

  @override
  String get roadmapCompetitorTitle => 'Wettbewerbsanalyse';

  @override
  String get roadmapCompetitorBody =>
      'Sieh, wie deine Bilder im Vergleich zu Wettbewerbern stehen';

  @override
  String get roadmap3dTitle => '3D-Produktvisualisierung';

  @override
  String get roadmap3dBody => 'Wandle ein Foto in ein 3D-Modell um';

  @override
  String get roadmapArTitle => 'AR-Vorschau';

  @override
  String get roadmapArBody => 'Zeige das Produkt in einem echten Raum';

  @override
  String get roadmapB2bTitle => 'B2B-API';

  @override
  String get roadmapB2bBody => 'Verbinde dich mit Shopify oder WooCommerce';

  @override
  String get roadmapCloudTitle => 'Cloud-Sync';

  @override
  String get roadmapCloudBody => 'Zwischen deinen Geräten synchronisieren';

  @override
  String get voiceSearchHint => 'Suchen... z. B. „Hintergrund heute“';

  @override
  String voiceListeningWith(String text) {
    return 'Höre zu: „$text“';
  }

  @override
  String get voiceNoResults => 'Keine Ergebnisse — versuche eine andere Suche';

  @override
  String get aiDescriptionTitle => 'KI-Beschreibung';

  @override
  String aiDescriptionError(String message) {
    return 'Fehler: $message';
  }

  @override
  String get aiDescTitleLabel => 'Titel';

  @override
  String get aiDescBodyLabel => 'Beschreibung';

  @override
  String get aiDescTagsLabel => 'Schlagwörter';

  @override
  String get aiDescSwitchToEnglish => 'Auf Englisch umschalten';

  @override
  String get aiDescSwitchToArabic => 'Auf Arabisch umschalten';

  @override
  String get copied => 'Kopiert';

  @override
  String get favoritesTitle => 'Favoriten';

  @override
  String get favoritesEmptyTitle => 'Noch keine Favoriten';

  @override
  String get favoritesEmptySub =>
      'Tippe auf das Herz, um deine besten Bilder zu speichern';

  @override
  String get voicePresetsEmptyTitle => 'Noch keine Vorlagen';

  @override
  String get voicePresetsEmptySub => 'Speichere deine häufigen Sprachbefehle';

  @override
  String get voicePresetsLoadDefaults => 'Standardwerte laden';

  @override
  String get voicePresetNew => 'Neue Sprachvorlage';

  @override
  String get voicePresetPhrase => 'Sprachbefehl';

  @override
  String get voicePresetPhraseHint => 'Hintergrund entfernen';

  @override
  String get voicePresetOperation => 'Vorgang';

  @override
  String get voiceFeedbackSub => 'Vorgänge per Stimme bestätigen';

  @override
  String get voiceAutoSpeak => 'Ergebnisse vorlesen';

  @override
  String get voiceAutoSpeakSub => 'Ergebnisse laut vorlesen';

  @override
  String get voiceWakeWord => 'Aktivierungswort';

  @override
  String get voiceWakeWordSub => 'Demnächst';

  @override
  String get voiceSectionFeatures => 'Funktionen';

  @override
  String get voiceSectionLanguage => 'Sprache';

  @override
  String get voiceSectionSpeech => 'Spracheinstellungen';

  @override
  String get voiceSectionTest => 'Test';

  @override
  String get voiceSectionAvailable => 'Verfügbare Stimmen';

  @override
  String get voiceTestText => 'Testtext';

  @override
  String get voiceTestHint => 'Etwas zum Vorlesen eingeben';

  @override
  String get tipsTitle => 'Tipps & Tricks';

  @override
  String get tipsGetStarted => 'Loslegen';

  @override
  String get tipsChatTitle => 'Chatte mit deinem Bild';

  @override
  String get tipsChatBody =>
      'Tippe „Hintergrund entfernen“ oder „Schatten hinzufügen“ — den Rest erledigt die KI.';

  @override
  String get tipsAnalysisTitle => 'Lass dir Verbesserungen vorschlagen';

  @override
  String get tipsAnalysisBody =>
      'Lade ein Bild hoch — es wird automatisch mit bis zu 5 Vorschlägen analysiert.';

  @override
  String get tipsVoiceTitle => 'Nutze Sprachbefehle';

  @override
  String get tipsVoiceBody =>
      'Tippe auf das Mikrofon und sprich deinen Befehl in 17 Sprachen.';

  @override
  String get tipsBatchTitle => 'Bearbeite 100 Bilder auf einmal';

  @override
  String get tipsBatchBody =>
      'Bearbeite viele Bilder auf einmal mit automatischer Hintergrundentfernung.';

  @override
  String get tipsBrandTitle => 'Speichere deine Marke';

  @override
  String get tipsBrandBody =>
      'Wende Logo, Farben und Schriften auf jeden Export an.';

  @override
  String get tipsComplianceTitle => 'Prüfe die Marktplatz-Konformität';

  @override
  String get tipsComplianceBody =>
      'Prüfe dein Bild gegen die Anforderungen von Amazon, Etsy und Shopify.';

  @override
  String get tipsModelsTitle => 'KI-Modelle herunterladen';

  @override
  String get tipsModelsBody =>
      'Installiere die Pakete, die du brauchst — von Hintergrundentfernung bis Texterkennung.';

  @override
  String get tipsPrivacyTitle => 'Deine Fotos bleiben privat';

  @override
  String get tipsPrivacyBody =>
      'Die gesamte Verarbeitung läuft auf deinem Gerät. Nichts wird hochgeladen.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBeforeTitle => 'Vor dem Kontakt mit dem Support';

  @override
  String get supportBeforeBody =>
      'Notiere App-Version, Android-Version, Gerätemodell, den ausgeführten Vorgang und ob das Problem mit einem kleineren Bild weiterhin auftritt.';

  @override
  String get supportPrivacyTitle => 'Datenschutzhinweis';

  @override
  String get supportPrivacyBody =>
      'Sende keine Produktbilder oder Kauftoken in einer Support-Anfrage, bevor du die Datenschutzfolgen geprüft hast.';

  @override
  String get faqTitle => 'Häufige Fragen';

  @override
  String get faqWhereTitle => 'Wo werden Bilder verarbeitet?';

  @override
  String get faqWhereBody =>
      'Lokale Bearbeitungen laufen auf dem Gerät. Die lokale Verarbeitung lädt keine Bilder hoch.';

  @override
  String get faqFreeTitle => 'Was ist im Gratis-Tarif enthalten?';

  @override
  String faqFreeBody(int count) {
    return 'Gratis umfasst jedes Werkzeug außer den zwei Pro-Werkzeugen, für $count Bilder pro UTC-Monat, mit Gratis-Wasserzeichen.';
  }

  @override
  String get faqRestoreTitle => 'Was bewirkt „Käufe wiederherstellen“?';

  @override
  String get faqRestoreBody =>
      'Wiederherstellen bittet Google Play, berechtigte Abo- oder Lebenslang-Käufe erneut zu senden. Verbrauchbare Credits werden nicht wiederhergestellt.';

  @override
  String get legalTitle => 'Datenschutz und Bedingungen';

  @override
  String get legalPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio verarbeitet die von dir gewählten Produktbilder bei lokalen KI-Funktionen auf dem Gerät selbst. Die lokale Bearbeitung lädt keine Bilder hoch. Modell-Downloads nutzen das konfigurierte Modell-Repository.';

  @override
  String legalPublicPolicy(String url) {
    return 'Öffentliche Fassung: $url';
  }

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get legalTermsBody =>
      'Du bist für die Bilder verantwortlich, die du bearbeitest und exportierst. KI-Ergebnisse sind Bearbeitungshilfe und vor kommerzieller Nutzung zu prüfen. Es gelten die Abrechnungs- und Store-Bedingungen, sobald Käufe aktiviert sind.';

  @override
  String get legalRetentionTitle => 'Datenaufbewahrung';

  @override
  String get legalRetentionBody =>
      'Ausgewählte Bilder und lokale KI-Ergebnisse bleiben auf dem Gerät, sofern du sie nicht ausdrücklich teilst oder exportierst. Dauerhafte Einstellungen und ein begrenzter lokaler Verlauf werden mit versionierten Metadaten auf dem Gerät gespeichert. Das Löschen eines Verlaufseintrags löscht dessen erfasstes Ergebnis, wenn die Datei noch vorhanden ist; das Leeren des Verlaufs entfernt erfasste Ergebnisse. Das Betriebssystem kann auch Cache-Dateien entfernen.';

  @override
  String get legalOpenPolicy => 'Öffentliche Datenschutzerklärung öffnen';

  @override
  String get updateTitle => 'Nach Updates suchen';

  @override
  String get updateChecking => 'Suche nach Updates...';

  @override
  String get updateAvailable => 'Update verfügbar!';

  @override
  String get updateUpToDate => 'Du bist auf dem neuesten Stand';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'Version $latest ist verfügbar. Aktuell: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Aktuelle Version: $current';
  }

  @override
  String get updateNow => 'Jetzt aktualisieren';

  @override
  String get updateCheckAgain => 'Erneut prüfen';

  @override
  String get feedbackTitle => 'Feedback senden';

  @override
  String get feedbackIntro => 'Dein Feedback hilft uns, besser zu werden';

  @override
  String get feedbackCategory => 'Kategorie';

  @override
  String get feedbackBug => 'Fehlerbericht';

  @override
  String get feedbackSuggestion => 'Funktionsvorschlag';

  @override
  String get feedbackUi => 'UI/UX-Feedback';

  @override
  String get feedbackPerformance => 'Leistungsproblem';

  @override
  String get feedbackOther => 'Sonstiges';

  @override
  String get feedbackRate => 'Bewerte deine Erfahrung';

  @override
  String get feedbackMessage => 'Deine Nachricht';

  @override
  String get feedbackMessageHint => 'Beschreibe dein Feedback im Detail...';

  @override
  String get feedbackEmail => 'E-Mail (optional)';

  @override
  String get feedbackEmailHint => 'du@beispiel.de';

  @override
  String get feedbackSubmit => 'Absenden';

  @override
  String get feedbackEmptyMessage => 'Bitte gib dein Feedback ein';

  @override
  String get feedbackThanks => 'Danke für dein Feedback!';

  @override
  String get referralTitle => 'Freunde einladen';

  @override
  String get referralYourCode => 'Dein persönlicher Code';

  @override
  String get referralShare => 'Teilen';

  @override
  String referralSuccesses(int count) {
    return 'Erfolgreiche Einladungen: $count';
  }

  @override
  String get referralApply => 'Anwenden';

  @override
  String referralShareMessage(String link) {
    return 'Probier ProductChat Studio aus! $link';
  }

  @override
  String get marketplaceTitle => 'Marktplatz-Anbindung';

  @override
  String get marketplaceStoreUrl => 'Shop-URL';

  @override
  String get marketplaceAccessToken => 'Zugriffstoken';

  @override
  String get marketplaceConsumerKey => 'Consumer Key';

  @override
  String get marketplaceConsumerSecret => 'Consumer Secret';

  @override
  String get marketplaceConnect => 'Verbinden';

  @override
  String get marketplaceDisconnect => 'Trennen';

  @override
  String marketplaceConnected(String name) {
    return '$name verbunden';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Code angewendet. $count Credits hinzugefügt.';
  }

  @override
  String get referralStatusInvalid => 'Dieser Code ist ungültig.';

  @override
  String get referralStatusAlreadyUsed =>
      'Du hast diesen Code bereits verwendet.';

  @override
  String get referralStatusOwnCode => 'Das ist dein eigener Code.';

  @override
  String get referralStatusLimitReached =>
      'Du hast das Einladungslimit erreicht.';

  @override
  String get marketplaceConnectedState => 'Verbunden';

  @override
  String get marketplaceNotConnected => 'Nicht verbunden';

  @override
  String get marketplaceNote => 'Hinweis';

  @override
  String get marketplaceNoteBody =>
      'Nach dem Verbinden kannst du Bilder direkt aus dem Editor hochladen. Alle Zugangsdaten werden nur lokal auf deinem Gerät gespeichert.';

  @override
  String get marketplaceSave => 'Speichern';

  @override
  String get permPhotoTitle => 'Fotozugriff';

  @override
  String get permPhotoBody =>
      'ProductChat Studio benötigt Zugriff auf deine Fotos, damit du ein Produktbild zum Bearbeiten auswählen kannst. Du kannst diese Berechtigung später in den Android-Einstellungen ändern.';

  @override
  String get permNotNow => 'Nicht jetzt';

  @override
  String get permContinue => 'Weiter';

  @override
  String get permDisabledTitle => 'Fotozugriff ist deaktiviert';

  @override
  String get permDisabledBody =>
      'Aktiviere die Foto-Berechtigung in den Android-Einstellungen, um Produktbilder auszuwählen.';

  @override
  String get permOpenSettings => 'Einstellungen öffnen';

  @override
  String get smartStepRemoveBg => 'Hintergrund wird entfernt';

  @override
  String get smartStepReplaceBg => 'Hintergrund wird ersetzt';

  @override
  String get smartStepInpaint => 'Maskierter Bereich wird gefüllt';

  @override
  String get smartStepRelight => 'Beleuchtung wird korrigiert';

  @override
  String get smartStepShadow => 'Produktschatten wird erzeugt';

  @override
  String get smartStepCrop => 'Produkt wird gerahmt';

  @override
  String get smartStepEnhance => 'Details werden verbessert';

  @override
  String get smartStepFidelity =>
      'Prüfung, ob das Produkt unverändert aussieht';

  @override
  String get smartStepCompliance => 'Marktplatz-Anforderungen werden geprüft';

  @override
  String get smartStepExport => 'Ergebnis wird exportiert';

  @override
  String get smartErrCancelled => 'Der Lauf wurde abgebrochen.';

  @override
  String get smartErrNoInput =>
      'Das Bild konnte nicht geöffnet werden. Wähle es erneut.';

  @override
  String get smartErrAnalysis => 'Das Bild konnte nicht analysiert werden.';

  @override
  String get smartErrFidelity =>
      'Das Ergebnis hat das Produkt zu stark verändert und wurde nicht gespeichert. Versuche eine kleinere Bearbeitung.';

  @override
  String get smartErrExport => 'Der Export hat keine Datei erzeugt.';

  @override
  String smartErrStep(String step) {
    return 'Ein Schritt der Verarbeitung ist fehlgeschlagen: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Farbe um $percent% verschoben';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Produktumriss um $percent% verändert';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Produktproportionen um $percent% verändert';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Kantendetails um $percent% verändert';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Beleuchtung um $percent% verschoben';
  }

  @override
  String get fidelityDecode =>
      'Das bearbeitete Bild konnte nicht gelesen werden.';

  @override
  String get fidelityFailed => 'Die Produktprüfung konnte nicht laufen.';

  @override
  String get fidelityOk => 'Das Produkt sieht unverändert aus.';

  @override
  String get fidelityChangedTitle =>
      'Die Bearbeitung hat das Produkt verändert';

  @override
  String get complianceIssueDecode => 'Das Bild konnte nicht gelesen werden.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Aktuell $width×$height. Mindestens ${minSize}px erforderlich.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Empfohlen: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Ein quadratisches Bild (1:1) wird bevorzugt.';

  @override
  String get complianceIssueBgNotWhite =>
      'Der Hintergrund ist nicht reinweiß (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Das Produkt füllt $percent%. Amazon verlangt $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Die Datei ist $mb MB groß. Unter $limit MB wird empfohlen.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Erwartet $expected, erhalten $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'Das PNG hat transparente Bereiche — mit weißem Hintergrund nicht zulässig.';

  @override
  String complianceFixResize(int size) {
    return 'Auf $size×$size skalieren';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Auf $size×$size hochskalieren';
  }

  @override
  String get complianceFixCropSquare => 'Auf ein Quadrat zuschneiden';

  @override
  String get complianceFixReplaceBg => 'Hintergrund entfernen oder ersetzen';

  @override
  String get complianceFixCropCloser =>
      'Enger zuschneiden oder Produkt vergrößern';

  @override
  String get complianceFixCompress => 'Bild komprimieren';

  @override
  String complianceFixReformat(String format) {
    return 'Als $format exportieren';
  }

  @override
  String get complianceFixFlattenWhite =>
      'Auf weißem Hintergrund zusammenführen';

  @override
  String get fidelityTitle => 'Produktprüfung';

  @override
  String get fidelityShowDetails => 'Details anzeigen';

  @override
  String complianceNeedsWork(String platform) {
    return 'Einiges für $platform zu korrigieren';
  }

  @override
  String get compareTitle => 'Vergleichen';

  @override
  String get filtersTitle => 'Filter';

  @override
  String get filtersIntensity => 'Stärke';

  @override
  String get actionRemoveText => 'Text löschen';

  @override
  String get actionSearchableExport => 'Durchsuchbares Bild';

  @override
  String get homeSectionClean => 'Freistellen und reinigen';

  @override
  String get homeSectionLight => 'Licht und Form';

  @override
  String get homeSectionDetail => 'Details und Schärfe';

  @override
  String get homeSectionText => 'Text und Prüfungen';

  @override
  String get actionPortraitCutout => 'Person freistellen';

  @override
  String get actionBeautyLight => 'Gesichtslicht';

  @override
  String get actionTapToSelect => 'Antippen zum Auswählen';

  @override
  String get tapToSelectHint =>
      'Tippe das Objekt an, das du behalten willst. Nur das Angetippte wird freigestellt.';

  @override
  String get actionReplaceBg => 'Hintergrund ersetzen';

  @override
  String get backdropWhite => 'Weiß';

  @override
  String get backdropLightGrey => 'Hellgrau';

  @override
  String get backdropWarmGrey => 'Warngrau';

  @override
  String get backdropCream => 'Creme';

  @override
  String get backdropCharcoal => 'Anthrazit';

  @override
  String get backdropContactShadow => 'Kontaktschatten';

  @override
  String get backdropContactShadowHint =>
      'Lässt das Produkt auf einer Fläche stehen';

  @override
  String get actionPublish => 'Zum Verkauf vorbereiten';

  @override
  String get publishChoosePlatform => 'Bei welchem Marktplatz stellst du ein?';

  @override
  String get publishPrepare => 'Bild vorbereiten';

  @override
  String get publishWorking => 'Wird vorbereitet…';

  @override
  String publishRuleSize(int size) {
    return 'Mindestens ${size}px an der langen Kante';
  }

  @override
  String get publishRuleSquare => 'Quadrat (1:1) bevorzugt';

  @override
  String get publishRuleAnyShape => 'Jede Form erlaubt';

  @override
  String publishRuleBackground(String hex) {
    return 'Hintergrund $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Unter $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Im Editor öffnen';

  @override
  String get actionExtend => 'Leinwand erweitern';

  @override
  String get extendSquare => 'Quadrat';

  @override
  String get extendPortrait45 => 'Hochformat 4:5';

  @override
  String get extendStory => 'Story 9:16';

  @override
  String get extendWide => 'Breit 16:9';

  @override
  String get extendChooseShape => 'Wähle das benötigte Format';

  @override
  String extendGenerated(int percent) {
    return '$percent% des Ergebnisses ist generiert';
  }

  @override
  String get extendAlreadyThisShape => 'Dieses Foto hat dieses Format bereits';

  @override
  String extendSize(int width, int height) {
    return 'Ergebnis: $width × $height';
  }

  @override
  String get obSkip => 'Überspringen';

  @override
  String get obNext => 'Weiter';

  @override
  String get obBack => 'Zurück';

  @override
  String get obStart => 'Loslegen';

  @override
  String get obP1Title => 'Deine Produktfotos, richtig gemacht';

  @override
  String get obP1Body =>
      'Zwanzig Werkzeuge in einer App: freistellen, Hintergrund aufräumen, Licht korrigieren, Etikett lesen oder für einen Marktplatz zuschneiden — ganz ohne Designkenntnisse.';

  @override
  String get obP2Title => 'Foto wählen, dann Werkzeug antippen';

  @override
  String get obP2Body =>
      'Starte auf dem Startbildschirm. Jede Kachel erledigt eine Aufgabe, zeigt das Ergebnis und lässt das Original unangetastet — so kannst du vergleichen und rückgängig machen.';

  @override
  String get obP3Title => 'Es funktioniert ohne Internet';

  @override
  String get obP3Body =>
      'Die KI-Modelle laufen auf diesem Telefon. Nach dem einmaligen Download funktioniert das Bearbeiten im Flugzeug, im Ladenkeller, überall — ohne dass ein Verbindungsabbruch die Arbeit stoppt.';

  @override
  String get obP4Title => 'Echte Ergebnisse, keine Filter';

  @override
  String get obP4Body =>
      'Freisteller trennt ein Segmentierungsmodell vom Hintergrund, die Hintergrundunschärfe folgt echter Tiefe, und Fotos lassen sich mit zurückgeholten Details vergrößern. Nichts davon ist ein Farbfilter.';

  @override
  String get obP5Title => 'Deine Fotos verlassen das Telefon nie';

  @override
  String get obP5Body =>
      'Kein Konto, kein Upload, kein Server. Wir sammeln, speichern oder verkaufen weder deine Bilder noch deine Daten. Alles bleibt auf diesem Gerät und lässt sich mit dem Löschen der App entfernen.';

  @override
  String get obPrivB1 => 'Kein Bild verlässt dieses Gerät';

  @override
  String get obPrivB2 => 'Kein Konto und keine Anmeldung nötig';

  @override
  String get obPrivB3 => 'Wir verkaufen oder teilen deine Daten nicht';

  @override
  String get obPrivB4 => 'Du kannst alles jederzeit löschen';

  @override
  String get obPrivReadFull => 'Vollständige Datenschutzerklärung lesen';

  @override
  String settingsFreeTierSub(int count) {
    return 'Jedes Werkzeug, mit $count Bildern pro Monat.';
  }

  @override
  String get chatNeedImage => 'Lade zuerst ein Bild hoch';

  @override
  String get chatQuotaExhausted => 'Das monatliche Gratis-Kontingent ist aufgebraucht. Wechsle zu Pro, um weiterzumachen.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Diese Bearbeitung braucht $cost Credits. Du hast $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Fertig in $ms ms';
  }

  @override
  String get chatEditFailed => 'Die Bearbeitung konnte nicht abgeschlossen werden.';

  @override
  String get chatConversationUnsupported => 'Bearbeitung per Chat ist offline nicht verfügbar. Nutze stattdessen die lokalen Werkzeuge im Editor.';

  @override
  String get chatMaskRequired => 'Markiere zuerst den Bereich, den du ändern willst.';

  @override
  String get chatBatchUnsupported => 'Stapelbearbeitung ist hier nicht verfügbar. Öffne stattdessen „Stapel“ aus dem Menü.';
}
