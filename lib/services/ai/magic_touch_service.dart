import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';

/// Magic Touch: tap an object and get exactly it, on a photo where nothing is
/// sure what the subject is.
///
/// ## Why this is not [EditOp.removeBg]
///
/// `removeBg` answers "what is not background", using a matting model that was
/// trained on saliency. That is right for a product photographed on a plain
/// surface and wrong for everything else: a bottle held in a hand, a watch on a
/// wrist, a garment laid across a chair - the saliency model either takes the
/// hand with the bottle or leaves the bottle's handle behind, and no threshold
/// fixes it, because the model was never told which object the seller cares
/// about.
///
/// This operation takes that answer from the user: one tap, on the thing they
/// want, and the six-class model segments that thing. It is the difference
/// between "remove the background" and "keep this".
///
/// ## Why it lives in its own channel
///
/// The artifact is a MediaPipe `.task` bundle, which is a zip holding two
/// graphs that run in sequence. `LitertChannel` compiles one file and runs it;
/// it cannot unzip and cannot carry five feature maps between two compilations.
/// `MagicTouchChannel` does, and returns a finished mask.
///
/// The two stages take different things: the encoder takes the photo, and the
/// decoder takes a prompt canvas - a black image with the tap drawn into red -
/// alongside the encoder's feature maps. Passing the photo to both produces a
/// mask over most of the frame regardless of the tap, which is why the bridge
/// keeps them apart rather than reusing one array.
class MagicTouchService {
  static const MethodChannel _channel =
      MethodChannel('com.productchat/magictouch');

  final ModelManager _models;

  MagicTouchService({ModelManager? models})
      : _models = models ?? ModelManager();

  /// True when the bundle is on disk. The channel also has to have compiled it,
  /// which [segment] handles.
  Future<bool> isModelReady() async {
    try {
      return await _models.readyPath(ModelSpec.magicTouch) != null;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _ensureLoaded() async {
    final path = await _models.readyPath(ModelSpec.magicTouch);
    if (path == null) return 'MODEL_NOT_READY';

    try {
      final loaded = await _channel.invokeMethod<bool>('isLoaded') ?? false;
      if (loaded) return null;
      await _channel.invokeMapMethod<String, dynamic>(
        'loadModel',
        {'path': path},
      );
      return null;
    } on PlatformException catch (e) {
      return 'MAGIC_TOUCH_LOAD_FAILED: ${e.message ?? e.code}';
    } catch (e) {
      return 'MAGIC_TOUCH_LOAD_FAILED: $e';
    }
  }

  /// Segments the object under the tap at ([x], [y]) in source pixels.
  ///
  /// Returns a mask PNG at the source resolution, or a failure token. The mask
  /// is greyscale so it reads like every other matte in the app.
  ///
  /// [radius] is the tap's feathered footprint in source pixels. The model was
  /// trained on a soft click, not a single pixel; too small a radius produces a
  /// ragged edge and too large a one swallows neighbouring objects. The default
  /// is a fraction of the photo's long edge, so the same tap behaves the same on
  /// a phone snapshot and on a 4000px studio shot.
  Future<EditResult> segment(
    String inputPath, {
    required double x,
    required double y,
    double? radius,
  }) async {
    final sw = Stopwatch()..start();

    final loadError = await _ensureLoaded();
    if (loadError != null) {
      return EditResult(ok: false, error: loadError, duration: sw.elapsed);
    }

    try {
      final source = img.decodeImage(await File(inputPath).readAsBytes());
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'MAGIC_TOUCH_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }

      // Clamp the tap inside the frame. A tap on the very edge - which is what
      // a user aiming at a product touching the border produces - otherwise
      // lands outside the model's input after the square resize.
      final cx = x.clamp(0.0, (source.width - 1).toDouble());
      final cy = y.clamp(0.0, (source.height - 1).toDouble());

      final r = radius ??
          (source.width > source.height ? source.width : source.height) * 0.03;

      final maskPath = nextOutputPath(inputPath, '_tapmask');
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'segment',
        {
          'path': inputPath,
          'x': cx,
          'y': cy,
          'radius': r,
          'output': maskPath,
        },
      );

      if (raw == null || raw['ok'] != true) {
        return EditResult(
          ok: false,
          error: raw?['error']?.toString() ?? 'MAGIC_TOUCH_INFERENCE_FAILED',
          duration: sw.elapsed,
        );
      }

      // Two ways a tap fails, and both must be reported rather than returned.
      //
      // Nearly-empty: the tap landed on background the model considers
      // unselectable, so the cut-out would be a fully transparent PNG.
      //
      // Nearly-full: the model took the whole frame, which happens when the
      // subject fills the picture or the stroke is too large. A cut-out that
      // looks identical to the input reads as "the feature did nothing".
      //
      // The first case is the common one and was previously unreachable: an
      // empty prompt canvas returns an empty mask, so the old check for
      // coverage > 0.97 could never fire on a missed tap.
      final coverage = (raw['coverage'] as num?)?.toDouble() ?? 1.0;
      if (coverage > 0.97 || coverage < 0.005) {
        return EditResult(
          ok: false,
          error: 'MAGIC_TOUCH_NOTHING_SELECTED',
          duration: sw.elapsed,
        );
      }

      final outPath = nextOutputPath(inputPath, '_tapcut');
      await _composite(source, maskPath, outPath);

      // The mask is an intermediate. Leaving it in the output directory would
      // put a grey rectangle next to the user's cut-out in the history screen.
      try {
        await File(maskPath).delete();
      } catch (_) {
        // Best effort: a leftover mask is untidy, not a failure.
      }

      return EditResult(
        ok: true,
        outputPath: outPath,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(
        ok: false,
        error: 'MAGIC_TOUCH_FAILED: ${e.message ?? e.code}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'MAGIC_TOUCH_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Applies the mask to the source at full resolution.
  ///
  /// The model segments at 768px; the photo is whatever size it is. Resampling
  /// the mask up with cubic interpolation keeps the silhouette smooth, where a
  /// nearest-neighbour upscale would leave visible steps on a large photo.
  Future<void> _composite(
      img.Image source, String maskPath, String outPath) async {
    final rawMask = img.decodeImage(await File(maskPath).readAsBytes());
    if (rawMask == null) {
      throw StateError('mask unreadable');
    }

    final mask =
        rawMask.width == source.width && rawMask.height == source.height
            ? rawMask
            : img.copyResize(
                rawMask,
                width: source.width,
                height: source.height,
                interpolation: img.Interpolation.cubic,
              );

    final out = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 4,
    );

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        final p = source.getPixel(x, y);
        final a = mask.getPixel(x, y).r.round().clamp(0, 255);
        out.setPixelRgba(
          x,
          y,
          p.r.round().clamp(0, 255),
          p.g.round().clamp(0, 255),
          p.b.round().clamp(0, 255),
          a,
        );
      }
    }

    await File(outPath).writeAsBytes(img.encodePng(out));
  }

  Future<void> unload() async {
    try {
      await _channel.invokeMethod('unloadModel');
    } catch (_) {
      // Best effort.
    }
  }
}
