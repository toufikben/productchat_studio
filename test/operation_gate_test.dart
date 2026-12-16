import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/core/constants.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/operation_gate.dart';

void main() {
  group('OperationGate prices every op', () {
    test('no operation is priced at zero by accident', () {
      // A zero price is how an expensive tool becomes a free one. Export is the
      // only genuinely free operation, because it moves bytes rather than
      // running a model.
      for (final op in EditOp.values) {
        final cost = OperationGate.costOf(op);
        if (op == EditOp.export) {
          expect(cost, 0, reason: 'export is the one free operation');
        } else {
          expect(cost, greaterThan(0),
              reason: '${op.name} would be free to every Pro user');
        }
      }
    });

    test('every op resolves through the switch', () {
      // Exhaustiveness is enforced by the compiler, but a wildcard default in a
      // future edit would silently swallow a new op into the same price as
      // another. This pins the mapping so that change has to be deliberate.
      expect(
          OperationGate.costOf(EditOp.deblur), AppConstants.creditsPerEnhance);
      expect(
          OperationGate.costOf(EditOp.lowLight), AppConstants.creditsPerShadow);
      expect(OperationGate.costOf(EditOp.portraitBlur),
          AppConstants.creditsPerRelight);
      expect(OperationGate.costOf(EditOp.upscaleFaithful),
          AppConstants.creditsPerEnhance * 2);
      expect(OperationGate.costOf(EditOp.upscaleCrisp),
          AppConstants.creditsPerEnhance * 2);
    });

    test('the two upscalers cost the same as each other', () {
      // They are the same amount of work. If they ever differ, users will infer
      // that the cheaper one is the worse one, which is not what the difference
      // between them means.
      expect(
        OperationGate.costOf(EditOp.upscaleFaithful),
        OperationGate.costOf(EditOp.upscaleCrisp),
      );
    });
  });
}
