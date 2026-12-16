import '../core/constants.dart';
import '../l10n/app_localizations.dart';
import 'error_messages.dart';

/// Turns a [ClassifiedError] into a sentence in the user's language.
///
/// The classification lives in `services/error_messages.dart` because the
/// service layer has no BuildContext and needs none. This file is the other
/// half of that split: it is only ever called from the UI layer, where a
/// localisation lookup is legal.
///
/// Keeping them apart is what makes the errors translatable at all. A single
/// `friendlyError` that both classified and worded could only have produced
/// English, which is exactly what it did for twenty-seven sentences.
extension ClassifiedErrorL10n on ClassifiedError {
  /// The sentence to show the user.
  ///
  /// [fallback] is used when the error could not be recognised. Callers pass a
  /// screen-specific one where they have it ("Background removal failed."),
  /// because it says more than the generic sentence does.
  String message(AppLocalizations t, {String? fallback}) {
    switch (kind) {
      case ErrorKind.modelMissing:
        final pack = detail.packName;
        return pack == null || pack.isEmpty
            ? t.errModelMissingGeneric
            : t.errModelMissingPack(pack);

      case ErrorKind.shadowFailed:
        return t.errShadow;
      case ErrorKind.relightFailed:
        return t.errRelight;
      case ErrorKind.portraitBlurFailed:
        return t.errPortraitBlur;
      case ErrorKind.restoreFailed:
        return t.errRestore;
      case ErrorKind.upscaleFailed:
        return t.errUpscale;
      case ErrorKind.inferenceFailed:
        return t.errInference;
      case ErrorKind.inpaintFailed:
        return t.errInpaint;
      case ErrorKind.depthFailed:
        return t.errDepth;

      case ErrorKind.outputInvalid:
        return t.errOutputInvalid;
      case ErrorKind.outputUnreadable:
        return t.errOutputUnreadable;
      case ErrorKind.restoreOutputUnreadable:
        return t.errRestoreOutputUnreadable;
      case ErrorKind.decodeFailed:
        return t.errDecode;
      case ErrorKind.encodeFailed:
        return t.errEncode;

      case ErrorKind.noStraightLines:
        return t.errNoStraightLines;
      case ErrorKind.alreadyLevel:
        return t.errAlreadyLevel;
      case ErrorKind.noQuadrilateral:
        return t.errNoQuadrilateral;

      case ErrorKind.saliencyFailed:
        return t.errSaliencyFailed;
      case ErrorKind.saliencyUnreadable:
        return t.errSaliencyUnreadable;
      case ErrorKind.noSalientRegion:
        return t.errNoSalientRegion;

      case ErrorKind.noColorCast:
        return t.errNoColorCast;

      case ErrorKind.noFaceFound:
        return t.errNoFaceFound;
      case ErrorKind.faceFailed:
        return t.errFaceFailed;

      case ErrorKind.outOfMemory:
        return t.errOutOfMemory;
      case ErrorKind.delegateFailure:
        return t.errDelegate;
      case ErrorKind.permissionDenied:
        return t.errPermission;
      case ErrorKind.noSpace:
        return t.errNoSpace;
      case ErrorKind.fileGone:
        return t.errFileGone;

      case ErrorKind.smartCancelled:
        return t.smartErrCancelled;
      case ErrorKind.smartNoInput:
        return t.smartErrNoInput;
      case ErrorKind.smartAnalysisFailed:
        return t.smartErrAnalysis;
      case ErrorKind.smartFidelityRejected:
        return t.smartErrFidelity;
      case ErrorKind.smartExportEmpty:
        return t.smartErrExport;
      case ErrorKind.smartStepFailed:
        // The step id is data; the label is ours. An unknown id names no step
        // rather than leaking the raw id into the sentence.
        final step = _smartStepLabel(t, detail.stepId);
        return step == null
            ? (fallback ?? t.errFallback)
            : t.smartErrStep(step);

      case ErrorKind.gateProRequired:
        return t.errGatePro;
      case ErrorKind.gateQuotaExhausted:
        return t.errGateQuota(detail.count ?? AppConstants.freeMonthlyQuota);
      case ErrorKind.gateCredits:
        return t.errGateCredits;
      case ErrorKind.watermarkFailed:
        return t.errWatermark;
      case ErrorKind.creditsMoved:
        return t.errCreditsMoved;
      case ErrorKind.quotaRace:
        return t.errQuotaRace;

      case ErrorKind.passthrough:
        // The service wrote a sentence for a reader; it is not ours to replace.
        return detail.sentence ?? fallback ?? t.errFallback;

      case ErrorKind.unknown:
        return fallback ?? t.errFallback;
    }
  }
}

/// The progress/label wording for a Smart Product Photo step id.
///
/// Shared by the classifier and the progress line, so a step cannot read one
/// way while running and another way when it fails.
String? _smartStepLabel(AppLocalizations t, String? id) => switch (id) {
      'remove_bg' => t.smartStepRemoveBg,
      'replace_background' => t.smartStepReplaceBg,
      'inpaint' => t.smartStepInpaint,
      'relight' => t.smartStepRelight,
      'shadow' => t.smartStepShadow,
      'crop' => t.smartStepCrop,
      'enhance' => t.smartStepEnhance,
      'fidelity' => t.smartStepFidelity,
      'compliance' => t.smartStepCompliance,
      'export' => t.smartStepExport,
      _ => null,
    };

/// Public entry point for the progress line in the chat screen.
///
/// Returns null for an id this build does not know, so the caller can leave the
/// previous line alone rather than print a bare id.
String? smartStepLabel(AppLocalizations t, String? id) =>
    _smartStepLabel(t, id);

/// Convenience for the common shape: classify a raw service string and word it.
///
/// Screens call this instead of the old `friendlyError`, which returned English.
String localisedError(
  String? raw,
  AppLocalizations t, {
  String? fallback,
}) =>
    classifyError(raw).message(t, fallback: fallback);
