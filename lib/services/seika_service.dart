import '../models/edit_result.dart';
import 'ai/migan_service.dart';

/// Local inpainting, routed to MI-GAN.
///
/// This class used to open a LaMa ONNX session through the Seika native bridge.
/// LaMa was retired for two independent reasons: its Places2 provenance is
/// unresolved for a commercial app, and MI-GAN does the same job at 16.3 MB
/// instead of 107.8 MB with an MIT licence.
///
/// The class is kept as a thin delegate rather than deleted because
/// `SmartProductPhotoEngine` takes it as a constructor parameter, and tests
/// substitute it. There is now exactly one inpainting implementation in the
/// app, so a mask produces the same result no matter which screen asked.
class SeikaService {
  final MIGanService _migan;

  SeikaService({MIGanService? migan}) : _migan = migan ?? MIGanService();

  Future<EditResult> inpaint(String imagePath, String maskPath) async {
    if (imagePath.trim().isEmpty || maskPath.trim().isEmpty) {
      return const EditResult.failure(
          'An image path and a real mask path are required.');
    }
    return _migan.inpaint(imagePath, maskPath);
  }

  /// Preloads the inpainting model so the first real edit is not slower than
  /// the rest. Safe to call more than once.
  Future<bool> warmUp() async {
    try {
      await _migan.ensureLoaded();
      return true;
    } catch (_) {
      return false;
    }
  }
}
