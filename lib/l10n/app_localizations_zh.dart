// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => '对话式 AI 产品照片编辑';

  @override
  String get navHome => '首页';

  @override
  String get navChat => '聊天';

  @override
  String get navEditor => '编辑器';

  @override
  String get navBatch => '批量';

  @override
  String get navSettings => '设置';

  @override
  String get actionRemoveBg => '移除背景';

  @override
  String get actionEnhance => '增强';

  @override
  String get actionShadow => '阴影';

  @override
  String get actionRecipes => '配方';

  @override
  String get actionCheck => '检查';

  @override
  String get actionRelight => '调整光照';

  @override
  String get actionWhiteBalance => '白平衡';

  @override
  String get actionFaceBrighten => '提亮面部';

  @override
  String get actionInpaint => '移除对象';

  @override
  String get actionExport => '导出';

  @override
  String get actionPortraitBlur => '人像虚化';

  @override
  String get actionDeblur => '去模糊';

  @override
  String get actionLowLight => '弱光增强';

  @override
  String get actionUpscaleFaithful => '忠实放大';

  @override
  String get actionUpscaleCrisp => '锐利放大';

  @override
  String get actionModelPacks => '模型包';

  @override
  String get homePickHint => '选择一张照片，操作将直接应用到它。';

  @override
  String get homeWorking => '处理中…';

  @override
  String get homeWelcome => '欢迎';

  @override
  String get homeQuickActions => '快捷操作';

  @override
  String get homeRecent => '最近';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeRemoveBg => '移除背景';

  @override
  String get homeEnhance => '增强';

  @override
  String get homeShadow => '阴影';

  @override
  String get emptyChat => '上传产品照片开始编辑';

  @override
  String get emptyChatHint => '或直接输入您的命令';

  @override
  String get uploadImage => '上传图片';

  @override
  String get takePhoto => '拍照';

  @override
  String get fromGallery => '从相册选择';

  @override
  String get voiceInput => '语音输入';

  @override
  String get send => '发送';

  @override
  String get typeMessage => '输入您的命令...';

  @override
  String get chatStudioTitle => '聊天工作室';

  @override
  String get chatStudioWelcome => '欢迎！上传图片并输入您的命令。';

  @override
  String get chatStudioType => '输入您的命令...';

  @override
  String get processing => '处理中...';

  @override
  String get done => '完成！';

  @override
  String get success => '成功';

  @override
  String get error => '错误';

  @override
  String get loading => '加载中...';

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get confirm => '确认';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get ok => '确定';

  @override
  String get apply => '应用';

  @override
  String get clear => '清除';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get next => '下一步';

  @override
  String get skip => '跳过';

  @override
  String get start => '开始使用';

  @override
  String get outOfCredits => '积分不足。点击升级。';

  @override
  String get featureProOnly => '此功能需要 Pro。点击升级。';

  @override
  String get featureDisabled => '此功能正在开发中';

  @override
  String get modelNotReady => '模型未加载。请在设置中下载。';

  @override
  String get downloadModel => '下载模型';

  @override
  String get creditsRefunded => '积分已退还';

  @override
  String get voiceTitle => '语音命令';

  @override
  String get voiceStart => '开始聆听';

  @override
  String get voiceStop => '停止聆听';

  @override
  String get voiceSpeak => '说话';

  @override
  String get voiceStopSpeak => '停止说话';

  @override
  String get voiceListening => '聆听中...';

  @override
  String get voiceError => '语音错误';

  @override
  String get voiceSettings => '语音设置';

  @override
  String get voiceFeedback => '语音反馈';

  @override
  String get voiceLanguage => '语音语言';

  @override
  String get voiceSpeed => '语速';

  @override
  String get voicePitch => '音调';

  @override
  String get voicePresets => '语音预设';

  @override
  String get voiceSearch => '语音搜索';

  @override
  String get modelsTitle => 'AI 模型';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready/$total 已就绪';
  }

  @override
  String get modelsDownloadHint => '仅下载您需要的模型';

  @override
  String get modelsDownload => '下载';

  @override
  String get modelsCancel => '取消';

  @override
  String get modelsDelete => '删除';

  @override
  String get modelsReady => '就绪';

  @override
  String get modelsFailed => '失败';

  @override
  String get modelsDownloading => '下载中...';

  @override
  String get modelsVerifying => '验证中...';

  @override
  String get maskPainterTitle => '绘制蒙版';

  @override
  String get maskPainterApply => '应用';

  @override
  String get maskPainterClear => '清除';

  @override
  String get maskPainterUndo => '撤销';

  @override
  String get maskPainterBrushSize => '画笔大小';

  @override
  String get settingsAccount => '账户';

  @override
  String get settingsPro => '升级到 Pro';

  @override
  String get settingsProSub => '\$4.99/月起';

  @override
  String get settingsCredits => '购买积分';

  @override
  String get settingsCreditsSub => '为您的账户添加积分';

  @override
  String get settingsModels => 'AI 模型';

  @override
  String get settingsModelsSub => '下载/删除本地模型';

  @override
  String get settingsBrand => '品牌身份';

  @override
  String get settingsBrandColor => '品牌颜色';

  @override
  String get settingsBrandFont => '首选字体';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeAuto => '自动';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsSound => '音效';

  @override
  String get settingsHaptics => '触觉反馈';

  @override
  String get settingsGeneral => '通用';

  @override
  String get settingsClearCache => '清除缓存';

  @override
  String get settingsClearHistory => '清除历史记录';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsSupport => '支持';

  @override
  String get settingsFAQ => '常见问题';

  @override
  String get settingsContact => '联系我们';

  @override
  String get settingsRate => '评价应用';

  @override
  String get settingsShare => '分享应用';

  @override
  String get settingsPrivacy => '隐私政策';

  @override
  String get settingsTerms => '服务条款';

  @override
  String get settingsDeveloper => '开发者选项';

  @override
  String get settingsMarketplace => '市场整合';

  @override
  String get settingsFavorites => '收藏夹';

  @override
  String get settingsFeedback => '发送反馈';

  @override
  String get settingsUpdate => '检查更新';

  @override
  String get settingsAnalytics => '统计';

  @override
  String get settingsRoadmap => '路线图';

  @override
  String get billingTitle => '升级';

  @override
  String get billingUnlock => '解锁全部功能';

  @override
  String get billingSubtitle => '无限图片 • 所有模型 • 无水印';

  @override
  String get billingLifetime => '终身访问';

  @override
  String get billingLifetimeDesc => '一次性付款，永久拥有';

  @override
  String get billingMonthly => 'Pro 月度';

  @override
  String get billingYearly => 'Pro 年度';

  @override
  String get billingYearlySave => '节省 50%';

  @override
  String get billingCredits => '积分';

  @override
  String get billingRestore => '恢复购买';

  @override
  String get billingTrial => '免费试用 Pro 7 天';

  @override
  String get billingTrialSub => '无需信用卡';

  @override
  String get billingStart => '开始';

  @override
  String get billingPromoCode => '有促销代码吗？';

  @override
  String get billingSubscription => '订阅状态';

  @override
  String get billingPaymentHistory => '付款历史';

  @override
  String get billingNoPayments => '暂无付款记录';

  @override
  String get billingCancel => '取消订阅';

  @override
  String get batchTitle => '批量处理';

  @override
  String get batchSelect => '选择';

  @override
  String get batchProcess => '全部处理';

  @override
  String batchProgress(int done, int total) {
    return '已处理 $done/$total';
  }

  @override
  String get batchProOnly => '批量处理为 Pro 功能';

  @override
  String get complianceTitle => '合规检查';

  @override
  String get complianceSelectPlatform => '选择平台';

  @override
  String get complianceCheck => '检查';

  @override
  String compliancePassed(String platform) {
    return '已符合 $platform 要求';
  }

  @override
  String get complianceIssues => '发现问题';

  @override
  String get historyTitle => '历史记录';

  @override
  String get historyEmpty => '暂无历史记录';

  @override
  String get historyEmptySub => '您的编辑将显示在此处';

  @override
  String get brandTitle => '品牌身份';

  @override
  String get brandLogo => '您的徽标';

  @override
  String get brandColor => '品牌颜色';

  @override
  String get brandFont => '字体';

  @override
  String get brandTagline => '标语（可选）';

  @override
  String get brandWatermark => '显示水印';

  @override
  String get brandPreview => '预览';

  @override
  String get brandSave => '保存品牌';

  @override
  String get errorNetwork => '无网络连接';

  @override
  String get errorGeneric => '出错了';

  @override
  String get errorDecode => '图片解码失败';

  @override
  String get errorModelMissing => '模型未下载';

  @override
  String get errorPermissionDenied => '权限被拒绝';

  @override
  String get errorStorageFull => '存储空间已满';

  @override
  String get confirmDelete => '删除？';

  @override
  String get confirmDeleteMessage => '此操作无法撤销。';

  @override
  String get confirmClear => '清除？';

  @override
  String get confirmClearMessage => '所有项目将被移除。';

  @override
  String get actionText => '文字';

  @override
  String get actionLayers => '图层';

  @override
  String get actionStraighten => '拉直';

  @override
  String get actionFixAngle => '校正角度';

  @override
  String get actionQuality => '质量';

  @override
  String get actionAutoFrame => '自动构图';

  @override
  String get actionReadLabel => '读取标签';

  @override
  String get editorTitle => '编辑器';

  @override
  String get editorReset => '重置';

  @override
  String get editorDone => '完成';

  @override
  String get editorNoImage => '请先从聊天中上传图片';

  @override
  String get editorNoText => '这张照片中没有找到文字。';

  @override
  String get editorExportFailed => '导出失败，请重试。';

  @override
  String get editorExported => '已导出';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsTierLifetime => '永久版已激活';

  @override
  String get settingsTierPro => '专业版已激活';

  @override
  String get settingsTierFree => '免费版';

  @override
  String get settingsTierLifetimeSub => '永久本地授权。';

  @override
  String get settingsRestorePurchases => '恢复购买';

  @override
  String get settingsViewPlans => '查看专业版和永久版方案';

  @override
  String get settingsSubscriptionStatus => '订阅状态';

  @override
  String get settingsManagePlan => '管理你的方案';

  @override
  String get settingsPromoCode => '优惠码';

  @override
  String get settingsRedeemCode => '兑换代码';

  @override
  String get settingsLocalUsage => '本地使用统计';

  @override
  String get settingsInviteFriends => '邀请好友';

  @override
  String get settingsEarnCredits => '通过推荐赚取积分';

  @override
  String get settingsSeeUpcoming => '查看即将推出的功能';

  @override
  String get settingsBatchProcessing => '批量处理';

  @override
  String get settingsModelsAndCapabilities => '模型与能力';

  @override
  String get settingsPrivacyAndTerms => '隐私与条款';

  @override
  String get settingsReviewChecklist => '检查清单';

  @override
  String get settingsGettingStarted => '新手上路';

  @override
  String get settingsAboutSub => '版本、链接、积分';

  @override
  String get settingsGetLatest => '获取最新版本';

  @override
  String get settingsYourSavedImages => '你保存的图片';

  @override
  String get settingsHelpUsImprove => '帮助我们改进';

  @override
  String get settingsEditorPresets => '编辑器预设';

  @override
  String get settingsSaveCombinations => '保存操作组合';

  @override
  String get settingsMarketplaceSub => 'Shopify、WooCommerce';

  @override
  String get settingsVoiceAndAudio => '语音与音频';

  @override
  String get settingsVoiceSettings => '语音设置';

  @override
  String get settingsLanguageSpeedPitch => '语言、速度、音调';

  @override
  String get settingsVoicePresets => '语音预设';

  @override
  String get settingsSavedVoiceCommands => '已保存的语音指令';

  @override
  String get settingsVoiceSearch => '语音搜索';

  @override
  String get settingsSearchByVoice => '用语音搜索历史';

  @override
  String get settingsConfigureLocally => '本地配置';

  @override
  String get settingsProRequired => '需要专业版或永久版';

  @override
  String get settingsFullHistory => '完整的成功编辑记录';

  @override
  String get settingsLatestFive => '最近 5 次成功编辑';

  @override
  String get settingsUpTo100 => '最多 100 张图片';

  @override
  String get settingsManagedByPlay => '由 Google Play 管理';

  @override
  String get chatSelectImage => '选择商品图片';

  @override
  String get chatChangeImage => '更换图片';

  @override
  String get chatSmartSuggestions => '智能建议';

  @override
  String get chatProEnabled => '专业版已启用';

  @override
  String get chatProEnabledSub => '所有可用的本地操作均已启用。';

  @override
  String chatFreeSub(int count) {
    return '全部工具，每月 $count 张 • 水印';
  }

  @override
  String get chatRemoveBg => '移除背景';

  @override
  String get chatSmartProductPhoto => '智能商品图';

  @override
  String get chatOpenEditor => '打开编辑器';

  @override
  String get chatSelectToBegin => '选择商品图片开始';

  @override
  String get homeNoProjects => '还没有项目';

  @override
  String get homeCreateFirst => '创建你的第一张商品图';

  @override
  String get homeWelcomeBack => '欢迎';

  @override
  String get chatRemoveBgHint => '移除这张照片的背景';

  @override
  String get chatSmartPhotoHint => '在此设备上生成智能商品图';

  @override
  String get chatBgFailed => '移除背景失败。';

  @override
  String get chatSmartFailed => '智能商品图生成失败。';

  @override
  String get chatPickFailed => '无法打开这张图片。';

  @override
  String get suggestDarkTitle => '图片偏暗';

  @override
  String get suggestDarkBody => '亮度偏低，要提亮吗？';

  @override
  String get suggestBrightTitle => '图片过曝';

  @override
  String get suggestBrightBody => '太亮了，要压低高光吗？';

  @override
  String get suggestLowResTitle => '分辨率偏低';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height，要放大吗？';
  }

  @override
  String get suggestBusyBgTitle => '背景杂乱';

  @override
  String get suggestBusyBgBody => '要移除背景让画面更干净吗？';

  @override
  String get suggestFlatBgTitle => '背景单一';

  @override
  String get suggestFlatBgBody => '这张照片可以干净地抠图';

  @override
  String get suggestNoShadowTitle => '没有阴影';

  @override
  String get suggestNoShadowBody => '要加一层真实阴影增加立体感吗？';

  @override
  String get suggestSmallTitle => '商品显得偏小';

  @override
  String suggestSmallBody(String percent) {
    return '商品只占画面的 $percent%，要拉近裁切吗？';
  }

  @override
  String get suggestAspectTitle => '不是正方形';

  @override
  String get suggestAspectBody => '电商平台更偏好 1:1 方图';

  @override
  String get splashTagline => '设备端 AI，专为商品图';

  @override
  String get batchUnderDevelopment => '批量处理暂不可用';

  @override
  String get batchEnabled => '批量已启用';

  @override
  String get batchRequiresPro => '批量处理需要专业版或终身版';

  @override
  String get batchUpTo100 => '每次最多处理 100 张。';

  @override
  String get batchChooseOperation => '选择处理方式';

  @override
  String get batchSameOperation => '所有选中的图片都会执行同一种本地处理。';

  @override
  String get batchSelectImages => '选择图片';

  @override
  String batchRetryFailed(int count) {
    return '重试失败项（$count）';
  }

  @override
  String get batchRetryItem => '重试这张图片';

  @override
  String get batchPause => '暂停';

  @override
  String get batchResume => '继续';

  @override
  String get batchAddShadow => '添加阴影';

  @override
  String get paywallTitle => '解锁 ProductChat Studio';

  @override
  String get paywallAvailableCredits => '可用额度';

  @override
  String get paywallFreeMonthly => '每月免费张数';

  @override
  String get paywallFreeAnyTool => '全部工具，含水印';

  @override
  String get paywallTrialTitle => '免费试用专业版 7 天';

  @override
  String get paywallTrialSub => '无需信用卡';

  @override
  String get paywallStart => '开始';

  @override
  String get paywallHavePromo => '有优惠码吗？';

  @override
  String get paywallSectionLifetime => '终身版';

  @override
  String get paywallSectionSubscriptions => '订阅';

  @override
  String get paywallSectionCredits => '额度';

  @override
  String get paywallNotConfigured => '商品暂未在 Google Play 上架。';

  @override
  String get paywallRetryPlay => '重试 Google Play 连接';

  @override
  String get paywallFinePrint =>
      'Google Play 价格在可获取时显示。待处理、失败或已恢复的消耗型购买不会增加额度。专业版访问需要经过验证的购买凭证。';

  @override
  String get paywallLifetimeTitle => '终身专业版';

  @override
  String get paywallLifetimeSub => '永久使用全部专业版功能';

  @override
  String paywallSubTitle(String name) {
    return '$name — 专业版订阅';
  }

  @override
  String get paywallSubSub => '专业版权限；单独验证';

  @override
  String paywallCreditsCount(int count) {
    return '$count 额度';
  }

  @override
  String get modelsPrivacy => '所有处理都在本机运行，不会上传任何内容。';

  @override
  String get modelsAllOffline => '全部功能均可离线使用';

  @override
  String modelsMbLeft(int mb) {
    return '还需下载 $mb MB · 下载一次后即可离线使用';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count 项功能 · $mb MB';
  }

  @override
  String get modelsInstalled => '已安装';

  @override
  String get modelsInstalling => '正在安装…';

  @override
  String modelsInstallMb(int mb) {
    return '安装 $mb MB';
  }

  @override
  String get modelsRetry => '重试';

  @override
  String get modelsInstall => '安装';

  @override
  String modelsRemoveHint(String name) {
    return '移除 $name';
  }

  @override
  String get modelsDownloadFailed => '下载失败';

  @override
  String get modelsCorrupt => '下载文件已损坏，请点安装重试。';

  @override
  String get modelsDownloadFailedHint => '下载失败，请检查网络后重试。';

  @override
  String get modelsPackCutClean => '去除背景、擦除物体、点按选中商品';

  @override
  String get modelsPackLightDepth => '真实景深、落地阴影、棚拍布光、质量评分';

  @override
  String get modelsPackDetail => '忠实放大、细节修复、降噪';

  @override
  String get modelsPackText => '读取标签、擦除印刷文字、分离人物与商品';

  @override
  String get modelsPackNameCutClean => '抠图与清理';

  @override
  String get modelsPackNameLightDepth => '光影与立体';

  @override
  String get modelsPackNameDetail => '细节与清晰度';

  @override
  String get modelsPackNameText => '文字与识别';

  @override
  String errModelMissingPack(String pack) {
    return '还需再下载一次 — 设置 → 模型包中的「$pack」。';
  }

  @override
  String get errModelMissingGeneric => '此工具需要模型包。请打开 设置 → 模型包。';

  @override
  String get errShadow => '无法为这张图片添加阴影。';

  @override
  String get errRelight => '无法更改这张图片的光线。';

  @override
  String get errPortraitBlur => '无法应用背景虚化。';

  @override
  String get errRestore => '无法修复这张图片。';

  @override
  String get errUpscale => '无法放大这张图片。';

  @override
  String get errInference => '模型无法处理这张图片。';

  @override
  String get errInpaint => '无法填充擦除的区域。';

  @override
  String get errDepth => '无法读取这张图片的景深。';

  @override
  String get errOutputInvalid => '结果为空，请重试。';

  @override
  String get errOutputUnreadable => '无法打开结果，请重试。';

  @override
  String get errRestoreOutputUnreadable => '无法打开修复后的图片。';

  @override
  String get errDecode => '无法打开这种图片格式。';

  @override
  String get errEncode => '无法保存结果。';

  @override
  String get errNoStraightLines => '这张图片没有可对齐的清晰直边。请换一张有桌子、墙壁或纸张边缘的图片。';

  @override
  String get errAlreadyLevel => '这张图片已经是正的。';

  @override
  String get errNoQuadrilateral => '未能找到四个角。请把整张纸或整个盒子拍进画面后重试。';

  @override
  String get errSaliencyFailed => '无法判断这张图片的主体位置。';

  @override
  String get errSaliencyUnreadable => '无法读取主体位置，请重试。';

  @override
  String get errNoSalientRegion => '这张图片没有突出的主体。请换一张主体清晰的图片。';

  @override
  String get errNoColorCast => '这张图片的颜色看起来已经正常，因此没有做任何更改。';

  @override
  String get errNoFaceFound => '这张图片中没有找到人脸。此工具适用于人物照片。';

  @override
  String get errFaceFailed => '无法提亮这张图片中的面部。';

  @override
  String get errOutOfMemory => '这张图片对这台设备来说太大。请换一张小一些的。';

  @override
  String get errDelegate => '这台设备无法运行该模型。换一张小一些的图片也许可以。';

  @override
  String get errPermission => '应用需要权限才能打开此文件。';

  @override
  String get errNoSpace => '没有可用空间来保存结果。';

  @override
  String get errFileGone => '那张图片已不可用，请重新选择。';

  @override
  String get errFallback => '没有成功。';

  @override
  String get errGatePro => '此工具需要专业版。点按徽章升级。';

  @override
  String errGateQuota(int count) {
    return '本月 $count 张免费图片已用完。升级专业版以继续编辑。';
  }

  @override
  String get errGateCredits => '此工具所需额度不足。请打开额度页面。';

  @override
  String get errWatermark => '无法添加免费水印，因此没有保存。';

  @override
  String get errCreditsMoved => '编辑完成前额度已发生变化。请重试。';

  @override
  String get errQuotaRace => '编辑完成前免费张数已用完。请升级专业版。';

  @override
  String get chatHistoryTitle => '聊天记录';

  @override
  String get chatHistoryClearTitle => '清除记录？';

  @override
  String get chatHistoryClearBody => '此操作无法撤销';

  @override
  String get chatHistoryEmptyTitle => '还没有记录';

  @override
  String get chatHistoryEmptySub => '你的编辑会显示在这里';

  @override
  String get historyOpRemoveBg => '已去除背景';

  @override
  String get historyOpEnhance => '已优化';

  @override
  String get historyOpShadow => '已添加阴影';

  @override
  String get historyOpRelight => '已更改光线';

  @override
  String get historyOpWhiteBalance => '已校正白平衡';

  @override
  String get historyOpInpaint => '已擦除物体';

  @override
  String get historyOpDeblur => '已锐化';

  @override
  String get historyOpLowLight => '已提亮';

  @override
  String get historyOpUpscale => '已放大';

  @override
  String get historyOpPortraitBlur => '已虚化背景';

  @override
  String get historyOpFaceBrighten => '已提亮面部';

  @override
  String get historyOpStraighten => '已校正角度';

  @override
  String get historyOpPerspectiveFix => '已校正透视';

  @override
  String get historyOpAiEdit => 'AI 编辑';

  @override
  String get timeJustNow => '刚刚';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get smartAnalysisTitle => '智能分析';

  @override
  String get ratingTitle => '喜欢 ProductChat 吗？';

  @override
  String get ratingRateNow => '立即评分';

  @override
  String get errorBoundaryTitle => '出了点问题';

  @override
  String get errorBoundaryBody => '我们已记录该错误。你可以重试或重启应用。';

  @override
  String get betaGotIt => '知道了';

  @override
  String get later => '稍后';

  @override
  String get ratingBody => '你的评分能帮助我们改进，并触达更多卖家。';

  @override
  String get errorDetails => '错误详情';

  @override
  String get debugDetails => '详情';

  @override
  String get errorUnknown => '未知';

  @override
  String get errorNoStack => '没有堆栈跟踪';

  @override
  String get betaBadge => '测试版';

  @override
  String get soonBadge => '即将';

  @override
  String get betaFeatureTitle => '测试版功能';

  @override
  String get betaFeatureBody => '此功能处于测试阶段。你的反馈能帮助我们改进。';

  @override
  String get betaMiGan => '首次使用需下载约 30MB 的模型';

  @override
  String get betaRealEsrgan => '首次使用需下载约 67MB 的模型';

  @override
  String get betaBatch => '测试版：建议每批不超过 50 张';

  @override
  String get betaBrand => '测试版 — 你的反馈能帮助我们改进';

  @override
  String get betaRecipes => '一键配方 — 测试版质量';

  @override
  String get betaRelight => '高级打光 — 欢迎反馈';

  @override
  String get subTitle => '订阅';

  @override
  String get subLifetimePro => '永久 Pro';

  @override
  String get subProActive => 'Pro 已启用';

  @override
  String get subFreeTrial => '免费试用';

  @override
  String get subFreeTier => '免费版';

  @override
  String get subForeverYours => '永久属于你';

  @override
  String subRenewsIn(int count) {
    return '$count 天后续订';
  }

  @override
  String subDaysRemaining(int count) {
    return '剩余 $count 天';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '本月 $total 张免费图片中剩余 $remaining 张';
  }

  @override
  String get subFreeQuota => '免费额度';

  @override
  String get subUsed => '已用';

  @override
  String get subRemaining => '剩余';

  @override
  String get subNextReset => '下次重置';

  @override
  String get subCreditsBalance => '积分余额';

  @override
  String subCreditsCount(int count) {
    return '$count 积分';
  }

  @override
  String get subBuyMore => '购买更多';

  @override
  String get subUpgradeToPro => '升级到 Pro';

  @override
  String get subPaymentHistory => '付款记录';

  @override
  String get subNoPayments => '还没有付款';

  @override
  String get subManage => '管理';

  @override
  String get subRestorePurchases => '恢复购买';

  @override
  String get subPurchasesRestored => '已恢复购买';

  @override
  String get subRefundPolicy => '退款政策';

  @override
  String get subCancelSubscription => '取消订阅';

  @override
  String get subCancelTitle => '要取消订阅吗？';

  @override
  String get subCancelBody =>
      '要取消订阅，请前往应用商店的设置：\n\n• Google Play：订阅\n• App Store：订阅';

  @override
  String get promoTitle => '优惠码';

  @override
  String get promoHeading => '有优惠码吗？';

  @override
  String get promoSubheading => '在下方输入即可解锁奖励';

  @override
  String get promoRedeem => '兑换';

  @override
  String get promoDebugExamples => '示例代码（仅限调试版本）：';

  @override
  String promoCreditsAdded(int count) {
    return '已添加 $count 积分';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro 已激活 $count 天';
  }

  @override
  String promoDiscountApplied(int count) {
    return '已应用 $count% 折扣';
  }

  @override
  String get promoApplied => '已应用代码';

  @override
  String get promoEnterCode => '请输入代码';

  @override
  String get promoAlreadyUsed => '该代码已被使用';

  @override
  String get promoInvalid => '代码无效';

  @override
  String get promoExpired => '代码已过期';

  @override
  String get refundTitle => '退款政策';

  @override
  String get refundUpdated => '最后更新：2026 年 9 月 15 日';

  @override
  String get refundPrecedence => '本译文仅为方便阅读而提供。如与英文版本有出入，以英文版本为准。';

  @override
  String get refundS1Title => '1. 概述';

  @override
  String get refundS1Body =>
      '我们希望你对 ProductChat Studio 完全满意。如果不满意，本政策说明了你可以选择的处理方式。';

  @override
  String get refundS2Title => '2. 订阅';

  @override
  String get refundS2Body =>
      '订阅由 Google Play 或 App Store 管理。\n\n订阅退款：\n• 48 小时内：请直接联系应用商店\n• 48 小时后：是否退款由商店决定\n• 取消：在计费周期结束前仍可继续使用 Pro';

  @override
  String get refundS3Title => '3. 积分';

  @override
  String get refundS3Body =>
      '积分在首次使用时扣除。\n\n可退款：\n• 购买后 14 天内未使用的积分\n• 全额退款，扣除支付处理费\n\n不可退款：\n• 已用于操作的积分\n• 购买 14 天后的积分';

  @override
  String get refundS4Title => '4. 永久购买';

  @override
  String get refundS4Body =>
      '未使用的永久购买可在 14 天内退款。\n\n超过 14 天后，仅在以下情况退款：\n• 导致无法使用的技术故障\n• 误重复购买\n• 经核实的未授权交易';

  @override
  String get refundS5Title => '5. 拒付政策';

  @override
  String get refundS5Body =>
      '如果你向银行发起拒付（争议）：\n• 你的 Pro 访问权限将立即暂停\n• 你的账户将被标记\n• 剩余积分可能被作废\n• 需要重新购买才能恢复访问\n\n我们建议你先通过 support@productchat.app 联系我们';

  @override
  String get refundS6Title => '6. 免费试用';

  @override
  String get refundS6Body =>
      '7 天免费试用每位用户仅限一次。\n\n试用：\n• 提供完整的 Pro 访问权限\n• 如果你不订阅，将转为免费版（不收费）\n• 无法在同一账户上重复使用';

  @override
  String get refundS7Title => '7. 联系方式';

  @override
  String get refundS7Body =>
      '退款申请：\n邮箱：refunds@productchat.app\n回复时间：48 小时内\n\n请附上：\n• 你的订单号\n• 退款原因\n• 如适用，请附截图';

  @override
  String get onboardTitle => '开始使用';

  @override
  String get onboardHeading => '在你的设备上制作更好的商品照片';

  @override
  String get onboardBody => '选择一张图片，去除背景或改善光线，并在导出前检查每一个结果。本地操作不会上传你的图片。';

  @override
  String get onboardStart => '开始编辑';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version（$build）';
  }

  @override
  String get aboutWebsite => '网站';

  @override
  String get aboutContact => '联系方式';

  @override
  String get aboutPrivacy => '隐私政策';

  @override
  String get aboutTerms => '服务条款';

  @override
  String get aboutOpenSource => '开源';

  @override
  String get aboutModelLicenses => '模型许可';

  @override
  String get aboutView => '查看';

  @override
  String get aboutMadeWith => '由 ProductChat 团队用心制作';

  @override
  String get routePageNotFound => '找不到页面';

  @override
  String get routeGoHome => '返回首页';

  @override
  String get routeUnableToOpen => '无法打开';

  @override
  String get routeImageRequired => '需要一张图片。';

  @override
  String get routeComparisonRequired => '对比需要两张图片。';

  @override
  String get historyClearTooltip => '清除历史';

  @override
  String get historyEmptyEdits => '还没有成功的编辑。';

  @override
  String get historyDeleteTooltip => '删除历史项';

  @override
  String historyFreeLimit(int count) {
    return '免费版显示最近 $count 次成功的编辑。Pro 和永久版可解锁完整历史。';
  }

  @override
  String get timelineTitle => '时间线';

  @override
  String get timelineAll => '全部';

  @override
  String get timelineEmptyTitle => '还没有活动';

  @override
  String get timelineEmptySub => '你的编辑将按时间顺序显示在这里';

  @override
  String get timelineToday => '今天';

  @override
  String get timelineYesterday => '昨天';

  @override
  String get timelineUnknownDate => '日期未知';

  @override
  String get recipesTitle => '配方';

  @override
  String get recipeCleanTitle => '干净背景';

  @override
  String get recipeCleanBody => '在设备上去除背景，然后检查透明结果。';

  @override
  String get recipeShadowTitle => '商品阴影';

  @override
  String get recipeShadowBody => '用根据商品自身深度生成的阴影把它放到地面上。需要 Pro 或永久版。';

  @override
  String get recipeExportTitle => '准备导出';

  @override
  String get recipeExportBody => '检查编辑结果后选择输出格式和尺寸。';

  @override
  String get presetsTitle => '编辑器预设';

  @override
  String get presetsEmptyTitle => '还没有预设';

  @override
  String get presetsEmptySub => '保存你常用的操作组合';

  @override
  String get presetsNew => '新建预设';

  @override
  String get presetsNameHint => '预设名称';

  @override
  String presetsCount(int count) {
    return '$count 个操作';
  }

  @override
  String get brandPrimaryColor => '主色';

  @override
  String get brandSecondaryColor => '辅色';

  @override
  String get brandSaved => '品牌已保存';

  @override
  String get brandUpload => '上传';

  @override
  String get complianceReviewTitle => '检查清单';

  @override
  String get complianceGuidelinesOnly => '仅供参考 — 并非法律认证';

  @override
  String get complianceReviewBeforeUse => '商业使用前请检查';

  @override
  String get complianceItemOwnership => '确认你拥有原图或有权编辑它。';

  @override
  String get complianceItemEdges => '检查边缘、文字、标志和生成的阴影。';

  @override
  String get complianceItemLicence => '确认所选模型和输出在你的使用范围内被允许。';

  @override
  String get complianceDisclaimer => '本清单仅供参考，不构成法律意见。应用不认证权利、许可或法规合规性。';

  @override
  String get analyticsTitle => '统计';

  @override
  String get analyticsTotalEvents => '事件总数';

  @override
  String get analyticsEventTypes => '事件类型';

  @override
  String get analyticsTopEvents => '高频事件';

  @override
  String get analyticsEmptyTitle => '还没有事件';

  @override
  String get analyticsEmptySub => '使用统计将显示在这里';

  @override
  String get roadmapTitle => '产品路线图';

  @override
  String get roadmapComingSoon => '即将推出';

  @override
  String get roadmapComingSoonSub => '我们正在为后续版本开发的功能';

  @override
  String roadmapPhase(int count) {
    return '第 $count 阶段';
  }

  @override
  String get roadmapPlanned => '计划中';

  @override
  String get roadmapVirtualModelsTitle => 'AI 虚拟模特';

  @override
  String get roadmapVirtualModelsBody => '用人像生成模型替换假人模特';

  @override
  String get roadmapImageToVideoTitle => '图片转视频';

  @override
  String get roadmapImageToVideoBody => '把商品照片变成短视频';

  @override
  String get roadmapColorChangeTitle => '更换商品颜色';

  @override
  String get roadmapColorChangeBody => '无需重新拍摄即可更换商品颜色';

  @override
  String get roadmapLifestyleTitle => '生活场景';

  @override
  String get roadmapLifestyleBody => '把商品放在木桌、大理石等材质上';

  @override
  String get roadmapAbTestingTitle => 'A/B 测试';

  @override
  String get roadmapAbTestingBody => '对比两张图片，挑出更好的那张';

  @override
  String get roadmapCompetitorTitle => '竞品分析';

  @override
  String get roadmapCompetitorBody => '看看你的图片与竞品的差距';

  @override
  String get roadmap3dTitle => '3D 商品展示';

  @override
  String get roadmap3dBody => '把照片转成 3D 模型';

  @override
  String get roadmapArTitle => 'AR 预览';

  @override
  String get roadmapArBody => '在真实空间里预览商品';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => '连接 Shopify 或 WooCommerce';

  @override
  String get roadmapCloudTitle => '云端同步';

  @override
  String get roadmapCloudBody => '在你的设备之间同步';

  @override
  String get voiceSearchHint => '搜索...例如\"今天的背景\"';

  @override
  String voiceListeningWith(String text) {
    return '正在聆听：\"$text\"';
  }

  @override
  String get voiceNoResults => '没有结果 — 试试其他搜索词';

  @override
  String get aiDescriptionTitle => 'AI 描述';

  @override
  String aiDescriptionError(String message) {
    return '错误：$message';
  }

  @override
  String get aiDescTitleLabel => '标题';

  @override
  String get aiDescBodyLabel => '描述';

  @override
  String get aiDescTagsLabel => '标签';

  @override
  String get aiDescSwitchToEnglish => '切换到英语';

  @override
  String get aiDescSwitchToArabic => '切换到阿拉伯语';

  @override
  String get copied => '已复制';

  @override
  String get favoritesTitle => '收藏';

  @override
  String get favoritesEmptyTitle => '还没有收藏';

  @override
  String get favoritesEmptySub => '点按爱心图标保存你最好的图片';

  @override
  String get voicePresetsEmptyTitle => '还没有预设';

  @override
  String get voicePresetsEmptySub => '保存你常用的语音指令';

  @override
  String get voicePresetsLoadDefaults => '加载默认值';

  @override
  String get voicePresetNew => '新建语音预设';

  @override
  String get voicePresetPhrase => '语音短语';

  @override
  String get voicePresetPhraseHint => '移除背景';

  @override
  String get voicePresetOperation => '操作';

  @override
  String get voiceFeedbackSub => '用语音确认操作';

  @override
  String get voiceAutoSpeak => '自动朗读结果';

  @override
  String get voiceAutoSpeakSub => '大声朗读结果';

  @override
  String get voiceWakeWord => '唤醒词';

  @override
  String get voiceWakeWordSub => '即将推出';

  @override
  String get voiceSectionFeatures => '功能';

  @override
  String get voiceSectionLanguage => '语言';

  @override
  String get voiceSectionSpeech => '语音';

  @override
  String get voiceSectionTest => '测试';

  @override
  String get voiceSectionAvailable => '可用语音';

  @override
  String get voiceTestText => '测试文本';

  @override
  String get voiceTestHint => '输入要朗读的内容';

  @override
  String get tipsTitle => '技巧与提示';

  @override
  String get tipsGetStarted => '开始体验';

  @override
  String get tipsChatTitle => '和你的图片对话';

  @override
  String get tipsChatBody => '输入\"移除背景\"或\"添加阴影\"，剩下的交给 AI。';

  @override
  String get tipsAnalysisTitle => '让 AI 给出改进建议';

  @override
  String get tipsAnalysisBody => '上传图片，自动分析并给出最多 5 条建议。';

  @override
  String get tipsVoiceTitle => '使用语音指令';

  @override
  String get tipsVoiceBody => '点按麦克风，用 17 种语言说出指令。';

  @override
  String get tipsBatchTitle => '一次处理 100 张图片';

  @override
  String get tipsBatchBody => '自动移除背景，一次处理多张图片。';

  @override
  String get tipsBrandTitle => '保存你的品牌';

  @override
  String get tipsBrandBody => '把标志、颜色和字体应用到每次导出。';

  @override
  String get tipsComplianceTitle => '检查电商平台要求';

  @override
  String get tipsComplianceBody => '对照 Amazon、Etsy 和 Shopify 的要求检查图片。';

  @override
  String get tipsModelsTitle => '下载 AI 模型';

  @override
  String get tipsModelsBody => '安装你需要的模型包，从移除背景到文字识别。';

  @override
  String get tipsPrivacyTitle => '你的照片保持私密';

  @override
  String get tipsPrivacyBody => '所有处理都在你的设备上完成，不会上传任何内容。';

  @override
  String get supportTitle => '支持';

  @override
  String get supportBeforeTitle => '联系支持之前';

  @override
  String get supportBeforeBody =>
      '记录应用版本、Android 版本、设备型号、执行的操作，以及用更小的图片是否仍会重现问题。';

  @override
  String get supportPrivacyTitle => '隐私说明';

  @override
  String get supportPrivacyBody => '在评估隐私影响之前，请勿在支持请求中发送商品图片或购买令牌。';

  @override
  String get faqTitle => '常见问题';

  @override
  String get faqWhereTitle => '图片在哪里处理？';

  @override
  String get faqWhereBody => '本地编辑操作在设备上运行。本地处理流程不会上传图片。';

  @override
  String get faqFreeTitle => '免费版包含什么？';

  @override
  String faqFreeBody(int count) {
    return '免费版包含除两个 Pro 专属工具外的所有工具，每 UTC 月 $count 张，带水印。';
  }

  @override
  String get faqRestoreTitle => '\"恢复购买\"有什么作用？';

  @override
  String get faqRestoreBody =>
      '\"恢复购买\"会请求 Google Play 重新发送符合条件的订阅或永久购买事件。消耗型积分不会恢复。';

  @override
  String get legalTitle => '隐私与条款';

  @override
  String get legalPrivacyPolicy => '隐私政策';

  @override
  String get legalPrivacyBody =>
      '使用本地 AI 功能时，ProductChat Studio 会在设备本身上处理你选择的商品图片。本地编辑流程不会上传图片。模型下载使用已配置的模型仓库。';

  @override
  String legalPublicPolicy(String url) {
    return '公开政策：$url';
  }

  @override
  String get legalTerms => '使用条款';

  @override
  String get legalTermsBody =>
      '你对自己编辑和导出的图片负责。AI 结果只是编辑辅助，商业使用前应自行检查。启用购买后将适用结算与商店条款。';

  @override
  String get legalRetentionTitle => '数据保留';

  @override
  String get legalRetentionBody =>
      '除非你明确分享或导出，所选图片和本地 AI 输出都留在设备上。持久设置和有上限的本地历史记录以带版本的元数据存储在设备上。删除某条历史记录时，若文件仍在，其记录的输出也会被删除；清空历史记录会移除记录的输出。操作系统也可能删除缓存文件。';

  @override
  String get legalOpenPolicy => '打开公开隐私政策';

  @override
  String get updateTitle => '检查更新';

  @override
  String get updateChecking => '正在检查更新...';

  @override
  String get updateAvailable => '有可用更新！';

  @override
  String get updateUpToDate => '已是最新版本';

  @override
  String updateAvailableBody(String latest, String current) {
    return '版本 $latest 可用。当前：$current';
  }

  @override
  String updateCurrentVersion(String current) {
    return '当前版本：$current';
  }

  @override
  String get updateNow => '立即更新';

  @override
  String get updateCheckAgain => '重新检查';

  @override
  String get feedbackTitle => '发送反馈';

  @override
  String get feedbackIntro => '你的反馈能帮助我们改进';

  @override
  String get feedbackCategory => '类别';

  @override
  String get feedbackBug => '错误报告';

  @override
  String get feedbackSuggestion => '功能建议';

  @override
  String get feedbackUi => '界面体验反馈';

  @override
  String get feedbackPerformance => '性能问题';

  @override
  String get feedbackOther => '其他';

  @override
  String get feedbackRate => '为你的体验评分';

  @override
  String get feedbackMessage => '你的留言';

  @override
  String get feedbackMessageHint => '详细描述你的反馈...';

  @override
  String get feedbackEmail => '邮箱（可选）';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackSubmit => '提交';

  @override
  String get feedbackEmptyMessage => '请填写你的反馈';

  @override
  String get feedbackThanks => '感谢你的反馈！';

  @override
  String get referralTitle => '邀请好友';

  @override
  String get referralYourCode => '你的专属邀请码';

  @override
  String get referralShare => '分享';

  @override
  String referralSuccesses(int count) {
    return '成功邀请：$count';
  }

  @override
  String get referralApply => '应用';

  @override
  String referralShareMessage(String link) {
    return '试试 ProductChat Studio！$link';
  }

  @override
  String get marketplaceTitle => '电商平台集成';

  @override
  String get marketplaceStoreUrl => '店铺网址';

  @override
  String get marketplaceAccessToken => '访问令牌';

  @override
  String get marketplaceConsumerKey => '消费者密钥';

  @override
  String get marketplaceConsumerSecret => '消费者密钥密文';

  @override
  String get marketplaceConnect => '连接';

  @override
  String get marketplaceDisconnect => '断开';

  @override
  String marketplaceConnected(String name) {
    return '$name 已连接';
  }

  @override
  String referralStatusSuccess(int count) {
    return '邀请码已应用，已增加 $count 积分。';
  }

  @override
  String get referralStatusInvalid => '该邀请码无效。';

  @override
  String get referralStatusAlreadyUsed => '你已使用过该邀请码。';

  @override
  String get referralStatusOwnCode => '这是你自己的邀请码。';

  @override
  String get referralStatusLimitReached => '你已达到邀请上限。';

  @override
  String get marketplaceConnectedState => '已连接';

  @override
  String get marketplaceNotConnected => '未连接';

  @override
  String get marketplaceNote => '说明';

  @override
  String get marketplaceNoteBody => '连接后可直接从编辑器上传图片。所有凭据仅保存在你的设备本地。';

  @override
  String get marketplaceSave => '保存';

  @override
  String get permPhotoTitle => '照片访问权限';

  @override
  String get permPhotoBody =>
      'ProductChat Studio 需要访问你的照片，以便你选择要编辑的商品图片。你可以稍后在 Android 设置中更改此权限。';

  @override
  String get permNotNow => '以后再说';

  @override
  String get permContinue => '继续';

  @override
  String get permDisabledTitle => '照片访问权限已关闭';

  @override
  String get permDisabledBody => '请在 Android 设置中启用照片权限，以选择商品图片。';

  @override
  String get permOpenSettings => '打开设置';

  @override
  String get smartStepRemoveBg => '正在移除背景';

  @override
  String get smartStepReplaceBg => '正在替换背景';

  @override
  String get smartStepInpaint => '正在填充蒙版区域';

  @override
  String get smartStepRelight => '正在校正光照';

  @override
  String get smartStepShadow => '正在生成商品阴影';

  @override
  String get smartStepCrop => '正在调整商品构图';

  @override
  String get smartStepEnhance => '正在增强细节';

  @override
  String get smartStepFidelity => '正在检查商品是否保持原样';

  @override
  String get smartStepCompliance => '正在检查电商平台要求';

  @override
  String get smartStepExport => '正在导出结果';

  @override
  String get smartErrCancelled => '处理已取消。';

  @override
  String get smartErrNoInput => '无法打开该图片，请重新选择。';

  @override
  String get smartErrAnalysis => '无法分析该图片。';

  @override
  String get smartErrFidelity => '结果对商品的改动过大，因此没有保存。请尝试更小的编辑。';

  @override
  String get smartErrExport => '导出没有生成文件。';

  @override
  String smartErrStep(String step) {
    return '处理中的某个步骤失败：$step';
  }

  @override
  String fidelityColor(int percent) {
    return '颜色变化了 $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return '商品轮廓变化了 $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return '商品比例变化了 $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return '边缘细节变化了 $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return '光照变化了 $percent%';
  }

  @override
  String get fidelityDecode => '无法读取编辑后的图片。';

  @override
  String get fidelityFailed => '无法执行商品检查。';

  @override
  String get fidelityOk => '商品看起来没有改变。';

  @override
  String get fidelityChangedTitle => '编辑改变了商品';

  @override
  String get complianceIssueDecode => '无法读取该图片。';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return '当前 $width×$height，至少需要 ${minSize}px。';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return '建议 ${recommended}px。';
  }

  @override
  String get complianceIssueNotSquare => '建议使用正方形（1:1）图片。';

  @override
  String get complianceIssueBgNotWhite => '背景不是纯白色（255,255,255）。';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return '商品占 $percent%。Amazon 要求 $required% 以上。';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return '文件为 $mb MB，建议小于 $limit MB。';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return '需要 $expected，实际为 $got。';
  }

  @override
  String get complianceIssueTransparentBg => 'PNG 包含透明区域，白色背景不允许这样。';

  @override
  String complianceFixResize(int size) {
    return '调整为 $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return '放大到 $size×$size';
  }

  @override
  String get complianceFixCropSquare => '裁剪为正方形';

  @override
  String get complianceFixReplaceBg => '移除或替换背景';

  @override
  String get complianceFixCropCloser => '裁剪更近或放大商品';

  @override
  String get complianceFixCompress => '压缩图片';

  @override
  String complianceFixReformat(String format) {
    return '导出为 $format';
  }

  @override
  String get complianceFixFlattenWhite => '合成到白色背景上';

  @override
  String get fidelityTitle => '商品检查';

  @override
  String get fidelityShowDetails => '显示详情';

  @override
  String complianceNeedsWork(String platform) {
    return '有需要为 $platform 修正的地方';
  }

  @override
  String get compareTitle => '对比';

  @override
  String get filtersTitle => '滤镜';

  @override
  String get filtersIntensity => '强度';

  @override
  String get actionRemoveText => '擦除文字';

  @override
  String get actionSearchableExport => '可搜索图片';

  @override
  String get homeSectionClean => '抠图与清理';

  @override
  String get homeSectionLight => '光线与外形';

  @override
  String get homeSectionDetail => '细节与清晰度';

  @override
  String get homeSectionText => '文字与检查';

  @override
  String get actionPortraitCutout => '抠出人物';

  @override
  String get actionBeautyLight => '面部补光';

  @override
  String get actionTapToSelect => '点按选择';

  @override
  String get tapToSelectHint => '点按要保留的对象。只有您触碰的部分会被抠出。';

  @override
  String get actionReplaceBg => '更换背景';

  @override
  String get backdropWhite => '白色';

  @override
  String get backdropLightGrey => '浅灰色';

  @override
  String get backdropWarmGrey => '暖灰色';

  @override
  String get backdropCream => '米色';

  @override
  String get backdropCharcoal => '炭灰色';

  @override
  String get backdropContactShadow => '接触阴影';

  @override
  String get backdropContactShadowHint => '让商品看起来立在平面上';

  @override
  String get actionPublish => '准备发布';

  @override
  String get publishChoosePlatform => '你要发布到哪个平台？';

  @override
  String get publishPrepare => '处理图片';

  @override
  String get publishWorking => '正在处理…';

  @override
  String publishRuleSize(int size) {
    return '长边至少 ${size}px';
  }

  @override
  String get publishRuleSquare => '建议正方形（1:1）';

  @override
  String get publishRuleAnyShape => '不限形状';

  @override
  String publishRuleBackground(String hex) {
    return '背景 $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return '小于 $limit MB';
  }

  @override
  String get publishOpenInEditor => '在编辑器中打开';

  @override
  String get actionExtend => '扩展画布';

  @override
  String get extendSquare => '正方形';

  @override
  String get extendPortrait45 => '竖版 4:5';

  @override
  String get extendStory => '故事 9:16';

  @override
  String get extendWide => '宽版 16:9';

  @override
  String get extendChooseShape => '选择你需要的比例';

  @override
  String extendGenerated(int percent) {
    return '结果中 $percent% 为生成内容';
  }

  @override
  String get extendAlreadyThisShape => '这张照片已经是这个比例';

  @override
  String extendSize(int width, int height) {
    return '结果：$width × $height';
  }

  @override
  String get obSkip => '跳过';

  @override
  String get obNext => '下一步';

  @override
  String get obBack => '返回';

  @override
  String get obStart => '开始';

  @override
  String get obP1Title => '把你的商品照片做到位';

  @override
  String get obP1Body => '一个应用里二十种工具：抠出商品、清理背景、修正光线、读取标签，或按平台尺寸调整——无需设计基础。';

  @override
  String get obP2Title => '选择照片，然后点一个工具';

  @override
  String get obP2Body => '从主屏幕开始。每个按钮只做一件事，展示结果并保留原图，方便你对比和撤销。';

  @override
  String get obP3Title => '没有网络也能用';

  @override
  String get obP3Body => 'AI 模型就在这台手机上运行。一次下载之后，飞机上、店里地下室、任何地方都能修图，信号断了也不会中断。';

  @override
  String get obP4Title => '真正处理，不是滤镜';

  @override
  String get obP4Body => '抠图由分割模型完成，背景虚化跟随真实景深，照片可以放大并恢复细节。这里没有一个是叠颜色。';

  @override
  String get obP5Title => '你的照片永远不离开手机';

  @override
  String get obP5Body =>
      '不需要账号，不上传，没有服务器。我们不收集、不存储、不售卖你的图片或数据。一切都在本机，清除应用数据即可全部删除。';

  @override
  String get obPrivB1 => '任何图片都不会离开这台设备';

  @override
  String get obPrivB2 => '无需账号，无需登录';

  @override
  String get obPrivB3 => '我们不出售、不共享你的数据';

  @override
  String get obPrivB4 => '你可以随时删除所有内容';

  @override
  String get obPrivReadFull => '阅读完整隐私政策';

  @override
  String settingsFreeTierSub(int count) {
    return '全部工具，每月 $count 张。';
  }

  @override
  String get chatNeedImage => '请先上传图片';

  @override
  String get chatQuotaExhausted => '每月免费额度已用完。升级到 Pro 继续使用。';

  @override
  String chatNeedCredits(int cost, int have) {
    return '此编辑需要 $cost 积分。你有 $have。';
  }

  @override
  String chatDoneIn(int ms) {
    return '完成，用时 $ms 毫秒';
  }

  @override
  String get chatEditFailed => '这项编辑未能完成。';

  @override
  String get chatConversationUnsupported => '对话式编辑在离线时不可用。请使用本地编辑器工具。';

  @override
  String get chatMaskRequired => '请先标出要修改的区域。';

  @override
  String get chatBatchUnsupported => '此处不支持批量编辑。请从菜单打开“批量”。';
}
