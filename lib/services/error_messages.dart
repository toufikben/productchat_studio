import '../models/edit_request.dart';

/// Turns a service's error string into something a user can act on.
///
/// ## Why the strings need translating at all
///
/// Every failure travels to the user as `EditResult.error`, and each screen
/// prints it directly — `result.error ?? 'Image operation failed.'`. That is the
/// right shape: the service knows what went wrong and the screen does not. What
/// went wrong with it is that the services speak in internal labels.
///
/// A first run with no packs downloaded told the user `MODEL_NOT_READY`. A
/// corrupt file said `SHADOW_FAILED: FileSystemException: ... errno = 2`. A
/// native delegate crash surfaced as `DELEGATE_ERROR: GpuDelegate prepare
/// failed`. None of these are wrong; all of them are unreadable, and the first
/// one is indistinguishable from a crash.
///
/// The mapping is deliberately conservative. A message that is already a
/// sentence passes through unchanged, because a service that took the trouble
/// to explain itself should not have its wording replaced by something more
/// generic. Only recognisable internal prefixes are rewritten.
String friendlyError(String? raw, {String fallback = 'That did not work.'}) {
  final text = (raw ?? '').trim();
  if (text.isEmpty) return fallback;

  // The pack-missing case carries its own instruction, built where the pack is
  // known. Keep the instruction and drop the label.
  if (text.startsWith('MODEL_NOT_READY')) {
    final detail = text.substring('MODEL_NOT_READY'.length).trim();
    final instruction =
        detail.startsWith(':') ? detail.substring(1).trim() : '';
    if (instruction.isNotEmpty)
      return 'One more download needed — $instruction.';
    return 'This tool needs a model pack. Open Settings → Model packs.';
  }

  // Prefix families. The part after the colon is a platform detail the user
  // cannot act on, so it is dropped rather than appended.
  const families = <String, String>{
    'SHADOW_FAILED': 'The shadow could not be added to this photo.',
    'RELIGHT_FAILED': 'The lighting could not be changed on this photo.',
    'PORTRAIT_BLUR_FAILED': 'The background blur could not be applied.',
    'RESTORE_FAILED': 'The photo could not be repaired.',
    'UPSCALE_FAILED': 'The photo could not be enlarged.',
    'INFERENCE_FAILED': 'The model could not process this photo.',
    'INPAINT_FAILED': 'The erased area could not be filled.',
    'DEPTH_FAILED': 'The depth of this photo could not be read.',
    'OUTPUT_INVALID': 'The result was empty. Try again.',
    'OUTPUT_UNREADABLE': 'The result could not be opened. Try again.',
    'RESTORE_OUTPUT_UNREADABLE': 'The repaired image could not be opened.',
    'DECODE_FAILED': 'This image format could not be opened.',
    'ENCODE_FAILED': 'The result could not be saved.',
    // Geometry refusals. These are not failures: the tool measured the photo,
    // found no reliable straight structure, and declined to guess. Saying so is
    // the correct behaviour, but "NO_QUADRILATERAL" is not saying so.
    'NO_STRAIGHT_LINES': 'This photo has no clear straight edges to line up. '
        'Try a photo with a table, wall or paper edge in it.',
    'ALREADY_LEVEL': 'This photo is already straight.',
    'NO_QUADRILATERAL': 'Could not find four corners in this photo. '
        'Frame the whole sheet or box and try again.',
    // Saliency refusals. A map with no attention anywhere is a blank or
    // near-blank frame; cropping it would invent a composition.
    'SALIENCY_FAILED': 'Could not work out where the subject is in this photo.',
    'SALIENCY_UNREADABLE': 'Could not read where the subject is. Try again.',
    'NO_SALIENT_REGION': 'This photo has nothing standing out to frame. '
        'Try a photo with a clear subject.',
    // A white-balance refusal is not a failure. The estimator found no cast it
    // trusted, which for an already-neutral photo is the right answer and for a
    // saturated product is the honest one - correcting it would grey the product.
    'NO_COLOR_CAST': 'The colours in this photo already look correct, '
        'so nothing was changed.',
    // A face-lift refusal. The detector ran and found nobody, which for a
    // product shot is the normal case and not an error - the tool simply has
    // nothing to brighten.
    'NO_FACE_FOUND': 'No face was found in this photo. This tool is for '
        'photos of people.',
    'FACE_FAILED': 'The face could not be brightened in this photo.',
  };

  for (final entry in families.entries) {
    if (text.startsWith(entry.key)) return entry.value;
  }

  // Platform errors leak through several services. They are all one situation
  // from the user's side: the phone refused or could not do it.
  final lower = text.toLowerCase();
  if (lower.contains('out of memory') ||
      lower.contains('outofmemory') ||
      lower.contains('failed to allocate')) {
    return 'This photo is too large for this phone. Try a smaller one.';
  }
  if (lower.contains('delegate') || lower.contains('gpu')) {
    return 'This phone could not run the model. The result may still work '
        'on a smaller photo.';
  }
  if (lower.contains('permission')) {
    return 'The app needs permission to open this file.';
  }
  if (lower.contains('no space') ||
      lower.contains('enospc') ||
      lower.contains('disk full')) {
    return 'There is no free space to save the result.';
  }
  if (lower.contains('filenotfound') ||
      lower.contains('no such file') ||
      lower.contains('errno = 2')) {
    return 'That photo is no longer available. Pick it again.';
  }

  // A sentence passes through: it was written for a reader.
  final looksLikeSentence = RegExp(r'^[A-Z][^:]{12,}[.!?]?$').hasMatch(text);
  if (looksLikeSentence) return text;

  return fallback;
}

/// Whether [raw] describes a missing model pack, which the UI may want to turn
/// into a "download" action rather than a message.
bool isMissingModel(String? raw) =>
    (raw ?? '').trimLeft().startsWith('MODEL_NOT_READY');

/// The [EditResult] an operation returns when its model pack is not installed.
EditResult missingModelResult() => EditResult.failure(
      'MODEL_NOT_READY: this tool needs a model pack. '
      'Open Settings → Model packs to download it.',
    );
