import 'dart:math' as math;

/// Conservative limits used before decoding or sending an image to a model.
/// It does not claim to measure native peak RSS; runtime profiling is still
/// required on representative Android devices.
enum DeviceProfile { low, balanced, high }

class MemoryPolicy {
  static DeviceProfile profile({required int availableRamMb, required int cpuCores}) {
    if (availableRamMb < 4096 || cpuCores <= 4) return DeviceProfile.low;
    if (availableRamMb < 6144 || cpuCores <= 6) return DeviceProfile.balanced;
    return DeviceProfile.high;
  }

  static int inferenceMaxDimension(DeviceProfile profile) => switch (profile) {
        DeviceProfile.low => 768,
        DeviceProfile.balanced => 1024,
        DeviceProfile.high => 1536,
      };

  static ImageWorkSize boundedSize({
    required int width,
    required int height,
    required DeviceProfile profile,
  }) {
    final limit = inferenceMaxDimension(profile);
    final scale = math.min(1.0, limit / math.max(width, height)).toDouble();
    return ImageWorkSize(
      width: math.max(1, (width * scale).round()).toInt(),
      height: math.max(1, (height * scale).round()).toInt(),
      resized: scale < 1,
    );
  }

  static const int maxConcurrentImages = 1;
}

class ImageWorkSize {
  final int width;
  final int height;
  final bool resized;
  const ImageWorkSize({required this.width, required this.height, required this.resized});
}
