// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => '会話型 AI 商品写真編集';

  @override
  String get navHome => 'ホーム';

  @override
  String get navChat => 'チャット';

  @override
  String get navEditor => 'エディター';

  @override
  String get navBatch => 'バッチ';

  @override
  String get navSettings => '設定';

  @override
  String get actionRemoveBg => '背景を削除';

  @override
  String get actionEnhance => '高画質化';

  @override
  String get actionShadow => '影';

  @override
  String get actionRecipes => 'レシピ';

  @override
  String get actionCheck => 'チェック';

  @override
  String get actionRelight => '照明調整';

  @override
  String get actionWhiteBalance => 'ホワイトバランス';

  @override
  String get actionFaceBrighten => '顔を明るく';

  @override
  String get actionInpaint => 'オブジェクト削除';

  @override
  String get actionExport => 'エクスポート';

  @override
  String get actionPortraitBlur => '背景ぼかし';

  @override
  String get actionDeblur => 'ブレ補正';

  @override
  String get actionLowLight => '暗所補正';

  @override
  String get actionUpscaleFaithful => '忠実に拡大';

  @override
  String get actionUpscaleCrisp => 'くっきり拡大';

  @override
  String get actionModelPacks => 'モデルパック';

  @override
  String get homePickHint => '写真を選ぶと、その写真に処理が実行されます。';

  @override
  String get homeWorking => '処理中…';

  @override
  String get homeWelcome => 'ようこそ';

  @override
  String get homeQuickActions => 'クイック操作';

  @override
  String get homeRecent => '最近';

  @override
  String get homeSeeAll => 'すべて表示';

  @override
  String get homeRemoveBg => '背景を削除';

  @override
  String get homeEnhance => '高画質化';

  @override
  String get homeShadow => '影';

  @override
  String get emptyChat => '商品写真をアップロードして開始';

  @override
  String get emptyChatHint => 'またはコマンドを直接入力';

  @override
  String get uploadImage => '画像をアップロード';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get fromGallery => 'ギャラリーから';

  @override
  String get voiceInput => '音声入力';

  @override
  String get send => '送信';

  @override
  String get typeMessage => 'コマンドを入力...';

  @override
  String get chatStudioTitle => 'チャットスタジオ';

  @override
  String get chatStudioWelcome => 'ようこそ！画像をアップロードしてコマンドを入力してください。';

  @override
  String get chatStudioType => 'コマンドを入力...';

  @override
  String get processing => '処理中...';

  @override
  String get done => '完了！';

  @override
  String get success => '成功';

  @override
  String get error => 'エラー';

  @override
  String get loading => '読み込み中...';

  @override
  String get retry => '再試行';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get confirm => '確認';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get ok => 'OK';

  @override
  String get apply => '適用';

  @override
  String get clear => 'クリア';

  @override
  String get undo => '元に戻す';

  @override
  String get redo => 'やり直す';

  @override
  String get close => '閉じる';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get skip => 'スキップ';

  @override
  String get start => '始める';

  @override
  String get outOfCredits => 'クレジット不足。アップグレードするにはタップ。';

  @override
  String get featureProOnly => 'この機能には Pro が必要です。タップしてアップグレード。';

  @override
  String get featureDisabled => 'この機能は開発中です';

  @override
  String get modelNotReady => 'モデルが読み込まれていません。設定からダウンロードしてください。';

  @override
  String get downloadModel => 'モデルをダウンロード';

  @override
  String get creditsRefunded => 'クレジットを返金しました';

  @override
  String get voiceTitle => '音声コマンド';

  @override
  String get voiceStart => '聞き取り開始';

  @override
  String get voiceStop => '聞き取り停止';

  @override
  String get voiceSpeak => '話す';

  @override
  String get voiceStopSpeak => '話すのを停止';

  @override
  String get voiceListening => '聞き取り中...';

  @override
  String get voiceError => '音声エラー';

  @override
  String get voiceSettings => '音声設定';

  @override
  String get voiceFeedback => '音声フィードバック';

  @override
  String get voiceLanguage => '音声言語';

  @override
  String get voiceSpeed => '話す速度';

  @override
  String get voicePitch => 'ピッチ';

  @override
  String get voicePresets => '音声プリセット';

  @override
  String get voiceSearch => '音声検索';

  @override
  String get modelsTitle => 'AI モデル';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$total 中 $ready 準備完了';
  }

  @override
  String get modelsDownloadHint => '必要なものだけダウンロード';

  @override
  String get modelsDownload => 'ダウンロード';

  @override
  String get modelsCancel => 'キャンセル';

  @override
  String get modelsDelete => '削除';

  @override
  String get modelsReady => '準備完了';

  @override
  String get modelsFailed => '失敗';

  @override
  String get modelsDownloading => 'ダウンロード中...';

  @override
  String get modelsVerifying => '検証中...';

  @override
  String get maskPainterTitle => 'マスクを描く';

  @override
  String get maskPainterApply => '適用';

  @override
  String get maskPainterClear => 'クリア';

  @override
  String get maskPainterUndo => '元に戻す';

  @override
  String get maskPainterBrushSize => 'ブラシサイズ';

  @override
  String get settingsAccount => 'アカウント';

  @override
  String get settingsPro => 'Pro にアップグレード';

  @override
  String get settingsProSub => '月額 \$4.99 から';

  @override
  String get settingsCredits => 'クレジットを購入';

  @override
  String get settingsCreditsSub => 'アカウントにクレジットを追加';

  @override
  String get settingsModels => 'AI モデル';

  @override
  String get settingsModelsSub => 'モデルのダウンロード/削除';

  @override
  String get settingsBrand => 'ブランドアイデンティティ';

  @override
  String get settingsBrandColor => 'ブランドカラー';

  @override
  String get settingsBrandFont => 'お好みのフォント';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeAuto => '自動';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsSound => '効果音';

  @override
  String get settingsHaptics => '触覚フィードバック';

  @override
  String get settingsGeneral => '一般';

  @override
  String get settingsClearCache => 'キャッシュをクリア';

  @override
  String get settingsClearHistory => '履歴をクリア';

  @override
  String get settingsAbout => 'について';

  @override
  String get settingsSupport => 'サポート';

  @override
  String get settingsFAQ => 'よくある質問';

  @override
  String get settingsContact => 'お問い合わせ';

  @override
  String get settingsRate => 'アプリを評価';

  @override
  String get settingsShare => 'アプリを共有';

  @override
  String get settingsPrivacy => 'プライバシーポリシー';

  @override
  String get settingsTerms => '利用規約';

  @override
  String get settingsDeveloper => '開発者オプション';

  @override
  String get settingsMarketplace => 'マーケットプレイス連携';

  @override
  String get settingsFavorites => 'お気に入り';

  @override
  String get settingsFeedback => 'フィードバックを送信';

  @override
  String get settingsUpdate => 'アップデートを確認';

  @override
  String get settingsAnalytics => '統計';

  @override
  String get settingsRoadmap => 'ロードマップ';

  @override
  String get billingTitle => 'アップグレード';

  @override
  String get billingUnlock => 'すべてをアンロック';

  @override
  String get billingSubtitle => '無制限の画像 • 全モデル • 透かしなし';

  @override
  String get billingLifetime => '生涯アクセス';

  @override
  String get billingLifetimeDesc => '一度のお支払いで永久に利用可能';

  @override
  String get billingMonthly => 'Pro 月額';

  @override
  String get billingYearly => 'Pro 年額';

  @override
  String get billingYearlySave => '50% お得';

  @override
  String get billingCredits => 'クレジット';

  @override
  String get billingRestore => '購入を復元';

  @override
  String get billingTrial => 'Pro を 7 日間無料で試す';

  @override
  String get billingTrialSub => 'クレジットカード不要';

  @override
  String get billingStart => '開始';

  @override
  String get billingPromoCode => 'プロモコードをお持ちですか？';

  @override
  String get billingSubscription => 'サブスクリプション状況';

  @override
  String get billingPaymentHistory => '支払い履歴';

  @override
  String get billingNoPayments => '支払い履歴がありません';

  @override
  String get billingCancel => 'サブスクリプションを解約';

  @override
  String get batchTitle => 'バッチ処理';

  @override
  String get batchSelect => '選択';

  @override
  String get batchProcess => 'すべて処理';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total 処理済み';
  }

  @override
  String get batchProOnly => 'バッチ処理は Pro 機能です';

  @override
  String get complianceTitle => 'コンプライアンスチェック';

  @override
  String get complianceSelectPlatform => 'プラットフォームを選択';

  @override
  String get complianceCheck => 'チェック';

  @override
  String compliancePassed(String platform) {
    return '$platform の準備ができました';
  }

  @override
  String get complianceIssues => '問題が見つかりました';

  @override
  String get historyTitle => '履歴';

  @override
  String get historyEmpty => '履歴がありません';

  @override
  String get historyEmptySub => '編集内容がここに表示されます';

  @override
  String get brandTitle => 'ブランドアイデンティティ';

  @override
  String get brandLogo => 'ロゴ';

  @override
  String get brandColor => 'ブランドカラー';

  @override
  String get brandFont => 'フォント';

  @override
  String get brandTagline => 'タグライン（任意）';

  @override
  String get brandWatermark => '透かしを表示';

  @override
  String get brandPreview => 'プレビュー';

  @override
  String get brandSave => 'ブランドを保存';

  @override
  String get errorNetwork => 'インターネット接続がありません';

  @override
  String get errorGeneric => '問題が発生しました';

  @override
  String get errorDecode => '画像のデコードに失敗しました';

  @override
  String get errorModelMissing => 'モデルがダウンロードされていません';

  @override
  String get errorPermissionDenied => '許可が拒否されました';

  @override
  String get errorStorageFull => 'ストレージがいっぱいです';

  @override
  String get confirmDelete => '削除しますか？';

  @override
  String get confirmDeleteMessage => 'この操作は元に戻せません。';

  @override
  String get confirmClear => 'クリアしますか？';

  @override
  String get confirmClearMessage => 'すべての項目が削除されます。';

  @override
  String get actionText => 'テキスト';

  @override
  String get actionLayers => 'レイヤー';

  @override
  String get actionStraighten => '傾き補正';

  @override
  String get actionFixAngle => '角度補正';

  @override
  String get actionQuality => '品質';

  @override
  String get actionAutoFrame => '自動フレーム';

  @override
  String get actionReadLabel => 'ラベルを読む';

  @override
  String get editorTitle => 'エディター';

  @override
  String get editorReset => 'リセット';

  @override
  String get editorDone => '完了';

  @override
  String get editorNoImage => '先にチャットから画像を読み込んでください';

  @override
  String get editorNoText => 'この写真にはテキストが見つかりませんでした。';

  @override
  String get editorExportFailed => '書き出しに失敗しました。もう一度お試しください。';

  @override
  String get editorExported => '書き出しました';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsTierLifetime => '買い切り版が有効です';

  @override
  String get settingsTierPro => 'Pro が有効です';

  @override
  String get settingsTierFree => '無料版';

  @override
  String get settingsTierLifetimeSub => '端末上の永続ライセンスです。';

  @override
  String get settingsRestorePurchases => '購入を復元';

  @override
  String get settingsViewPlans => 'Pro と買い切りのプランを見る';

  @override
  String get settingsSubscriptionStatus => 'サブスクリプションの状態';

  @override
  String get settingsManagePlan => 'プランを管理';

  @override
  String get settingsPromoCode => 'プロモコード';

  @override
  String get settingsRedeemCode => 'コードを使う';

  @override
  String get settingsLocalUsage => 'ローカル利用統計';

  @override
  String get settingsInviteFriends => '友だちを招待';

  @override
  String get settingsEarnCredits => '紹介でクレジットを獲得';

  @override
  String get settingsSeeUpcoming => '今後の機能を見る';

  @override
  String get settingsBatchProcessing => '一括処理';

  @override
  String get settingsModelsAndCapabilities => 'モデルと機能';

  @override
  String get settingsPrivacyAndTerms => 'プライバシーと規約';

  @override
  String get settingsReviewChecklist => 'チェックリスト';

  @override
  String get settingsGettingStarted => 'はじめに';

  @override
  String get settingsAboutSub => 'バージョン・リンク・クレジット';

  @override
  String get settingsGetLatest => '最新版を入手';

  @override
  String get settingsYourSavedImages => '保存した画像';

  @override
  String get settingsHelpUsImprove => '改善にご協力ください';

  @override
  String get settingsEditorPresets => 'エディターのプリセット';

  @override
  String get settingsSaveCombinations => '操作の組み合わせを保存';

  @override
  String get settingsMarketplaceSub => 'Shopify、WooCommerce';

  @override
  String get settingsVoiceAndAudio => '音声とオーディオ';

  @override
  String get settingsVoiceSettings => '音声設定';

  @override
  String get settingsLanguageSpeedPitch => '言語・速度・ピッチ';

  @override
  String get settingsVoicePresets => '音声プリセット';

  @override
  String get settingsSavedVoiceCommands => '保存した音声コマンド';

  @override
  String get settingsVoiceSearch => '音声検索';

  @override
  String get settingsSearchByVoice => '音声で履歴を検索';

  @override
  String get settingsConfigureLocally => '端末内で設定';

  @override
  String get settingsProRequired => 'Pro または買い切りが必要です';

  @override
  String get settingsFullHistory => '成功した編集の全履歴';

  @override
  String get settingsLatestFive => '直近の成功した編集5件';

  @override
  String get settingsUpTo100 => '最大100枚';

  @override
  String get settingsManagedByPlay => 'Google Play が管理';

  @override
  String get chatSelectImage => '商品画像を選択';

  @override
  String get chatChangeImage => '画像を変更';

  @override
  String get chatSmartSuggestions => 'スマート提案';

  @override
  String get chatProEnabled => 'Pro 有効';

  @override
  String get chatProEnabledSub => '利用可能なローカル処理はすべて有効です。';

  @override
  String chatFreeSub(int count) {
    return '全ツール、月$count枚 • 透かし入り';
  }

  @override
  String get chatRemoveBg => '背景を削除';

  @override
  String get chatSmartProductPhoto => 'スマート商品写真';

  @override
  String get chatOpenEditor => 'エディターを開く';

  @override
  String get chatSelectToBegin => '開始するには商品画像を選択してください';

  @override
  String get homeNoProjects => 'プロジェクトはまだありません';

  @override
  String get homeCreateFirst => '最初の商品写真を作成';

  @override
  String get homeWelcomeBack => 'ようこそ';

  @override
  String get chatRemoveBgHint => 'この写真の背景を削除';

  @override
  String get chatSmartPhotoHint => 'この端末でスマート商品写真を作成';

  @override
  String get chatBgFailed => '背景を削除できませんでした。';

  @override
  String get chatSmartFailed => 'スマート商品写真を作成できませんでした。';

  @override
  String get chatPickFailed => 'この画像を開けませんでした。';

  @override
  String get suggestDarkTitle => '画像が暗い';

  @override
  String get suggestDarkBody => '明るさが不足しています。明るくしますか？';

  @override
  String get suggestBrightTitle => '画像が明るすぎる';

  @override
  String get suggestBrightBody => '明るすぎます。ハイライトを抑えますか？';

  @override
  String get suggestLowResTitle => '解像度が低い';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height。拡大しますか？';
  }

  @override
  String get suggestBusyBgTitle => '背景がごちゃごちゃ';

  @override
  String get suggestBusyBgBody => '背景を削除してすっきりさせますか？';

  @override
  String get suggestFlatBgTitle => '背景が均一';

  @override
  String get suggestFlatBgBody => 'この写真はきれいに切り抜けます';

  @override
  String get suggestNoShadowTitle => '影がない';

  @override
  String get suggestNoShadowBody => '立体感を出すため影を追加しますか？';

  @override
  String get suggestSmallTitle => '商品が小さく見える';

  @override
  String suggestSmallBody(String percent) {
    return '商品が画面の$percent%を占めています。もっと寄ってトリミングしますか？';
  }

  @override
  String get suggestAspectTitle => '正方形ではない';

  @override
  String get suggestAspectBody => 'マーケットプレイスは1:1が主流です';

  @override
  String get splashTagline => '端末内AIで商品写真を編集';

  @override
  String get batchUnderDevelopment => 'バッチ処理はまだ利用できません';

  @override
  String get batchEnabled => 'バッチ有効';

  @override
  String get batchRequiresPro => 'バッチには Pro または Lifetime が必要です';

  @override
  String get batchUpTo100 => '1回の処理で最大100枚。';

  @override
  String get batchChooseOperation => '処理を選択';

  @override
  String get batchSameOperation => '選んだすべての画像に同じローカル処理を適用します。';

  @override
  String get batchSelectImages => '画像を選択';

  @override
  String batchRetryFailed(int count) {
    return '失敗分を再試行（$count）';
  }

  @override
  String get batchRetryItem => 'この画像を再試行';

  @override
  String get batchPause => '一時停止';

  @override
  String get batchResume => '再開';

  @override
  String get batchAddShadow => '影を追加';

  @override
  String get paywallTitle => 'ProductChat Studio を解放';

  @override
  String get paywallAvailableCredits => '利用可能なクレジット';

  @override
  String get paywallFreeMonthly => '毎月の無料枚数';

  @override
  String get paywallFreeAnyTool => '全ツール、透かし入り';

  @override
  String get paywallTrialTitle => 'Pro を7日間無料で試す';

  @override
  String get paywallTrialSub => 'クレジットカード不要';

  @override
  String get paywallStart => '開始';

  @override
  String get paywallHavePromo => 'プロモコードをお持ちですか？';

  @override
  String get paywallSectionLifetime => '買い切り';

  @override
  String get paywallSectionSubscriptions => 'サブスクリプション';

  @override
  String get paywallSectionCredits => 'クレジット';

  @override
  String get paywallNotConfigured => '商品はまだ Google Play で利用できません。';

  @override
  String get paywallRetryPlay => 'Google Play 接続を再試行';

  @override
  String get paywallFinePrint =>
      'Google Play の価格は取得でき次第表示されます。保留中・失敗・復元された消費型購入にはクレジットは追加されません。Pro の利用には検証済みの購入権が必要です。';

  @override
  String get paywallLifetimeTitle => '買い切り Pro';

  @override
  String get paywallLifetimeSub => 'すべての Pro 機能を永久に';

  @override
  String paywallSubTitle(String name) {
    return '$name — Pro サブスクリプション';
  }

  @override
  String get paywallSubSub => 'Pro アクセス。別途検証されます';

  @override
  String paywallCreditsCount(int count) {
    return '$count クレジット';
  }

  @override
  String get modelsPrivacy => '処理はこの端末内で行われ、何もアップロードされません。';

  @override
  String get modelsAllOffline => 'すべての機能がオフラインで使えます';

  @override
  String modelsMbLeft(int mb) {
    return '残り${mb}MB · 一度ダウンロードすればオフラインで使えます';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count機能 · ${mb}MB';
  }

  @override
  String get modelsInstalled => 'インストール済み';

  @override
  String get modelsInstalling => 'インストール中…';

  @override
  String modelsInstallMb(int mb) {
    return '${mb}MB をインストール';
  }

  @override
  String get modelsRetry => '再試行';

  @override
  String get modelsInstall => 'インストール';

  @override
  String modelsRemoveHint(String name) {
    return '$name を削除';
  }

  @override
  String get modelsDownloadFailed => 'ダウンロードに失敗しました';

  @override
  String get modelsCorrupt => 'ダウンロードが壊れています。インストールを押してください。';

  @override
  String get modelsDownloadFailedHint => 'ダウンロードに失敗しました。接続を確認して再試行してください。';

  @override
  String get modelsPackCutClean => '背景除去・オブジェクト消去・タップで範囲選択';

  @override
  String get modelsPackLightDepth => '奥行き・接地影・スタジオ照明・品質スコア';

  @override
  String get modelsPackDetail => '忠実な拡大・ディテール修復・ノイズ除去';

  @override
  String get modelsPackText => 'ラベル読み取り・印刷文字の消去・人物と商品の分離';

  @override
  String get modelsPackNameCutClean => '切り抜きと消去';

  @override
  String get modelsPackNameLightDepth => '光と立体感';

  @override
  String get modelsPackNameDetail => 'ディテールと鮮明さ';

  @override
  String get modelsPackNameText => 'テキストと検出';

  @override
  String errModelMissingPack(String pack) {
    return 'もう1つダウンロードが必要です — 設定 → モデルパックの「$pack」。';
  }

  @override
  String get errModelMissingGeneric =>
      'このツールにはモデルパックが必要です。設定 → モデルパックを開いてください。';

  @override
  String get errShadow => 'この写真に影を追加できませんでした。';

  @override
  String get errRelight => 'この写真の照明を変更できませんでした。';

  @override
  String get errPortraitBlur => '背景のぼかしを適用できませんでした。';

  @override
  String get errRestore => '写真を修復できませんでした。';

  @override
  String get errUpscale => '写真を拡大できませんでした。';

  @override
  String get errInference => 'モデルがこの写真を処理できませんでした。';

  @override
  String get errInpaint => '消した部分を埋められませんでした。';

  @override
  String get errDepth => 'この写真の奥行きを読み取れませんでした。';

  @override
  String get errOutputInvalid => '結果が空でした。もう一度お試しください。';

  @override
  String get errOutputUnreadable => '結果を開けませんでした。もう一度お試しください。';

  @override
  String get errRestoreOutputUnreadable => '修復した画像を開けませんでした。';

  @override
  String get errDecode => 'この画像形式を開けませんでした。';

  @override
  String get errEncode => '結果を保存できませんでした。';

  @override
  String get errNoStraightLines =>
      'この写真にはまっすぐな辺が見つかりません。机や壁、紙の端が写った写真をお試しください。';

  @override
  String get errAlreadyLevel => 'この写真はすでに水平です。';

  @override
  String get errNoQuadrilateral => '四隅が見つかりませんでした。用紙や箱全体が入るように撮り直してください。';

  @override
  String get errSaliencyFailed => 'この写真の被写体の位置を特定できませんでした。';

  @override
  String get errSaliencyUnreadable => '被写体の位置を読み取れませんでした。もう一度お試しください。';

  @override
  String get errNoSalientRegion =>
      'この写真には切り取れるほど目立つものがありません。被写体がはっきりした写真をお試しください。';

  @override
  String get errNoColorCast => 'この写真の色はすでに適切に見えるため、変更していません。';

  @override
  String get errNoFaceFound => 'この写真には顔が見つかりません。このツールは人物写真用です。';

  @override
  String get errFaceFailed => 'この写真の顔を明るくできませんでした。';

  @override
  String get errOutOfMemory => 'この写真はこの端末には大きすぎます。小さい写真をお試しください。';

  @override
  String get errDelegate => 'この端末ではモデルを実行できませんでした。小さい写真なら動く場合があります。';

  @override
  String get errPermission => 'このファイルを開くにはアプリの許可が必要です。';

  @override
  String get errNoSpace => '結果を保存する空き容量がありません。';

  @override
  String get errFileGone => 'その写真はもう利用できません。選び直してください。';

  @override
  String get errFallback => 'うまくいきませんでした。';

  @override
  String get errGatePro => 'このツールには Pro が必要です。バッジをタップしてアップグレードしてください。';

  @override
  String errGateQuota(int count) {
    return '今月の無料$count枚を使い切りました。続けるには Pro にアップグレードしてください。';
  }

  @override
  String get errGateCredits => 'このツールに必要なクレジットが足りません。クレジット画面を開いてください。';

  @override
  String get errWatermark => '無料の透かしを適用できなかったため、保存していません。';

  @override
  String get errCreditsMoved => '編集の完了前にクレジットが変わりました。もう一度お試しください。';

  @override
  String get errQuotaRace => '編集の完了前に無料枠がなくなりました。Pro にアップグレードしてください。';

  @override
  String get chatHistoryTitle => 'チャット履歴';

  @override
  String get chatHistoryClearTitle => '履歴を消去しますか？';

  @override
  String get chatHistoryClearBody => '元に戻せません';

  @override
  String get chatHistoryEmptyTitle => '履歴はまだありません';

  @override
  String get chatHistoryEmptySub => '編集内容がここに表示されます';

  @override
  String get historyOpRemoveBg => '背景を削除';

  @override
  String get historyOpEnhance => '画質を改善';

  @override
  String get historyOpShadow => '影を追加';

  @override
  String get historyOpRelight => '照明を変更';

  @override
  String get historyOpWhiteBalance => '色味を補正';

  @override
  String get historyOpInpaint => 'オブジェクトを消去';

  @override
  String get historyOpDeblur => 'くっきり補正';

  @override
  String get historyOpLowLight => '明るく補正';

  @override
  String get historyOpUpscale => '拡大';

  @override
  String get historyOpPortraitBlur => '背景をぼかす';

  @override
  String get historyOpFaceBrighten => '顔を明るく';

  @override
  String get historyOpStraighten => '傾きを補正';

  @override
  String get historyOpPerspectiveFix => '遠近を補正';

  @override
  String get historyOpAiEdit => 'AI 編集';

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    return '$count分前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count日前';
  }

  @override
  String get smartAnalysisTitle => 'スマート分析';

  @override
  String get ratingTitle => 'ProductChat はお役に立っていますか？';

  @override
  String get ratingRateNow => '今すぐ評価';

  @override
  String get errorBoundaryTitle => '問題が発生しました';

  @override
  String get errorBoundaryBody => 'エラーを記録しました。もう一度試すか、アプリを再起動してください。';

  @override
  String get betaGotIt => '了解しました';

  @override
  String get later => 'あとで';

  @override
  String get ratingBody => '評価は、私たちの改善と、より多くの販売者への到達に役立ちます。';

  @override
  String get errorDetails => 'エラーの詳細';

  @override
  String get debugDetails => '詳細';

  @override
  String get errorUnknown => '不明';

  @override
  String get errorNoStack => 'スタックトレースなし';

  @override
  String get betaBadge => 'ベータ';

  @override
  String get soonBadge => '近日';

  @override
  String get betaFeatureTitle => 'ベータ機能';

  @override
  String get betaFeatureBody => 'この機能はベータ版です。ご意見が改善に役立ちます。';

  @override
  String get betaMiGan => '初回利用時に約30MBのモデルをダウンロードします';

  @override
  String get betaRealEsrgan => '初回利用時に約67MBのモデルをダウンロードします';

  @override
  String get betaBatch => 'ベータ版：1回50枚までを推奨します';

  @override
  String get betaBrand => 'ベータ版 — ご意見が改善に役立ちます';

  @override
  String get betaRecipes => 'ワンタップレシピ — ベータ品質';

  @override
  String get betaRelight => '高度な照明 — ご意見をお待ちしています';

  @override
  String get subTitle => 'サブスクリプション';

  @override
  String get subLifetimePro => '永久 Pro';

  @override
  String get subProActive => 'Pro 有効';

  @override
  String get subFreeTrial => '無料トライアル';

  @override
  String get subFreeTier => '無料プラン';

  @override
  String get subForeverYours => 'ずっとあなたのもの';

  @override
  String subRenewsIn(int count) {
    return '$count日後に更新されます';
  }

  @override
  String subDaysRemaining(int count) {
    return '残り$count日';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '今月の無料画像 $total枚中$remaining枚';
  }

  @override
  String get subFreeQuota => '無料枠';

  @override
  String get subUsed => '使用済み';

  @override
  String get subRemaining => '残り';

  @override
  String get subNextReset => '次回リセット';

  @override
  String get subCreditsBalance => 'クレジット残高';

  @override
  String subCreditsCount(int count) {
    return '$countクレジット';
  }

  @override
  String get subBuyMore => '追加購入';

  @override
  String get subUpgradeToPro => 'Pro にアップグレード';

  @override
  String get subPaymentHistory => '支払い履歴';

  @override
  String get subNoPayments => '支払いはまだありません';

  @override
  String get subManage => '管理';

  @override
  String get subRestorePurchases => '購入を復元';

  @override
  String get subPurchasesRestored => '購入を復元しました';

  @override
  String get subRefundPolicy => '返金ポリシー';

  @override
  String get subCancelSubscription => 'サブスクリプションを解約';

  @override
  String get subCancelTitle => 'サブスクリプションを解約しますか？';

  @override
  String get subCancelBody =>
      '解約するには、アプリストアの設定を開いてください:\n\n• Google Play: サブスクリプション\n• App Store: サブスクリプション';

  @override
  String get promoTitle => 'プロモコード';

  @override
  String get promoHeading => 'プロモコードをお持ちですか？';

  @override
  String get promoSubheading => '以下に入力して特典を受け取りましょう';

  @override
  String get promoRedeem => '引き換える';

  @override
  String get promoDebugExamples => 'サンプルコード（デバッグビルドのみ）:';

  @override
  String promoCreditsAdded(int count) {
    return '$countクレジットを追加しました';
  }

  @override
  String promoProActivated(int count) {
    return '$count日間 Pro を有効にしました';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count% の割引を適用しました';
  }

  @override
  String get promoApplied => 'コードを適用しました';

  @override
  String get promoEnterCode => 'コードを入力してください';

  @override
  String get promoAlreadyUsed => 'このコードは使用済みです';

  @override
  String get promoInvalid => 'コードが無効です';

  @override
  String get promoExpired => 'コードの有効期限が切れています';

  @override
  String get refundTitle => '返金ポリシー';

  @override
  String get refundUpdated => '最終更新日：2026年9月15日';

  @override
  String get refundPrecedence => 'この翻訳は便宜のために提供されています。英語版と相違する場合は英語版が優先します。';

  @override
  String get refundS1Title => '1. 概要';

  @override
  String get refundS1Body =>
      'ProductChat Studio にご満足いただけることを願っています。ご満足いただけない場合、このポリシーで選択肢をご案内します。';

  @override
  String get refundS2Title => '2. サブスクリプション';

  @override
  String get refundS2Body =>
      'サブスクリプションは Google Play または App Store が管理します。\n\n返金について:\n• 48時間以内: アプリストアに直接お問い合わせください\n• 48時間経過後: 返金はストアの判断によります\n• 解約: 請求期間の終了まで Pro をご利用いただけます';

  @override
  String get refundS3Title => '3. クレジット';

  @override
  String get refundS3Body =>
      'クレジットは初回利用時に消費されます。\n\n返金可能:\n• 購入後14日以内の未使用クレジット\n• 決済手数料を差し引いた全額\n\n返金不可:\n• すでに操作に使用したクレジット\n• 購入から14日を経過したクレジット';

  @override
  String get refundS4Title => '4. 永久購入';

  @override
  String get refundS4Body =>
      '永久購入は未使用であれば14日以内に返金可能です。\n\n14日経過後の返金は次の場合に限られます:\n• 利用を妨げる技術的な不具合\n• 誤った二重購入\n• 確認された不正な取引';

  @override
  String get refundS5Title => '5. チャージバック';

  @override
  String get refundS5Body =>
      '銀行にチャージバック（異議申立て）を行った場合:\n• Pro へのアクセスは直ちに停止されます\n• アカウントにフラグが付きます\n• 残りのクレジットは失効する場合があります\n• アクセスを復元するには再購入が必要です\n\nまず support@productchat.app までご連絡ください';

  @override
  String get refundS6Title => '6. 無料トライアル';

  @override
  String get refundS6Body =>
      '7日間の無料トライアルはお一人様1回限りです。\n\nトライアル:\n• Pro への完全なアクセスを付与します\n• 購読しない場合は無料プランに移行します（課金なし）\n• 同じアカウントでは繰り返せません';

  @override
  String get refundS7Title => '7. お問い合わせ';

  @override
  String get refundS7Body =>
      '返金のご依頼:\nメール: refunds@productchat.app\n返信時間: 48時間以内\n\n以下をご記載ください:\n• 注文 ID\n• 返金の理由\n• 該当する場合はスクリーンショット';

  @override
  String get onboardTitle => 'はじめに';

  @override
  String get onboardHeading => '端末上でより良い商品写真を作成';

  @override
  String get onboardBody =>
      '画像を選び、背景を削除したり光を整えたりして、書き出す前に結果を確認できます。ローカル処理では画像はアップロードされません。';

  @override
  String get onboardStart => '編集を始める';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'ウェブサイト';

  @override
  String get aboutContact => 'お問い合わせ';

  @override
  String get aboutPrivacy => 'プライバシーポリシー';

  @override
  String get aboutTerms => '利用規約';

  @override
  String get aboutOpenSource => 'オープンソース';

  @override
  String get aboutModelLicenses => 'モデルライセンス';

  @override
  String get aboutView => '表示';

  @override
  String get aboutMadeWith => 'ProductChat チームが心を込めて制作';

  @override
  String get routePageNotFound => 'ページが見つかりません';

  @override
  String get routeGoHome => 'ホームへ戻る';

  @override
  String get routeUnableToOpen => '開けませんでした';

  @override
  String get routeImageRequired => '画像が必要です。';

  @override
  String get routeComparisonRequired => '比較には画像が2枚必要です。';

  @override
  String get historyClearTooltip => '履歴を消去';

  @override
  String get historyEmptyEdits => '成功した編集はまだありません。';

  @override
  String get historyDeleteTooltip => '履歴項目を削除';

  @override
  String historyFreeLimit(int count) {
    return '無料版では直近$count件の成功した編集を表示します。Pro と永久版で全履歴を解放します。';
  }

  @override
  String get timelineTitle => 'タイムライン';

  @override
  String get timelineAll => 'すべて';

  @override
  String get timelineEmptyTitle => 'まだアクティビティがありません';

  @override
  String get timelineEmptySub => '編集内容が時系列でここに表示されます';

  @override
  String get timelineToday => '今日';

  @override
  String get timelineYesterday => '昨日';

  @override
  String get timelineUnknownDate => '不明な日付';

  @override
  String get recipesTitle => 'レシピ';

  @override
  String get recipeCleanTitle => '背景を整える';

  @override
  String get recipeCleanBody => '端末上で背景を削除し、透過した結果を確認します。';

  @override
  String get recipeShadowTitle => '商品の影';

  @override
  String get recipeShadowBody => '商品自身の奥行きから作った影で地面に置きます。Pro または永久版が必要です。';

  @override
  String get recipeExportTitle => '書き出しの準備';

  @override
  String get recipeExportBody => '編集結果を確認してから、出力形式とサイズを選びます。';

  @override
  String get presetsTitle => 'エディタのプリセット';

  @override
  String get presetsEmptyTitle => 'プリセットはまだありません';

  @override
  String get presetsEmptySub => 'よく使う操作の組み合わせを保存できます';

  @override
  String get presetsNew => '新しいプリセット';

  @override
  String get presetsNameHint => 'プリセット名';

  @override
  String presetsCount(int count) {
    return '$count個の操作';
  }

  @override
  String get brandPrimaryColor => 'メインカラー';

  @override
  String get brandSecondaryColor => 'サブカラー';

  @override
  String get brandSaved => 'ブランドを保存しました';

  @override
  String get brandUpload => 'アップロード';

  @override
  String get complianceReviewTitle => '確認チェックリスト';

  @override
  String get complianceGuidelinesOnly => 'ガイドラインのみ — 法的認証ではありません';

  @override
  String get complianceReviewBeforeUse => '商用利用の前に確認してください';

  @override
  String get complianceItemOwnership => '元画像を所有しているか、編集する権利があることを確認してください。';

  @override
  String get complianceItemEdges => '輪郭、文字、ロゴ、生成された影を確認してください。';

  @override
  String get complianceItemLicence => '選択したモデルと出力が利用目的に許容されていることを確認してください。';

  @override
  String get complianceDisclaimer =>
      'このチェックリストは指針であり、法的助言ではありません。権利・ライセンス・規制遵守を認証するものではありません。';

  @override
  String get analyticsTitle => '統計';

  @override
  String get analyticsTotalEvents => '総イベント数';

  @override
  String get analyticsEventTypes => 'イベントの種類';

  @override
  String get analyticsTopEvents => '上位イベント';

  @override
  String get analyticsEmptyTitle => 'イベントはまだありません';

  @override
  String get analyticsEmptySub => '使用状況の統計がここに表示されます';

  @override
  String get roadmapTitle => '製品ロードマップ';

  @override
  String get roadmapComingSoon => '近日公開';

  @override
  String get roadmapComingSoonSub => '今後のリリースに向けて開発中の機能';

  @override
  String roadmapPhase(int count) {
    return 'フェーズ$count';
  }

  @override
  String get roadmapPlanned => '予定';

  @override
  String get roadmapVirtualModelsTitle => 'AI バーチャルモデル';

  @override
  String get roadmapVirtualModelsBody => 'マネキンを AI 生成の人物モデルに置き換えます';

  @override
  String get roadmapImageToVideoTitle => '画像から動画';

  @override
  String get roadmapImageToVideoBody => '商品写真を短い動画にします';

  @override
  String get roadmapColorChangeTitle => '商品の色を変更';

  @override
  String get roadmapColorChangeBody => '撮り直さずに商品の色を変更できます';

  @override
  String get roadmapLifestyleTitle => 'ライフスタイルシーン';

  @override
  String get roadmapLifestyleBody => '商品を木材や大理石などの上に置けます';

  @override
  String get roadmapAbTestingTitle => 'A/B テスト';

  @override
  String get roadmapAbTestingBody => '2枚の画像を比べて良い方を選びます';

  @override
  String get roadmapCompetitorTitle => '競合分析';

  @override
  String get roadmapCompetitorBody => 'あなたの画像を競合と比較できます';

  @override
  String get roadmap3dTitle => '商品の3D表示';

  @override
  String get roadmap3dBody => '写真を3Dモデルに変換します';

  @override
  String get roadmapArTitle => 'AR プレビュー';

  @override
  String get roadmapArBody => '実際の空間で商品を確認できます';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => 'Shopify や WooCommerce と連携します';

  @override
  String get roadmapCloudTitle => 'クラウド同期';

  @override
  String get roadmapCloudBody => '複数の端末間で同期します';

  @override
  String get voiceSearchHint => '検索... 例:「今日の背景」';

  @override
  String voiceListeningWith(String text) {
    return '聞き取り中:「$text」';
  }

  @override
  String get voiceNoResults => '結果がありません — 別の検索をお試しください';

  @override
  String get aiDescriptionTitle => 'AI 説明文';

  @override
  String aiDescriptionError(String message) {
    return 'エラー: $message';
  }

  @override
  String get aiDescTitleLabel => 'タイトル';

  @override
  String get aiDescBodyLabel => '説明';

  @override
  String get aiDescTagsLabel => 'タグ';

  @override
  String get aiDescSwitchToEnglish => '英語に切り替え';

  @override
  String get aiDescSwitchToArabic => 'アラビア語に切り替え';

  @override
  String get copied => 'コピーしました';

  @override
  String get favoritesTitle => 'お気に入り';

  @override
  String get favoritesEmptyTitle => 'お気に入りはまだありません';

  @override
  String get favoritesEmptySub => 'ハートをタップしてベストな画像を保存できます';

  @override
  String get voicePresetsEmptyTitle => 'プリセットはまだありません';

  @override
  String get voicePresetsEmptySub => 'よく使う音声コマンドを保存できます';

  @override
  String get voicePresetsLoadDefaults => '既定値を読み込む';

  @override
  String get voicePresetNew => '新しい音声プリセット';

  @override
  String get voicePresetPhrase => '音声フレーズ';

  @override
  String get voicePresetPhraseHint => '背景を削除';

  @override
  String get voicePresetOperation => '操作';

  @override
  String get voiceFeedbackSub => '音声で操作を確認します';

  @override
  String get voiceAutoSpeak => '結果を自動で読み上げ';

  @override
  String get voiceAutoSpeakSub => '結果を声に出して読み上げます';

  @override
  String get voiceWakeWord => 'ウェイクワード';

  @override
  String get voiceWakeWordSub => '近日公開';

  @override
  String get voiceSectionFeatures => '機能';

  @override
  String get voiceSectionLanguage => '言語';

  @override
  String get voiceSectionSpeech => '音声';

  @override
  String get voiceSectionTest => 'テスト';

  @override
  String get voiceSectionAvailable => '利用可能な音声';

  @override
  String get voiceTestText => 'テスト用テキスト';

  @override
  String get voiceTestHint => '読み上げるテキストを入力';

  @override
  String get tipsTitle => 'ヒントとコツ';

  @override
  String get tipsGetStarted => 'はじめる';

  @override
  String get tipsChatTitle => '画像と会話できます';

  @override
  String get tipsChatBody => '「背景を削除」「影を追加」と入力するだけで、あとは AI が行います。';

  @override
  String get tipsAnalysisTitle => 'AI に改善案を提案させましょう';

  @override
  String get tipsAnalysisBody => '画像をアップロードすると、最大5件の提案つきで自動分析されます。';

  @override
  String get tipsVoiceTitle => '音声コマンドを使えます';

  @override
  String get tipsVoiceBody => 'マイクをタップして、17 言語で指示を話してください。';

  @override
  String get tipsBatchTitle => '100 枚の画像を一度に処理';

  @override
  String get tipsBatchBody => '自動背景除去で、多くの画像をまとめて処理できます。';

  @override
  String get tipsBrandTitle => 'ブランドを保存できます';

  @override
  String get tipsBrandBody => 'ロゴ・色・フォントを書き出しごとに適用します。';

  @override
  String get tipsComplianceTitle => 'マーケットプレイス要件を確認';

  @override
  String get tipsComplianceBody => 'Amazon・Etsy・Shopify の要件と画像を照らし合わせます。';

  @override
  String get tipsModelsTitle => 'AI モデルをダウンロード';

  @override
  String get tipsModelsBody => '背景除去から文字認識まで、必要なパックをインストールできます。';

  @override
  String get tipsPrivacyTitle => '写真は非公開のままです';

  @override
  String get tipsPrivacyBody => '処理はすべて端末上で行われます。アップロードはありません。';

  @override
  String get supportTitle => 'サポート';

  @override
  String get supportBeforeTitle => 'サポートに連絡する前に';

  @override
  String get supportBeforeBody =>
      'アプリのバージョン、Android のバージョン、端末モデル、実行した操作、小さい画像でも問題が再現するかを控えてください。';

  @override
  String get supportPrivacyTitle => 'プライバシーに関する注意';

  @override
  String get supportPrivacyBody =>
      'プライバシーへの影響を確認するまで、サポート依頼に商品画像や購入トークンを含めないでください。';

  @override
  String get faqTitle => 'よくある質問';

  @override
  String get faqWhereTitle => '画像はどこで処理されますか？';

  @override
  String get faqWhereBody => 'ローカル編集は端末上で実行されます。ローカル処理が画像をアップロードすることはありません。';

  @override
  String get faqFreeTitle => '無料プランには何が含まれますか？';

  @override
  String faqFreeBody(int count) {
    return '無料では Pro 専用の2つを除くすべてのツールを、UTC の1か月あたり $count 枚まで、透かし付きで使えます。';
  }

  @override
  String get faqRestoreTitle => '「購入を復元」は何をしますか？';

  @override
  String get faqRestoreBody =>
      '復元は Google Play に対象となるサブスクリプションまたは永久購入のイベントを再送するよう要求します。消費型クレジットは復元されません。';

  @override
  String get legalTitle => 'プライバシーと規約';

  @override
  String get legalPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio は、ローカル AI 機能を使う際に選択した商品画像を端末上で処理します。ローカル編集パイプラインは画像をアップロードしません。モデルのダウンロードには設定済みのモデルリポジトリを使用します。';

  @override
  String legalPublicPolicy(String url) {
    return '公開ポリシー: $url';
  }

  @override
  String get legalTerms => '利用規約';

  @override
  String get legalTermsBody =>
      '編集・書き出しする画像についてはお客様が責任を負います。AI の結果は編集支援であり、商用利用の前に確認してください。購入が有効な場合は請求およびストアの規約が適用されます。';

  @override
  String get legalRetentionTitle => 'データの保持';

  @override
  String get legalRetentionBody =>
      '選択した画像とローカル AI の出力は、明示的に共有または書き出さない限り端末上に残ります。永続設定と上限付きのローカル履歴は、バージョン管理されたメタデータとともに端末に保存されます。履歴項目を削除すると、ファイルが残っている場合は記録された出力も削除されます。履歴を消去すると記録された出力が削除されます。オペレーティングシステムがキャッシュファイルを削除する場合もあります。';

  @override
  String get legalOpenPolicy => '公開プライバシーポリシーを開く';

  @override
  String get updateTitle => 'アップデートを確認';

  @override
  String get updateChecking => 'アップデートを確認中...';

  @override
  String get updateAvailable => 'アップデートがあります！';

  @override
  String get updateUpToDate => '最新の状態です';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'バージョン $latest が利用可能です。現在: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return '現在のバージョン: $current';
  }

  @override
  String get updateNow => '今すぐ更新';

  @override
  String get updateCheckAgain => '再確認';

  @override
  String get feedbackTitle => 'フィードバックを送る';

  @override
  String get feedbackIntro => 'ご意見は改善に役立ちます';

  @override
  String get feedbackCategory => 'カテゴリ';

  @override
  String get feedbackBug => 'バグ報告';

  @override
  String get feedbackSuggestion => '機能の提案';

  @override
  String get feedbackUi => 'UI/UX への意見';

  @override
  String get feedbackPerformance => 'パフォーマンスの問題';

  @override
  String get feedbackOther => 'その他';

  @override
  String get feedbackRate => '体験を評価してください';

  @override
  String get feedbackMessage => 'メッセージ';

  @override
  String get feedbackMessageHint => 'ご意見を詳しくお書きください...';

  @override
  String get feedbackEmail => 'メール（任意）';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackSubmit => '送信';

  @override
  String get feedbackEmptyMessage => 'ご意見を入力してください';

  @override
  String get feedbackThanks => 'ご意見ありがとうございます！';

  @override
  String get referralTitle => '友達を招待';

  @override
  String get referralYourCode => 'あなたのコード';

  @override
  String get referralShare => '共有';

  @override
  String referralSuccesses(int count) {
    return '招待成功: $count';
  }

  @override
  String get referralApply => '適用';

  @override
  String referralShareMessage(String link) {
    return 'ProductChat Studio を試してみてください！$link';
  }

  @override
  String get marketplaceTitle => 'マーケットプレイス連携';

  @override
  String get marketplaceStoreUrl => 'ストア URL';

  @override
  String get marketplaceAccessToken => 'アクセストークン';

  @override
  String get marketplaceConsumerKey => 'コンシューマーキー';

  @override
  String get marketplaceConsumerSecret => 'コンシューマーシークレット';

  @override
  String get marketplaceConnect => '接続';

  @override
  String get marketplaceDisconnect => '切断';

  @override
  String marketplaceConnected(String name) {
    return '$name を接続しました';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'コードを適用しました。$count クレジットを追加しました。';
  }

  @override
  String get referralStatusInvalid => 'そのコードは無効です。';

  @override
  String get referralStatusAlreadyUsed => 'そのコードは既に使用済みです。';

  @override
  String get referralStatusOwnCode => 'それはあなた自身のコードです。';

  @override
  String get referralStatusLimitReached => '紹介の上限に達しました。';

  @override
  String get marketplaceConnectedState => '接続済み';

  @override
  String get marketplaceNotConnected => '未接続';

  @override
  String get marketplaceNote => 'ご注意';

  @override
  String get marketplaceNoteBody =>
      '接続後はエディタから直接画像をアップロードできます。認証情報はすべて端末内にのみ保存されます。';

  @override
  String get marketplaceSave => '保存';

  @override
  String get permPhotoTitle => '写真へのアクセス';

  @override
  String get permPhotoBody =>
      'ProductChat Studio が写真にアクセスすると、編集する商品画像を選べます。この権限は後から Android の設定で変更できます。';

  @override
  String get permNotNow => '後で';

  @override
  String get permContinue => '続ける';

  @override
  String get permDisabledTitle => '写真へのアクセスが無効です';

  @override
  String get permDisabledBody => '商品画像を選ぶには、Android の設定で写真の権限を有効にしてください。';

  @override
  String get permOpenSettings => '設定を開く';

  @override
  String get smartStepRemoveBg => '背景を削除中';

  @override
  String get smartStepReplaceBg => '背景を置き換え中';

  @override
  String get smartStepInpaint => 'マスク領域を補完中';

  @override
  String get smartStepRelight => 'ライティングを補正中';

  @override
  String get smartStepShadow => '商品の影を作成中';

  @override
  String get smartStepCrop => '商品をフレーミング中';

  @override
  String get smartStepEnhance => 'ディテールを強調中';

  @override
  String get smartStepFidelity => '商品が見た目どおりか確認中';

  @override
  String get smartStepCompliance => 'マーケットプレイス要件を確認中';

  @override
  String get smartStepExport => '結果を書き出し中';

  @override
  String get smartErrCancelled => '処理を中止しました。';

  @override
  String get smartErrNoInput => '画像を開けませんでした。もう一度選択してください。';

  @override
  String get smartErrAnalysis => '画像を分析できませんでした。';

  @override
  String get smartErrFidelity => '結果が商品を変えすぎたため保存しませんでした。より小さな編集をお試しください。';

  @override
  String get smartErrExport => '書き出しでファイルが作成されませんでした。';

  @override
  String smartErrStep(String step) {
    return '処理の一部が失敗しました: $step';
  }

  @override
  String fidelityColor(int percent) {
    return '色が $percent% 変化しました';
  }

  @override
  String fidelitySilhouette(int percent) {
    return '商品の輪郭が $percent% 変化しました';
  }

  @override
  String fidelityAspect(int percent) {
    return '商品の比率が $percent% 変化しました';
  }

  @override
  String fidelityEdges(int percent) {
    return '輪郭のディテールが $percent% 変化しました';
  }

  @override
  String fidelityLighting(int percent) {
    return 'ライティングが $percent% 変化しました';
  }

  @override
  String get fidelityDecode => '編集後の画像を読み込めませんでした。';

  @override
  String get fidelityFailed => '商品チェックを実行できませんでした。';

  @override
  String get fidelityOk => '商品は変わっていないようです。';

  @override
  String get fidelityChangedTitle => '編集で商品が変わりました';

  @override
  String get complianceIssueDecode => '画像を読み込めませんでした。';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return '現在 $width×$height。最低 ${minSize}px 必要です。';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return '推奨: ${recommended}px。';
  }

  @override
  String get complianceIssueNotSquare => '正方形（1:1）の画像が推奨されます。';

  @override
  String get complianceIssueBgNotWhite => '背景が純白（255,255,255）ではありません。';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return '商品が $percent% を占めています。Amazon は $required% 以上を要求します。';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'ファイルは $mb MB です。$limit MB 未満が推奨されます。';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return '$expected が必要ですが $got です。';
  }

  @override
  String get complianceIssueTransparentBg => 'PNG に透明部分があります。白背景では許可されません。';

  @override
  String complianceFixResize(int size) {
    return '$size×$size にリサイズ';
  }

  @override
  String complianceFixUpscale(int size) {
    return '$size×$size に拡大';
  }

  @override
  String get complianceFixCropSquare => '正方形に切り抜く';

  @override
  String get complianceFixReplaceBg => '背景を削除または置き換える';

  @override
  String get complianceFixCropCloser => 'より近くで切り抜くか商品を大きくする';

  @override
  String get complianceFixCompress => '画像を圧縮する';

  @override
  String complianceFixReformat(String format) {
    return '$format で書き出す';
  }

  @override
  String get complianceFixFlattenWhite => '白背景に合成する';

  @override
  String get fidelityTitle => '商品チェック';

  @override
  String get fidelityShowDetails => '詳細を表示';

  @override
  String complianceNeedsWork(String platform) {
    return '$platform 向けに修正が必要です';
  }

  @override
  String get compareTitle => '比較';

  @override
  String get filtersTitle => 'フィルター';

  @override
  String get filtersIntensity => '強さ';

  @override
  String get actionRemoveText => 'テキストを消す';

  @override
  String get actionSearchableExport => '検索できる画像';

  @override
  String get homeSectionClean => '切り抜きとクリーニング';

  @override
  String get homeSectionLight => '光と形';

  @override
  String get homeSectionDetail => 'ディテールとシャープさ';

  @override
  String get homeSectionText => 'テキストと検査';

  @override
  String get actionPortraitCutout => '人物を切り抜く';

  @override
  String get actionBeautyLight => '顔の明かり';

  @override
  String get actionTapToSelect => 'タップして選択';

  @override
  String get tapToSelectHint => '残したいものをタップしてください。触れた部分だけが切り抜かれます。';

  @override
  String get actionReplaceBg => '背景を変更';

  @override
  String get backdropWhite => '白';

  @override
  String get backdropLightGrey => 'ライトグレー';

  @override
  String get backdropWarmGrey => 'ウォームグレー';

  @override
  String get backdropCream => 'クリーム';

  @override
  String get backdropCharcoal => 'チャコール';

  @override
  String get backdropContactShadow => '接地影';

  @override
  String get backdropContactShadowHint => '商品が面の上に置かれているように見せます';

  @override
  String get actionPublish => '出品用に整える';

  @override
  String get publishChoosePlatform => 'どのマーケットプレイスに出品しますか？';

  @override
  String get publishPrepare => '画像を整える';

  @override
  String get publishWorking => '整えています…';

  @override
  String publishRuleSize(int size) {
    return '長辺 ${size}px 以上';
  }

  @override
  String get publishRuleSquare => '正方形（1:1）推奨';

  @override
  String get publishRuleAnyShape => 'どの形でも可';

  @override
  String publishRuleBackground(String hex) {
    return '背景 $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return '$limit MB 未満';
  }

  @override
  String get publishOpenInEditor => 'エディタで開く';

  @override
  String get actionExtend => 'キャンバスを拡張';

  @override
  String get extendSquare => '正方形';

  @override
  String get extendPortrait45 => '縦長 4:5';

  @override
  String get extendStory => 'ストーリー 9:16';

  @override
  String get extendWide => '横長 16:9';

  @override
  String get extendChooseShape => '必要な形を選んでください';

  @override
  String extendGenerated(int percent) {
    return '結果の $percent% は生成された部分です';
  }

  @override
  String get extendAlreadyThisShape => 'この写真はすでにこの形です';

  @override
  String extendSize(int width, int height) {
    return '結果: $width × $height';
  }

  @override
  String get obSkip => 'スキップ';

  @override
  String get obNext => '次へ';

  @override
  String get obBack => '戻る';

  @override
  String get obStart => 'はじめる';

  @override
  String get obP1Title => '商品写真を、きちんと';

  @override
  String get obP1Body =>
      '20のツールを1つのアプリに。切り抜き、背景の整理、明るさ補正、ラベルの読み取り、マーケットプレイス向けのサイズ調整まで、デザインの知識なしで。';

  @override
  String get obP2Title => '写真を選び、ツールをタップ';

  @override
  String get obP2Body =>
      'ホーム画面から始めます。各ボタンは1つの作業を行い、結果を見せ、元の写真はそのまま残すので、見比べて取り消せます。';

  @override
  String get obP3Title => 'インターネットなしで動きます';

  @override
  String get obP3Body =>
      'AIモデルはこの端末で動きます。一度ダウンロードすれば、飛行機の中でも、店の地下でも、どこでも編集できます。電波が切れても作業は止まりません。';

  @override
  String get obP4Title => 'フィルターではなく、本物の仕上がり';

  @override
  String get obP4Body =>
      '切り抜きはセグメンテーションモデルが背景から分離し、背景ぼかしは実際の奥行きに従い、写真は細部を取り戻して拡大できます。色をかぶせるだけの処理はしていません。';

  @override
  String get obP5Title => '写真が端末の外に出ることはありません';

  @override
  String get obP5Body =>
      'アカウントなし、アップロードなし、サーバーなし。画像やデータを集めたり、保存したり、売ったりしません。すべてこの端末の中に残り、アプリのデータを消せば削除できます。';

  @override
  String get obPrivB1 => '画像がこの端末の外に出ることはありません';

  @override
  String get obPrivB2 => 'アカウントもログインも不要';

  @override
  String get obPrivB3 => 'データを販売・共有しません';

  @override
  String get obPrivB4 => 'いつでもすべて削除できます';

  @override
  String get obPrivReadFull => 'プライバシーポリシー全文を読む';

  @override
  String settingsFreeTierSub(int count) {
    return 'すべてのツールが使え、月$count枚まで。';
  }

  @override
  String get chatNeedImage => '先に画像をアップロードしてください';

  @override
  String get chatQuotaExhausted => '月間の無料枠を使い切りました。続けるには Pro にアップグレードしてください。';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'この編集には $cost クレジットが必要です。所持数は $have です。';
  }

  @override
  String chatDoneIn(int ms) {
    return '$ms ミリ秒で完了';
  }

  @override
  String get chatEditFailed => 'この編集を完了できませんでした。';

  @override
  String get chatConversationUnsupported => '会話による編集はオフラインでは利用できません。ローカルエディタのツールをご利用ください。';

  @override
  String get chatMaskRequired => '変更したい範囲を先に指定してください。';

  @override
  String get chatBatchUnsupported => 'ここでは一括編集を利用できません。メニューから「一括」を開いてください。';
}
