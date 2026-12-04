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
  String modelsReadyCount(Object ready, Object total) {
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
  String batchProgress(Object done, Object total) {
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
  String get compliancePassed => '合格';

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
}
