import 'dart:io';

import '../core/constants.dart';
import '../models/edit_request.dart';
import 'ai_service.dart';
import 'billing_service.dart';
import 'device_tier_service.dart';
import 'free_watermark_service.dart';
import 'model_manager.dart';
import 'png_metadata.dart';

/// Gate refusal tokens.
///
/// The gate has no BuildContext, so it cannot translate. These are resolved by
/// `error_l10n.dart` in the UI layer; `classifyError` recognises them so a
/// caller that routes a block reason through the normal error path still gets a
/// translated sentence rather than a token on screen.
const gateProRequired = 'GATE_PRO_REQUIRED';
const gateQuotaExhausted = 'GATE_QUOTA_EXHAUSTED';
const gateCredits = 'GATE_CREDITS';

/// Failures that happen during the operation rather than before it.
const gateWatermarkFailed = 'GATE_WATERMARK_FAILED';
const gateCreditsMoved = 'GATE_CREDITS_MOVED';
const gateQuotaRace = 'GATE_QUOTA_RACE';

/// The one place an operation is charged for.
///
/// ## Why this exists
///
/// The editor and the chat each had their own copy of the pricing rules, and
/// they disagreed. The chat let a free user spend *credits* it does not have,
/// so its gate never fired and the operation failed later with "credits changed
/// before the operation completed". The editor required Pro for everything
/// except background removal, which contradicted the "3 free images this month"
/// counter the paywall and the subscription screen both display. And the
/// dashboard's seven actions charged nothing at all, because they called
/// [AiService.apply] directly.
///
/// Three implementations of one rule, each wrong in a different direction. This
/// is the single implementation: decide whether the operation is allowed, run
/// it, then charge exactly once in the currency the tier uses — the monthly
/// allowance for Free, credits for Pro.
///
/// ## Charging after, not before
///
/// The amount charged is the service's own `creditsUsed`, not an estimate.
/// Pre-charging an estimate and refunding the difference is how a failed
/// operation ends up costing the user: the refund path runs after an exception
/// it does not expect. Here a failed operation is never charged, because the
/// charge is only reached when the result reports success.
class OperationGate {
  final BillingService _billing;
  final FreeWatermarkService _watermark;
  final AiService _ai;
  final ModelManager _models;

  OperationGate({
    BillingService? billing,
    FreeWatermarkService? watermark,
    AiService? ai,
    ModelManager? models,
  })  : _billing = billing ?? billingService,
        _watermark = watermark ?? freeWatermarkService,
        _ai = ai ?? AiService(),
        _models = models ?? ModelManager();

  /// Operations the Free tier cannot reach at all.
  ///
  /// These are not "expensive"; they are the ones whose output a free user
  /// cannot act on meaningfully — a mask-driven edit needs a mask the free tier
  /// has no tool to draw, and the conversational path is unavailable offline.
  /// Everything else is limited by the monthly allowance instead.
  static const proOnlyOps = <EditOp>{
    EditOp.conversational,
    EditOp.inpaint,
  };

  /// What [op] costs in credits for a Pro user.
  ///
  /// Kept next to the gate rather than in each screen so a price change cannot
  /// reach one surface and miss another. Mirrors the services' reported
  /// `creditsUsed`.
  static int costOf(EditOp op) => switch (op) {
        EditOp.removeBg => AppConstants.creditsPerBackgroundFast,
        EditOp.shadow => AppConstants.creditsPerShadow,
        EditOp.enhance => AppConstants.creditsPerEnhance,
        EditOp.relight => AppConstants.creditsPerRelight,
        EditOp.autoWhiteBalance => AppConstants.creditsPerWhiteBalance,
        EditOp.inpaint => AppConstants.creditsPerInpaint,
        EditOp.export => AppConstants.creditsPerExport,
        EditOp.conversational => AppConstants.creditsPerConversational,
        EditOp.recipe => AppConstants.creditsPerConversational,
        EditOp.batch => AppConstants.creditsPerShadow,
        EditOp.portraitBlur => AppConstants.creditsPerRelight,
        EditOp.deblur => AppConstants.creditsPerEnhance,
        EditOp.lowLight => AppConstants.creditsPerShadow,
        EditOp.upscaleFaithful => AppConstants.creditsPerEnhance * 2,
        EditOp.upscaleCrisp => AppConstants.creditsPerEnhance * 2,
        // Reading is cheap — one detector pass, or one recogniser pass per
        // detected line. Erasing is priced with inpainting because that is what
        // it does. Searchable export costs what a read costs, because that is
        // all it adds to the file.
        EditOp.readLabel => AppConstants.creditsPerShadow,
        EditOp.removeText => AppConstants.creditsPerInpaint,
        EditOp.searchableExport => AppConstants.creditsPerShadow,
        // Geometry is one detector pass plus a resample - the cheapest pair of
        // operations here, and priced with shadow for the same reason: the work
        // is a single pass over the picture, not a reconstruction.
        EditOp.autoStraighten => AppConstants.creditsPerShadow,
        EditOp.perspectiveFix => AppConstants.creditsPerRelight,
        // Two 224px MobileNet passes, no resampling of the output - the
        // cheapest operation here, priced with shadow.
        EditOp.qualityCheck => AppConstants.creditsPerShadow,
        // One 256px pass plus a crop - same cost as shadow.
        EditOp.autoFrame => AppConstants.creditsPerShadow,
        // One 640px detector pass, then arithmetic on the pixels. The detector
        // is 256KB and the lift is a lookup table, so this costs what a shadow
        // costs.
        EditOp.faceBrighten => AppConstants.creditsPerShadow,
        // One 256px six-class pass, then a mask resample to the photo's own
        // size. Priced with the other single-pass operations; the per-pixel
        // compositing is arithmetic, not another inference.
        EditOp.portraitCutout => AppConstants.creditsPerShadow,
        EditOp.beautyLight => AppConstants.creditsPerShadow,
        // Two 768px graph runs - the encoder and the decoder - then a mask
        // resample. The most expensive single operation here, priced with the
        // upscalers rather than with the cheap single-pass ones.
        EditOp.tapToSelect => AppConstants.creditsPerRelight,
        // A cut-out plus per-pixel compositing. When the caller already
        // holds a cut-out it is cheaper, but the price cannot depend on
        // that without the gate inspecting params, so it is priced for
        // the common case: the whole job.
        EditOp.replaceBg =>
          AppConstants.creditsPerBackgroundPro + AppConstants.creditsPerShadow,
        // Preparing a listing runs no model: it composites, pads, resamples and
        // re-encodes. That is a full-image pass per pixel, the same work
        // `qualityCheck` does, so it is priced with shadow - not at zero, which
        // the gate reserves for export alone, the one operation that merely
        // moves bytes.
        EditOp.publish => AppConstants.creditsPerShadow,
        // One 1024px inpainting pass over a padded canvas, then a resample. The
        // graph run is the cost, and it is the same graph object removal uses,
        // so it is priced the same.
        EditOp.extendCanvas => AppConstants.creditsPerInpaint,
      };

  /// The reason [op] is unavailable right now, or null when it is allowed.
  ///
  /// Returns a *token*, not a sentence. This gate has no BuildContext, and the
  /// three sentences it used to return were the ones a Free user saw most often
  /// in the whole app - every gated tap produced one - in English. The tokens
  /// are resolved by `error_l10n.dart`, which lives in the UI layer.
  String? blockReason(EditOp op) {
    // Development bypass: see [AppConstants.devUnlimited]. Checked here rather
    // than in the billing services so a single flag disables every gate -
    // pro-only, quota and credits - without touching production behaviour.
    if (AppConstants.devUnlimited) return null;

    final isPro = _billing.proService.isPro;

    if (!isPro && proOnlyOps.contains(op)) {
      return gateProRequired;
    }
    if (!isPro) {
      if (!_billing.freeQuota.canUse()) {
        return '$gateQuotaExhausted:${AppConstants.freeMonthlyQuota}';
      }
      return null;
    }
    // Pro (subscription, lifetime AND the 7-day trial) spends NO credits:
    // every model runs on the user's phone, so our marginal cost per
    // operation is zero and metering it was charging twice for the same
    // thing - a $4.99 subscription whose balance starts at zero and only
    // moves via separate credit packs. Free spends its monthly
    // allowance, never credits; packs stay purchasable as a silent
    // legacy option but are spent nowhere.
    return null;
  }

  /// Runs [op] if it is allowed, charges for it once, and returns the result.
  ///
  /// A Free user's output is watermarked before it is returned, for every
  /// operation and not just background removal — a free watermark that only
  /// applies to one tool is not a watermark, it is a reason to use the others.
  Future<EditResult> run(
    String imagePath,
    EditOp op, {
    Map<String, dynamic> params = const {},
  }) async {
    final block = blockReason(op);
    if (block != null) return EditResult.failure(block);

    // The development bypass used to return `_ai.apply(...)` straight from
    // here, which skipped the just-in-time install below it. The three CI
    // workflows all build with `--dart-define=DEV_UNLIMITED=true`, so every
    // emulator run in this repository was taking a path in which the model
    // repair could not execute - and reported the repair as verified. The
    // bypass now suppresses only what it is for: the charge and the watermark.
    // It runs the same repair a release build runs, so a green sweep means the
    // same thing on both.
    final isPro = _billing.proService.isPro;

    final result = await _ai.apply(imagePath, op, params: params);
    if (!result.ok || result.outputPath == null) {
      // Just-in-time install. A released build ships with 0 of 19 model packs,
      // so without this a new user's first tap on Remove BG is answered with
      // "download Cut & Clean in Settings" - a real defect measured on the
      // phone (Dec 2026): the app could cut out a photo perfectly well, but only
      // after the user found a settings screen they had no reason to open.
      //
      // Installing the missing artifacts and retrying means the first tap
      // does the work. Only artifacts of the feature this operation named are
      // installed, cheapest-first, and the walk stops as soon as the
      // operation runs or fails for its own reason: installing packs the
      // operation did not ask for would spend the user's data on tools they
      // never chose.
      final retried = await _retryAfterInstalling(result, imagePath, op,
          params: params);
      if (retried != null) return _settle(retried, op, isPro: isPro);
      return result;
    }

    return _settle(result, op, isPro: isPro);
  }

  /// The feature id behind [op], for the just-in-time install.
  ///
  /// The repair used to install the whole pack the error named. Measured
  /// against the catalogue, `cutAndClean` is 201.8 MB across five artifacts,
  /// while the fast cut-out the user actually tapped reads one of them: a first
  /// tap on Remove BG downloaded 38 times what it used, and - because the
  /// install runs inside the tap with no progress surface - the screen simply
  /// sat there. Mapping to a feature lets the install be ordered by size and
  /// stop as soon as the operation runs.
  ///
  /// Returns null for the operations whose ids differ from the catalogue's
  /// feature ids, so a mismatch fails closed to the pack path rather than
  /// downloading something unrelated.
  static String? featureFor(EditOp op) => switch (op) {
        EditOp.removeBg => 'removeBg',
        EditOp.shadow => 'shadow',
        EditOp.relight => 'relight',
        EditOp.portraitBlur => 'portraitBlur',
        EditOp.replaceBg => 'replaceBg',
        EditOp.inpaint => 'inpaint',
        EditOp.removeText => 'removeText',
        EditOp.extendCanvas => 'extendCanvas',
        EditOp.deblur => 'deblur',
        EditOp.lowLight => 'lowLight',
        EditOp.upscaleFaithful => 'upscaleFaithful',
        EditOp.upscaleCrisp => 'upscaleCrisp',
        EditOp.readLabel => 'readLabel',
        EditOp.searchableExport => 'searchableExport',
        EditOp.autoStraighten => 'autoStraighten',
        EditOp.perspectiveFix => 'perspectiveFix',
        EditOp.qualityCheck => 'qualityCheck',
        EditOp.autoFrame => 'autoFrame',
        EditOp.faceBrighten => 'faceBrighten',
        EditOp.portraitCutout => 'portraitCutout',
        EditOp.beautyLight => 'beautyLight',
        EditOp.tapToSelect => 'tapToSelect',
        _ => null,
      };

  /// Installs what [op] needs, then runs it again.
  ///
  /// Returns the fresh result as soon as the operation stops reporting
  /// `MODEL_NOT_READY` - success, or a real failure of its own. Returns null
  /// when the original failure is not `MODEL_NOT_READY`, or nothing could be
  /// installed; the caller then keeps the original result and its message.
  Future<EditResult?> _retryAfterInstalling(
    EditResult failed,
    String imagePath,
    EditOp op, {
    required Map<String, dynamic> params,
  }) async {
    final error = failed.error;
    if (error == null || !error.trimLeft().startsWith('MODEL_NOT_READY')) {
      return null;
    }

    // The feature is chosen from the error code alone. Requiring a pack title
    // first excluded exactly the operations that name no pack:
    // `geometry_engine.dart` answers with a bare `MODEL_NOT_READY`, so a first
    // tap on Straighten or Fix Angle could never be repaired and always ended in
    // "download this pack".
    final feature = featureFor(op);
    // Only the pack fallback needs a title. The feature path runs on the error
    // code alone, so a bare `MODEL_NOT_READY` - which is exactly what
    // `geometry_engine.dart` raises - must not be able to block it.
    final pack = feature == null
        ? ModelSpec.packForTitle(_packTitleFrom(error))
        : null;
    if (feature == null && pack == null) return null;

    try {
      if (feature != null) {
        // Smallest viable artifact first, then the rest only if that was not
        // enough to run the operation.
        //
        // `ensureForFeature` installs every artifact that declares the feature,
        // which for Remove BG is birefnet (109.2MB) plus interactive
        // segmentation (29.1MB) plus modnet (24.7MB) plus u2netp (4.4MB) -
        // 167.4MB for a tap whose fast tier reads exactly one of them. Ordered
        // smallest-first, the common case fetches 4.4MB and stops; the RAM
        // floor is applied before the sort so a phone that cannot hold BiRefNet
        // is never asked to.
        final deviceRamMb = await _deviceRamMb();
        final viable = ModelSpec.forFeature(feature)
            .where((s) => s.minRamMb == 0 || s.minRamMb <= deviceRamMb)
            .toList()
          ..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));
        if (viable.isEmpty) return null;

        // Walk the feature's artifacts cheapest-first. Each pass installs the
        // smallest artifact still missing and re-runs the operation, so the
        // common case fetches 4.4MB and stops, and an operation split across
        // several artifacts gets every file it needs. There is deliberately no
        // fixed attempt cap: a cap of two stranded read_label, which needs
        // three files (dict 74KB, detector 10.1MB, recogniser 17.2MB), with the
        // recogniser still absent after both retries. Every artifact installed
        // here is one the operation itself asked for.
        EditResult? lastRetry;
        for (final spec in viable) {
          if (await _models.isReady(spec)) continue;
          await _models.download(spec.fileName);
          final retried = await _ai.apply(imagePath, op, params: params);
          lastRetry = retried;
          if (retried.ok ||
              !(retried.error ?? '').trimLeft().startsWith('MODEL_NOT_READY')) {
            // Success, or it is running now and failing for its own reasons.
            // Surfacing that error is more truthful than keeping the original
            // "download this pack" after the pack has been installed.
            return retried;
          }
          // Still MODEL_NOT_READY: another file of this feature is missing and
          // the error names it. Keep walking, cheapest outstanding first.
        }
        // Still MODEL_NOT_READY after installing every artifact the feature
        // declares. Returning the last real result tells the user what the app
        // actually needs - usually a restart so the new packs are picked up -
        // instead of repeating "download this pack" over files that are now on
        // disk.
        return lastRetry;
      }

      // The feature path returned above, so this is the pack fallback and a
      // title is the only thing that can have got us here.
      if (pack == null) return null;
      await _models.ensurePack(pack);
    } on ModelUnavailable {
      // The device cannot hold this model. The service's own message says which
      // pack; the screen will add the RAM reason if it wants to.
      return null;
    } catch (_) {
      // Network or checksum failure. Returning null keeps the original
      // "download this pack" message, which is still the correct instruction.
      return null;
    }

    final retried = await _ai.apply(imagePath, op, params: params);
    // Same rule as the feature path: once the pack is installed, a failure is
    // the operation's own and worth showing. The stale "download this pack"
    // would send the user to install a pack that is already on disk.
    return retried;
  }

  /// Total device RAM, or a conservative floor when the probe is unavailable.
  Future<int> _deviceRamMb() async {
    try {
      return (await DeviceTierService().detect()).totalRamMb;
    } catch (_) {
      // Unknown device: assume the smallest tier. That keeps the weak cut-out
      // rather than fetching a 114 MB graph the device may not be able to run.
      return 4096;
    }
  }

  /// The pack title inside a `MODEL_NOT_READY` error, or an empty string.
  ///
  /// Services write `MODEL_NOT_READY: download Cut & Clean in Settings →
  /// Model packs`. Only the title is data; everything after "in " is the
  /// English sentence `error_l10n.dart` replaces.
  static String _packTitleFrom(String error) {
    final detail = error.trimLeft().substring('MODEL_NOT_READY'.length).trim();
    final instruction = detail.startsWith(':') ? detail.substring(1).trim() : '';
    if (instruction.isEmpty) return '';
    final match = RegExp(r'^download (.+?) in ').firstMatch(instruction);
    return match?.group(1) ?? '';
  }

  /// Watermarks and charges a successful result, or returns it untouched.
  ///
  /// Split out of [run] because the just-in-time retry needs the same tail.
  /// Charging happens here and only here, so a retried operation is billed once.
  Future<EditResult> _settle(
    EditResult result,
    EditOp op, {
    required bool isPro,
  }) async {
    if (!result.ok || result.outputPath == null) return result;

    var outputPath = result.outputPath!;

    // The development bypass suppresses the charge and the watermark, and
    // nothing else. It is checked here rather than in [run] so a verification
    // build still runs the model repair - the old early return made it
    // impossible for CI, which always builds with the flag, to observe that
    // repair at all.
    if (AppConstants.devUnlimited) return result;

    // A Free user's picture is watermarked; a Free user's *text* is not.
    //
    // The watermark decodes its input as an image. A read-label result is a
    // `.txt` file, so the watermark returned null and the gate reported
    // "Unable to apply the Free watermark" — which meant reading text simply
    // did not work on the Free tier, for a tool whose entire output is text.
    // Watermarking text makes no sense either: the words are the output, and
    // there is nowhere in them to hide a brand.
    if (!isPro && op.canWatermark) {
      final watermarked = await _watermark.apply(outputPath);
      if (watermarked == null) {
        return const EditResult.failure(gateWatermarkFailed);
      }
      outputPath = watermarked;

      // The watermark re-encoded the picture, so any text the operation had
      // embedded is gone. Put it back: a searchable export whose words were
      // dropped by the branding step is a correctly-branded useless file.
      if (result.metadata.isNotEmpty) {
        final restored = await _reembed(outputPath, result.metadata);
        if (restored != null) outputPath = restored;
      }
    }

    // Charge only now. Pro/Lifetime/trial: never charged (on-device
    // processing costs us nothing - see blockReason). Free: one slot of
    // the monthly allowance, refunded automatically by never charging
    // when the operation failed above.
    if (!isPro) {
      final charged = await _billing.freeQuota.consume();
      if (!charged) {
        return EditResult.failure(gateQuotaRace);
      }
    }

    // The watermarked copy replaced the raw output; the raw one is an
    // intermediate the user never sees, and leaving it behind doubles the disk
    // cost of every free operation.
    if (outputPath != result.outputPath) {
      try {
        await File(result.outputPath!).delete();
      } catch (_) {
        // Best effort. A leftover intermediate is not worth failing a
        // successful edit over.
      }
    }

    return EditResult(
      ok: true,
      outputPath: outputPath,
      creditsUsed: isPro ? result.creditsUsed : 0,
      duration: result.duration,
      metadata: result.metadata,
    );
  }

  /// Re-embeds [metadata] into the PNG at [path].
  ///
  /// Returns the same path on success, so the caller can use the result
  /// uniformly. Returns null when the file cannot be rewritten, leaving the
  /// watermark in place: branding the file and losing its text is a worse
  /// outcome than branding it and reporting success, and refusing the whole
  /// operation because a chunk could not be written would be worse still.
  Future<String?> _reembed(String path, Map<String, String> metadata) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final text = PngMetadata.readText(await file.readAsBytes());
      // Already present: a Pro result never reaches here, but an operation that
      // wrote its own chunk and needed no watermark would, and rewriting it
      // would duplicate every keyword.
      if (metadata.entries.every((e) => text[e.key] == e.value)) return path;

      final bytes = await file.readAsBytes();
      var out = bytes;
      for (final entry in metadata.entries) {
        out = PngMetadata.withText(out, entry.key, entry.value);
      }
      await file.writeAsBytes(out, flush: true);
      return path;
    } catch (_) {
      return null;
    }
  }
}
