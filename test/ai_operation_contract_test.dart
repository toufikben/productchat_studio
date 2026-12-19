import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/chat/chat_controller.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/ai_service.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AI service rejects an empty image path without calling native code', () async {
    final result = await AiService().apply('', EditOp.removeBg);

    expect(result.ok, isFalse);
    expect(result.outputPath, isNull);
    expect(result.error, contains('image path'));
  });

  test('AI service does not require a mask for local relighting', () async {
    final result = await AiService().apply('/tmp/image.png', EditOp.relight);

    expect(result.ok, isFalse);
    expect(result.outputPath, isNull);
    expect(result.error, contains('Image file'));
  });

  test('chat dispatch fails safely when no image is selected', () async {
    final controller = ChatController(imagePath: null);
    final result = await controller.dispatch(
      const EditRequest(op: EditOp.removeBg),
    );

    final en = AppLocalizationsEn();
    expect(result.ok, isFalse);
    // The controller answers from the ARB, so the assertion is against the
    // shipped English string rather than a phrase the code used to hard-code.
    expect(result.error, en.chatSelectImage);
    expect(result.error, isNot(contains('image path')));
  });

  test('chat conversational edit requires a real mask', () async {
    final controller = ChatController(imagePath: '/tmp/image.png');
    final result = await controller.dispatch(
      const EditRequest(op: EditOp.inpaint),
    );

    final en = AppLocalizationsEn();
    expect(result.ok, isFalse);
    expect(result.error, en.chatMaskRequired);
  });

  test('Pro chat conversational edit rejects a missing mask before native code', () async {
    final billing = BillingService(storage: StorageService());
    await billing.proService.activateLifetime(verificationData: 'test-play-reference');

    final controller = ChatController(
      imagePath: '/tmp/image.png',
      billing: billing,
    );
    final result = await controller.dispatch(
      const EditRequest(op: EditOp.inpaint),
    );

    final en = AppLocalizationsEn();
    expect(result.ok, isFalse);
    expect(result.outputPath, isNull);
    expect(result.error, en.chatMaskRequired);
  });

  test('every operation is either dispatched or explicitly delegated', () {
    // The enum is what the UI and the chat can ask for; `AiService.apply` is
    // what answers. Adding a value to the enum and forgetting the switch branch
    // is caught here rather than by a user tapping a tile that does nothing.
    //
    // Reading the source is deliberate. `costOf` is an exhaustive switch, so the
    // compiler already guards pricing; `apply` cannot be, because two operations
    // are served by BatchService and RecipeRunnerService instead, and the test
    // is the only place that distinction is written down as a check.
    final source = File('lib/services/ai_service.dart').readAsStringSync();
    final dispatched = {
      for (final m in RegExp(r'case EditOp\.(\w+):').allMatches(source))
        m.group(1)!,
    };

    // These two are orchestration over many images, not single-image edits, and
    // `apply` returns an explicit message telling the caller to use the service
    // that owns them. They must still APPEAR as cases - that is how the caller
    // gets a sentence instead of a silent failure.
    final accountless = <String>{};

    final missing = <String>{
      for (final op in EditOp.values)
        if (!dispatched.contains(op.name)) op.name,
    }.difference(accountless);

    expect(missing, isEmpty,
        reason: 'these operations exist in the enum with no branch in '
            'AiService.apply, so asking for them would hit the final return '
            'and fail without saying why: ${missing.join(', ')}');
  });
}
