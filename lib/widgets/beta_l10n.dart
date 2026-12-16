import '../../l10n/app_localizations.dart';

/// Turns a `FeatureFlags` beta note into the words for the user's language.
///
/// ## Why the note is keyed by flag id
///
/// `FeatureFlags` is a registry: it answers "is this enabled, and is it beta?".
/// The explanation shown when someone taps the badge is *wording*, and wording
/// belongs in the UI layer where a localisation lookup is legal. So the sheet
/// asks this extension for the sentence and passes the flag's key, keeping the
/// registry data-only.
///
/// ## Why an unknown key falls back rather than throwing
///
/// A new beta flag added to the registry without a translation should show the
/// generic beta note on that one badge, not crash the sheet or - worse - show
/// the note for a different feature, which would mislead the user about what
/// they are about to run.
extension BetaNoteL10n on AppLocalizations {
  String betaNoteFor(String? flagKey, {String? fallback}) {
    switch (flagKey) {
      case 'miGan':
        return betaMiGan;
      case 'realEsrgan':
        return betaRealEsrgan;
      case 'batchProcessing':
        return betaBatch;
      case 'brandIdentity':
        return betaBrand;
      case 'recipesAutomation':
        return betaRecipes;
      case 'relightAdvanced':
        return betaRelight;
      default:
        // A note the caller already had (possibly an English one from a
        // disabled path) is still better than the generic sentence.
        return fallback ?? betaFeatureBody;
    }
  }
}
