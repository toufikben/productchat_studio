// ai_service.dart
//
// يصدّر الخدمات المساعدة للاستخدام خارج هذا الملف.
export 'ai/migan_service.dart';
export 'ai/birefnet_service.dart';
export 'ai/white_balance_engine.dart';
export 'model_manager.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../core/constants.dart';
import '../models/edit_request.dart';
import 'output_paths.dart';
import 'model_manager.dart';
import 'ai/birefnet_service.dart';
import 'ai/white_balance_engine.dart';
import 'ai/depth_engine.dart';
import 'ai/face_engine.dart';
import 'ai/frame_engine.dart';
import 'ai/geometry_engine.dart';
import 'ai/lighting_engine.dart';
import 'ai/migan_service.dart';
import 'ai/ocr_engine.dart';
import 'ai/backdrop_service.dart';
import 'ai/canvas_extend_service.dart';
import 'ai/publication_service.dart';
import 'ai/magic_touch_service.dart';
import 'ai/modnet_service.dart';
import 'ai/u2net_service.dart';
import 'ai/portrait_engine.dart';
import 'ai/quality_engine.dart';
import 'ai/restoration_service.dart';
import 'ai/upscale_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Fix C3: كانت هذه الكلاس تحمل اسم SeikaService، مما أنشأ تعارضاً مع
// lib/services/seika_service.dart التي تملك قناة مختلفة. أُعيدت التسمية
// إلى _InternalInpaintBridge لتمييزها بوضوح.
// ─────────────────────────────────────────────────────────────────────────────
class BorderCutService {
  static const MethodChannel _channel = MethodChannel('com.productchat/seika');

  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();
    try {
      final file = File(inputPath);
      if (!await file.exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      final out = await _channel.invokeMapMethod<String, dynamic>('removeBg', {
        'path': inputPath,
        'quality': 'fast',
      });
      if (out == null || out['ok'] != true) {
        final errorMsg =
            out?['error']?.toString() ?? 'Fast background removal failed';
        // Check for model not loaded error and provide helpful message
        if (errorMsg.contains('MODEL_NOT_LOADED')) {
          // This used to say "requires the PatchMatch algorithm. No download
          // needed - it works offline!" which was wrong twice over: PatchMatch
          // is gone, and background removal does need a download - BiRefNet is
          // a 114MB pack. Telling a user no download is needed sends them
          // looking for a bug instead of a button.
          return EditResult(
            ok: false,
            error: 'Background removal needs the Cut & Clean model pack. '
                'Open Settings → Model packs to download it.',
            duration: sw.elapsed,
          );
        }
        return EditResult(
          ok: false,
          error: errorMsg,
          duration: sw.elapsed,
        );
      }
      final outputPath = out['outputPath']?.toString();
      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
          ok: false,
          error: 'Background removal output was not created',
          duration: sw.elapsed,
        );
      }
      // The last line of defence, and the one that would have caught the
      // worst defect in this app. On a fresh install this heuristic used to
      // write the input back unchanged and report success - charging a Free
      // operation and stamping the watermark on an image it had not touched
      // (byte-identical canvas, verified on device Dec 2026). Every caller of
      // this service gets the same refusal rather than the same silent no-op.
      final cut = img.decodeImage(await File(outputPath).readAsBytes());
      if (cut != null && alphaIsUncut(cut)) {
        return EditResult(
          ok: false,
          error: 'CUTOUT_FAILED: the background could not be separated from '
              'this photo.',
          duration: sw.elapsed,
        );
      }
      return EditResult(
          ok: true,
          outputPath: outputPath,
          creditsUsed: 1,
          duration: sw.elapsed);
    } on PlatformException catch (e) {
      // Provide helpful message for model loading errors
      if (e.code == 'MODEL_NOT_LOADED') {
        return EditResult(
          ok: false,
          error: 'Background removal is processing your image...',
          duration: sw.elapsed,
        );
      }
      return EditResult(
          ok: false, error: '${e.code}: ${e.message}', duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }
}

class BasicEnhanceService {
  Future<EditResult> enhance(
    String inputPath, {
    int factor = 2,
    bool sharpen = true,
    bool denoise = false,
  }) async {
    final sw = Stopwatch()..start();
    try {
      if (factor < 1 || factor > 4) {
        return const EditResult.failure(
            'Enhancement factor must be between 1 and 4');
      }
      final bytes = await File(inputPath).readAsBytes();
      final src = img.decodeImage(bytes);
      if (src == null) {
        return const EditResult.failure('Unable to decode image');
      }
      var out = img.copyResize(
        src,
        width: src.width * factor,
        height: src.height * factor,
        interpolation: img.Interpolation.cubic,
      );
      if (denoise) out = img.gaussianBlur(out, radius: 1);
      if (sharpen) out = _unsharp(out, amount: 0.9, radius: 2);

      final path = _outputPath(inputPath, '_enhanced');
      final encoded = img.encodePng(out);
      if (encoded.isEmpty) {
        return const EditResult.failure('Failed to encode enhanced image');
      }
      await File(path).writeAsBytes(encoded);
      if (!await File(path).exists()) {
        return const EditResult.failure('Enhanced image was not created');
      }
      return EditResult(
          ok: true, outputPath: path, creditsUsed: 2, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  img.Image _unsharp(img.Image src,
      {required double amount, required int radius}) {
    // gaussianBlur blurs in place (same image returned) - blur a copy,
    // or (src - blurred) is zero and this "sharpen" only softens.
    final blurred = img.gaussianBlur(img.Image.from(src), radius: radius);
    final out = img.Image(width: src.width, height: src.height, numChannels: 4);
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final s = src.getPixel(x, y);
        final b = blurred.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (s.r + amount * (s.r - b.r)).round().clamp(0, 255),
          (s.g + amount * (s.g - b.g)).round().clamp(0, 255),
          (s.b + amount * (s.b - b.b)).round().clamp(0, 255),
          s.a.toInt().clamp(0, 255),
        );
      }
    }
    return out;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ExportService — Fix C1/C2:
// EditOp.export كان يقع في default ويُرجع فشلاً صامتاً. الآن يُعالَج
// صراحةً: يضغط الصورة إلى JPEG بجودة 90 وينتج مساراً بـ _exported_<ts>.
// ─────────────────────────────────────────────────────────────────────────────
class ExportService {
  Future<EditResult> exportImage(
    String inputPath, {
    String format = 'jpg',
    int quality = 90,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final file = File(inputPath);
      if (!await file.exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      final bytes = await file.readAsBytes();
      final src = img.decodeImage(bytes);
      if (src == null) {
        return const EditResult.failure('Unable to decode image for export');
      }
      final path = _outputPath(inputPath, '_exported',
          ext: format == 'png' ? 'png' : 'jpg');
      final encoded = format == 'png'
          ? img.encodePng(src)
          // JPEG has no alpha channel: flatten onto white so transparent
          // remove-bg results don't come out with a black background.
          : img.encodeJpg(flattenOntoWhite(src), quality: quality);
      if (encoded.isEmpty) {
        return const EditResult.failure('Failed to encode image for export');
      }
      await File(path).writeAsBytes(encoded);
      return EditResult(
          ok: true, outputPath: path, creditsUsed: 0, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared helper — يُنشئ مسار إخراج آمن من مسار الدخل.
// Fix H4: نستخدم stem الاسم فقط (بدون extension) لتجنّب تراكم الامتدادات.
// Fix audit batch 3: delegated to nextOutputPath (unique suffix + safe for
// extension-less inputs that previously overwrote the source file).
// ─────────────────────────────────────────────────────────────────────────────
String _outputPath(String input, String suffix, {String ext = 'png'}) =>
    nextOutputPath(input, suffix, ext: ext);

// ─────────────────────────────────────────────────────────────────────────────
// AiService — Fix C1/C2:
// أُضيفت cases صريحة لـ export, autoWhiteBalance, batch, recipe.
// batch و recipe تُرجعان رسالة واضحة بدل فشل صامت في default.
// ─────────────────────────────────────────────────────────────────────────────
class AiService {
  final BasicEnhanceService _enhance = BasicEnhanceService();
  final LightingEngine _lighting = LightingEngine();
  final MIGanService _migan = MIGanService();
  final BiRefNetService _birefnet = BiRefNetService();
  final ModNetService _modnet = ModNetService();
  final U2NetService _u2net = U2NetService();
  final BackdropService _backdrop = BackdropService();
  final PublicationService _publication = PublicationService();
  final CanvasExtendService _extend = CanvasExtendService();
  final WhiteBalanceEngine _whiteBalance = WhiteBalanceEngine();
  final ExportService _export = ExportService();
  final DepthEngine _depth = DepthEngine();
  final RestorationService _restoration = RestorationService();
  final UpscaleService _upscale = UpscaleService();
  final OcrEngine _ocr = OcrEngine();
  final GeometryEngine _geometry = GeometryEngine();
  final QualityEngine _quality = const QualityEngine();
  final FrameEngine _frame = FrameEngine();
  final FaceEngine _face = FaceEngine();
  final PortraitEngine _portrait = PortraitEngine();
  final MagicTouchService _magicTouch = MagicTouchService();

  /// True when [path] is a readable image whose alpha is degenerate
  /// (see [alphaIsDegenerate]). Unreadable files are not degenerate.
  Future<bool> _alphaDegenerate(String path) async {
    try {
      final decoded = img.decodeImage(await File(path).readAsBytes());
      return decoded != null && alphaIsDegenerate(decoded);
    } catch (_) {
      return false;
    }
  }

  /// True when [path] came back fully opaque - a "cut-out" that cut nothing
  /// (see [alphaIsUncut]). The mirror of [_alphaDegenerate]: that one catches an
  /// empty matte, this one catches the input echoed back unchanged.
  Future<bool> _alphaUncut(String path) async {
    try {
      final decoded = img.decodeImage(await File(path).readAsBytes());
      return decoded != null && alphaIsUncut(decoded);
    } catch (_) {
      return false;
    }
  }

  Future<EditResult> apply(
    String imagePath,
    EditOp op, {
    String? maskPath,
    String removeBgQuality = 'fast',
    String exportFormat = 'jpg',
    int exportQuality = 90,
    Map<String, dynamic> params = const {},
  }) async {
    if (imagePath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final imageFile = File(imagePath);
    if (!await imageFile.exists() || await imageFile.length() <= 0) {
      return const EditResult.failure('Image file was not found');
    }

    switch (op) {
      case EditOp.removeBg:
        // The three declared price tiers were dead: creditsPerBackgroundPro (2)
        // and Ultra (3) had no reference anywhere, so every quality level was
        // billed as `fast` (1). Price now tracks the work actually performed.
        // The tier arrives either as the named parameter or in `params` - the
        // gate forwards only `params`. (Replace background used to pass
        // `balanced` there; reading only the named parameter silently ran
        // MODNet for it, and honouring the tier then measured BiRefNet at
        // ~6GB PSS - killed by the LMK on an 8GB emulator. That screen now
        // takes the standard cut-out explicitly, and the tiers below fall
        // back to MODNet when BiRefNet fails cleanly.)
        final String quality =
            ((params['quality'] as String?) ?? removeBgQuality).toLowerCase();
        EditResult result;
        final int cost;
        switch (quality) {
          case 'fast':
            // U2Netp salient-object segmentation is primary: MODNet is
            // portrait matting and measured degenerate (empty matte) on
            // real product-only photos, while U2Netp segments the same
            // photos cleanly at 4.6MB. MODNet remains the next rung (it is
            // the better matte for people/hair).
            //
            // The border heuristic used to be the last rung, and it was the
            // worst defect in the app: on a fresh install (0 of 19 models)
            // it wrote the photo back unchanged, reported success, charged a
            // Free operation and added the watermark. Verified on device Dec
            // 2026 by byte-comparing the canvas before and after the tap - it
            // was identical. A missing pack now says so, and a "cut-out" that
            // cut nothing is rejected instead of billed.
            result = await _u2net.removeBg(imagePath);
            if (result.ok && await _alphaDegenerate(result.outputPath!)) {
              result = await _modnet.removeBg(imagePath);
            }
            if (!result.ok) {
              // Both model rungs refused, usually because the pack is not
              // installed. Surface that, with the pack name the user needs.
              final u2Ready = await _u2net.isModelReady();
              final modReady = await _modnet.isModelReady();
              if (!u2Ready && !modReady) {
                return EditResult.failure(
                  'MODEL_NOT_READY: download ${ModelPack.cutAndClean.title} '
                  'in Settings \u2192 Model packs',
                );
              }
              return result;
            }
            if (await _alphaDegenerate(result.outputPath!) ||
                await _alphaUncut(result.outputPath!)) {
              // A matte that is empty, or one that covers the whole frame,
              // means the model produced nothing usable. Do not charge for it.
              return result.ok && result.outputPath != null
                  ? EditResult.failure(
                      'CUTOUT_FAILED: no subject was separated from the '
                      'background. Try a photo where the product is clearly '
                      'in frame.',
                    )
                  : result;
            }
            cost = AppConstants.creditsPerBackgroundFast;
          case 'balanced':
          case 'best':
            result = await _birefnet.removeBg(imagePath);
            if (!result.ok) {
              // BiRefNet is opt-in via the developer quality setting only;
              // a clean load/run failure degrades to the standard cut-out
              // instead of failing the operation. (A low-memory kill cannot
              // be caught - hence the 8GB floor on the spec - but every
              // survivable failure lands here.)
              result = await _u2net.removeBg(imagePath);
              if (result.ok && await _alphaDegenerate(result.outputPath!)) {
                result = await _modnet.removeBg(imagePath);
              }
            }
            if (!result.ok) {
              final birefReady = await _birefnet.isModelReady();
              final u2Ready = await _u2net.isModelReady();
              final modReady = await _modnet.isModelReady();
              if (!birefReady && !u2Ready && !modReady) {
                return EditResult.failure(
                  'MODEL_NOT_READY: download ${ModelPack.cutAndClean.title} '
                  'in Settings \u2192 Model packs',
                );
              }
              return result;
            }
            // Same guard as the fast tier: an empty matte or a fully opaque
            // one is a refused operation, never a billed one.
            if (result.outputPath != null &&
                (await _alphaDegenerate(result.outputPath!) ||
                    await _alphaUncut(result.outputPath!))) {
              return EditResult.failure(
                'CUTOUT_FAILED: no subject was separated from the background.',
              );
            }
            cost = quality == 'balanced'
                ? AppConstants.creditsPerBackgroundPro
                : AppConstants.creditsPerBackgroundUltra;
          default:
            return const EditResult.failure(
                'Unsupported background-removal quality');
        }
        if (!result.ok) return result;
        return EditResult(
          ok: true,
          outputPath: result.outputPath,
          creditsUsed: cost,
          duration: result.duration,
        );

      case EditOp.inpaint:
        if (maskPath == null || maskPath.trim().isEmpty) {
          return const EditResult.failure('A mask is required for inpainting');
        }
        final maskFile = File(maskPath);
        if (!await maskFile.exists() || await maskFile.length() <= 0) {
          return const EditResult.failure(
              'Mask file was not found for inpainting');
        }
        // MI-GAN, not the old LaMa bridge. LaMa was retired from the catalogue
        // and its Kotlin handler removed with it, but this branch still called
        // a channel method that no longer exists - so every mask-based erase
        // failed with "notImplemented" while the UI offered the tool.
        return _migan.inpaint(imagePath, maskPath);

      case EditOp.conversational:
        if (maskPath == null || maskPath.trim().isEmpty) {
          return const EditResult.failure(
              'A mask is required for conversational editing');
        }
        final convMask = File(maskPath);
        if (!await convMask.exists() || await convMask.length() <= 0) {
          return const EditResult.failure(
              'Mask file was not found for conversational editing');
        }
        return _migan.inpaint(imagePath, maskPath);

      case EditOp.enhance:
        return _enhance.enhance(imagePath, factor: 2);

      case EditOp.shadow:
        return _lighting.shadow(
          imagePath,
          type: (params['type'] as String?) ?? 'natural',
          intensity: (params['intensity'] as num?)?.toDouble() ?? 0.65,
        );

      case EditOp.relight:
        return _lighting.relight(
          imagePath,
          style: (params['style'] as String?) ?? 'studio',
          intensity: (params['intensity'] as num?)?.toDouble() ?? 1.0,
        );

      // Was `colorize`: a fixed sepia ramp that turned a colour photo brown
      // while the tile promised colourisation, and the catalogue has no
      // colorisation model to back that promise. This is the correction a
      // product photo actually needs - a white shirt shot under a warm bulb
      // came out cream and nothing in the app could fix it.
      case EditOp.autoWhiteBalance:
        return _whiteBalance.autoWhiteBalance(imagePath);

      // Depth-driven background blur. Routed here rather than kept inside a
      // separate service because it reuses the same depth map the shadow and
      // relight passes need, and a second entry point would let the three
      // disagree about the scene's geometry.
      case EditOp.portraitBlur:
        final strength = (params['strength'] as num?)?.toInt() ?? 18;
        final focusShift = (params['focusShift'] as num?)?.toDouble() ?? 0.0;
        return _depth.portraitBlur(
          imagePath,
          strength: strength,
          focusShift: focusShift,
        );

      // Restoration runs before anything else should touch the pixels: every
      // later stage amplifies whatever noise and blur it is given.
      case EditOp.deblur:
        return _restoration.deblur(imagePath);
      case EditOp.lowLight:
        return _restoration.lowLight(imagePath);

      // Two separate ops on purpose. They make different promises about the
      // product's real surface: EDSR reconstructs, ESRGAN invents. Only the
      // seller knows which claim their marketplace allows.
      case EditOp.upscaleFaithful:
        return _upscale.upscaleFaithful(imagePath);
      case EditOp.upscaleCrisp:
        return _upscale.upscaleCrisp(imagePath);

      // Text. Three different products from one pair of graphs, which is why
      // they are three ops and not one with a flag: one reads, one erases, one
      // makes the photo findable. `readLabel` needs only the detector's boxes
      // to be useful, while `removeText` needs the recogniser too — see
      // OcrEngine, which decides that per call rather than per op.
      case EditOp.readLabel:
        return _ocr.readText(imagePath);
      case EditOp.removeText:
        return _ocr.removeText(imagePath);
      case EditOp.searchableExport:
        return _ocr.searchableExport(imagePath);

      // Geometry. Both features come from one line-detection pass, so they are
      // two ops on one model rather than two models. A photo whose lines do not
      // agree is reported as such instead of being rotated on a guess.
      case EditOp.autoStraighten:
        return _geometry.autoStraighten(imagePath);
      case EditOp.perspectiveFix:
        return _geometry.perspectiveFix(
          imagePath,
          aspectRatio: (params['aspectRatio'] as num?)?.toDouble(),
        );
      case EditOp.qualityCheck:
        return _quality.checkAndAnnotate(imagePath);
      case EditOp.autoFrame:
        return _frame.autoFrame(
          imagePath,
          attentionShare:
              (params['attentionShare'] as num?)?.toDouble() ?? 0.80,
          targetAspect: (params['targetAspect'] as num?)?.toDouble() ?? 1.0,
        );

      // Face lift. Product photos are people-free, but the same seller shoots
      // themselves modelling the item, and that shot is lit from above: the
      // forehead is bright and the eyes are dark. Global brightening blows the
      // background out before the face comes up, so this needs the detector.
      case EditOp.faceBrighten:
        return _face.brightenFaces(
          imagePath,
          amount: (params['amount'] as num?)?.toDouble() ?? 0.5,
        );

      // Portrait. Two products from one six-class segmenter, which is why it
      // earns its 16MB: a product cut-out has no notion of hair or skin, so
      // neither of these can be built on BiRefNet's alpha edge.
      case EditOp.portraitCutout:
        // MODNet first: portrait matting is its designed job, and measured
        // desktop A/B (Dec 2026, seated-woman fixture with visible hands,
        // arms and legs) its matte keeps limbs fully opaque where the
        // 256px selfie-multiclass mask fades them soft. The `feather`
        // param only applies to the segmenter path below - MODNet's matte
        // is already soft. An empty matte or an absent pack falls through
        // to the segmenter, exactly like the fast removeBg chain.
        var cut = await _modnet.removeBg(imagePath);
        if (!cut.ok || await _alphaDegenerate(cut.outputPath!)) {
          cut = await _portrait.cutout(
            imagePath,
            feather: (params['feather'] as num?)?.toDouble(),
          );
        }
        // A portrait matte that covers the whole frame separated nobody, and
        // must not be presented - or billed - as a cut-out.
        if (cut.ok &&
            cut.outputPath != null &&
            (await _alphaDegenerate(cut.outputPath!) ||
                await _alphaUncut(cut.outputPath!))) {
          return EditResult.failure(
            'CUTOUT_FAILED: no subject was separated from the background.',
          );
        }
        return cut;
      case EditOp.beautyLight:
        return _portrait.beautyLight(
          imagePath,
          maxGain: (params['maxGain'] as num?)?.toDouble() ?? 0.45,
        );

      // Replace background. Takes a cut-out, not the original: the alpha is the
      // input, and handing this a flattened photo would composite an opaque
      // rectangle. When only a photo is given, the cut-out runs first so the
      // operation is usable in one tap from the dashboard.
      case EditOp.replaceBg:
        var cutout = imagePath;
        if (!((params['cutout'] as bool?) ?? false)) {
          final cut = await _birefnet.removeBg(imagePath);
          if (!cut.ok || cut.outputPath == null) return cut;
          cutout = cut.outputPath!;
        }
        // Compositing onto an opaque rectangle would produce the original photo
        // with a coloured border - a failure dressed as a result.
        if (await _alphaDegenerate(cutout) || await _alphaUncut(cutout)) {
          return EditResult.failure(
            'CUTOUT_FAILED: no subject was separated from the background.',
          );
        }
        return _backdrop.replace(
          cutout,
          preset: (params['preset'] as String?) ?? 'white',
          color: (params['color'] as num?)?.toInt(),
          contactShadow: (params['contactShadow'] as bool?) ?? true,
          shadowStrength:
              (params['shadowStrength'] as num?)?.toDouble() ?? 0.35,
        );

      case EditOp.publish:
        return _publication.prepare(
          imagePath,
          platform: (params['platform'] as String?) ?? 'Amazon',
        );

      // Growing the frame. The margin is generated by the same graph that
      // removes objects, which is why this costs no extra download: the canvas
      // is padded and the new edge is an inpaint request. A missing aspect is a
      // caller error, and the service says so rather than guessing a shape.
      case EditOp.extendCanvas:
        return _extend.extend(
          imagePath,
          aspect: (params['aspect'] as num?)?.toDouble() ?? 0,
        );

      // Tap to select. Needs the tap, so unlike every other operation it cannot
      // run without parameters - a missing point is a programming error, not a
      // user error, and saying so is better than selecting the centre and
      // presenting that as the user's choice.
      case EditOp.tapToSelect:
        final x = (params['x'] as num?)?.toDouble();
        final y = (params['y'] as num?)?.toDouble();
        if (x == null || y == null) {
          return const EditResult.failure(
              'TAP_TO_SELECT_NEEDS_POINT: x and y are required');
        }
        return _magicTouch.segment(
          imagePath,
          x: x,
          y: y,
          radius: (params['radius'] as num?)?.toDouble(),
        );

      // Fix C1/C2: export كان يقع في default ويُرجع فشلاً صامتاً.
      case EditOp.export:
        return _export.exportImage(imagePath,
            format: exportFormat, quality: exportQuality);

      // batch و recipe تُنفَّذان على مستوى BatchService/RecipeRunnerService
      // وليس هنا؛ نُرجع رسالة واضحة بدل فشل صامت.
      case EditOp.batch:
        return const EditResult.failure(
            'Batch operations must go through BatchService, not AiService.apply.');

      case EditOp.recipe:
        return const EditResult.failure(
            'Recipe operations must go through RecipeRunnerService, not AiService.apply.');
    }
  }
}
