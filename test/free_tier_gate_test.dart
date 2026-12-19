import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/core/constants.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/ai_service.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/free_quota_service.dart';
import 'package:productchat_studio/services/free_watermark_service.dart';
import 'package:productchat_studio/services/operation_gate.dart';
import 'package:productchat_studio/services/storage_service.dart';

/// The Free tier is the tier every new user gets, and until now nothing ran it.
///
/// All three CI workflows build with `--dart-define=DEV_UNLIMITED=true`, and the
/// bypass in `OperationGate` skips the monthly allowance and the watermark. The
/// only path a paying customer never takes was therefore the only path the
/// emulator ever took, and the whole charge/watermark half of the gate had no
/// test behind it at all. These tests exercise it without a flag: a fresh
/// `StorageService` has no entitlement, so `ProService.isPro` is false and the
/// gate behaves exactly as it does on a released build.
void main() {
  /// A real fixture, because the watermark is a pixel operation.
  const fixture = 'test/fixtures/patchmatch/flat_background_product.png';

  group('a build with no flag is a Free build', () {
    test('the bypass is off, so these tests are testing production rules', () {
      expect(AppConstants.devUnlimited, isFalse,
          reason: 'the assertions below mean nothing if the bypass is on');
    });

    test('a fresh install is not Pro', () {
      final billing = BillingService(storage: StorageService());
      expect(billing.proService.isPro, isFalse);
    });
  });

  group('Free tier charging', () {
    test('a Free operation spends one slot of the monthly allowance', () async {
      final storage = StorageService();
      final billing = BillingService(storage: storage);
      final quota = FreeQuotaService(storage: storage);
      final before = quota.remaining;

      expect(await quota.consume(), isTrue);
      expect(quota.remaining, before - 1);
      expect(billing.proService.isPro, isFalse);
    });

    test('an exhausted allowance refuses before any work starts', () async {
      final storage = StorageService();
      await storage.set(FreeQuotaService.monthKey,
          '${DateTime.now().year.toString().padLeft(4, '0')}-'
              '${DateTime.now().month.toString().padLeft(2, '0')}');
      await storage.set(FreeQuotaService.usedKey, AppConstants.freeMonthlyQuota);

      final billing = BillingService(storage: storage);
      final gate = OperationGate(billing: billing);

      // The token, not a sentence: the screen translates it, and it carries the
      // allowance so the sentence never needs a second copy of the constant.
      expect(gate.blockReason(EditOp.removeBg),
          '$gateQuotaExhausted:${AppConstants.freeMonthlyQuota}');
    });

    test('Pro-only operations are refused to a Free user by kind, not by quota',
        () {
      final billing = BillingService(storage: StorageService());
      final gate = OperationGate(billing: billing);

      // A quota refusal here would tell a Free user to wait for next month for
      // a feature they will never get. Pro-only has to answer first.
      expect(gate.blockReason(EditOp.inpaint), gateProRequired);
      expect(gate.blockReason(EditOp.conversational), gateProRequired);
    });

    test('Pro reaches the Pro-only operations', () async {
      final storage = StorageService();
      // A lifetime entitlement as the store would write it.
      await storage.set('pro.isPro', true);
      await storage.set('pro.isLifetime', true);
      await storage.set('pro.productId', 'lifetime');

      final pro = BillingService(storage: storage);
      expect(pro.proService.isPro, isTrue,
          reason: 'a stored lifetime entitlement must survive the reload');
      expect(OperationGate(billing: pro).blockReason(EditOp.inpaint), isNull);
      // Every operation, not just the pro-only ones: a Pro user is metered on
      // nothing, because every model runs on their own phone.
      for (final op in EditOp.values) {
        expect(OperationGate(billing: pro).blockReason(op), isNull,
            reason: '${op.name} would be refused to a paying user');
      }
    });
  });

  group('Free tier watermark', () {
    test('a Free result is watermarked', () async {
      final source = File(fixture);
      expect(source.existsSync(), isTrue,
          reason: '$fixture is the real photograph this module is tested on');

      final watermarked = await const FreeWatermarkService().apply(fixture);
      expect(watermarked, isNotNull,
          reason: 'a Free user must always get a branded copy');
      final out = File(watermarked!);
      expect(out.existsSync(), isTrue);
      expect(out.path, contains('_free_watermarked_'));

      final original = img.decodeImage(source.readAsBytesSync())!;
      final branded = img.decodeImage(out.readAsBytesSync())!;
      expect(branded.width, original.width);
      expect(branded.height, original.height);

      await out.delete();
    });

    test('text operations are never watermarked', () {
      // readLabel produces a .txt. The watermark decodes its input as an image,
      // returns null, and the gate then reported "Unable to apply the Free
      // watermark" - so reading a label simply did not work on the Free tier.
      expect(EditOp.readLabel.canWatermark, isFalse);
      // A searchable export is still a picture: it carries its words in the
      // file, so branding it is possible and the gate re-embeds the text
      // afterwards. Only the pure-text read result cannot be branded.
      expect(EditOp.searchableExport.canWatermark, isTrue);
      expect(EditOp.removeBg.canWatermark, isTrue);
    });

    test('a Free run returns the branded file and spends a slot', () async {
      final storage = StorageService();
      final billing = BillingService(storage: storage);
      final dir = await Directory.systemTemp.createTemp('pcm-free-');
      final produced = File('${dir.path}/result.png')
        ..writeAsBytesSync(File(fixture).readAsBytesSync());

      final gate = OperationGate(
        billing: billing,
        ai: _FixedAi(EditResult.success(outputPath: produced.path)),
      );
      final before = billing.freeQuota.remaining;

      final result = await gate.run(fixture, EditOp.removeBg);

      expect(result.ok, isTrue);
      // The picture the user receives is the branded one, not the raw output:
      // a Free result that escapes unbranded is the whole tier bypassed.
      expect(result.outputPath, isNotNull);
      expect(result.outputPath, contains('_free_watermarked_'));
      expect(File(result.outputPath!).existsSync(), isTrue);
      expect(billing.freeQuota.remaining, before - 1);
      // The raw intermediate is gone, so a Free operation does not leave the
      // unbranded original behind on disk.
      expect(produced.existsSync(), isFalse);

      await dir.delete(recursive: true);
    });

    test('a Pro run returns the file untouched and spends nothing', () async {
      final storage = StorageService();
      await storage.set('pro.isPro', true);
      await storage.set('pro.isLifetime', true);
      await storage.set('pro.productId', 'lifetime');
      final billing = BillingService(storage: storage);

      final dir = await Directory.systemTemp.createTemp('pcm-pro-');
      final produced = File('${dir.path}/result.png')
        ..writeAsBytesSync(File(fixture).readAsBytesSync());

      final gate = OperationGate(
        billing: billing,
        ai: _FixedAi(EditResult.success(outputPath: produced.path)),
      );
      final before = billing.freeQuota.remaining;

      final result = await gate.run(fixture, EditOp.removeBg);

      expect(result.ok, isTrue);
      expect(result.outputPath, produced.path,
          reason: 'a paying user must not receive a branded copy');
      expect(produced.existsSync(), isTrue);
      expect(billing.freeQuota.remaining, before,
          reason: 'Pro is never metered - the models run on their own phone');

      await dir.delete(recursive: true);
    });
  });
}

/// An `AiService` that answers with a file already written.
///
/// The gate's charge and watermark happen in `_settle`, after the operation has
/// reported success with a real path, so the operation itself is the one thing
/// these tests do not need to run.
class _FixedAi implements AiService {
  _FixedAi(this.result);

  final EditResult result;

  @override
  Future<EditResult> apply(
    String imagePath,
    EditOp op, {
    String? maskPath,
    String removeBgQuality = 'fast',
    String exportFormat = 'jpg',
    int exportQuality = 90,
    Map<String, dynamic> params = const {},
  }) async =>
      result;
}
