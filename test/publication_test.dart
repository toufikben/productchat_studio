import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/models/platform_spec.dart';
import 'package:productchat_studio/services/ai/publication_service.dart';
import 'package:productchat_studio/services/compliance_service.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// The marketplace rules were enforced nowhere.
///
/// `PlatformSpec` has held five real rulebooks since the compliance check was
/// written, and the export ignored all of them: the app could tell a seller
/// "Amazon wants 1000px on white" and then hand back whatever it had. These
/// tests pin the half that was missing - that `prepare` actually produces a
/// file the same spec accepts.
void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('productchat-publish-');
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Future<String> writePhoto(
    int width,
    int height, {
    int channels = 3,
  }) async {
    final image =
        img.Image(width: width, height: height, numChannels: channels);
    // A subject in the middle so the coverage measure has something to find and
    // the corners stay background-coloured, which is how a real product shot
    // looks to `ComplianceService`.
    img.fill(image, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(
      image,
      x1: width ~/ 4,
      y1: height ~/ 4,
      x2: (width * 3) ~/ 4,
      y2: (height * 3) ~/ 4,
      color: img.ColorRgb8(30, 90, 160),
    );
    final path = '${tmp.path}/shot_${width}x$height.png';
    await File(path).writeAsBytes(img.encodePng(image));
    return path;
  }

  group('prepare writes a file the marketplace accepts', () {
    test('a small photo is brought up to the minimum size on both edges',
        () async {
      final source = await writePhoto(400, 300);

      final result =
          await PublicationService().prepare(source, platform: 'Amazon');

      expect(result.ok, isTrue, reason: result.error);
      final out =
          img.decodeImage(await File(result.outputPath!).readAsBytes())!;

      // Amazon requires 1000px. `PlatformSpec` words it as the long edge, but
      // `ComplianceService` checks both - so both have to clear it, or the tool
      // produces a file its own checker fails. 400x300 must become at least
      // 1334x1000, not 1000x750.
      expect(out.width, greaterThanOrEqualTo(1000));
      expect(out.height, greaterThanOrEqualTo(1000));
    });

    test('a photo already large enough is not resized upward', () async {
      // The recommended size (2000px for Amazon) is deliberately NOT applied:
      // a cubic resample from 1200 to 2000 is a soft image pretending to be a
      // big one, and the app has two real upscalers for that job.
      final source = await writePhoto(1200, 1200);

      final result =
          await PublicationService().prepare(source, platform: 'Amazon');
      expect(result.ok, isTrue, reason: result.error);

      final out =
          img.decodeImage(await File(result.outputPath!).readAsBytes())!;
      expect(out.width, 1200);
      expect(out.height, 1200);
    });

    test('a square-only marketplace gets a square image', () async {
      final source = await writePhoto(1200, 600);

      final result =
          await PublicationService().prepare(source, platform: 'eBay');
      expect(result.ok, isTrue, reason: result.error);

      final out =
          img.decodeImage(await File(result.outputPath!).readAsBytes())!;
      expect(out.width, out.height,
          reason: 'eBay is squareOnly, and padding is the way to get there '
              'without cropping the product');
    });

    test('a non-square marketplace keeps the original proportions', () async {
      final source = await writePhoto(1200, 600);

      final result =
          await PublicationService().prepare(source, platform: 'Etsy');
      expect(result.ok, isTrue, reason: result.error);

      final out =
          img.decodeImage(await File(result.outputPath!).readAsBytes())!;
      expect(out.width, greaterThan(out.height),
          reason: 'Etsy does not require square, so padding would be a '
              'change nobody asked for');
    });

    test('a transparent cut-out is flattened onto the required background',
        () async {
      // JPEG has no alpha. Encoding an RGBA image straight to JPEG puts BLACK
      // where the cut-out was transparent - the exact thing a marketplace
      // rejects, produced by the tool meant to fix it.
      final image = img.Image(width: 1200, height: 1200, numChannels: 4);
      img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
      img.fillRect(
        image,
        x1: 300,
        y1: 300,
        x2: 900,
        y2: 900,
        color: img.ColorRgba8(30, 90, 160, 255),
      );
      final source = '${tmp.path}/cutout.png';
      await File(source).writeAsBytes(img.encodePng(image));

      final result =
          await PublicationService().prepare(source, platform: 'Amazon');
      expect(result.ok, isTrue, reason: result.error);

      final out =
          img.decodeImage(await File(result.outputPath!).readAsBytes())!;
      // A corner was fully transparent; on Amazon's white it must now be white.
      final corner = out.getPixel(2, 2);
      expect(corner.r, greaterThan(250));
      expect(corner.g, greaterThan(250));
      expect(corner.b, greaterThan(250));
    });

    test('the written extension matches the bytes written', () async {
      // The `image` package's WebP encoder is lossless-only, so a WebP spec is
      // written as JPEG - and then the file must be named .jpg, or the
      // marketplace validates an extension the bytes do not have.
      final source = await writePhoto(1200, 1200);

      final result =
          await PublicationService().prepare(source, platform: 'Shopify');
      expect(result.ok, isTrue, reason: result.error);
      expect(result.outputPath, endsWith('.jpg'));
    });

    test('an unreadable input fails instead of returning a photo', () async {
      final bad = '${tmp.path}/not-an-image.png';
      await File(bad).writeAsString('this is not a png');

      final result =
          await PublicationService().prepare(bad, platform: 'Amazon');

      expect(result.ok, isFalse);
      expect(result.outputPath, isNull);
      expect(result.error, contains('PUBLISH_DECODE_FAILED'));
    });
  });

  group('prepare and check agree', () {
    test('the prepared file passes the compliance check for its own spec',
        () async {
      // This is the whole point of the operation: it must not be possible to
      // produce a file with this tool that the app's own checker rejects.
      final source = await writePhoto(400, 300);

      final prepared =
          await PublicationService().prepare(source, platform: 'Amazon');
      expect(prepared.ok, isTrue, reason: prepared.error);

      final check = await ComplianceService()
          .check(prepared.outputPath!, PlatformSpec.amazon);

      final errors = check.issues.where((i) => i.severity == 'error').toList();
      expect(errors, isEmpty,
          reason: 'the tool produced a file its own checker rejects: '
              '${errors.map((e) => e.code).join(', ')}');
      expect(check.passed, isTrue);
    });

    test('it holds for every marketplace in the catalogue', () async {
      // Five rulebooks, five chances for one of them to have a rule the
      // preparation step does not implement.
      final source = await writePhoto(600, 400);

      for (final spec in PlatformSpec.all) {
        final prepared =
            await PublicationService().prepare(source, platform: spec.name);
        expect(prepared.ok, isTrue, reason: '${spec.name}: ${prepared.error}');

        final check =
            await ComplianceService().check(prepared.outputPath!, spec);
        final errors =
            check.issues.where((i) => i.severity == 'error').toList();
        expect(errors, isEmpty,
            reason: '${spec.name} rejected the file prepared for it: '
                '${errors.map((e) => e.code).join(', ')}');
      }
    });
  });

  group('wiring', () {
    test('the operation exists and is priced', () {
      expect(EditOp.values, contains(EditOp.publish));
      expect(OperationGate.costOf(EditOp.publish), greaterThan(0),
          reason: 'a zero price would make it free to every Pro user, and the '
              'gate reserves zero for export alone');
    });

    test('an unknown marketplace falls back to the strictest rulebook', () {
      // Falling back to the loosest spec would let a typo ship a file eBay
      // rejects; Amazon's rules satisfy the rest on size and background.
      expect(PlatformSpec.byName('nonsense').name, 'Amazon');
      expect(PlatformSpec.byName(null).name, 'Amazon');
    });
  });
}
