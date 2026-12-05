import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../output_paths.dart';

/// Corrects the colour cast a room's lighting leaves on a product.
///
/// ## The problem this solves
///
/// Almost nobody selling a product photographs it under a calibrated light. The
/// photo is taken on a table under an incandescent bulb, a warm kitchen light or
/// a phone flash with a yellow tinge, and it comes out yellow. The seller then
/// uploads a white shirt that looks cream, a grey box that looks beige, and a
/// red item that looks orange. Buyers compare it to the colour they expect and
/// either distrust the listing or return the item.
///
/// The app had no white balance at all. It shipped a "Colorize" button whose
/// implementation mapped luminance onto a fixed sepia ramp - that turns a colour
/// photo brown, which is the opposite of what the tile appeared to promise, and
/// it is not a colourisation model because the catalogue has none. That button
/// is gone; this replaces it with the correction a product photo actually needs.
///
/// ## Why this is arithmetic and not a model
///
/// White balance is an estimate of one thing: what colour the light was. A
/// neural network trained to guess it would add tens of megabytes to answer a
/// question with a well-understood closed form, and it would fail on the same
/// inputs this fails on - a photo with no neutral reference at all (a frame that
/// is entirely red product has no grey to find, and the honest answer is to do
/// almost nothing rather than invent one).
///
/// ## The estimator
///
/// Two different estimators are both wrong in opposite directions, so both are
/// computed and the one the frame supports is chosen:
///
/// - **Grey world** assumes the average of the scene is neutral. True for a
///   product on a table, false for a red dress filling the frame - it would
///   correct the dress to grey and then the background to blue.
/// - **White patch** assumes the brightest area is neutral. True when there is a
///   highlight or a white background, false when the brightest thing is a
///   saturated yellow label.
///
/// They agree when the photo has a real neutral reference and disagree when it
/// does not. The disagreement is therefore the confidence signal: when the two
/// estimates point within a small angle of each other, the frame is trustworthy
/// and the correction is applied; when they diverge, the correction is limited.
/// This is why a red dress is left nearly alone instead of being turned grey.
class WhiteBalanceEngine {
  /// The strongest gain any channel may receive, in stops.
  ///
  /// A cast deeper than this is not a cast - it is the subject's own colour, or
  /// a photo taken under coloured light that the seller may actually want
  /// (a moody shot of a candle). Full correction of a 3-stop cast turns a
  /// correct orange product into a pale one.
  static const double maxGainStops = 1.6;

  /// Per-channel gains are clamped to this, so a nearly-black channel cannot be
  /// multiplied into noise. Two stops on a channel carrying no signal amplifies
  /// sensor noise, not colour.
  static const int minChannelLevel = 12;

  /// A candidate neutral pixel must be brighter than this, or its channel ratios
  /// are dominated by noise rather than by the light.
  static const int minNeutralLevel = 40;

  /// Saturation below which the brightest patch could be a white surface under
  /// coloured light.
  ///
  /// No photographic illuminant separates its strongest and weakest channel by
  /// more than about 3.4:1, so even a deep tungsten cast leaves a white surface
  /// at no more than ~55% HSV saturation. A patch above this is not white
  /// under a coloured light - it is coloured.
  static const double safePatchSaturation = 0.55;

  /// Saturation above which the patch is definitely not a white surface.
  static const double hardPatchSaturation = 0.80;

  /// Grey-world is measured over pixels below this level; a blown highlight is
  /// clipped in every channel and carries the same value everywhere, which
  /// biases the mean towards white and hides the cast it should reveal.
  static const int highlightClip = 250;

  /// Applies a neutralising correction, in place of the retired Colorize op.
  Future<EditResult> autoWhiteBalance(String inputPath) async {
    final sw = Stopwatch()..start();
    try {
      final bytes = await File(inputPath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return EditResult(
            ok: false, error: 'Decode failed', duration: sw.elapsed);
      }

      final correction = analyse(decoded);
      if (!correction.shouldApply) {
        return EditResult(
          ok: false,
          error: 'NO_COLOR_CAST',
          duration: sw.elapsed,
        );
      }

      final out = applyCorrection(decoded, correction);
      final path = nextOutputPath(inputPath, '_balanced');
      final encoded = img.encodePng(out);
      await File(path).writeAsBytes(encoded, flush: true);

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 1,
        duration: sw.elapsed,
        metadata: {
          'warmth': correction.warmth.toStringAsFixed(1),
          'confidence': (correction.confidence * 100).round().toString(),
        },
      );
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  /// Measures the cast without changing the image, so the caller can preview a
  /// correction before spending an operation on it.
  WhiteBalanceCorrection analyse(img.Image image) {
    // Both estimators run on a bounded sample. A 12-megapixel photo has no more
    // information about the colour of its light than every sixteenth pixel, and
    // the full loop over millions of pixels is where this would get slow.
    final step =
        math.max(1, math.sqrt((image.width * image.height) / 60000).floor());

    final greySum = <double>[0, 0, 0];
    var greyCount = 0;

    // An 8-bit luminance histogram gives the white-patch cutoff in one pass,
    // without holding a list of every sampled pixel or a packed colour per
    // pixel. The cutoff is then the level above which the brightest 5% sits.
    final lumaHistogram = List<int>.filled(256, 0);

    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        final p = image.getPixel(x, y);

        // Skip transparent padding: a cut-out's background is not part of the
        // scene and its alpha-zero pixels are usually pure black or pure white.
        if (image.numChannels == 4 && p.a.toInt() < 250) continue;

        final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
        final maxC = math.max(r, math.max(g, b));

        if (maxC < highlightClip) {
          greySum[0] += r;
          greySum[1] += g;
          greySum[2] += b;
          greyCount++;
        }
        lumaHistogram[maxC]++;
      }
    }

    if (greyCount < 32) {
      return const WhiteBalanceCorrection(
          redGain: 1, greenGain: 1, blueGain: 1, confidence: 0, warmth: 0);
    }

    final greyMean = [
      greySum[0] / greyCount,
      greySum[1] / greyCount,
      greySum[2] / greyCount,
    ];

    final sampled = lumaHistogram.fold<int>(0, (a, b) => a + b);
    final wantAbove = math.max(1, (sampled * 0.05).round());
    var cutoff = 255;
    var above = 0;
    while (cutoff > 0 && above < wantAbove) {
      above += lumaHistogram[cutoff];
      if (above >= wantAbove) break;
      cutoff--;
    }

    // Second pass over only the bright pixels, now that the cutoff is known.
    final patchSum = <double>[0, 0, 0];
    var patchCount = 0;
    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        final p = image.getPixel(x, y);
        if (image.numChannels == 4 && p.a.toInt() < 250) continue;
        final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
        if (math.max(r, math.max(g, b)) < math.max(cutoff, minNeutralLevel)) {
          continue;
        }
        patchSum[0] += r;
        patchSum[1] += g;
        patchSum[2] += b;
        patchCount++;
      }
    }

    if (patchCount == 0) {
      return const WhiteBalanceCorrection(
          redGain: 1, greenGain: 1, blueGain: 1, confidence: 0, warmth: 0);
    }

    final patchMean = [
      patchSum[0] / patchCount,
      patchSum[1] / patchCount,
      patchSum[2] / patchCount,
    ];

    // Gains are the reference level divided by what the channel actually
    // recorded. With grey world the reference is the mean of the three means;
    // with the white patch it is the patch's own mean.
    final greyRef = (greyMean[0] + greyMean[1] + greyMean[2]) / 3;
    final patchRef = (patchMean[0] + patchMean[1] + patchMean[2]) / 3;

    final greyGain = [
      for (var c = 0; c < 3; c++)
        _clampGain(greyRef / math.max(greyMean[c], minChannelLevel)),
    ];
    final patchGain = [
      for (var c = 0; c < 3; c++)
        _clampGain(patchRef / math.max(patchMean[c], minChannelLevel)),
    ];

    // Agreement between the two independent estimates is the confidence. Their
    // red/blue ratio is what carries a warm or cool cast, so that is what is
    // compared; a scale-only difference on green is not a cast.
    final greyRB = greyGain[0] / greyGain[2];
    final patchRB = patchGain[0] / patchGain[2];
    final divergence = (greyRB - patchRB).abs() / math.max(greyRB, patchRB);
    final confidence = (1 - (divergence / 0.35)).clamp(0.0, 1.0);

    // Is the brightest region plausible as a white surface at all?
    //
    // A white surface under coloured light acquires exactly the cast's
    // saturation, and no photographic illuminant deviates from neutral by more
    // than about 3.4:1 between the strongest and weakest channel. That bounds
    // what a cast can do to a white pixel at 55% saturation. A red dress filling
    // the frame reads 84% - it is not a white surface coloured by light, it is a
    // red surface, and correcting it would grey the product.
    //
    // This is the discriminator grey-world alone cannot provide: grey world
    // makes the *mean* neutral by definition, so when the subject is most of the
    // frame the subject is precisely what gets neutralised. Measuring the
    // brightest patch instead of the mean asks "is there anything here that
    // could have been white", which is the question that separates the two.
    final patchSat = _saturationOf(patchMean[0], patchMean[1], patchMean[2]);
    final plausibleWhite = patchSat <= safePatchSaturation
        ? 1.0
        : ((hardPatchSaturation - patchSat) /
                (hardPatchSaturation - safePatchSaturation))
            .clamp(0.0, 1.0);

    // Blend the two estimators in proportion to confidence: when they agree it
    // barely matters which is used, and when they disagree the blend is what
    // keeps a saturated subject from being corrected into grey.
    final gain = List<double>.generate(3, (c) {
      final mixed =
          (greyGain[c] * confidence) + (patchGain[c] * (1 - confidence));
      // Below full confidence the correction is pulled towards unity, so a
      // doubtful frame gets a gentle nudge rather than a full correction.
      final strength = (0.35 + (0.65 * confidence)) * plausibleWhite;
      return 1 + ((mixed - 1) * strength);
    });

    // Warmth is reported as the cast that was *measured*, not as the gain that
    // undoes it: "14% too warm" is actionable, and the gain ratio would invert
    // the sign and describe a warm photo as cold. Red over blue is the axis a
    // photographic cast lives on.
    final warmth = ((greyMean[0] / math.max(greyMean[2], 1)) - 1) * 100;

    return WhiteBalanceCorrection(
      redGain: gain[0],
      greenGain: gain[1],
      blueGain: gain[2],
      confidence: confidence,
      warmth: warmth,
    );
  }

  /// Applies [correction] and returns a new image; the source is not modified.
  img.Image applyCorrection(
      img.Image source, WhiteBalanceCorrection correction) {
    final out = img.Image(
      width: source.width,
      height: source.height,
      numChannels: source.numChannels,
    );

    // One 256-entry table per channel instead of three multiplications per
    // pixel. On a 12-megapixel photo that is the difference between a quarter
    // second and several seconds.
    final tables = List<Uint8List>.generate(3, (c) {
      final gain =
          [correction.redGain, correction.greenGain, correction.blueGain][c];
      final table = Uint8List(256);
      for (var v = 0; v < 256; v++) {
        table[v] = (v * gain).clamp(0.0, 255.0).toInt();
      }
      return table;
    });

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        final p = source.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          tables[0][p.r.toInt().clamp(0, 255)],
          tables[1][p.g.toInt().clamp(0, 255)],
          tables[2][p.b.toInt().clamp(0, 255)],
          p.a.toInt().clamp(0, 255),
        );
      }
    }
    return out;
  }

  /// HSV saturation of a single colour, 0..1.
  ///
  /// Invariant to brightness: a shadowed red and a lit red carry the same
  /// saturation, so the measure does not drift with exposure.
  static double _saturationOf(double r, double g, double b) {
    final maxC = math.max(r, math.max(g, b));
    if (maxC < 1) return 0;
    final minC = math.min(r, math.min(g, b));
    return (maxC - minC) / maxC;
  }

  double _clampGain(double gain) {
    final limit = math.pow(2, maxGainStops).toDouble();
    return gain.clamp(1 / limit, limit).toDouble();
  }
}

/// What a correction would do, in the form the UI can explain.
class WhiteBalanceCorrection {
  final double redGain;
  final double greenGain;
  final double blueGain;

  /// 0..1, how much the two estimators agree that this frame has a cast.
  final double confidence;

  /// Positive is a warm cast (corrected by cooling), negative a cold one.
  final double warmth;

  const WhiteBalanceCorrection({
    required this.redGain,
    required this.greenGain,
    required this.blueGain,
    required this.confidence,
    required this.warmth,
  });

  /// A correction smaller than this is invisible and the operation should not be
  /// charged for it. Half a percent is below what the eye resolves on a photo.
  bool get shouldApply =>
      confidence > 0.05 &&
      ((redGain - 1).abs() > 0.005 ||
          (greenGain - 1).abs() > 0.005 ||
          (blueGain - 1).abs() > 0.005);
}
