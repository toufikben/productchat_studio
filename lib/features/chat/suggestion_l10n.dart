import '../../l10n/app_localizations.dart';
import '../../services/smart_analysis_service.dart';

/// Turns an [AnalysisSuggestion] into the words for the user's language.
///
/// ## Why this is not inside the service
///
/// `SmartAnalysisService` is pure analysis: it decodes a photo, measures it, and
/// reports what it found. It has no BuildContext and should not have one - it is
/// called from a state object after an await, and a context captured across that
/// gap is exactly the kind of thing that throws once the widget is gone.
///
/// So the service emits a stable `id` plus the numbers behind each finding, and
/// this extension - which lives in the UI layer, where a localisation lookup is
/// legal - supplies the sentence. The split also means the analysis is testable
/// without a widget tree.
///
/// ## Why the ids are matched by name and not by index
///
/// An unknown id falls back to the service's own English sentence rather than
/// throwing. That is deliberate: adding a ninth suggestion to the service should
/// degrade to English on that one card, not crash the screen or - worse - show
/// the wrong translated sentence under the wrong icon.
extension SuggestionL10n on AnalysisSuggestion {
  String titleFor(AppLocalizations t) {
    switch (id) {
      case 'dark_image':
        return t.suggestDarkTitle;
      case 'overexposed':
        return t.suggestBrightTitle;
      case 'low_resolution':
        return t.suggestLowResTitle;
      case 'complex_bg':
        return t.suggestBusyBgTitle;
      case 'solid_bg':
        return t.suggestFlatBgTitle;
      case 'no_shadow':
        return t.suggestNoShadowTitle;
      case 'small_product':
        return t.suggestSmallTitle;
      case 'aspect_ratio':
        return t.suggestAspectTitle;
      default:
        return title;
    }
  }

  String descriptionFor(AppLocalizations t) {
    switch (id) {
      case 'dark_image':
        return t.suggestDarkBody;
      case 'overexposed':
        return t.suggestBrightBody;
      case 'low_resolution':
        // The measurements travel as ints; the sentence decides where they go.
        return t.suggestLowResBody(imageWidth ?? 0, imageHeight ?? 0);
      case 'complex_bg':
        return t.suggestBusyBgBody;
      case 'solid_bg':
        return t.suggestFlatBgBody;
      case 'no_shadow':
        return t.suggestNoShadowBody;
      case 'small_product':
        return t.suggestSmallBody('${percent ?? 0}');
      case 'aspect_ratio':
        return t.suggestAspectBody;
      default:
        return description;
    }
  }
}
