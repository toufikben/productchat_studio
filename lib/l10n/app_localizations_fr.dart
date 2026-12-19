// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'IA conversationnelle pour photos de produits';

  @override
  String get navHome => 'Accueil';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Éditeur';

  @override
  String get navBatch => 'Lot';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get actionRemoveBg => 'Supprimer fond';

  @override
  String get actionEnhance => 'Améliorer';

  @override
  String get actionShadow => 'Ombre';

  @override
  String get actionRecipes => 'Recettes';

  @override
  String get actionCheck => 'Vérifier';

  @override
  String get actionRelight => 'Éclairage';

  @override
  String get actionWhiteBalance => 'Balance des blancs';

  @override
  String get actionFaceBrighten => 'Éclaircir le visage';

  @override
  String get actionInpaint => 'Supprimer objet';

  @override
  String get actionExport => 'Exporter';

  @override
  String get actionPortraitBlur => 'Flou portrait';

  @override
  String get actionDeblur => 'Netteté';

  @override
  String get actionLowLight => 'Faible lumière';

  @override
  String get actionUpscaleFaithful => 'Agrandir fidèle';

  @override
  String get actionUpscaleCrisp => 'Agrandir net';

  @override
  String get actionModelPacks => 'Packs de modèles';

  @override
  String get homePickHint => 'Choisissez une photo, l’action s’y applique.';

  @override
  String get homeWorking => 'En cours…';

  @override
  String get homeWelcome => 'Bienvenue';

  @override
  String get homeQuickActions => 'Actions rapides';

  @override
  String get homeRecent => 'Récent';

  @override
  String get homeSeeAll => 'Voir tout';

  @override
  String get homeRemoveBg => 'Supprimer fond';

  @override
  String get homeEnhance => 'Améliorer';

  @override
  String get homeShadow => 'Ombre';

  @override
  String get emptyChat => 'Téléchargez une photo produit pour commencer';

  @override
  String get emptyChatHint => 'Ou tapez votre commande directement';

  @override
  String get uploadImage => 'Télécharger une image';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get fromGallery => 'Depuis la galerie';

  @override
  String get voiceInput => 'Entrée vocale';

  @override
  String get send => 'Envoyer';

  @override
  String get typeMessage => 'Tapez votre commande...';

  @override
  String get chatStudioTitle => 'Studio de chat';

  @override
  String get chatStudioWelcome =>
      'Bienvenue ! Téléchargez une image et tapez votre commande.';

  @override
  String get chatStudioType => 'Tapez votre commande...';

  @override
  String get processing => 'Traitement...';

  @override
  String get done => 'Terminé !';

  @override
  String get success => 'Succès';

  @override
  String get error => 'Erreur';

  @override
  String get loading => 'Chargement...';

  @override
  String get retry => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Appliquer';

  @override
  String get clear => 'Effacer';

  @override
  String get undo => 'Annuler';

  @override
  String get redo => 'Rétablir';

  @override
  String get close => 'Fermer';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get start => 'Commencer';

  @override
  String get outOfCredits => 'Plus de crédits. Appuyez pour mettre à niveau.';

  @override
  String get featureProOnly =>
      'Cette fonction nécessite Pro. Appuyez pour mettre à niveau.';

  @override
  String get featureDisabled => 'Cette fonction est en développement';

  @override
  String get modelNotReady =>
      'Modèle non chargé. Téléchargez-le depuis les Paramètres.';

  @override
  String get downloadModel => 'Télécharger le modèle';

  @override
  String get creditsRefunded => 'Crédits remboursés';

  @override
  String get voiceTitle => 'Commandes vocales';

  @override
  String get voiceStart => 'Démarrer l\'écoute';

  @override
  String get voiceStop => 'Arrêter l\'écoute';

  @override
  String get voiceSpeak => 'Parler';

  @override
  String get voiceStopSpeak => 'Arrêter de parler';

  @override
  String get voiceListening => 'Écoute...';

  @override
  String get voiceError => 'Erreur vocale';

  @override
  String get voiceSettings => 'Paramètres vocaux';

  @override
  String get voiceFeedback => 'Retour vocal';

  @override
  String get voiceLanguage => 'Langue vocale';

  @override
  String get voiceSpeed => 'Vitesse de la parole';

  @override
  String get voicePitch => 'Tonalité';

  @override
  String get voicePresets => 'Préréglages vocaux';

  @override
  String get voiceSearch => 'Recherche vocale';

  @override
  String get modelsTitle => 'Modèles IA';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready sur $total prêts';
  }

  @override
  String get modelsDownloadHint =>
      'Téléchargez uniquement ce dont vous avez besoin';

  @override
  String get modelsDownload => 'Télécharger';

  @override
  String get modelsCancel => 'Annuler';

  @override
  String get modelsDelete => 'Supprimer';

  @override
  String get modelsReady => 'Prêt';

  @override
  String get modelsFailed => 'Échec';

  @override
  String get modelsDownloading => 'Téléchargement...';

  @override
  String get modelsVerifying => 'Vérification...';

  @override
  String get maskPainterTitle => 'Dessiner un masque';

  @override
  String get maskPainterApply => 'Appliquer';

  @override
  String get maskPainterClear => 'Effacer';

  @override
  String get maskPainterUndo => 'Annuler';

  @override
  String get maskPainterBrushSize => 'Taille du pinceau';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsPro => 'Passer à Pro';

  @override
  String get settingsProSub => 'À partir de 4,99 \$/mois';

  @override
  String get settingsCredits => 'Acheter des crédits';

  @override
  String get settingsCreditsSub => 'Ajouter des crédits à votre compte';

  @override
  String get settingsModels => 'Modèles IA';

  @override
  String get settingsModelsSub => 'Télécharger/supprimer les modèles';

  @override
  String get settingsBrand => 'Identité de marque';

  @override
  String get settingsBrandColor => 'Couleur de marque';

  @override
  String get settingsBrandFont => 'Police préférée';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsSound => 'Effets sonores';

  @override
  String get settingsHaptics => 'Retour haptique';

  @override
  String get settingsGeneral => 'Général';

  @override
  String get settingsClearCache => 'Vider le cache';

  @override
  String get settingsClearHistory => 'Effacer l\'historique';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsFAQ => 'FAQ';

  @override
  String get settingsContact => 'Nous contacter';

  @override
  String get settingsRate => 'Noter l\'app';

  @override
  String get settingsShare => 'Partager l\'app';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsDeveloper => 'Options développeur';

  @override
  String get settingsMarketplace => 'Intégration marketplace';

  @override
  String get settingsFavorites => 'Favoris';

  @override
  String get settingsFeedback => 'Envoyer un commentaire';

  @override
  String get settingsUpdate => 'Vérifier les mises à jour';

  @override
  String get settingsAnalytics => 'Statistiques';

  @override
  String get settingsRoadmap => 'Feuille de route';

  @override
  String get billingTitle => 'Mettre à niveau';

  @override
  String get billingUnlock => 'Débloquer tout';

  @override
  String get billingSubtitle =>
      'Images illimitées • Tous les modèles • Sans filigrane';

  @override
  String get billingLifetime => 'À vie';

  @override
  String get billingLifetimeDesc => 'Paiement unique, à vous pour toujours';

  @override
  String get billingMonthly => 'Pro mensuel';

  @override
  String get billingYearly => 'Pro annuel';

  @override
  String get billingYearlySave => 'Économisez 50%';

  @override
  String get billingCredits => 'Crédits';

  @override
  String get billingRestore => 'Restaurer les achats';

  @override
  String get billingTrial => 'Essayez Pro gratuitement 7 jours';

  @override
  String get billingTrialSub => 'Sans carte de crédit';

  @override
  String get billingStart => 'Commencer';

  @override
  String get billingPromoCode => 'Vous avez un code promo ?';

  @override
  String get billingSubscription => 'Statut d\'abonnement';

  @override
  String get billingPaymentHistory => 'Historique des paiements';

  @override
  String get billingNoPayments => 'Aucun paiement pour l\'instant';

  @override
  String get billingCancel => 'Annuler l\'abonnement';

  @override
  String get batchTitle => 'Traitement par lot';

  @override
  String get batchSelect => 'Sélectionner';

  @override
  String get batchProcess => 'Tout traiter';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total traités';
  }

  @override
  String get batchProOnly => 'Le traitement par lot est Pro';

  @override
  String get complianceTitle => 'Vérification de conformité';

  @override
  String get complianceSelectPlatform => 'Sélectionner une plateforme';

  @override
  String get complianceCheck => 'Vérifier';

  @override
  String compliancePassed(String platform) {
    return 'Prête pour $platform';
  }

  @override
  String get complianceIssues => 'Problèmes détectés';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyEmpty => 'Pas encore d\'historique';

  @override
  String get historyEmptySub => 'Vos modifications apparaîtront ici';

  @override
  String get brandTitle => 'Identité de marque';

  @override
  String get brandLogo => 'Votre logo';

  @override
  String get brandColor => 'Couleur de marque';

  @override
  String get brandFont => 'Police';

  @override
  String get brandTagline => 'Slogan (optionnel)';

  @override
  String get brandWatermark => 'Afficher le filigrane';

  @override
  String get brandPreview => 'Aperçu';

  @override
  String get brandSave => 'Enregistrer la marque';

  @override
  String get errorNetwork => 'Pas de connexion internet';

  @override
  String get errorGeneric => 'Quelque chose s\'est mal passé';

  @override
  String get errorDecode => 'Échec du décodage de l\'image';

  @override
  String get errorModelMissing => 'Modèle non téléchargé';

  @override
  String get errorPermissionDenied => 'Permission refusée';

  @override
  String get errorStorageFull => 'Stockage plein';

  @override
  String get confirmDelete => 'Supprimer ?';

  @override
  String get confirmDeleteMessage => 'Cette action ne peut pas être annulée.';

  @override
  String get confirmClear => 'Effacer ?';

  @override
  String get confirmClearMessage => 'Tous les éléments seront supprimés.';

  @override
  String get actionText => 'Texte';

  @override
  String get actionLayers => 'Calques';

  @override
  String get actionStraighten => 'Redresser';

  @override
  String get actionFixAngle => 'Corriger l\'angle';

  @override
  String get actionQuality => 'Qualité';

  @override
  String get actionAutoFrame => 'Cadrage auto';

  @override
  String get actionReadLabel => 'Lire l\'étiquette';

  @override
  String get editorTitle => 'Éditeur';

  @override
  String get editorReset => 'Réinitialiser';

  @override
  String get editorDone => 'Terminé';

  @override
  String get editorNoImage => 'Chargez d\'abord une image depuis le chat';

  @override
  String get editorNoText => 'Aucun texte trouvé dans cette photo.';

  @override
  String get editorExportFailed => 'Échec de l\'export. Réessayez.';

  @override
  String get editorExported => 'Exporté';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsTierLifetime => 'Lifetime actif';

  @override
  String get settingsTierPro => 'Pro actif';

  @override
  String get settingsTierFree => 'Gratuit';

  @override
  String get settingsTierLifetimeSub => 'Licence locale permanente.';

  @override
  String get settingsRestorePurchases => 'Restaurer les achats';

  @override
  String get settingsViewPlans => 'Voir les offres Pro et Lifetime';

  @override
  String get settingsSubscriptionStatus => 'Statut de l\'abonnement';

  @override
  String get settingsManagePlan => 'Gérer votre offre';

  @override
  String get settingsPromoCode => 'Code promo';

  @override
  String get settingsRedeemCode => 'Utiliser un code';

  @override
  String get settingsLocalUsage => 'Statistiques d\'usage locales';

  @override
  String get settingsInviteFriends => 'Inviter des amis';

  @override
  String get settingsEarnCredits => 'Gagnez des crédits par parrainage';

  @override
  String get settingsSeeUpcoming => 'Voir les fonctionnalités à venir';

  @override
  String get settingsBatchProcessing => 'Traitement par lot';

  @override
  String get settingsModelsAndCapabilities => 'Modèles et capacités';

  @override
  String get settingsPrivacyAndTerms => 'Confidentialité et conditions';

  @override
  String get settingsReviewChecklist => 'Liste de vérification';

  @override
  String get settingsGettingStarted => 'Premiers pas';

  @override
  String get settingsAboutSub => 'Version, liens, crédits';

  @override
  String get settingsGetLatest => 'Obtenir la dernière version';

  @override
  String get settingsYourSavedImages => 'Vos images enregistrées';

  @override
  String get settingsHelpUsImprove => 'Aidez-nous à progresser';

  @override
  String get settingsEditorPresets => 'Préréglages de l\'éditeur';

  @override
  String get settingsSaveCombinations =>
      'Enregistrer des combinaisons d\'opérations';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Voix et audio';

  @override
  String get settingsVoiceSettings => 'Réglages vocaux';

  @override
  String get settingsLanguageSpeedPitch => 'Langue, vitesse, hauteur';

  @override
  String get settingsVoicePresets => 'Préréglages vocaux';

  @override
  String get settingsSavedVoiceCommands => 'Commandes vocales enregistrées';

  @override
  String get settingsVoiceSearch => 'Recherche vocale';

  @override
  String get settingsSearchByVoice => 'Chercher l\'historique à la voix';

  @override
  String get settingsConfigureLocally => 'Configurer localement';

  @override
  String get settingsProRequired => 'Pro ou Lifetime requis';

  @override
  String get settingsFullHistory => 'Historique complet des retouches';

  @override
  String get settingsLatestFive => '5 dernières retouches réussies';

  @override
  String get settingsUpTo100 => 'Jusqu\'à 100 images';

  @override
  String get settingsManagedByPlay => 'géré par Google Play';

  @override
  String get chatSelectImage => 'Choisir une image produit';

  @override
  String get chatChangeImage => 'Changer d\'image';

  @override
  String get chatSmartSuggestions => 'Suggestions intelligentes';

  @override
  String get chatProEnabled => 'Pro actif';

  @override
  String get chatProEnabledSub => 'Toutes les opérations locales sont actives.';

  @override
  String chatFreeSub(int count) {
    return 'Tous les outils, $count photos par mois • filigrane';
  }

  @override
  String get chatRemoveBg => 'Supprimer le fond';

  @override
  String get chatSmartProductPhoto => 'Photo produit intelligente';

  @override
  String get chatOpenEditor => 'Ouvrir l\'éditeur';

  @override
  String get chatSelectToBegin => 'Choisissez une image produit pour commencer';

  @override
  String get homeNoProjects => 'Aucun projet pour le moment';

  @override
  String get homeCreateFirst => 'Créez votre première photo produit';

  @override
  String get homeWelcomeBack => 'Bienvenue';

  @override
  String get chatRemoveBgHint => 'Supprimer le fond de cette photo';

  @override
  String get chatSmartPhotoHint =>
      'Créer une photo produit intelligente sur cet appareil';

  @override
  String get chatBgFailed => 'La suppression du fond a échoué.';

  @override
  String get chatSmartFailed => 'La photo produit intelligente a échoué.';

  @override
  String get chatPickFailed => 'Impossible d\'ouvrir cette image.';

  @override
  String get suggestDarkTitle => 'L\'image est sombre';

  @override
  String get suggestDarkBody =>
      'La luminosité est faible. Améliorer l\'éclairage ?';

  @override
  String get suggestBrightTitle => 'L\'image est surexposée';

  @override
  String get suggestBrightBody =>
      'Trop lumineux. Réduire les hautes lumières ?';

  @override
  String get suggestLowResTitle => 'Basse résolution';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Agrandir l\'image ?';
  }

  @override
  String get suggestBusyBgTitle => 'Fond chargé';

  @override
  String get suggestBusyBgBody => 'Supprimer le fond pour un rendu plus net ?';

  @override
  String get suggestFlatBgTitle => 'Fond uni';

  @override
  String get suggestFlatBgBody => 'Détourage net possible pour cette photo';

  @override
  String get suggestNoShadowTitle => 'Aucune ombre';

  @override
  String get suggestNoShadowBody =>
      'Ajouter une ombre réaliste pour la profondeur ?';

  @override
  String get suggestSmallTitle => 'Le produit paraît petit';

  @override
  String suggestSmallBody(String percent) {
    return 'Le produit occupe $percent % du cadre. Recadrer de plus près ?';
  }

  @override
  String get suggestAspectTitle => 'Pas carrée';

  @override
  String get suggestAspectBody =>
      'Les places de marché préfèrent le format 1:1';

  @override
  String get splashTagline => 'IA sur l\'appareil pour les photos produit';

  @override
  String get batchUnderDevelopment =>
      'Le traitement par lots n\'est pas encore disponible';

  @override
  String get batchEnabled => 'Traitement par lots activé';

  @override
  String get batchRequiresPro => 'Le traitement par lots requiert Pro ou À vie';

  @override
  String get batchUpTo100 => 'Jusqu\'à 100 images par opération.';

  @override
  String get batchChooseOperation => 'Choisir une opération';

  @override
  String get batchSameOperation =>
      'La même opération locale est appliquée à toutes les images.';

  @override
  String get batchSelectImages => 'Choisir des images';

  @override
  String batchRetryFailed(int count) {
    return 'Réessayer les échecs ($count)';
  }

  @override
  String get batchRetryItem => 'Réessayer cette image';

  @override
  String get batchPause => 'Mettre en pause';

  @override
  String get batchResume => 'Reprendre';

  @override
  String get batchAddShadow => 'Ajouter une ombre';

  @override
  String get paywallTitle => 'Débloquer ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Crédits disponibles';

  @override
  String get paywallFreeMonthly => 'Images gratuites par mois';

  @override
  String get paywallFreeAnyTool => 'Tous les outils, avec filigrane';

  @override
  String get paywallTrialTitle => 'Essayez Pro gratuitement 7 jours';

  @override
  String get paywallTrialSub => 'Aucune carte bancaire requise';

  @override
  String get paywallStart => 'Commencer';

  @override
  String get paywallHavePromo => 'Vous avez un code promo ?';

  @override
  String get paywallSectionLifetime => 'À vie';

  @override
  String get paywallSectionSubscriptions => 'Abonnements';

  @override
  String get paywallSectionCredits => 'Crédits';

  @override
  String get paywallNotConfigured =>
      'Les produits ne sont pas encore disponibles sur Google Play.';

  @override
  String get paywallRetryPlay => 'Réessayer la connexion à Google Play';

  @override
  String get paywallFinePrint =>
      'Les prix Google Play s\'affichent lorsqu\'ils sont disponibles. Aucun crédit n\'est ajouté pour les achats en attente, échoués ou restaurés. L\'accès Pro nécessite une autorisation vérifiée.';

  @override
  String get paywallLifetimeTitle => 'Pro à vie';

  @override
  String get paywallLifetimeSub => 'Toutes les fonctions Pro, pour toujours';

  @override
  String paywallSubTitle(String name) {
    return '$name — abonnement Pro';
  }

  @override
  String get paywallSubSub => 'Accès Pro ; vérifié séparément';

  @override
  String paywallCreditsCount(int count) {
    return '$count crédits';
  }

  @override
  String get modelsPrivacy =>
      'Les améliorations tournent sur ce téléphone. Rien n\'est envoyé.';

  @override
  String get modelsAllOffline =>
      'Toutes les fonctions sont disponibles hors ligne';

  @override
  String modelsMbLeft(int mb) {
    return '$mb Mo restants · télécharger une fois, puis hors ligne';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count fonctions · $mb Mo';
  }

  @override
  String get modelsInstalled => 'Installé';

  @override
  String get modelsInstalling => 'Installation…';

  @override
  String modelsInstallMb(int mb) {
    return 'Installer $mb Mo';
  }

  @override
  String get modelsRetry => 'Réessayer';

  @override
  String get modelsInstall => 'Installer';

  @override
  String modelsRemoveHint(String name) {
    return 'Supprimer $name';
  }

  @override
  String get modelsDownloadFailed => 'Échec du téléchargement';

  @override
  String get modelsCorrupt =>
      'Le téléchargement est corrompu. Touchez installer.';

  @override
  String get modelsDownloadFailedHint =>
      'Échec du téléchargement. Vérifiez votre connexion.';

  @override
  String get modelsPackCutClean =>
      'Supprimer des fonds, effacer des objets, sélectionner au doigt';

  @override
  String get modelsPackLightDepth =>
      'Profondeur réelle, ombres, éclairage studio, note de qualité';

  @override
  String get modelsPackDetail =>
      'Agrandissement fidèle, réparation du détail, débruitage';

  @override
  String get modelsPackText =>
      'Lire l\'étiquette, effacer le texte, séparer personnes et produits';

  @override
  String get modelsPackNameCutClean => 'Détourer et nettoyer';

  @override
  String get modelsPackNameLightDepth => 'Lumière et forme';

  @override
  String get modelsPackNameDetail => 'Détail et netteté';

  @override
  String get modelsPackNameText => 'Texte et détection';

  @override
  String errModelMissingPack(String pack) {
    return 'Un téléchargement de plus : $pack dans Réglages → Packs de modèles.';
  }

  @override
  String get errModelMissingGeneric =>
      'Cet outil a besoin d\'un pack de modèles. Réglages → Packs de modèles.';

  @override
  String get errShadow => 'L\'ombre n\'a pas pu être ajoutée à cette photo.';

  @override
  String get errRelight =>
      'L\'éclairage n\'a pas pu être modifié sur cette photo.';

  @override
  String get errPortraitBlur =>
      'Le flou d\'arrière-plan n\'a pas pu être appliqué.';

  @override
  String get errRestore => 'La photo n\'a pas pu être réparée.';

  @override
  String get errUpscale => 'La photo n\'a pas pu être agrandie.';

  @override
  String get errInference => 'Le modèle n\'a pas pu traiter cette photo.';

  @override
  String get errInpaint => 'La zone effacée n\'a pas pu être comblée.';

  @override
  String get errDepth => 'La profondeur de cette photo n\'a pas pu être lue.';

  @override
  String get errOutputInvalid => 'Le résultat était vide. Réessayez.';

  @override
  String get errOutputUnreadable =>
      'Le résultat n\'a pas pu être ouvert. Réessayez.';

  @override
  String get errRestoreOutputUnreadable =>
      'L\'image réparée n\'a pas pu être ouverte.';

  @override
  String get errDecode => 'Ce format d\'image n\'a pas pu être ouvert.';

  @override
  String get errEncode => 'Le résultat n\'a pas pu être enregistré.';

  @override
  String get errNoStraightLines =>
      'Cette photo n\'a pas de bords droits nets. Essayez avec une table, un mur ou le bord d\'une feuille.';

  @override
  String get errAlreadyLevel => 'Cette photo est déjà droite.';

  @override
  String get errNoQuadrilateral =>
      'Quatre coins n\'ont pas été trouvés. Cadrez toute la feuille ou la boîte et réessayez.';

  @override
  String get errSaliencyFailed =>
      'Impossible de déterminer où se trouve le sujet.';

  @override
  String get errSaliencyUnreadable =>
      'Impossible de lire où se trouve le sujet. Réessayez.';

  @override
  String get errNoSalientRegion =>
      'Rien ne ressort dans cette photo. Essayez avec un sujet net.';

  @override
  String get errNoColorCast =>
      'Les couleurs de cette photo semblent déjà justes, rien n\'a été modifié.';

  @override
  String get errNoFaceFound =>
      'Aucun visage trouvé. Cet outil sert aux photos de personnes.';

  @override
  String get errFaceFailed =>
      'Le visage n\'a pas pu être éclairci sur cette photo.';

  @override
  String get errOutOfMemory =>
      'Cette photo est trop lourde pour ce téléphone. Essayez-en une plus petite.';

  @override
  String get errDelegate =>
      'Ce téléphone n\'a pas pu exécuter le modèle. Une photo plus petite peut marcher.';

  @override
  String get errPermission =>
      'L\'application a besoin d\'une autorisation pour ouvrir ce fichier.';

  @override
  String get errNoSpace =>
      'Il n\'y a pas d\'espace libre pour enregistrer le résultat.';

  @override
  String get errFileGone =>
      'Cette photo n\'est plus disponible. Choisissez-la à nouveau.';

  @override
  String get errFallback => 'Cela n\'a pas fonctionné.';

  @override
  String get errGatePro =>
      'Cet outil nécessite Pro. Touchez la pastille pour passer à Pro.';

  @override
  String errGateQuota(int count) {
    return 'Vos $count images gratuites du mois sont épuisées. Passez à Pro pour continuer.';
  }

  @override
  String get errGateCredits =>
      'Crédits insuffisants pour cet outil. Ouvrez l\'écran Crédits.';

  @override
  String get errWatermark =>
      'Le filigrane gratuit n\'a pas pu être appliqué, rien n\'a été enregistré.';

  @override
  String get errCreditsMoved =>
      'Vos crédits ont changé avant la fin. Réessayez.';

  @override
  String get errQuotaRace =>
      'Vos images gratuites ont été épuisées avant la fin. Passez à Pro.';

  @override
  String get chatHistoryTitle => 'Historique du chat';

  @override
  String get chatHistoryClearTitle => 'Effacer l\'historique ?';

  @override
  String get chatHistoryClearBody => 'Action irréversible';

  @override
  String get chatHistoryEmptyTitle => 'Pas encore d\'historique';

  @override
  String get chatHistoryEmptySub => 'Vos retouches apparaîtront ici';

  @override
  String get historyOpRemoveBg => 'Fond supprimé';

  @override
  String get historyOpEnhance => 'Améliorée';

  @override
  String get historyOpShadow => 'Ombre ajoutée';

  @override
  String get historyOpRelight => 'Éclairage modifié';

  @override
  String get historyOpWhiteBalance => 'Couleurs équilibrées';

  @override
  String get historyOpInpaint => 'Objet supprimé';

  @override
  String get historyOpDeblur => 'Netteté';

  @override
  String get historyOpLowLight => 'Éclaircie';

  @override
  String get historyOpUpscale => 'Agrandie';

  @override
  String get historyOpPortraitBlur => 'Fond flouté';

  @override
  String get historyOpFaceBrighten => 'Visage éclairci';

  @override
  String get historyOpStraighten => 'Redressée';

  @override
  String get historyOpPerspectiveFix => 'Perspective corrigée';

  @override
  String get historyOpAiEdit => 'Retouche IA';

  @override
  String get timeJustNow => 'À l\'instant';

  @override
  String timeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'il y a $count j';
  }

  @override
  String get smartAnalysisTitle => 'Analyse intelligente';

  @override
  String get ratingTitle => 'ProductChat vous plaît ?';

  @override
  String get ratingRateNow => 'Noter maintenant';

  @override
  String get errorBoundaryTitle => 'Une erreur est survenue';

  @override
  String get errorBoundaryBody =>
      'L\'erreur a été enregistrée. Réessayez ou redémarrez l\'application.';

  @override
  String get betaGotIt => 'Compris';

  @override
  String get later => 'Plus tard';

  @override
  String get ratingBody =>
      'Votre note nous aide à progresser et à toucher plus de vendeurs.';

  @override
  String get errorDetails => 'Détails de l’erreur';

  @override
  String get debugDetails => 'Détails';

  @override
  String get errorUnknown => 'Inconnu';

  @override
  String get errorNoStack => 'Aucune trace de pile';

  @override
  String get betaBadge => 'BÊTA';

  @override
  String get soonBadge => 'BIENTÔT';

  @override
  String get betaFeatureTitle => 'Fonction en bêta';

  @override
  String get betaFeatureBody =>
      'Cette fonction est en bêta. Vos retours nous aident à l’améliorer.';

  @override
  String get betaMiGan =>
      'La première utilisation télécharge un modèle de ~30 Mo';

  @override
  String get betaRealEsrgan =>
      'La première utilisation télécharge un modèle de ~67 Mo';

  @override
  String get betaBatch => 'Bêta : lots de 50 images maximum recommandés';

  @override
  String get betaBrand => 'Bêta — vos retours nous aident à progresser';

  @override
  String get betaRecipes => 'Recettes en un geste — qualité bêta';

  @override
  String get betaRelight => 'Éclairage avancé — vos retours sont bienvenus';

  @override
  String get subTitle => 'Abonnement';

  @override
  String get subLifetimePro => 'Pro à vie';

  @override
  String get subProActive => 'Pro actif';

  @override
  String get subFreeTrial => 'Essai gratuit';

  @override
  String get subFreeTier => 'Formule gratuite';

  @override
  String get subForeverYours => 'À vous pour toujours';

  @override
  String subRenewsIn(int count) {
    return 'Se renouvelle dans $count jours';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Il reste $count jours';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining images gratuites sur $total ce mois-ci';
  }

  @override
  String get subFreeQuota => 'Quota gratuite';

  @override
  String get subUsed => 'Utilisées';

  @override
  String get subRemaining => 'Restantes';

  @override
  String get subNextReset => 'Prochaine réinitialisation';

  @override
  String get subCreditsBalance => 'Solde de crédits';

  @override
  String subCreditsCount(int count) {
    return '$count crédits';
  }

  @override
  String get subBuyMore => 'En acheter';

  @override
  String get subUpgradeToPro => 'Passer à Pro';

  @override
  String get subPaymentHistory => 'Historique des paiements';

  @override
  String get subNoPayments => 'Aucun paiement pour le moment';

  @override
  String get subManage => 'Gérer';

  @override
  String get subRestorePurchases => 'Restaurer les achats';

  @override
  String get subPurchasesRestored => 'Achats restaurés';

  @override
  String get subRefundPolicy => 'Politique de remboursement';

  @override
  String get subCancelSubscription => 'Annuler l\'abonnement';

  @override
  String get subCancelTitle => 'Annuler l\'abonnement ?';

  @override
  String get subCancelBody =>
      'Pour annuler, passez par les réglages de votre boutique d\'apps :\n\n• Google Play : Abonnements\n• App Store : Abonnements';

  @override
  String get promoTitle => 'Code promo';

  @override
  String get promoHeading => 'Vous avez un code promo ?';

  @override
  String get promoSubheading =>
      'Saisissez-le ci-dessous pour débloquer des récompenses';

  @override
  String get promoRedeem => 'Utiliser';

  @override
  String get promoDebugExamples =>
      'Codes d’exemple (versions de débogage uniquement) :';

  @override
  String promoCreditsAdded(int count) {
    return '$count crédits ajoutés';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro activé pour $count jours';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count % de remise appliqués';
  }

  @override
  String get promoApplied => 'Code appliqué';

  @override
  String get promoEnterCode => 'Saisissez un code';

  @override
  String get promoAlreadyUsed => 'Code déjà utilisé';

  @override
  String get promoInvalid => 'Code invalide';

  @override
  String get promoExpired => 'Code expiré';

  @override
  String get refundTitle => 'Politique de remboursement';

  @override
  String get refundUpdated => 'Dernière mise à jour : 15 septembre 2026';

  @override
  String get refundPrecedence =>
      'Cette traduction est fournie à titre indicatif. En cas de divergence avec la version anglaise, celle-ci prévaut.';

  @override
  String get refundS1Title => '1. Aperçu';

  @override
  String get refundS1Body =>
      'Nous souhaitons que vous soyez entièrement satisfait de ProductChat Studio. Sinon, cette politique explique vos options.';

  @override
  String get refundS2Title => '2. Abonnements';

  @override
  String get refundS2Body =>
      'Les abonnements sont gérés par Google Play ou l’App Store.\n\nRemboursement des abonnements :\n• Sous 48 heures : contactez directement la boutique\n• Après 48 heures : le remboursement relève de la boutique\n• Résiliation : vous conservez Pro jusqu’à la fin de la période facturée';

  @override
  String get refundS3Title => '3. Crédits';

  @override
  String get refundS3Body =>
      'Les crédits sont consommés dès la première utilisation.\n\nRemboursables :\n• Crédits non utilisés dans les 14 jours suivant l’achat\n• Remboursement intégral moins les frais de traitement du paiement\n\nNon remboursables :\n• Crédits déjà utilisés pour des opérations\n• Crédits au-delà de 14 jours après l’achat';

  @override
  String get refundS4Title => '4. Achat à vie';

  @override
  String get refundS4Body =>
      'Les achats à vie sont remboursables dans les 14 jours s’ils n’ont pas été utilisés.\n\nAprès 14 jours, un remboursement n’est accordé qu’en cas de :\n• défaillance technique empêchant l’utilisation\n• achat en double accidentel\n• transaction non autorisée vérifiée';

  @override
  String get refundS5Title => '5. Contestations de paiement';

  @override
  String get refundS5Body =>
      'Si vous engagez une contestation (litige) auprès de votre banque :\n• votre accès Pro sera immédiatement suspendu\n• votre compte sera signalé\n• les crédits restants pourront être perdus\n• un nouvel achat sera nécessaire pour rétablir l’accès\n\nNous vous invitons à nous contacter d’abord à www.toufik.bendjeddah@gmail.com';

  @override
  String get refundS6Title => '6. Essai gratuit';

  @override
  String get refundS6Body =>
      'Un essai gratuit de 7 jours est disponible une fois par utilisateur.\n\nEssai :\n• Donne un accès Pro complet\n• Bascule vers la formule gratuite (sans frais) si vous ne vous abonnez pas\n• Ne peut pas être répété sur le même compte';

  @override
  String get refundS7Title => '7. Contact';

  @override
  String get refundS7Body =>
      'Pour les demandes de remboursement :\nE-mail : www.toufik.bendjeddah@gmail.com\nDélai de réponse : sous 48 heures\n\nMerci d’indiquer :\n• votre numéro de commande\n• le motif du remboursement\n• des captures d’écran le cas échéant';

  @override
  String get onboardTitle => 'Premiers pas';

  @override
  String get onboardHeading =>
      'Créez de meilleures photos produit sur votre appareil';

  @override
  String get onboardBody =>
      'Choisissez une image, retirez son fond ou améliorez sa lumière, puis vérifiez chaque résultat avant l’export. Les opérations locales n’envoient pas vos images.';

  @override
  String get onboardStart => 'Commencer';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutContact => 'Contact';

  @override
  String get aboutPrivacy => 'Politique de confidentialité';

  @override
  String get aboutTerms => 'Conditions d’utilisation';

  @override
  String get aboutModelLicenses => 'Licences des modèles';

  @override
  String get aboutView => 'Voir';

  @override
  String get aboutMadeWith => 'Fait avec soin par l’équipe ProductChat';

  @override
  String get routePageNotFound => 'Page introuvable';

  @override
  String get routeGoHome => 'Retour à l’accueil';

  @override
  String get routeUnableToOpen => 'Ouverture impossible';

  @override
  String get routeImageRequired => 'Une image est requise.';

  @override
  String get routeComparisonRequired =>
      'Deux images sont requises pour la comparaison.';

  @override
  String get historyClearTooltip => 'Effacer l\'historique';

  @override
  String get historyEmptyEdits => 'Aucune modification réussie pour le moment.';

  @override
  String get historyDeleteTooltip => 'Supprimer l\'élément';

  @override
  String historyFreeLimit(int count) {
    return 'La version gratuite affiche les $count dernières modifications réussies. Pro et À vie débloquent tout l’historique.';
  }

  @override
  String get timelineTitle => 'Chronologie';

  @override
  String get timelineAll => 'Tout';

  @override
  String get timelineEmptyTitle => 'Aucune activité pour le moment';

  @override
  String get timelineEmptySub =>
      'Vos modifications apparaîtront ici par ordre chronologique';

  @override
  String get timelineToday => 'Aujourd\'hui';

  @override
  String get timelineYesterday => 'Hier';

  @override
  String get timelineUnknownDate => 'Date inconnue';

  @override
  String get recipesTitle => 'Recettes';

  @override
  String get recipeCleanTitle => 'Fond net';

  @override
  String get recipeCleanBody =>
      'Retirez le fond sur votre appareil, puis vérifiez le résultat transparent.';

  @override
  String get recipeShadowTitle => 'Ombre du produit';

  @override
  String get recipeShadowBody =>
      'Ancrez le produit avec une ombre tirée de sa propre profondeur. Pro ou À vie requis.';

  @override
  String get recipeExportTitle => 'Préparer l\'export';

  @override
  String get recipeExportBody =>
      'Choisissez le format et la taille de sortie après avoir vérifié la modification.';

  @override
  String get presetsTitle => 'Préréglages de l\'éditeur';

  @override
  String get presetsEmptyTitle => 'Aucun préréglage';

  @override
  String get presetsEmptySub =>
      'Enregistrez vos combinaisons d’opérations préférées';

  @override
  String get presetsNew => 'Nouveau préréglage';

  @override
  String get presetsNameHint => 'Nom du préréglage';

  @override
  String presetsCount(int count) {
    return '$count opérations';
  }

  @override
  String get brandPrimaryColor => 'Couleur principale';

  @override
  String get brandSecondaryColor => 'Couleur secondaire';

  @override
  String get brandSaved => 'Marque enregistrée';

  @override
  String get brandUpload => 'Importer';

  @override
  String get complianceReviewTitle => 'Liste de vérification';

  @override
  String get complianceGuidelinesOnly =>
      'Indications seulement — pas une certification juridique';

  @override
  String get complianceReviewBeforeUse =>
      'À vérifier avant tout usage commercial';

  @override
  String get complianceItemOwnership =>
      'Confirmez que vous possédez l’image source ou que vous pouvez la modifier.';

  @override
  String get complianceItemEdges =>
      'Vérifiez les bords, le texte, les logos et les ombres générées.';

  @override
  String get complianceItemLicence =>
      'Confirmez que le modèle choisi et le résultat sont autorisés pour votre usage.';

  @override
  String get complianceDisclaimer =>
      'Cette liste est indicative et ne constitue pas un conseil juridique. L’application ne certifie ni droits, ni licences, ni conformité réglementaire.';

  @override
  String get analyticsTitle => 'Statistiques';

  @override
  String get analyticsTotalEvents => 'Événements au total';

  @override
  String get analyticsEventTypes => 'Types d’événement';

  @override
  String get analyticsTopEvents => 'Événements principaux';

  @override
  String get analyticsEmptyTitle => 'Aucun événement';

  @override
  String get analyticsEmptySub => 'Les statistiques d’usage apparaîtront ici';

  @override
  String get roadmapTitle => 'Feuille de route produit';

  @override
  String get roadmapComingSoon => 'Bientôt disponible';

  @override
  String get roadmapComingSoonSub =>
      'Fonctionnalités en préparation pour de futures versions';

  @override
  String roadmapPhase(int count) {
    return 'Phase $count';
  }

  @override
  String get roadmapPlanned => 'Prévu';

  @override
  String get roadmapVirtualModelsTitle => 'Mannequins virtuels par IA';

  @override
  String get roadmapVirtualModelsBody =>
      'Remplacez le mannequin par un modèle humain généré';

  @override
  String get roadmapImageToVideoTitle => 'Image en vidéo';

  @override
  String get roadmapImageToVideoBody =>
      'Transformez une photo produit en courte vidéo';

  @override
  String get roadmapColorChangeTitle => 'Changer la couleur du produit';

  @override
  String get roadmapColorChangeBody =>
      'Changez les couleurs du produit sans re-photographier';

  @override
  String get roadmapLifestyleTitle => 'Scènes de vie';

  @override
  String get roadmapLifestyleBody =>
      'Placez le produit sur du bois, du marbre et plus';

  @override
  String get roadmapAbTestingTitle => 'Tests A/B';

  @override
  String get roadmapAbTestingBody =>
      'Comparez deux images pour trouver la meilleure';

  @override
  String get roadmapCompetitorTitle => 'Analyse concurrentielle';

  @override
  String get roadmapCompetitorBody =>
      'Voyez comment vos images se comparent à la concurrence';

  @override
  String get roadmap3dTitle => 'Visualisation 3D du produit';

  @override
  String get roadmap3dBody => 'Convertissez une photo en modèle 3D';

  @override
  String get roadmapArTitle => 'Aperçu en RA';

  @override
  String get roadmapArBody => 'Prévisualisez le produit dans un espace réel';

  @override
  String get roadmapB2bTitle => 'API B2B';

  @override
  String get roadmapB2bBody => 'Connectez-vous à Shopify ou WooCommerce';

  @override
  String get roadmapCloudTitle => 'Synchro cloud';

  @override
  String get roadmapCloudBody => 'Synchronisez entre vos appareils';

  @override
  String get voiceSearchHint => 'Rechercher... ex. « fond aujourd’hui »';

  @override
  String voiceListeningWith(String text) {
    return 'Écoute : « $text »';
  }

  @override
  String get voiceNoResults => 'Aucun résultat — essayez une autre recherche';

  @override
  String get aiDescriptionTitle => 'Description par IA';

  @override
  String aiDescriptionError(String message) {
    return 'Erreur : $message';
  }

  @override
  String get aiDescTitleLabel => 'Titre';

  @override
  String get aiDescBodyLabel => 'Description';

  @override
  String get aiDescTagsLabel => 'Mots-clés';

  @override
  String get aiDescSwitchToEnglish => 'Passer à l’anglais';

  @override
  String get aiDescSwitchToArabic => 'Passer à l’arabe';

  @override
  String get copied => 'Copié';

  @override
  String get favoritesTitle => 'Favoris';

  @override
  String get favoritesEmptyTitle => 'Aucun favori';

  @override
  String get favoritesEmptySub =>
      'Touchez le cœur pour garder vos meilleures images';

  @override
  String get voicePresetsEmptyTitle => 'Aucun modèle';

  @override
  String get voicePresetsEmptySub =>
      'Enregistrez vos commandes vocales habituelles';

  @override
  String get voicePresetsLoadDefaults => 'Charger les valeurs par défaut';

  @override
  String get voicePresetNew => 'Nouveau modèle vocal';

  @override
  String get voicePresetPhrase => 'Phrase vocale';

  @override
  String get voicePresetPhraseHint => 'supprimer le fond';

  @override
  String get voicePresetOperation => 'Opération';

  @override
  String get voiceFeedbackSub => 'Confirmez les opérations à la voix';

  @override
  String get voiceAutoSpeak => 'Lire les résultats à voix haute';

  @override
  String get voiceAutoSpeakSub => 'Lisez les résultats à voix haute';

  @override
  String get voiceWakeWord => 'Mot d’activation';

  @override
  String get voiceWakeWordSub => 'Bientôt disponible';

  @override
  String get voiceSectionFeatures => 'Fonctions';

  @override
  String get voiceSectionLanguage => 'Langue';

  @override
  String get voiceSectionSpeech => 'Parole';

  @override
  String get voiceSectionTest => 'Test';

  @override
  String get voiceSectionAvailable => 'Voix disponibles';

  @override
  String get voiceTestText => 'Texte de test';

  @override
  String get voiceTestHint => 'Saisissez un texte à lire';

  @override
  String get tipsTitle => 'Astuces';

  @override
  String get tipsGetStarted => 'Commencer';

  @override
  String get tipsChatTitle => 'Discutez avec votre image';

  @override
  String get tipsChatBody =>
      'Tapez « supprimer le fond » ou « ajouter une ombre » : l’IA fait le reste.';

  @override
  String get tipsAnalysisTitle => 'Laissez l’IA suggérer des améliorations';

  @override
  String get tipsAnalysisBody =>
      'Importez une image : elle est analysée automatiquement avec jusqu’à 5 suggestions.';

  @override
  String get tipsVoiceTitle => 'Utilisez les commandes vocales';

  @override
  String get tipsVoiceBody =>
      'Touchez le micro et dictez votre commande en 17 langues.';

  @override
  String get tipsBatchTitle => 'Traitez 100 images à la fois';

  @override
  String get tipsBatchBody =>
      'Traitez de nombreuses images d’un coup avec suppression automatique du fond.';

  @override
  String get tipsBrandTitle => 'Enregistrez votre marque';

  @override
  String get tipsBrandBody =>
      'Appliquez votre logo, vos couleurs et vos polices à chaque export.';

  @override
  String get tipsComplianceTitle => 'Vérifiez la conformité marketplace';

  @override
  String get tipsComplianceBody =>
      'Vérifiez votre image au regard des exigences d’Amazon, Etsy et Shopify.';

  @override
  String get tipsModelsTitle => 'Téléchargez les modèles d’IA';

  @override
  String get tipsModelsBody =>
      'Installez les packs dont vous avez besoin, de la suppression du fond à la reconnaissance de texte.';

  @override
  String get tipsPrivacyTitle => 'Vos photos restent privées';

  @override
  String get tipsPrivacyBody =>
      'Tout le traitement se fait sur votre appareil. Rien n’est envoyé.';

  @override
  String get supportTitle => 'Assistance';

  @override
  String get supportBeforeTitle => 'Avant de contacter l’assistance';

  @override
  String get supportBeforeBody =>
      'Notez la version de l’app, la version d’Android, le modèle de l’appareil, l’opération effectuée et si le problème persiste avec une image plus petite.';

  @override
  String get supportPrivacyTitle => 'Note de confidentialité';

  @override
  String get supportPrivacyBody =>
      'N’envoyez pas d’images produit ni de jetons d’achat dans une demande d’assistance sans avoir mesuré les conséquences pour la vie privée.';

  @override
  String get faqTitle => 'Questions fréquentes';

  @override
  String get faqWhereTitle => 'Où les images sont-elles traitées ?';

  @override
  String get faqWhereBody =>
      'Les opérations d’édition locale s’exécutent sur l’appareil. Le traitement local n’envoie aucune image.';

  @override
  String get faqFreeTitle => 'Que comprend l’offre gratuite ?';

  @override
  String faqFreeBody(int count) {
    return 'Gratuit inclut tous les outils sauf les deux réservés à Pro, pour $count images par mois UTC, avec filigrane.';
  }

  @override
  String get faqRestoreTitle => 'À quoi sert « Restaurer les achats » ?';

  @override
  String get faqRestoreBody =>
      'Restaurer demande à Google Play de renvoyer les achats d’abonnement ou à vie éligibles. Les crédits consommables ne sont pas restaurés.';

  @override
  String get legalTitle => 'Confidentialité et conditions';

  @override
  String get legalPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio traite sur l’appareil lui-même les images produit que vous sélectionnez lorsque vous utilisez les fonctions d’IA locale. Le traitement d’édition local n’envoie aucune image. Les téléchargements de modèles passent par le dépôt de modèles configuré.';

  @override
  String legalPublicPolicy(String url) {
    return 'Politique publique : $url';
  }

  @override
  String get legalTerms => 'Conditions d’utilisation';

  @override
  String get legalTermsBody =>
      'Vous êtes responsable des images que vous modifiez et exportez. Les résultats d’IA sont une aide à l’édition et doivent être vérifiés avant tout usage commercial. Les conditions de facturation et de la boutique s’appliquent lorsque les achats sont activés.';

  @override
  String get legalRetentionTitle => 'Conservation des données';

  @override
  String get legalRetentionBody =>
      'Les images sélectionnées et les résultats d’IA locale restent sur l’appareil, sauf si vous les partagez ou les exportez explicitement. Les réglages durables et un historique local borné sont stockés sur l’appareil avec des métadonnées versionnées. Supprimer un élément de l’historique supprime son résultat enregistré si le fichier est encore disponible ; vider l’historique retire les résultats enregistrés. Le système d’exploitation peut aussi supprimer des fichiers de cache.';

  @override
  String get legalOpenPolicy =>
      'Ouvrir la politique de confidentialité publique';
  @override
  String get legalOpenTerms =>
      'Ouvrir les conditions d\'utilisation complètes';


  @override
  String get updateTitle => 'Rechercher des mises à jour';

  @override
  String get updateChecking => 'Recherche de mises à jour...';

  @override
  String get updateAvailable => 'Mise à jour disponible !';

  @override
  String get updateUpToDate => 'Vous êtes à jour';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'La version $latest est disponible. Actuelle : $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Version actuelle : $current';
  }

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get updateCheckAgain => 'Vérifier à nouveau';

  @override
  String get feedbackTitle => 'Envoyer un avis';

  @override
  String get feedbackIntro => 'Vos avis nous aident à progresser';

  @override
  String get feedbackCategory => 'Catégorie';

  @override
  String get feedbackBug => 'Signaler un bug';

  @override
  String get feedbackSuggestion => 'Suggestion de fonction';

  @override
  String get feedbackUi => 'Avis sur l’interface';

  @override
  String get feedbackPerformance => 'Problème de performance';

  @override
  String get feedbackOther => 'Autre';

  @override
  String get feedbackRate => 'Évaluez votre expérience';

  @override
  String get feedbackMessage => 'Votre message';

  @override
  String get feedbackMessageHint => 'Décrivez votre avis en détail...';

  @override
  String get feedbackEmail => 'E-mail (facultatif)';

  @override
  String get feedbackEmailHint => 'vous@exemple.fr';

  @override
  String get feedbackSubmit => 'Envoyer';

  @override
  String get feedbackEmptyMessage => 'Veuillez saisir votre avis';

  @override
  String get feedbackThanks => 'Merci pour votre avis !';

  @override
  String get referralTitle => 'Invitez vos amis';

  @override
  String get referralYourCode => 'Votre code personnel';

  @override
  String get referralShare => 'Partager';

  @override
  String referralSuccesses(int count) {
    return 'Invitations réussies : $count';
  }

  @override
  String get referralApply => 'Appliquer';

  @override
  String referralShareMessage(String link) {
    return 'Essayez ProductChat Studio ! $link';
  }

  @override
  String get marketplaceTitle => 'Intégration marketplace';

  @override
  String get marketplaceStoreUrl => 'URL de la boutique';

  @override
  String get marketplaceAccessToken => 'Jeton d’accès';

  @override
  String get marketplaceConsumerKey => 'Clé client';

  @override
  String get marketplaceConsumerSecret => 'Secret client';

  @override
  String get marketplaceConnect => 'Connecter';

  @override
  String get marketplaceDisconnect => 'Déconnecter';

  @override
  String marketplaceConnected(String name) {
    return '$name connecté';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Code appliqué. $count crédits ajoutés.';
  }

  @override
  String get referralStatusInvalid => 'Ce code n’est pas valide.';

  @override
  String get referralStatusAlreadyUsed => 'Vous avez déjà utilisé ce code.';

  @override
  String get referralStatusOwnCode => 'C’est votre propre code.';

  @override
  String get referralStatusLimitReached =>
      'Vous avez atteint la limite de parrainages.';

  @override
  String get marketplaceConnectedState => 'Connecté';

  @override
  String get marketplaceNotConnected => 'Non connecté';

  @override
  String get marketplaceNote => 'Remarque';

  @override
  String get marketplaceNoteBody =>
      'Une fois connecté, vous pouvez importer des images directement depuis l’éditeur. Tous les identifiants sont stockés uniquement en local sur votre appareil.';

  @override
  String get marketplaceSave => 'Enregistrer';

  @override
  String get permPhotoTitle => 'Accès aux photos';

  @override
  String get permPhotoBody =>
      'ProductChat Studio a besoin d’accéder à vos photos pour que vous puissiez choisir une image produit à modifier. Vous pouvez modifier cette autorisation plus tard dans les paramètres Android.';

  @override
  String get permNotNow => 'Plus tard';

  @override
  String get permContinue => 'Continuer';

  @override
  String get permDisabledTitle => 'L’accès aux photos est désactivé';

  @override
  String get permDisabledBody =>
      'Activez l’autorisation Photos dans les paramètres Android pour choisir des images produit.';

  @override
  String get permOpenSettings => 'Ouvrir les paramètres';

  @override
  String get smartStepRemoveBg => 'Suppression du fond';

  @override
  String get smartStepReplaceBg => 'Remplacement du fond';

  @override
  String get smartStepInpaint => 'Comblement de la zone masquée';

  @override
  String get smartStepRelight => 'Correction de l’éclairage';

  @override
  String get smartStepShadow => 'Création de l’ombre du produit';

  @override
  String get smartStepCrop => 'Cadrage du produit';

  @override
  String get smartStepEnhance => 'Amélioration des détails';

  @override
  String get smartStepFidelity => 'Vérification que le produit est inchangé';

  @override
  String get smartStepCompliance => 'Vérification des exigences marketplace';

  @override
  String get smartStepExport => 'Export du résultat';

  @override
  String get smartErrCancelled => 'Le traitement a été annulé.';

  @override
  String get smartErrNoInput =>
      'Impossible d’ouvrir l’image. Choisissez-la à nouveau.';

  @override
  String get smartErrAnalysis => 'L’image n’a pas pu être analysée.';

  @override
  String get smartErrFidelity =>
      'Le résultat a trop modifié le produit, il n’a pas été enregistré. Essayez une retouche plus légère.';

  @override
  String get smartErrExport => 'L’export n’a produit aucun fichier.';

  @override
  String smartErrStep(String step) {
    return 'Une étape du traitement a échoué : $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Couleur décalée de $percent %';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Contour du produit modifié de $percent %';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Proportions du produit modifiées de $percent %';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Détail des bords modifié de $percent %';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Éclairage décalé de $percent %';
  }

  @override
  String get fidelityDecode => 'L’image modifiée n’a pas pu être relue.';

  @override
  String get fidelityFailed =>
      'La vérification du produit n’a pas pu s’exécuter.';

  @override
  String get fidelityOk => 'Le produit semble inchangé.';

  @override
  String get fidelityChangedTitle => 'La retouche a modifié le produit';

  @override
  String get complianceIssueDecode => 'L’image n’a pas pu être lue.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Actuel $width×$height. Au moins $minSize px requis.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Recommandé : $recommended px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Une image carrée (1:1) est préférable.';

  @override
  String get complianceIssueBgNotWhite =>
      'Le fond n’est pas blanc pur (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Le produit occupe $percent %. Amazon exige $required %+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Le fichier fait $mb Mo. Moins de $limit Mo est recommandé.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Attendu $expected, obtenu $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'Le PNG comporte des zones transparentes, ce qu’un fond blanc n’autorise pas.';

  @override
  String complianceFixResize(int size) {
    return 'Redimensionner en $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Agrandir en $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Recadrer en carré';

  @override
  String get complianceFixReplaceBg => 'Supprimer ou remplacer le fond';

  @override
  String get complianceFixCropCloser =>
      'Recadrer plus près ou agrandir le produit';

  @override
  String get complianceFixCompress => 'Compresser l’image';

  @override
  String complianceFixReformat(String format) {
    return 'Exporter en $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Aplatir sur un fond blanc';

  @override
  String get fidelityTitle => 'Vérification du produit';

  @override
  String get fidelityShowDetails => 'Afficher les détails';

  @override
  String complianceNeedsWork(String platform) {
    return 'Quelques points à corriger pour $platform';
  }

  @override
  String get compareTitle => 'Comparer';

  @override
  String get filtersTitle => 'Filtres';

  @override
  String get filtersIntensity => 'Intensité';

  @override
  String get actionRemoveText => 'Effacer le texte';

  @override
  String get actionSearchableExport => 'Image consultable';

  @override
  String get homeSectionClean => 'Détourer et nettoyer';

  @override
  String get homeSectionLight => 'Lumière et forme';

  @override
  String get homeSectionDetail => 'Détail et netteté';

  @override
  String get homeSectionText => 'Texte et vérifications';

  @override
  String get actionPortraitCutout => 'Détourer la personne';

  @override
  String get actionBeautyLight => 'Lumière du visage';

  @override
  String get actionTapToSelect => 'Touchez pour sélectionner';

  @override
  String get tapToSelectHint =>
      'Touchez l’objet à conserver. Seul ce que vous touchez est détouré.';

  @override
  String get actionReplaceBg => 'Remplacer l’arrière-plan';

  @override
  String get backdropWhite => 'Blanc';

  @override
  String get backdropLightGrey => 'Gris clair';

  @override
  String get backdropWarmGrey => 'Gris chaud';

  @override
  String get backdropCream => 'Crème';

  @override
  String get backdropCharcoal => 'Anthracite';

  @override
  String get backdropContactShadow => 'Ombre de contact';

  @override
  String get backdropContactShadowHint =>
      'Donne l’impression que le produit repose sur une surface';

  @override
  String get actionPublish => 'Préparer pour la vente';

  @override
  String get publishChoosePlatform =>
      'Sur quelle place de marché publiez-vous ?';

  @override
  String get publishPrepare => 'Préparer l’image';

  @override
  String get publishWorking => 'Préparation…';

  @override
  String publishRuleSize(int size) {
    return 'Au moins $size px sur le grand côté';
  }

  @override
  String get publishRuleSquare => 'Carré (1:1) préféré';

  @override
  String get publishRuleAnyShape => 'Toute forme acceptée';

  @override
  String publishRuleBackground(String hex) {
    return 'Fond $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Moins de $limit Mo';
  }

  @override
  String get publishOpenInEditor => 'Ouvrir dans l’éditeur';

  @override
  String get actionExtend => 'Étendre le cadre';

  @override
  String get extendSquare => 'Carré';

  @override
  String get extendPortrait45 => 'Portrait 4:5';

  @override
  String get extendStory => 'Story 9:16';

  @override
  String get extendWide => 'Large 16:9';

  @override
  String get extendChooseShape => 'Choisissez la forme voulue';

  @override
  String extendGenerated(int percent) {
    return '$percent% du résultat est généré';
  }

  @override
  String get extendAlreadyThisShape => 'Cette photo a déjà cette forme';

  @override
  String extendSize(int width, int height) {
    return 'Résultat : $width × $height';
  }

  @override
  String get obSkip => 'Passer';

  @override
  String get obNext => 'Suivant';

  @override
  String get obBack => 'Retour';

  @override
  String get obStart => 'Commencer';

  @override
  String get obP1Title => 'Vos photos produit, bien faites';

  @override
  String get obP1Body =>
      'Vingt outils dans une seule app : détourer, nettoyer le fond, corriger la lumière, lire une étiquette ou recadrer pour une place de marché — sans compétences en design.';

  @override
  String get obP2Title => 'Choisissez une photo, puis touchez un outil';

  @override
  String get obP2Body =>
      'Commencez sur l\'écran d\'accueil. Chaque bouton fait une tâche, montre le résultat et garde l\'original intact, pour comparer et annuler.';

  @override
  String get obP3Title => 'Ça marche sans internet';

  @override
  String get obP3Body =>
      'Les modèles d\'IA tournent sur ce téléphone. Après le téléchargement unique, l\'édition marche dans l\'avion, en sous-sol, partout — sans que la perte de signal bloque le travail.';

  @override
  String get obP4Title => 'De vrais résultats, pas des filtres';

  @override
  String get obP4Body =>
      'Le détourage est fait par un modèle de segmentation, le flou suit la profondeur réelle et les photos s\'agrandissent avec le détail restauré. Rien ici n\'est un calque de couleur.';

  @override
  String get obP5Title => 'Vos photos ne quittent jamais le téléphone';

  @override
  String get obP5Body =>
      'Pas de compte, pas d\'envoi, pas de serveur. Nous ne collectons, ne stockons ni ne vendons vos images ou vos données. Tout reste sur cet appareil et se supprime en effaçant l\'app.';

  @override
  String get obPrivB1 => 'Aucune image ne quitte cet appareil';

  @override
  String get obPrivB2 => 'Aucun compte, aucune connexion requise';

  @override
  String get obPrivB3 => 'Nous ne vendons ni ne partageons vos données';

  @override
  String get obPrivB4 => 'Vous pouvez tout supprimer à tout moment';

  @override
  String get obPrivReadFull => 'Lire la politique de confidentialité complète';

  @override
  String settingsFreeTierSub(int count) {
    return 'Tous les outils, avec $count images par mois.';
  }

  @override
  String get chatNeedImage => 'Importez d\'abord une image';

  @override
  String get chatQuotaExhausted => 'Le quota mensuel gratuit est épuisé. Passez à Pro pour continuer.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Cette retouche coûte $cost crédits. Vous en avez $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Terminé en $ms ms';
  }

  @override
  String get chatEditFailed => 'Impossible de terminer cette retouche.';

  @override
  String get chatConversationUnsupported => 'L\'édition par conversation n\'est pas disponible hors ligne. Utilisez les outils de l\'éditeur local.';

  @override
  String get chatMaskRequired => 'Délimitez d\'abord la zone à modifier.';

  @override
  String get chatBatchUnsupported => 'L\'édition par lot n\'est pas disponible ici. Ouvrez Lot depuis le menu.';
}
