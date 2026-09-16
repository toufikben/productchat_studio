# Model Licenses — ProductChat Studio

This document lists local AI models referenced by the application. Historical cloud integrations are intentionally excluded because they are not part of the runtime architecture.

## Models

### 1. MI-GAN
- **Source**: https://github.com/Picsart-AI-Research/MI-GAN
- **Exact runtime artifact**: `migan.onnx` (repository-configured hash in `lib/core/constants.dart`)
- **License**: MIT
- **Commercial Use**: ✅ Allowed
- **Attribution**: Required
- **Modifications**: Converted to ONNX for mobile
- **Weights/runtime redistribution**: LICENSE NOT VERIFIED independently

### 2. LaMa
- **Source**: https://github.com/advimman/lama
- **Exact runtime artifact**: `lama_fp16.onnx` (repository-configured hash in `lib/core/constants.dart`)
- **License**: Apache 2.0
- **Commercial Use**: ✅ Allowed
- **Attribution**: Required
- **Modifications**: Converted to FP16 ONNX
- **Weights/runtime redistribution**: LICENSE NOT VERIFIED independently

### 3. Real-ESRGAN
- **Source**: https://github.com/xinntao/Real-ESRGAN
- **Exact runtime artifact**: `real_esrgan_x4.onnx` (repository-configured hash in `lib/core/constants.dart`)
- **License**: BSD-3-Clause
- **Commercial Use**: ✅ Allowed
- **Attribution**: Required
- **Modifications**: Tiny variant + ONNX export
- **Weights/runtime redistribution**: LICENSE NOT VERIFIED independently

### 4. PatchMatch
- **Source**: Original implementation
- **Exact runtime artifact**: Kotlin source implementation, no external model weights
- **License**: Part of this project (MIT)
- **Commercial Use**: ✅ Allowed
- **Redistribution/attribution**: Project-owned; review required before release

## License Compliance Checklist

Overall release gate: **LICENSE NOT VERIFIED** until the exact model-weight licenses, converted artifact redistribution terms, ONNX Runtime license, and attribution packaging are independently checked.

Before each release:
- [ ] Verify source repos still use same licenses
- [ ] Update About screen if models change
- [ ] Include attribution in `showLicensePage`
- [ ] Keep this document updated
