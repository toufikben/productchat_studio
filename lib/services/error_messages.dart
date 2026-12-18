import '../core/constants.dart';
import '../models/edit_request.dart';

/// What kind of failure a raw service string describes.
///
/// The services speak in internal labels - `SHADOW_FAILED`,
/// `java.lang.OutOfMemoryError`, `MODEL_NOT_READY: download Light & Shape`. None
/// of those are wrong, and none are readable. This enum is the *classification*
/// step only: it says which situation occurred and carries whatever detail the
/// sentence needs (a pack name, or an already-written sentence to pass through).
///
/// Classification is separate from wording because wording has to be
/// translated, and translation needs a BuildContext. Splitting them lets the
/// service layer classify - it has no context and needs none - while the widget
/// that draws the error supplies the words.
enum ErrorKind {
  /// A model pack is not installed. [ErrorDetail.packName] may name it.
  modelMissing,

  shadowFailed,
  relightFailed,
  portraitBlurFailed,
  restoreFailed,
  upscaleFailed,
  inferenceFailed,
  inpaintFailed,
  depthFailed,

  outputInvalid,
  outputUnreadable,
  restoreOutputUnreadable,
  decodeFailed,
  encodeFailed,

  /// Geometry refusals. Not failures: the tool measured the photo, found no
  /// reliable straight structure, and declined to guess.
  noStraightLines,
  alreadyLevel,
  noQuadrilateral,

  /// Saliency refusals. A map with no attention anywhere is a blank frame;
  /// cropping it would invent a composition.
  saliencyFailed,
  saliencyUnreadable,
  noSalientRegion,

  /// A white-balance refusal. For an already-neutral photo this is the right
  /// answer, and for a saturated product it is the honest one - correcting it
  /// would grey the product.
  noColorCast,

  /// A face-lift refusal. The detector ran and found nobody, which for a
  /// product shot is the normal case, not an error.
  noFaceFound,
  faceFailed,

  /// Smart Product Photo pipeline failures. These are their own kinds rather
  /// than one generic failure because they say different things: a cancelled
  /// run is not a fault, and a fidelity rejection is the safety net doing its
  /// job rather than the tool breaking.
  smartCancelled,
  smartNoInput,
  smartAnalysisFailed,
  smartFidelityRejected,
  smartExportEmpty,

  /// One named step of the pipeline failed. [ErrorDetail.stepId] names it.
  smartStepFailed,

  outOfMemory,
  delegateFailure,
  permissionDenied,
  noSpace,
  fileGone,

  /// Paywall gate refusals. These are not failures - the tool is fine, the
  /// account is not - so they get their own kinds rather than falling into the
  /// generic failure sentence.
  gateProRequired,
  gateQuotaExhausted,
  gateCredits,

  /// Failures that happen *during* the operation rather than before it: the
  /// watermark could not be applied, or the balance moved between the check and
  /// the spend.
  watermarkFailed,
  creditsMoved,
  quotaRace,

  /// The string was already written for a reader, so it is passed through
  /// rather than replaced: a service that took the trouble to explain itself
  /// should not have its wording swapped for something more generic.
  passthrough,

  /// Nothing recognisable. The caller supplies a fallback.
  unknown,
}

/// The detail a classified error carries.
class ErrorDetail {
  /// The pack the user needs to download, when the kind is [ErrorKind.modelMissing].
  final String? packName;

  /// The original sentence, when the kind is [ErrorKind.passthrough].
  final String? sentence;

  /// The pipeline step id, when the kind is [ErrorKind.smartStepFailed].
  ///
  /// Carried as the engine's own id (`remove_bg`, `inpaint`, ...) so the UI can
  /// name the step in the user's language instead of echoing a sentence.
  final String? stepId;

  /// The monthly allowance, when the kind is [ErrorKind.gateQuotaExhausted].
  ///
  /// Carried rather than read from [AppConstants] here, because the gate that
  /// refused knows which number it refused against and this layer should not
  /// guess a second copy of it.
  final int? count;

  const ErrorDetail({this.packName, this.sentence, this.count, this.stepId});
}

/// A classified failure.
class ClassifiedError {
  final ErrorKind kind;
  final ErrorDetail detail;

  const ClassifiedError(this.kind, [this.detail = const ErrorDetail()]);
}

/// Prefix families. The part after the colon is a platform detail the user
/// cannot act on, so it is dropped rather than appended.
const _families = <String, ErrorKind>{
  'GATE_PRO_REQUIRED': ErrorKind.gateProRequired,
  'GATE_QUOTA_EXHAUSTED': ErrorKind.gateQuotaExhausted,
  'GATE_CREDITS': ErrorKind.gateCredits,
  'GATE_WATERMARK_FAILED': ErrorKind.watermarkFailed,
  'GATE_CREDITS_MOVED': ErrorKind.creditsMoved,
  'GATE_QUOTA_RACE': ErrorKind.quotaRace,
  'SHADOW_FAILED': ErrorKind.shadowFailed,
  'RELIGHT_FAILED': ErrorKind.relightFailed,
  'PORTRAIT_BLUR_FAILED': ErrorKind.portraitBlurFailed,
  'RESTORE_OUTPUT_UNREADABLE': ErrorKind.restoreOutputUnreadable,
  'RESTORE_FAILED': ErrorKind.restoreFailed,
  'UPSCALE_FAILED': ErrorKind.upscaleFailed,
  'INFERENCE_FAILED': ErrorKind.inferenceFailed,
  'INPAINT_FAILED': ErrorKind.inpaintFailed,
  'DEPTH_FAILED': ErrorKind.depthFailed,
  'OUTPUT_INVALID': ErrorKind.outputInvalid,
  'OUTPUT_UNREADABLE': ErrorKind.outputUnreadable,
  'DECODE_FAILED': ErrorKind.decodeFailed,
  'ENCODE_FAILED': ErrorKind.encodeFailed,
  'NO_STRAIGHT_LINES': ErrorKind.noStraightLines,
  'ALREADY_LEVEL': ErrorKind.alreadyLevel,
  'NO_QUADRILATERAL': ErrorKind.noQuadrilateral,
  'SALIENCY_FAILED': ErrorKind.saliencyFailed,
  'SALIENCY_UNREADABLE': ErrorKind.saliencyUnreadable,
  'NO_SALIENT_REGION': ErrorKind.noSalientRegion,
  // A cut-out that separated nothing: an empty matte, or one that covers the
  // whole frame. Reuses the saliency wording ("could not work out where the
  // subject is") because it is accurate for both, and it is already translated
  // into every shipped language. The old behaviour was far worse than a bad
  // message: it reported success, charged a Free operation and watermarked an
  // image the model had not changed (verified on device, Dec 2026).
  'CUTOUT_FAILED': ErrorKind.saliencyFailed,
  'NO_COLOR_CAST': ErrorKind.noColorCast,
  'NO_FACE_FOUND': ErrorKind.noFaceFound,
  'FACE_FAILED': ErrorKind.faceFailed,
  'SMART_CANCELLED': ErrorKind.smartCancelled,
  'SMART_NO_INPUT': ErrorKind.smartNoInput,
  'SMART_ANALYSIS_FAILED': ErrorKind.smartAnalysisFailed,
  'SMART_FIDELITY_REJECTED': ErrorKind.smartFidelityRejected,
  'SMART_EXPORT_EMPTY': ErrorKind.smartExportEmpty,
  'SMART_STEP_FAILED': ErrorKind.smartStepFailed,
};

/// Classifies a service error into a [ClassifiedError].
///
/// This is pure: no localisation, no BuildContext, no widgets. It answers "what
/// happened", never "how do we say it".
ClassifiedError classifyError(String? raw) {
  final text = (raw ?? '').trim();
  if (text.isEmpty) return const ClassifiedError(ErrorKind.unknown);

  // The pack-missing case carries its own instruction, built where the pack is
  // known. The instruction names the pack; the sentence around it is ours.
  if (text.startsWith('MODEL_NOT_READY')) {
    final detail = text.substring('MODEL_NOT_READY'.length).trim();
    final instruction =
        detail.startsWith(':') ? detail.substring(1).trim() : '';
    if (instruction.isEmpty) {
      return const ClassifiedError(ErrorKind.modelMissing);
    }
    // Services write "download Light & Shape in Settings → Model packs". Only
    // the pack name is data; the rest is English we are about to replace.
    final match = RegExp(r'^download (.+?) in ').firstMatch(instruction);
    return ClassifiedError(
      ErrorKind.modelMissing,
      ErrorDetail(packName: match?.group(1)),
    );
  }

  // Longest prefix first, so RESTORE_OUTPUT_UNREADABLE cannot be shadowed by a
  // shorter sibling.
  final prefixes = _families.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final prefix in prefixes) {
    if (text.startsWith(prefix)) {
      final kind = _families[prefix]!;
      if (kind == ErrorKind.gateQuotaExhausted) {
        // "GATE_QUOTA_EXHAUSTED:20" - the allowance travels with the token so
        // the sentence does not need a second copy of the constant.
        final match = RegExp(r'(\d+)').firstMatch(
          text.substring(prefix.length),
        );
        return ClassifiedError(
          kind,
          ErrorDetail(
            count: match == null
                ? AppConstants.freeMonthlyQuota
                : int.tryParse(match.group(1)!) ??
                    AppConstants.freeMonthlyQuota,
          ),
        );
      }
      if (kind == ErrorKind.smartStepFailed) {
        // "SMART_STEP_FAILED:remove_bg" - the step id travels with the token so
        // the sentence can name the step in the reader's language.
        final detail = text.substring(prefix.length).trim();
        final id = detail.startsWith(':') ? detail.substring(1).trim() : '';
        return ClassifiedError(
          kind,
          ErrorDetail(stepId: id.isEmpty ? null : id),
        );
      }
      return ClassifiedError(kind);
    }
  }

  // Platform errors leak through several services. They are all one situation
  // from the user's side: the phone refused or could not do it.
  final lower = text.toLowerCase();
  if (lower.contains('out of memory') ||
      lower.contains('outofmemory') ||
      lower.contains('failed to allocate')) {
    return const ClassifiedError(ErrorKind.outOfMemory);
  }
  if (lower.contains('delegate') || lower.contains('gpu')) {
    return const ClassifiedError(ErrorKind.delegateFailure);
  }
  if (lower.contains('permission')) {
    return const ClassifiedError(ErrorKind.permissionDenied);
  }
  if (lower.contains('no space') ||
      lower.contains('enospc') ||
      lower.contains('disk full')) {
    return const ClassifiedError(ErrorKind.noSpace);
  }
  if (lower.contains('filenotfound') ||
      lower.contains('no such file') ||
      lower.contains('errno = 2')) {
    return const ClassifiedError(ErrorKind.fileGone);
  }

  // A sentence passes through: it was written for a reader.
  //
  // The lowercase requirement is what separates a sentence from an internal
  // label. `WEIRD_INTERNAL_LABEL` has no colon, starts with a capital and is
  // long enough, so it satisfied the shape test and was printed at the user
  // verbatim - the exact failure this function exists to prevent.
  final looksLikeSentence = text.length >= 12 &&
      RegExp(r'^[A-Z][^:]*[a-z][^:]*[.!?]?$').hasMatch(text);
  if (looksLikeSentence) {
    return ClassifiedError(ErrorKind.passthrough, ErrorDetail(sentence: text));
  }

  return const ClassifiedError(ErrorKind.unknown);
}

/// Whether [raw] describes a missing model pack, which the UI may want to turn
/// into a "download" action rather than a message.
bool isMissingModel(String? raw) =>
    (raw ?? '').trimLeft().startsWith('MODEL_NOT_READY');

/// The [EditResult] an operation returns when its model pack is not installed.
///
/// The instruction is deliberately a token plus the pack name rather than a
/// finished sentence: `error_l10n.dart` builds the sentence in the user's
/// language, and a sentence assembled here could only ever be English.
EditResult missingModelResult() =>
    EditResult.failure('MODEL_NOT_READY: download the model packs in Settings');
