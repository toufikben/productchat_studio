class AppConstants {
  static const appName = 'ProductChat Studio';

  /// Version shown in About and Developer.
  ///
  /// These used to be hand-maintained (`1.0.2` / `3`) while `pubspec.yaml` said
  /// `1.0.5+6`, so a user running the released build was told they were on
  /// 1.0.2. They must be bumped together with `pubspec.yaml`; CI asserts it.
  static const appVersion = '1.0.5';
  static const buildNumber = 6;

  /// The public policy page.
  ///
  /// One URL, referenced by the onboarding privacy page, the legal screen and
  /// the About screen. It must be the same URL that is saved in Play Console ->
  /// Store settings -> App content -> Privacy policy: Play reviewers follow the
  /// one on the listing, and a user who taps the one in the app has to land on
  /// the same document.
  static const privacyPolicyUrl =
      'https://toufikben.github.io/productchat-policy/';

  /// Terms of use. Served from the same static site as the policy.
  static const termsOfServiceUrl =
      'https://toufikben.github.io/productchat-policy/terms.html';

  /// Model attribution page. Same static site as the policies.
  static const modelLicensesUrl =
      'https://toufikben.github.io/productchat-policy/licenses.html';

  /// Support mailbox.
  ///
  /// Deliberately NOT at `productchat.app`: that domain does not resolve (NXDOMAIN
  /// on A, MX and NS), so both the site link and this address bounced. Support
  /// goes to the developer account address that Play Console publishes, which is
  /// a mailbox that exists.
  static const supportEmail = 'www.toufik.bendjeddah@gmail.com';

  /// Where the referral share sheet points.
  ///
  /// A real page, not a bare query string: the invite code is validated on the
  /// device (there is no server), so the link only has to show the code and the
  /// steps to redeem it. `?code=` is read by the page and rendered.
  static const referralInviteBase =
      'https://toufikben.github.io/productchat-policy/invite.html';

  /// Development bypass for billing and the monthly quota.
  ///
  /// Off unless the build is given `--dart-define=DEV_UNLIMITED=true`, so a
  /// release artifact is unaffected even though this constant lives in shared
  /// code. It exists because testing every operation on a device otherwise
  /// costs one of three monthly images per tap, which makes a verification pass
  /// impossible and hides real failures behind a paywall.
  static const devUnlimited = bool.fromEnvironment(
    'DEV_UNLIMITED',
    defaultValue: false,
  );

  // ─── Quotas & Credits ───
  /// Free allowance per month, counted in operations (one per op).
  /// 3 (the original value) read as a demo, not a product: both
  /// competitors' free tiers allow ~90-100 exports/month. 30 weighted
  /// ops ≈ 15-30 photos - enough to judge the app, small enough that
  /// a serious seller upgrades. (Owner-approved pricing, Dec 2026.)
  static const freeMonthlyQuota = 30;
  static const creditsPerBackgroundFast = 1;
  static const creditsPerBackgroundPro = 2;
  static const creditsPerBackgroundUltra = 3;
  static const creditsPerEnhance = 2;
  static const creditsPerConversational = 3;
  static const creditsPerShadow = 1;
  static const creditsPerRelight = 2;
  static const creditsPerWhiteBalance = 2;
  static const creditsPerInpaint = 3;
  static const creditsPerCompliance = 0;
  static const creditsPerExport = 0;
  static const freeHasWatermark = true;

  /// Whether the Free tier is restricted to background removal.
  ///
  /// Kept for the call sites that still read it, but it is no longer true: the
  /// Free tier may run any operation except the two Pro-only ones
  /// (`OperationGate.proOnlyOps`), limited by a monthly allowance instead of by
  /// tool. A `false` here is what the rest of the app already does; the old
  /// `true` only ever fed copy that undersold the app.
  static const freeUsesPatchMatchOnly = false;

  /// Legacy alias retained so existing call sites keep compiling. New code must
  /// pick an explicit tier: the quality actually performed determines the cost
  /// (fast 1 / balanced 2 / best 3), see `AiService.apply`.
  static const creditsPerBackground = creditsPerBackgroundFast;

  // ─── IAP Product IDs (must match Play Console exactly) ───
  static const iapProMonthly = 'pro_monthly';
  static const iapProYearly = 'pro_yearly';
  static const iapCredits100 = 'credits_100';
  static const iapCredits500 = 'credits_500';
  static const iapCredits1200 = 'credits_1200';
  static const iapLifetime = 'lifetime';

  // ─── Display names ───
  static const displayNames = {
    iapProMonthly: 'Pro Monthly',
    iapProYearly: 'Pro Yearly',
    iapCredits100: '100 Credits',
    iapCredits500: '500 Credits',
    iapCredits1200: '1200 Credits',
    iapLifetime: 'Lifetime Access',
  };

  // ─── Fallback prices (USD) ───
  // Owner-approved, Dec 2026: monthly $4.99, yearly $9.99 (two months
  // for the price of one - deliberately aggressive: on-device AI has
  // zero marginal cost to us), lifetime $19.99 once. Credit packs are
  // kept only as a silent option for subscription-refusers; Pro no
  // longer spends them (see OperationGate), so they are not promoted.
  static const fallbackPrices = {
    iapProMonthly: r'$4.99',
    iapProYearly: r'$9.99',
    iapCredits100: r'$4.99',
    iapCredits500: r'$19.99',
    iapCredits1200: r'$39.99',
    iapLifetime: r'$19.99',
  };

  static const creditsPerPack = {
    iapCredits100: 100,
    iapCredits500: 500,
    iapCredits1200: 1200,
  };

  static const proMonthlyDays = 30;
  static const proYearlyDays = 365;

  // ─── Model URLs ───
  static const modelMiganUrl =
      'https://huggingface.co/Toufikben/productchat-models/resolve/main/migan.onnx';
  static const modelBiRefNetUrl =
      'https://huggingface.co/onnx-community/BiRefNet_lite-ONNX/resolve/main/onnx/model_fp16.onnx';

  /// MODNet portrait/product matting — the low-tier cut-out path.
  ///
  /// 25.9MB instead of BiRefNet's 114.5MB so a 4GB device can still remove a
  /// background, and fast enough to refresh while a slider is dragged.
  ///
  /// fp32 rather than fp16: this is the CPU path for devices without a usable
  /// NNAPI/GPU delegate, and ONNX Runtime's CPU EP does not implement fp16
  /// kernels, so an fp16 graph would fall back or fail outright.
  static const modelModNetUrl =
      'https://huggingface.co/Xenova/modnet/resolve/main/onnx/model.onnx';

  // ─── SHA-256 for committed Hugging Face artifacts ───
  static const modelMiganSha256 =
      '593eba0b7e04730f1b61c0a3cbca68d97d8d6a7ff5c6a44a7b9d7fcd880fc5ae';
  static const modelBiRefNetSha256 =
      'd39b897ceb16ae654c1731f3dba0cf9b368d9cae74b5a57459b455cc8bfec402';

  /// Real checksum of `Xenova/modnet` `onnx/model.onnx` (25,888,640 B).
  static const modelModNetSha256 =
      '07c308cf0fc7e6e8b2065a12ed7fc07e1de8febb7dc7839d7b7f15dd66584df9';

  /// U2Netp salient-object segmentation (rembg release mirror of the
  /// original U2-Net weights, fp32, 4,574,861 B). The fast tier's primary
  /// cut-out model: MODNet is portrait matting and measured degenerate
  /// (99.7% transparent) on real product photos, while U2Netp segments
  /// the same photos cleanly (local ONNX verification, Dec 2026).
  static const modelU2NetUrl =
      'https://github.com/danielgatis/rembg/releases/download/v0.0.0/u2netp.onnx';
  static const modelU2NetSha256 =
      '309c8469258dda742793dce0ebea8e6dd393174f89934733ecc8b14c76f4ddd8';
  static const dreamLiteEnabled = false;

  // ─── LiteRT artifacts (all served straight from litert-community) ───
  //
  // Every entry below is fetched from the model's own upstream repository
  // rather than re-hosted. Re-hosting was only ever necessary for the ONNX
  // files, whose publishers did not ship a stable resolve URL. These do, and
  // each one is still gated by its SHA-256 before it is accepted, so a moved
  // or silently re-exported upstream file fails closed instead of becoming a
  // corrupt graph that crashes mid-inference.
  //
  // Pack A — cut & clean extras.
  static const modelMagicTouchUrl =
      'https://huggingface.co/litert-community/MediaPipe-InteractiveSegmenter-MagicTouch/resolve/main/interactive_segmentation.task';
  static const modelMagicTouchSha256 =
      '38431bc66b883404e8397f74c3579404315b9b52b04a46c6346fe906a7309b03';

  static const modelUniSalUrl =
      'https://huggingface.co/litert-community/UniSal-Saliency-LiteRT/resolve/main/unisal_fp16.tflite';
  static const modelUniSalSha256 =
      '60121fd9701d474e130f7ac6c2a45bdf48390c6157f640ff5ac01f22f7a0fe65';

  // Pack B — light, depth and framing.
  static const modelDepthAnythingUrl =
      'https://huggingface.co/litert-community/depth-anything-v2-small/resolve/main/tflite/depth_anything_v2_small_wi8_afp32.tflite';
  static const modelDepthAnythingSha256 =
      'f74509422e4a9270a354b249a9193abdd4903354be63701262238a7f4b869611';

  static const modelMlsdUrl =
      'https://huggingface.co/litert-community/M-LSD-tiny-LiteRT/resolve/main/mlsd_fp16.tflite';
  static const modelMlsdSha256 =
      'e5da930ae4a0dacd7725b0126a1d1481eaac3b3f537000f7f981461d1b1305f2';

  static const modelCpgaLowLightUrl =
      'https://huggingface.co/litert-community/CPGA-Net-LowLight-LiteRT/resolve/main/cpga_fp16.tflite';
  static const modelCpgaLowLightSha256 =
      '8b125569618cbc342b3c0a095f712dfc899ac739e896208baf13cb1769c4c319';

  static const modelYuNetUrl =
      'https://huggingface.co/litert-community/YuNet-Face-LiteRT/resolve/main/yunet_fp16.tflite';
  static const modelYuNetSha256 =
      'ced5f52bef6e76ad4a66d1055b2b404336ceafbae8eeac8fed6aa9c7b2e4d776';

  static const modelNimaAestheticUrl =
      'https://huggingface.co/litert-community/NIMA-LiteRT/resolve/main/nima_aesthetic_fp16.tflite';
  static const modelNimaAestheticSha256 =
      'a5051a0fcced735682735e3e0fd58ee54c83ed664282a003f52235b3dbcb9320';

  static const modelNimaTechnicalUrl =
      'https://huggingface.co/litert-community/NIMA-LiteRT/resolve/main/nima_technical_fp16.tflite';
  static const modelNimaTechnicalSha256 =
      '34fe245d9b6ae14f48cc1b0e276b93d18b905083dafe24f502e862dd8b81f0fa';

  // Pack C — detail recovery.
  // ONNX conversion (tf2onnx) of the same litert-community tflite weights.
  // The tflite graph explodes on dark HDR tiles under Android LiteRT
  // (measured, Dec 2026) while ONNX Runtime CPU stays sane on them.
  static const modelNafNetUrl =
      'https://huggingface.co/mlboydaisuke/NAFNet-GoPro-width32-OpenVINO/resolve/main/nafnet_fp16.onnx';
  static const modelNafNetSha256 =
      '9e3e1699ffddf39a17a9572ef7da7030da6b96827f681b60e59c041a5523d6e3';

  static const modelEdsrUrl =
      'https://huggingface.co/litert-community/EDSR-x4-LiteRT/resolve/main/edsr.tflite';
  static const modelEdsrSha256 =
      '77fdb8655436844e94187ce6675f5c8c73ed5bf3080327d8ebe96e15da829bde';

  static const modelEsrganX4v3Url =
      'https://huggingface.co/litert-community/real-esrgan-x4v3-litert/resolve/main/realesr_general_x4v3.tflite';
  static const modelEsrganX4v3Sha256 =
      '6d597b46d812ada42bdde641ec6e78c0ef0b78ff5a825fcfd74b9a1b3bcbe9a4';

  // Pack D — text and portrait.
  static const modelOcrDetUrl =
      'https://huggingface.co/litert-community/PP-OCRv5-LiteRT/resolve/main/ppocr_det_fp16.tflite';
  static const modelOcrDetSha256 =
      'b635b1d7f0e171a19beda7e8f386a62d4f0a3a1c46ed42a09603a902f2059ccc';

  static const modelOcrRecUrl =
      'https://huggingface.co/litert-community/PP-OCRv5-LiteRT/resolve/main/ppocr_rec_fp16.tflite';
  static const modelOcrRecSha256 =
      'ef7bb5aba20a1717101f0f112dd8cb1ed8b043ebaf96af05a395c6905ca66456';

  /// The recogniser's alphabet.
  ///
  /// Not an optional extra: the recogniser emits indices into this file, so a
  /// missing dictionary means indices without characters. It is also version
  /// locked to the graph — 18385 logits per column is blank + 18383 entries +
  /// space — so a different dictionary does not decode to different text, it
  /// decodes to the wrong characters. Hence a checksum like every other
  /// artifact.
  static const modelOcrDictUrl =
      'https://huggingface.co/litert-community/PP-OCRv5-LiteRT/resolve/main/ppocrv5_dict.txt';
  static const modelOcrDictSha256 =
      'd1979e9f794c464c0d2e0b70a7fe14dd978e9dc644c0e71f14158cdf8342af1b';

  static const modelSelfieMulticlassUrl =
      'https://huggingface.co/litert-community/MediaPipe-ImageSegmenter-Selfie-Multiclass/resolve/main/selfie_multiclass_256x256.tflite';
  static const modelSelfieMulticlassSha256 =
      'c6748b1253a99067ef71f7e26ca71096cd449baefa8f101900ea23016507e0e0';

  // ─── Limits ───
  static const maxBatchImages = 100;
  static const maxHistoryItems = 100;
  static const maxReferralRewards = 50;
  static const referralCreditsPerInvite = 20;
  static const maxLayers = 10;
  static const maxUndoSteps = 30;
}
