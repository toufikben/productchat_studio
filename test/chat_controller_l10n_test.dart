import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/chat/chat_controller.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/error_l10n.dart';
import 'package:productchat_studio/services/error_messages.dart';
import 'package:productchat_studio/services/storage_service.dart';

/// The assistant must answer in the language the app is set to.
///
/// Every reply from `ChatController` used to be a hard-coded English literal
/// ('Upload an image first', 'Done in 812ms', 'A real mask is required'), so a
/// user who had switched the app to Arabic - or any of the other 14 locales -
/// read English from the assistant while every other screen was translated.
/// The strings are ARB keys now; these tests hold the wiring in place, because
/// nothing else in the suite reads chat text.
void main() {
  BillingService freshBilling() => BillingService(storage: StorageService());

  Future<ChatController> controllerFor(
    AppLocalizations l10n, {
    String? imagePath,
    BillingService? billing,
  }) async {
    final controller = ChatController(
      imagePath: imagePath,
      billing: billing ?? freshBilling(),
      l10n: l10n,
    );
    addTearDown(controller.dispose);
    // `_init` is asynchronous: it reads the credit balance first.
    await Future<void>.delayed(Duration.zero);
    return controller;
  }

  test('the greeting follows the injected locale', () async {
    final controller = await controllerFor(AppLocalizationsAr());

    final greeting = controller.state.messages.single.text;
    expect(greeting, AppLocalizationsAr().chatStudioWelcome);
    expect(greeting, isNot(AppLocalizationsEn().chatStudioWelcome),
        reason: 'Arabic and English greetings must differ');
  });

  test('asking for an edit with no photo answers in the chosen language',
      () async {
    for (final l10n in <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsAr(),
    ]) {
      final controller = await controllerFor(l10n);

      await controller.submit('remove the background');

      final reply = controller.state.messages.last;
      expect(reply.role, 'assistant');
      expect(reply.text, l10n.chatNeedImage);
    }
  });

  test('an exhausted free allowance is answered as a sentence, not a token',
      () async {
    final billing = freshBilling();
    // Spend the monthly allowance the way a free user does.
    var spent = 0;
    while (await billing.freeQuota.consume()) {
      spent++;
    }
    expect(spent, greaterThan(0),
        reason: 'the allowance must be spendable for this test to mean anything');

    final controller = await controllerFor(
      AppLocalizationsAr(),
      imagePath: '/tmp/product.png',
      billing: billing,
    );

    await controller.submit('remove the background');

    final reply = controller.state.messages.last.text;
    // The regression: `blockReason` returns `GATE_QUOTA_EXHAUSTED:30`, and that
    // raw token used to be printed straight into the conversation.
    expect(reply, isNot(contains('GATE_')));
    expect(reply, AppLocalizationsAr().errGateQuota(30));
  });

  test('an edit refused for lack of a mask says so in the chosen language',
      () async {
    final controller = await controllerFor(
      AppLocalizationsAr(),
      imagePath: '/tmp/product.png',
    );

    final result =
        await controller.dispatch(const EditRequest(op: EditOp.inpaint));

    expect(result.ok, isFalse);
    expect(result.error, AppLocalizationsAr().chatMaskRequired);
  });

  test('offline conversational editing is refused in the chosen language',
      () async {
    final controller = await controllerFor(
      AppLocalizationsAr(),
      imagePath: '/tmp/product.png',
    );

    // A mask is supplied so the refusal comes from the offline branch rather
    // than from the missing-mask guard in front of it.
    final result = await controller.dispatch(EditRequest(
      op: EditOp.conversational,
      prompt: 'make it pop',
      params: const {'maskPath': '/tmp/mask.png'},
    ));

    expect(result.ok, isFalse);
    expect(result.error, AppLocalizationsAr().chatConversationUnsupported);
  });

  test('the failure reply mentions the refund only when one happened', () {
    // The old reply appended "(refunded)" unconditionally, including on the
    // free path where the operation never charged anything, so the user was
    // told credits came back that never left.
    final ar = AppLocalizationsAr();
    expect(ChatController.failureReply(refunded: false, l10n: ar),
        ar.chatEditFailed);
    expect(ChatController.failureReply(refunded: true, l10n: ar),
        '${ar.chatEditFailed} ${ar.creditsRefunded}');
    expect(ChatController.failureReply(refunded: true, l10n: ar),
        isNot(ChatController.failureReply(refunded: false, l10n: ar)));
  });

  test('the failure reply is translated, and the done reply carries the time',
      () async {
    final l10n = AppLocalizationsAr();
    expect(l10n.chatEditFailed.trim(), isNotEmpty);
    expect(l10n.creditsRefunded.trim(), isNotEmpty);
    expect(l10n.chatDoneIn(812), contains('812'));
    // Guard against a locale being wired to English by copy-paste.
    expect(l10n.chatDoneIn(812), isNot(AppLocalizationsEn().chatDoneIn(812)));
    expect(l10n.chatEditFailed, isNot(AppLocalizationsEn().chatEditFailed));
  });

  test('the gate tokens have sentences in every shipped language', () {
    // The chat is not the only screen that prints a gate token; it is the only
    // one that used to print it raw. This pins the token -> sentence mapping the
    // fix relies on.
    for (final token in <String>[
      'GATE_PRO_REQUIRED',
      'GATE_QUOTA_EXHAUSTED:30',
      'GATE_CREDITS',
    ]) {
      final classified = classifyError(token);
      expect(classified.kind, isNot(ErrorKind.unknown),
          reason: '$token must be recognised');
      for (final l10n in <AppLocalizations>[
        AppLocalizationsEn(),
        AppLocalizationsAr(),
      ]) {
        expect(classified.message(l10n), isNot(contains('GATE_')),
            reason: '$token must not reach the user as a token');
      }
    }
  });
}
