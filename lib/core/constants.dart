class AppConstants {
  static const appName = 'ProductChat Studio';
  static const appVersion = '1.0.2';
  static const buildNumber = 3;

  // ─── Quotas & Credits ───
  static const freeMonthlyQuota = 3;
  static const creditsPerBackgroundFast = 1;
  static const creditsPerBackgroundPro = 2;
  static const creditsPerBackgroundUltra = 3;
  static const creditsPerEnhance = 2;
  static const creditsPerConversational = 3;
  static const creditsPerShadow = 1;
  static const creditsPerRelight = 2;
  static const creditsPerColorize = 2;
  static const creditsPerInpaint = 3;
  static const creditsPerCompliance = 0;
  static const creditsPerExport = 0;
  static const freeHasWatermark = true;
  static const freeUsesPatchMatchOnly = true;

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
  static const fallbackPrices = {
    iapProMonthly: r'$4.99',
    iapProYearly: r'$29.99',
    iapCredits100: r'$4.99',
    iapCredits500: r'$19.99',
    iapCredits1200: r'$39.99',
    iapLifetime: r'$79.99',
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
  static const modelRealEsrganUrl =
      'https://huggingface.co/Toufikben/productchat-models/resolve/main/real_esrgan_x4.onnx';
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
  static const modelRealEsrganSha256 =
      '5c586662929cbc686c1a5c38d9c060dbdb4ea5863a1f7672b8c0761e6b89c033';
  static const modelBiRefNetSha256 =
      'd39b897ceb16ae654c1731f3dba0cf9b368d9cae74b5a57459b455cc8bfec402';

  /// Real checksum of `Xenova/modnet` `onnx/model.onnx` (25,888,640 B).
  static const modelModNetSha256 =
      '07c308cf0fc7e6e8b2065a12ed7fc07e1de8febb7dc7839d7b7f15dd66584df9';
  static const dreamLiteEnabled = false;

  // ─── Limits ───
  static const maxBatchImages = 100;
  static const maxHistoryItems = 100;
  static const maxReferralRewards = 50;
  static const referralCreditsPerInvite = 20;
  static const maxLayers = 10;
  static const maxUndoSteps = 30;
}
