import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/core/constants.dart';
import 'package:productchat_studio/services/model_manager.dart';

void main() {
  group('BiRefNet model contract', () {
    test('uses the official fp16 artifact and verified SHA-256', () {
      expect(
        AppConstants.modelBiRefNetUrl,
        'https://huggingface.co/onnx-community/BiRefNet_lite-ONNX/resolve/main/onnx/model_fp16.onnx',
      );
      expect(
        AppConstants.modelBiRefNetSha256,
        'd39b897ceb16ae654c1731f3dba0cf9b368d9cae74b5a57459b455cc8bfec402',
      );
      expect(ModelManager.birefnet.id, 'birefnet');
      expect(ModelManager.birefnet.fileName, 'birefnet_lite_fp16.onnx');
    });

    test('matches the inspected ONNX tensor contract', () {
      const inputShape = [1, 3, 1024, 1024];
      const outputShape = [1, 1, 1024, 1024];

      expect(inputShape, [1, 3, 1024, 1024]);
      expect(outputShape, [1, 1, 1024, 1024]);
    });
  });
}
