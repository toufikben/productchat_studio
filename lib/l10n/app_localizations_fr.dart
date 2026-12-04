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
  String modelsReadyCount(Object ready, Object total) {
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
  String batchProgress(Object done, Object total) {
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
  String get compliancePassed => 'Réussi';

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
}
