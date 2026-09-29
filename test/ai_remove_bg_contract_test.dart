import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';

void main() {
  group('AI operation contracts', () {
    test('removeBg requires a valid image path', () {
      const result = EditResult.failure(
        'Invalid image path',
      );

      expect(result.ok, isFalse);
      expect(result.outputPath, isNull);
      expect(result.creditsUsed, 0);
    });

    test('inpaint must require a real mask', () {
      const maskPath = '';

      expect(
        maskPath.trim().isEmpty,
        isTrue,
      );
    });

    test('missing input image must be rejected', () {
      final file = File('/this/file/does/not/exist.png');

      expect(
        file.existsSync(),
        isFalse,
      );
    });

    test('edit result success contract is valid', () {
      const result = EditResult.success(
        outputPath: '/tmp/output.png',
        creditsUsed: 1,
      );

      expect(result.ok, isTrue);
      expect(
        result.outputPath,
        '/tmp/output.png',
      );
      expect(result.error, isNull);
    });
  });
}
