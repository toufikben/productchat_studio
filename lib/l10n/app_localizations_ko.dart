// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => '대화형 AI 제품 사진 편집';

  @override
  String get navHome => '홈';

  @override
  String get navChat => '채팅';

  @override
  String get navEditor => '편집기';

  @override
  String get navBatch => '일괄';

  @override
  String get navSettings => '설정';

  @override
  String get actionRemoveBg => '배경 제거';

  @override
  String get actionEnhance => '향상';

  @override
  String get actionShadow => '그림자';

  @override
  String get actionRecipes => '레시피';

  @override
  String get actionCheck => '확인';

  @override
  String get actionRelight => '조명 조정';

  @override
  String get actionWhiteBalance => '화이트 밸런스';

  @override
  String get actionFaceBrighten => '얼굴 밝게';

  @override
  String get actionInpaint => '개체 제거';

  @override
  String get actionExport => '내보내기';

  @override
  String get actionPortraitBlur => '인물 흐림';

  @override
  String get actionDeblur => '선명하게';

  @override
  String get actionLowLight => '저조도 보정';

  @override
  String get actionUpscaleFaithful => '충실한 확대';

  @override
  String get actionUpscaleCrisp => '선명한 확대';

  @override
  String get actionModelPacks => '모델 팩';

  @override
  String get homePickHint => '사진을 선택하면 해당 사진에 작업이 실행됩니다.';

  @override
  String get homeWorking => '처리 중…';

  @override
  String get homeWelcome => '환영합니다';

  @override
  String get homeQuickActions => '빠른 작업';

  @override
  String get homeRecent => '최근';

  @override
  String get homeSeeAll => '모두 보기';

  @override
  String get homeRemoveBg => '배경 제거';

  @override
  String get homeEnhance => '향상';

  @override
  String get homeShadow => '그림자';

  @override
  String get emptyChat => '제품 사진을 업로드하여 시작하세요';

  @override
  String get emptyChatHint => '또는 명령을 직접 입력하세요';

  @override
  String get uploadImage => '이미지 업로드';

  @override
  String get takePhoto => '사진 찍기';

  @override
  String get fromGallery => '갤러리에서';

  @override
  String get voiceInput => '음성 입력';

  @override
  String get send => '보내기';

  @override
  String get typeMessage => '명령 입력...';

  @override
  String get chatStudioTitle => '채팅 스튜디오';

  @override
  String get chatStudioWelcome => '환영합니다! 이미지를 업로드하고 명령을 입력하세요.';

  @override
  String get chatStudioType => '명령 입력...';

  @override
  String get processing => '처리 중...';

  @override
  String get done => '완료!';

  @override
  String get success => '성공';

  @override
  String get error => '오류';

  @override
  String get loading => '로딩 중...';

  @override
  String get retry => '재시도';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get confirm => '확인';

  @override
  String get yes => '예';

  @override
  String get no => '아니오';

  @override
  String get ok => '확인';

  @override
  String get apply => '적용';

  @override
  String get clear => '지우기';

  @override
  String get undo => '실행 취소';

  @override
  String get redo => '다시 실행';

  @override
  String get close => '닫기';

  @override
  String get back => '뒤로';

  @override
  String get next => '다음';

  @override
  String get skip => '건너뛰기';

  @override
  String get start => '시작하기';

  @override
  String get outOfCredits => '크레딧 부족. 업그레이드하려면 탭하세요.';

  @override
  String get featureProOnly => '이 기능은 Pro가 필요합니다. 탭하여 업그레이드.';

  @override
  String get featureDisabled => '이 기능은 개발 중입니다';

  @override
  String get modelNotReady => '모델이 로드되지 않았습니다. 설정에서 다운로드하세요.';

  @override
  String get downloadModel => '모델 다운로드';

  @override
  String get creditsRefunded => '크레딧이 환불되었습니다';

  @override
  String get voiceTitle => '음성 명령';

  @override
  String get voiceStart => '듣기 시작';

  @override
  String get voiceStop => '듣기 중지';

  @override
  String get voiceSpeak => '말하기';

  @override
  String get voiceStopSpeak => '말하기 중지';

  @override
  String get voiceListening => '듣는 중...';

  @override
  String get voiceError => '음성 오류';

  @override
  String get voiceSettings => '음성 설정';

  @override
  String get voiceFeedback => '음성 피드백';

  @override
  String get voiceLanguage => '음성 언어';

  @override
  String get voiceSpeed => '말하기 속도';

  @override
  String get voicePitch => '음조';

  @override
  String get voicePresets => '음성 프리셋';

  @override
  String get voiceSearch => '음성 검색';

  @override
  String get modelsTitle => 'AI 모델';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$total개 중 $ready개 준비됨';
  }

  @override
  String get modelsDownloadHint => '필요한 것만 다운로드하세요';

  @override
  String get modelsDownload => '다운로드';

  @override
  String get modelsCancel => '취소';

  @override
  String get modelsDelete => '삭제';

  @override
  String get modelsReady => '준비됨';

  @override
  String get modelsFailed => '실패';

  @override
  String get modelsDownloading => '다운로드 중...';

  @override
  String get modelsVerifying => '검증 중...';

  @override
  String get maskPainterTitle => '마스크 그리기';

  @override
  String get maskPainterApply => '적용';

  @override
  String get maskPainterClear => '지우기';

  @override
  String get maskPainterUndo => '실행 취소';

  @override
  String get maskPainterBrushSize => '브러시 크기';

  @override
  String get settingsAccount => '계정';

  @override
  String get settingsPro => 'Pro로 업그레이드';

  @override
  String get settingsProSub => '월 \$4.99부터';

  @override
  String get settingsCredits => '크레딧 구매';

  @override
  String get settingsCreditsSub => '계정에 크레딧 추가';

  @override
  String get settingsModels => 'AI 모델';

  @override
  String get settingsModelsSub => '모델 다운로드/삭제';

  @override
  String get settingsBrand => '브랜드 아이덴티티';

  @override
  String get settingsBrandColor => '브랜드 색상';

  @override
  String get settingsBrandFont => '선호 글꼴';

  @override
  String get settingsAppearance => '모양';

  @override
  String get settingsTheme => '테마';

  @override
  String get settingsThemeDark => '어두움';

  @override
  String get settingsThemeLight => '밝음';

  @override
  String get settingsThemeAuto => '자동';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsNotifications => '알림';

  @override
  String get settingsSound => '음향 효과';

  @override
  String get settingsHaptics => '햅틱 피드백';

  @override
  String get settingsGeneral => '일반';

  @override
  String get settingsClearCache => '캐시 지우기';

  @override
  String get settingsClearHistory => '기록 지우기';

  @override
  String get settingsAbout => '정보';

  @override
  String get settingsSupport => '지원';

  @override
  String get settingsFAQ => '자주 묻는 질문';

  @override
  String get settingsContact => '문의하기';

  @override
  String get settingsRate => '앱 평가';

  @override
  String get settingsShare => '앱 공유';

  @override
  String get settingsPrivacy => '개인정보 처리방침';

  @override
  String get settingsTerms => '서비스 약관';

  @override
  String get settingsDeveloper => '개발자 옵션';

  @override
  String get settingsMarketplace => '마켓플레이스 통합';

  @override
  String get settingsFavorites => '즐겨찾기';

  @override
  String get settingsFeedback => '피드백 보내기';

  @override
  String get settingsUpdate => '업데이트 확인';

  @override
  String get settingsAnalytics => '통계';

  @override
  String get settingsRoadmap => '로드맵';

  @override
  String get billingTitle => '업그레이드';

  @override
  String get billingUnlock => '모든 기능 잠금 해제';

  @override
  String get billingSubtitle => '무제한 이미지 • 모든 모델 • 워터마크 없음';

  @override
  String get billingLifetime => '평생 이용';

  @override
  String get billingLifetimeDesc => '일회 결제, 영구 소유';

  @override
  String get billingMonthly => 'Pro 월간';

  @override
  String get billingYearly => 'Pro 연간';

  @override
  String get billingYearlySave => '50% 절약';

  @override
  String get billingCredits => '크레딧';

  @override
  String get billingRestore => '구매 복원';

  @override
  String get billingTrial => 'Pro 7일 무료 체험';

  @override
  String get billingTrialSub => '신용카드 불필요';

  @override
  String get billingStart => '시작';

  @override
  String get billingPromoCode => '프로모션 코드가 있나요?';

  @override
  String get billingSubscription => '구독 상태';

  @override
  String get billingPaymentHistory => '결제 내역';

  @override
  String get billingNoPayments => '결제 내역 없음';

  @override
  String get billingCancel => '구독 취소';

  @override
  String get batchTitle => '일괄 처리';

  @override
  String get batchSelect => '선택';

  @override
  String get batchProcess => '모두 처리';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total 처리됨';
  }

  @override
  String get batchProOnly => '일괄 처리는 Pro 기능입니다';

  @override
  String get complianceTitle => '규정 준수 확인';

  @override
  String get complianceSelectPlatform => '플랫폼 선택';

  @override
  String get complianceCheck => '확인';

  @override
  String compliancePassed(String platform) {
    return '$platform에 준비됨';
  }

  @override
  String get complianceIssues => '문제 발견됨';

  @override
  String get historyTitle => '기록';

  @override
  String get historyEmpty => '기록이 없습니다';

  @override
  String get historyEmptySub => '편집 내역이 여기에 표시됩니다';

  @override
  String get brandTitle => '브랜드 아이덴티티';

  @override
  String get brandLogo => '로고';

  @override
  String get brandColor => '브랜드 색상';

  @override
  String get brandFont => '글꼴';

  @override
  String get brandTagline => '태그라인 (선택)';

  @override
  String get brandWatermark => '워터마크 표시';

  @override
  String get brandPreview => '미리보기';

  @override
  String get brandSave => '브랜드 저장';

  @override
  String get errorNetwork => '인터넷 연결 없음';

  @override
  String get errorGeneric => '문제가 발생했습니다';

  @override
  String get errorDecode => '이미지 디코딩 실패';

  @override
  String get errorModelMissing => '모델이 다운로드되지 않음';

  @override
  String get errorPermissionDenied => '권한 거부됨';

  @override
  String get errorStorageFull => '저장 공간 가득 참';

  @override
  String get confirmDelete => '삭제하시겠습니까?';

  @override
  String get confirmDeleteMessage => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get confirmClear => '지우시겠습니까?';

  @override
  String get confirmClearMessage => '모든 항목이 제거됩니다.';

  @override
  String get actionText => '텍스트';

  @override
  String get actionLayers => '레이어';

  @override
  String get actionStraighten => '수평 맞추기';

  @override
  String get actionFixAngle => '각도 보정';

  @override
  String get actionQuality => '품질';

  @override
  String get actionAutoFrame => '자동 프레임';

  @override
  String get actionReadLabel => '라벨 읽기';

  @override
  String get editorTitle => '편집기';

  @override
  String get editorReset => '초기화';

  @override
  String get editorDone => '완료';

  @override
  String get editorNoImage => '먼저 채팅에서 이미지를 올리세요';

  @override
  String get editorNoText => '이 사진에서 텍스트를 찾지 못했습니다.';

  @override
  String get editorExportFailed => '내보내기에 실패했습니다. 다시 시도하세요.';

  @override
  String get editorExported => '내보냄';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsTierLifetime => '평생 버전 활성';

  @override
  String get settingsTierPro => '프로 활성';

  @override
  String get settingsTierFree => '무료';

  @override
  String get settingsTierLifetimeSub => '기기에 영구 적용됩니다.';

  @override
  String get settingsRestorePurchases => '구매 복원';

  @override
  String get settingsViewPlans => '프로 및 평생 요금제 보기';

  @override
  String get settingsSubscriptionStatus => '구독 상태';

  @override
  String get settingsManagePlan => '요금제 관리';

  @override
  String get settingsPromoCode => '프로모 코드';

  @override
  String get settingsRedeemCode => '코드 사용';

  @override
  String get settingsLocalUsage => '기기 내 사용 통계';

  @override
  String get settingsInviteFriends => '친구 초대';

  @override
  String get settingsEarnCredits => '추천으로 크레딧 받기';

  @override
  String get settingsSeeUpcoming => '향후 기능 보기';

  @override
  String get settingsBatchProcessing => '일괄 처리';

  @override
  String get settingsModelsAndCapabilities => '모델 및 기능';

  @override
  String get settingsPrivacyAndTerms => '개인정보 및 약관';

  @override
  String get settingsReviewChecklist => '검토 목록';

  @override
  String get settingsGettingStarted => '시작하기';

  @override
  String get settingsAboutSub => '버전, 링크, 크레딧';

  @override
  String get settingsGetLatest => '최신 버전 받기';

  @override
  String get settingsYourSavedImages => '저장한 이미지';

  @override
  String get settingsHelpUsImprove => '개선을 도와주세요';

  @override
  String get settingsEditorPresets => '편집기 프리셋';

  @override
  String get settingsSaveCombinations => '작업 조합 저장';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => '음성 및 오디오';

  @override
  String get settingsVoiceSettings => '음성 설정';

  @override
  String get settingsLanguageSpeedPitch => '언어, 속도, 음높이';

  @override
  String get settingsVoicePresets => '음성 프리셋';

  @override
  String get settingsSavedVoiceCommands => '저장한 음성 명령';

  @override
  String get settingsVoiceSearch => '음성 검색';

  @override
  String get settingsSearchByVoice => '음성으로 기록 검색';

  @override
  String get settingsConfigureLocally => '기기에서 설정';

  @override
  String get settingsProRequired => '프로 또는 평생 버전 필요';

  @override
  String get settingsFullHistory => '전체 편집 기록';

  @override
  String get settingsLatestFive => '최근 편집 5건';

  @override
  String get settingsUpTo100 => '최대 100장';

  @override
  String get settingsManagedByPlay => 'Google Play에서 관리';

  @override
  String get chatSelectImage => '제품 이미지 선택';

  @override
  String get chatChangeImage => '이미지 변경';

  @override
  String get chatSmartSuggestions => '스마트 제안';

  @override
  String get chatProEnabled => '프로 활성';

  @override
  String get chatProEnabledSub => '사용 가능한 모든 기기 내 작업이 활성화되어 있습니다.';

  @override
  String chatFreeSub(int count) {
    return '모든 도구, 월 $count장 • 워터마크';
  }

  @override
  String get chatRemoveBg => '배경 제거';

  @override
  String get chatSmartProductPhoto => '스마트 제품 사진';

  @override
  String get chatOpenEditor => '편집기 열기';

  @override
  String get chatSelectToBegin => '시작하려면 제품 이미지를 선택하세요';

  @override
  String get homeNoProjects => '아직 프로젝트가 없습니다';

  @override
  String get homeCreateFirst => '첫 제품 사진 만들기';

  @override
  String get homeWelcomeBack => '환영합니다';

  @override
  String get chatRemoveBgHint => '이 사진의 배경 제거';

  @override
  String get chatSmartPhotoHint => '이 기기에서 스마트 제품 사진 만들기';

  @override
  String get chatBgFailed => '배경 제거에 실패했습니다.';

  @override
  String get chatSmartFailed => '스마트 제품 사진 생성에 실패했습니다.';

  @override
  String get chatPickFailed => '이 이미지를 열 수 없습니다.';

  @override
  String get suggestDarkTitle => '이미지가 어둡습니다';

  @override
  String get suggestDarkBody => '밝기가 낮습니다. 밝게 할까요?';

  @override
  String get suggestBrightTitle => '이미지가 너무 밝습니다';

  @override
  String get suggestBrightBody => '너무 밝습니다. 하이라이트를 줄일까요?';

  @override
  String get suggestLowResTitle => '해상도가 낮습니다';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. 확대할까요?';
  }

  @override
  String get suggestBusyBgTitle => '배경이 복잡합니다';

  @override
  String get suggestBusyBgBody => '배경을 제거해 깔끔하게 만들까요?';

  @override
  String get suggestFlatBgTitle => '단색 배경';

  @override
  String get suggestFlatBgBody => '이 사진은 깔끔하게 오려낼 수 있습니다';

  @override
  String get suggestNoShadowTitle => '그림자 없음';

  @override
  String get suggestNoShadowBody => '입체감을 위해 사실적인 그림자를 넣을까요?';

  @override
  String get suggestSmallTitle => '제품이 작아 보입니다';

  @override
  String suggestSmallBody(String percent) {
    return '제품이 화면의 $percent%를 차지합니다. 더 가깝게 자를까요?';
  }

  @override
  String get suggestAspectTitle => '정사각형이 아닙니다';

  @override
  String get suggestAspectBody => '마켓플레이스는 1:1을 선호합니다';

  @override
  String get splashTagline => '기기 내 AI로 제품 사진 편집';

  @override
  String get batchUnderDevelopment => '일괄 처리는 아직 사용할 수 없습니다';

  @override
  String get batchEnabled => '일괄 처리 활성';

  @override
  String get batchRequiresPro => '일괄 처리에는 Pro 또는 평생 이용권이 필요합니다';

  @override
  String get batchUpTo100 => '한 번에 최대 100장까지.';

  @override
  String get batchChooseOperation => '작업 선택';

  @override
  String get batchSameOperation => '선택한 모든 이미지에 같은 기기 내 작업을 적용합니다.';

  @override
  String get batchSelectImages => '이미지 선택';

  @override
  String batchRetryFailed(int count) {
    return '실패 항목 다시 시도 ($count)';
  }

  @override
  String get batchRetryItem => '이 이미지 다시 시도';

  @override
  String get batchPause => '일시 중지';

  @override
  String get batchResume => '계속';

  @override
  String get batchAddShadow => '그림자 추가';

  @override
  String get paywallTitle => 'ProductChat Studio 잠금 해제';

  @override
  String get paywallAvailableCredits => '사용 가능한 크레딧';

  @override
  String get paywallFreeMonthly => '월 무료 이미지';

  @override
  String get paywallFreeAnyTool => '모든 도구, 워터마크 포함';

  @override
  String get paywallTrialTitle => 'Pro 7일 무료 체험';

  @override
  String get paywallTrialSub => '신용카드 필요 없음';

  @override
  String get paywallStart => '시작';

  @override
  String get paywallHavePromo => '프로모션 코드가 있으신가요?';

  @override
  String get paywallSectionLifetime => '평생 이용';

  @override
  String get paywallSectionSubscriptions => '구독';

  @override
  String get paywallSectionCredits => '크레딧';

  @override
  String get paywallNotConfigured => '상품이 아직 Google Play에 없습니다.';

  @override
  String get paywallRetryPlay => 'Google Play 연결 다시 시도';

  @override
  String get paywallFinePrint =>
      'Google Play 가격은 확인되는 대로 표시됩니다. 대기 중이거나 실패했거나 복원된 소모성 구매에는 크레딧이 추가되지 않습니다. Pro 이용에는 확인된 구매 권한이 필요합니다.';

  @override
  String get paywallLifetimeTitle => '평생 Pro';

  @override
  String get paywallLifetimeSub => '모든 Pro 기능을 영구히';

  @override
  String paywallSubTitle(String name) {
    return '$name — Pro 구독';
  }

  @override
  String get paywallSubSub => 'Pro 이용; 별도로 확인됩니다';

  @override
  String paywallCreditsCount(int count) {
    return '크레딧 $count개';
  }

  @override
  String get modelsPrivacy => '모든 처리는 이 기기에서 실행되며 아무것도 업로드되지 않습니다.';

  @override
  String get modelsAllOffline => '모든 기능을 오프라인으로 사용할 수 있습니다';

  @override
  String modelsMbLeft(int mb) {
    return '${mb}MB 남음 · 한 번 받으면 오프라인 사용';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '기능 $count개 · ${mb}MB';
  }

  @override
  String get modelsInstalled => '설치됨';

  @override
  String get modelsInstalling => '설치 중…';

  @override
  String modelsInstallMb(int mb) {
    return '${mb}MB 설치';
  }

  @override
  String get modelsRetry => '다시 시도';

  @override
  String get modelsInstall => '설치';

  @override
  String modelsRemoveHint(String name) {
    return '$name 제거';
  }

  @override
  String get modelsDownloadFailed => '다운로드 실패';

  @override
  String get modelsCorrupt => '다운로드가 손상되었습니다. 설치를 다시 누르세요.';

  @override
  String get modelsDownloadFailedHint => '다운로드 실패. 연결을 확인하고 다시 시도하세요.';

  @override
  String get modelsPackCutClean => '배경 제거, 객체 지우기, 터치로 선택';

  @override
  String get modelsPackLightDepth => '실제 깊이, 접지 그림자, 스튜디오 조명, 품질 점수';

  @override
  String get modelsPackDetail => '충실한 확대, 디테일 복원, 노이즈 제거';

  @override
  String get modelsPackText => '라벨 읽기, 인쇄된 글자 지우기, 사람과 제품 분리';

  @override
  String get modelsPackNameCutClean => '자르기 및 정리';

  @override
  String get modelsPackNameLightDepth => '조명과 형태';

  @override
  String get modelsPackNameDetail => '디테일과 선명도';

  @override
  String get modelsPackNameText => '텍스트와 감지';

  @override
  String errModelMissingPack(String pack) {
    return '다운로드가 하나 더 필요합니다 — 설정 → 모델 팩에서 $pack.';
  }

  @override
  String get errModelMissingGeneric => '이 도구에는 모델 팩이 필요합니다. 설정 → 모델 팩을 여세요.';

  @override
  String get errShadow => '이 사진에 그림자를 추가할 수 없습니다.';

  @override
  String get errRelight => '이 사진의 조명을 바꿀 수 없습니다.';

  @override
  String get errPortraitBlur => '배경 흐림을 적용할 수 없습니다.';

  @override
  String get errRestore => '사진을 복원할 수 없습니다.';

  @override
  String get errUpscale => '사진을 확대할 수 없습니다.';

  @override
  String get errInference => '모델이 이 사진을 처리할 수 없습니다.';

  @override
  String get errInpaint => '지운 영역을 채울 수 없습니다.';

  @override
  String get errDepth => '이 사진의 깊이를 읽을 수 없습니다.';

  @override
  String get errOutputInvalid => '결과가 비어 있습니다. 다시 시도하세요.';

  @override
  String get errOutputUnreadable => '결과를 열 수 없습니다. 다시 시도하세요.';

  @override
  String get errRestoreOutputUnreadable => '복원된 이미지를 열 수 없습니다.';

  @override
  String get errDecode => '이 이미지 형식을 열 수 없습니다.';

  @override
  String get errEncode => '결과를 저장할 수 없습니다.';

  @override
  String get errNoStraightLines =>
      '이 사진에는 맞출 직선 모서리가 없습니다. 책상, 벽, 종이 가장자리가 보이는 사진을 사용해 보세요.';

  @override
  String get errAlreadyLevel => '이 사진은 이미 수평입니다.';

  @override
  String get errNoQuadrilateral =>
      '네 모서리를 찾지 못했습니다. 종이나 상자 전체가 들어오게 다시 찍어 주세요.';

  @override
  String get errSaliencyFailed => '이 사진에서 피사체 위치를 파악할 수 없습니다.';

  @override
  String get errSaliencyUnreadable => '피사체 위치를 읽을 수 없습니다. 다시 시도하세요.';

  @override
  String get errNoSalientRegion => '이 사진에는 돋보이는 것이 없습니다. 피사체가 분명한 사진을 사용해 보세요.';

  @override
  String get errNoColorCast => '이 사진의 색은 이미 올바르게 보여 아무것도 바꾸지 않았습니다.';

  @override
  String get errNoFaceFound => '이 사진에서 얼굴을 찾지 못했습니다. 이 도구는 인물 사진용입니다.';

  @override
  String get errFaceFailed => '이 사진의 얼굴을 밝게 할 수 없습니다.';

  @override
  String get errOutOfMemory => '이 사진은 이 기기에 너무 큽니다. 더 작은 사진을 사용해 보세요.';

  @override
  String get errDelegate => '이 기기에서 모델을 실행할 수 없습니다. 더 작은 사진에서는 될 수 있습니다.';

  @override
  String get errPermission => '이 파일을 열려면 앱 권한이 필요합니다.';

  @override
  String get errNoSpace => '결과를 저장할 여유 공간이 없습니다.';

  @override
  String get errFileGone => '그 사진을 더 이상 사용할 수 없습니다. 다시 선택하세요.';

  @override
  String get errFallback => '잘 되지 않았습니다.';

  @override
  String get errGatePro => '이 도구에는 Pro가 필요합니다. 배지를 눌러 업그레이드하세요.';

  @override
  String errGateQuota(int count) {
    return '이번 달 무료 $count장을 모두 사용했습니다. 계속하려면 Pro로 업그레이드하세요.';
  }

  @override
  String get errGateCredits => '이 도구에 필요한 크레딧이 부족합니다. 크레딧 화면을 여세요.';

  @override
  String get errWatermark => '무료 워터마크를 적용할 수 없어 아무것도 저장하지 않았습니다.';

  @override
  String get errCreditsMoved => '편집이 끝나기 전에 크레딧이 변경되었습니다. 다시 시도하세요.';

  @override
  String get errQuotaRace => '편집이 끝나기 전에 무료 장수가 소진되었습니다. Pro로 업그레이드하세요.';

  @override
  String get chatHistoryTitle => '채팅 기록';

  @override
  String get chatHistoryClearTitle => '기록을 지울까요?';

  @override
  String get chatHistoryClearBody => '되돌릴 수 없습니다';

  @override
  String get chatHistoryEmptyTitle => '아직 기록이 없습니다';

  @override
  String get chatHistoryEmptySub => '편집 내용이 여기에 표시됩니다';

  @override
  String get historyOpRemoveBg => '배경 제거됨';

  @override
  String get historyOpEnhance => '개선됨';

  @override
  String get historyOpShadow => '그림자 추가됨';

  @override
  String get historyOpRelight => '조명 변경됨';

  @override
  String get historyOpWhiteBalance => '색상 균형 조정됨';

  @override
  String get historyOpInpaint => '객체 제거됨';

  @override
  String get historyOpDeblur => '선명하게 함';

  @override
  String get historyOpLowLight => '밝게 함';

  @override
  String get historyOpUpscale => '확대됨';

  @override
  String get historyOpPortraitBlur => '배경 흐림';

  @override
  String get historyOpFaceBrighten => '얼굴 밝게 함';

  @override
  String get historyOpStraighten => '수평 조정됨';

  @override
  String get historyOpPerspectiveFix => '원근 보정됨';

  @override
  String get historyOpAiEdit => 'AI 편집';

  @override
  String get timeJustNow => '방금';

  @override
  String timeMinutesAgo(int count) {
    return '$count분 전';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count시간 전';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count일 전';
  }

  @override
  String get smartAnalysisTitle => '스마트 분석';

  @override
  String get ratingTitle => 'ProductChat이 마음에 드시나요?';

  @override
  String get ratingRateNow => '지금 평가하기';

  @override
  String get errorBoundaryTitle => '문제가 발생했습니다';

  @override
  String get errorBoundaryBody => '오류를 기록했습니다. 다시 시도하거나 앱을 재시작하세요.';

  @override
  String get betaGotIt => '확인';

  @override
  String get later => '나중에';

  @override
  String get ratingBody => '평가는 저희가 개선하고 더 많은 판매자에게 다가가는 데 도움이 됩니다.';

  @override
  String get errorDetails => '오류 세부정보';

  @override
  String get debugDetails => '세부정보';

  @override
  String get errorUnknown => '알 수 없음';

  @override
  String get errorNoStack => '스택 추적 없음';

  @override
  String get betaBadge => '베타';

  @override
  String get soonBadge => '곧';

  @override
  String get betaFeatureTitle => '베타 기능';

  @override
  String get betaFeatureBody => '이 기능은 베타입니다. 의견을 보내주시면 개선에 도움이 됩니다.';

  @override
  String get betaMiGan => '처음 사용할 때 약 30MB 모델을 내려받습니다';

  @override
  String get betaRealEsrgan => '처음 사용할 때 약 67MB 모델을 내려받습니다';

  @override
  String get betaBatch => '베타: 한 번에 최대 50장 권장';

  @override
  String get betaBrand => '베타 — 의견을 보내주시면 개선에 도움이 됩니다';

  @override
  String get betaRecipes => '원탭 레시피 — 베타 품질';

  @override
  String get betaRelight => '고급 조명 — 의견을 환영합니다';

  @override
  String get subTitle => '구독';

  @override
  String get subLifetimePro => '평생 프로';

  @override
  String get subProActive => '프로 활성';

  @override
  String get subFreeTrial => '무료 체험';

  @override
  String get subFreeTier => '무료 요금제';

  @override
  String get subForeverYours => '영원히 당신의 것';

  @override
  String subRenewsIn(int count) {
    return '$count일 후 갱신됩니다';
  }

  @override
  String subDaysRemaining(int count) {
    return '$count일 남음';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '이번 달 무료 이미지 $total장 중 $remaining장';
  }

  @override
  String get subFreeQuota => '무료 할당량';

  @override
  String get subUsed => '사용';

  @override
  String get subRemaining => '남음';

  @override
  String get subNextReset => '다음 초기화';

  @override
  String get subCreditsBalance => '크레딧 잔액';

  @override
  String subCreditsCount(int count) {
    return '크레딧 $count개';
  }

  @override
  String get subBuyMore => '더 구매';

  @override
  String get subUpgradeToPro => '프로로 업그레이드';

  @override
  String get subPaymentHistory => '결제 내역';

  @override
  String get subNoPayments => '아직 결제 내역이 없습니다';

  @override
  String get subManage => '관리';

  @override
  String get subRestorePurchases => '구매 복원';

  @override
  String get subPurchasesRestored => '구매를 복원했습니다';

  @override
  String get subRefundPolicy => '환불 정책';

  @override
  String get subCancelSubscription => '구독 취소';

  @override
  String get subCancelTitle => '구독을 취소할까요?';

  @override
  String get subCancelBody =>
      '취소하려면 앱 스토어 설정으로 이동하세요:\n\n• Google Play: 구독\n• App Store: 구독';

  @override
  String get promoTitle => '프로모 코드';

  @override
  String get promoHeading => '프로모 코드가 있으신가요?';

  @override
  String get promoSubheading => '아래에 입력하고 보상을 받으세요';

  @override
  String get promoRedeem => '사용하기';

  @override
  String get promoDebugExamples => '예시 코드(디버그 빌드 전용):';

  @override
  String promoCreditsAdded(int count) {
    return '크레딧 $count개를 추가했습니다';
  }

  @override
  String promoProActivated(int count) {
    return '$count일 동안 프로가 활성화되었습니다';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count% 할인이 적용되었습니다';
  }

  @override
  String get promoApplied => '코드가 적용되었습니다';

  @override
  String get promoEnterCode => '코드를 입력하세요';

  @override
  String get promoAlreadyUsed => '이미 사용한 코드입니다';

  @override
  String get promoInvalid => '유효하지 않은 코드입니다';

  @override
  String get promoExpired => '코드가 만료되었습니다';

  @override
  String get refundTitle => '환불 정책';

  @override
  String get refundUpdated => '최종 업데이트: 2026년 9월 15일';

  @override
  String get refundPrecedence =>
      '이 번역은 편의를 위해 제공됩니다. 영어 버전과 차이가 있을 경우 영어 버전이 우선합니다.';

  @override
  String get refundS1Title => '1. 개요';

  @override
  String get refundS1Body =>
      'ProductChat Studio에 만족하시길 바랍니다. 만족하지 못하셨다면 이 정책에서 선택지를 안내합니다.';

  @override
  String get refundS2Title => '2. 구독';

  @override
  String get refundS2Body =>
      '구독은 Google Play 또는 App Store에서 관리합니다.\n\n구독 환불:\n• 48시간 이내: 앱 스토어에 직접 문의하세요\n• 48시간 이후: 환불은 스토어 재량입니다\n• 취소: 결제 기간이 끝날 때까지 Pro를 유지합니다';

  @override
  String get refundS3Title => '3. 크레딧';

  @override
  String get refundS3Body =>
      '크레딧은 처음 사용할 때 차감됩니다.\n\n환불 가능:\n• 구매 후 14일 이내의 미사용 크레딧\n• 결제 처리 수수료를 제외한 전액\n\n환불 불가:\n• 이미 작업에 사용한 크레딧\n• 구매 후 14일이 지난 크레딧';

  @override
  String get refundS4Title => '4. 평생 구매';

  @override
  String get refundS4Body =>
      '평생 구매는 사용하지 않은 경우 14일 이내에 환불할 수 있습니다.\n\n14일 이후에는 다음 경우에만 환불됩니다:\n• 사용을 막는 기술적 장애\n• 실수로 인한 중복 구매\n• 확인된 무단 거래';

  @override
  String get refundS5Title => '5. 지불 거절';

  @override
  String get refundS5Body =>
      '은행에 지불 거절(이의 제기)을 신청하면:\n• Pro 접근이 즉시 정지됩니다\n• 계정에 플래그가 지정됩니다\n• 남은 크레딧이 소멸될 수 있습니다\n• 접근을 복원하려면 다시 구매해야 합니다\n\n먼저 support@productchat.app으로 문의해 주시기 바랍니다';

  @override
  String get refundS6Title => '6. 무료 체험';

  @override
  String get refundS6Body =>
      '7일 무료 체험은 사용자당 한 번 제공됩니다.\n\n체험:\n• Pro 전체 접근 권한을 부여합니다\n• 구독하지 않으면 무료 요금제로 전환됩니다(요금 없음)\n• 같은 계정에서 반복할 수 없습니다';

  @override
  String get refundS7Title => '7. 문의';

  @override
  String get refundS7Body =>
      '환불 요청:\n이메일: refunds@productchat.app\n응답 시간: 48시간 이내\n\n다음을 포함해 주세요:\n• 주문 ID\n• 환불 사유\n• 해당되는 경우 스크린샷';

  @override
  String get onboardTitle => '시작하기';

  @override
  String get onboardHeading => '기기에서 더 나은 상품 사진을 만드세요';

  @override
  String get onboardBody =>
      '이미지를 고르고 배경을 지우거나 빛을 개선한 뒤, 내보내기 전에 결과를 확인하세요. 로컬 작업은 이미지를 업로드하지 않습니다.';

  @override
  String get onboardStart => '편집 시작';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => '웹사이트';

  @override
  String get aboutContact => '문의';

  @override
  String get aboutPrivacy => '개인정보 처리방침';

  @override
  String get aboutTerms => '서비스 약관';

  @override
  String get aboutOpenSource => '오픈 소스';

  @override
  String get aboutModelLicenses => '모델 라이선스';

  @override
  String get aboutView => '보기';

  @override
  String get aboutMadeWith => 'ProductChat 팀이 정성을 담아 만들었습니다';

  @override
  String get routePageNotFound => '페이지를 찾을 수 없습니다';

  @override
  String get routeGoHome => '홈으로 가기';

  @override
  String get routeUnableToOpen => '열 수 없습니다';

  @override
  String get routeImageRequired => '이미지가 필요합니다.';

  @override
  String get routeComparisonRequired => '비교하려면 이미지 두 장이 필요합니다.';

  @override
  String get historyClearTooltip => '기록 지우기';

  @override
  String get historyEmptyEdits => '아직 성공한 편집이 없습니다.';

  @override
  String get historyDeleteTooltip => '기록 항목 삭제';

  @override
  String historyFreeLimit(int count) {
    return '무료 버전은 최근 성공한 편집 $count개를 표시합니다. 프로와 평생 이용권은 전체 기록을 엽니다.';
  }

  @override
  String get timelineTitle => '타임라인';

  @override
  String get timelineAll => '전체';

  @override
  String get timelineEmptyTitle => '아직 활동이 없습니다';

  @override
  String get timelineEmptySub => '편집 내역이 시간순으로 여기에 표시됩니다';

  @override
  String get timelineToday => '오늘';

  @override
  String get timelineYesterday => '어제';

  @override
  String get timelineUnknownDate => '알 수 없는 날짜';

  @override
  String get recipesTitle => '레시피';

  @override
  String get recipeCleanTitle => '배경 정리';

  @override
  String get recipeCleanBody => '기기에서 배경을 지운 뒤 투명한 결과를 확인하세요.';

  @override
  String get recipeShadowTitle => '제품 그림자';

  @override
  String get recipeShadowBody =>
      '제품 자체의 깊이에서 만든 그림자로 바닥에 놓습니다. 프로 또는 평생 이용권이 필요합니다.';

  @override
  String get recipeExportTitle => '내보내기 준비';

  @override
  String get recipeExportBody => '편집 결과를 확인한 뒤 출력 형식과 크기를 선택하세요.';

  @override
  String get presetsTitle => '편집기 프리셋';

  @override
  String get presetsEmptyTitle => '아직 프리셋이 없습니다';

  @override
  String get presetsEmptySub => '자주 쓰는 작업 조합을 저장하세요';

  @override
  String get presetsNew => '새 프리셋';

  @override
  String get presetsNameHint => '프리셋 이름';

  @override
  String presetsCount(int count) {
    return '작업 $count개';
  }

  @override
  String get brandPrimaryColor => '기본 색상';

  @override
  String get brandSecondaryColor => '보조 색상';

  @override
  String get brandSaved => '브랜드를 저장했습니다';

  @override
  String get brandUpload => '업로드';

  @override
  String get complianceReviewTitle => '검토 체크리스트';

  @override
  String get complianceGuidelinesOnly => '안내일 뿐 — 법적 인증이 아닙니다';

  @override
  String get complianceReviewBeforeUse => '상업적 사용 전에 검토하세요';

  @override
  String get complianceItemOwnership => '원본 이미지를 소유했거나 편집할 권한이 있는지 확인하세요.';

  @override
  String get complianceItemEdges => '가장자리, 텍스트, 로고, 생성된 그림자를 확인하세요.';

  @override
  String get complianceItemLicence => '선택한 모델과 결과물이 사용 목적에 허용되는지 확인하세요.';

  @override
  String get complianceDisclaimer =>
      '이 체크리스트는 안내이며 법률 자문이 아닙니다. 권리, 라이선스, 규제 준수를 인증하지 않습니다.';

  @override
  String get analyticsTitle => '통계';

  @override
  String get analyticsTotalEvents => '전체 이벤트';

  @override
  String get analyticsEventTypes => '이벤트 유형';

  @override
  String get analyticsTopEvents => '상위 이벤트';

  @override
  String get analyticsEmptyTitle => '아직 이벤트가 없습니다';

  @override
  String get analyticsEmptySub => '사용 통계가 여기에 표시됩니다';

  @override
  String get roadmapTitle => '제품 로드맵';

  @override
  String get roadmapComingSoon => '곧 제공 예정';

  @override
  String get roadmapComingSoonSub => '다음 릴리스를 위해 준비 중인 기능';

  @override
  String roadmapPhase(int count) {
    return '$count단계';
  }

  @override
  String get roadmapPlanned => '예정';

  @override
  String get roadmapVirtualModelsTitle => 'AI 가상 모델';

  @override
  String get roadmapVirtualModelsBody => '마네킹을 AI로 생성한 사람 모델로 교체합니다';

  @override
  String get roadmapImageToVideoTitle => '이미지를 동영상으로';

  @override
  String get roadmapImageToVideoBody => '제품 사진을 짧은 동영상으로 만듭니다';

  @override
  String get roadmapColorChangeTitle => '제품 색상 변경';

  @override
  String get roadmapColorChangeBody => '다시 촬영하지 않고 제품 색상을 바꿉니다';

  @override
  String get roadmapLifestyleTitle => '라이프스타일 장면';

  @override
  String get roadmapLifestyleBody => '제품을 나무, 대리석 등 위에 배치합니다';

  @override
  String get roadmapAbTestingTitle => 'A/B 테스트';

  @override
  String get roadmapAbTestingBody => '두 이미지를 비교해 더 나은 쪽을 고릅니다';

  @override
  String get roadmapCompetitorTitle => '경쟁사 분석';

  @override
  String get roadmapCompetitorBody => '내 이미지를 경쟁사와 비교해 보세요';

  @override
  String get roadmap3dTitle => '3D 제품 시각화';

  @override
  String get roadmap3dBody => '사진을 3D 모델로 변환합니다';

  @override
  String get roadmapArTitle => 'AR 미리보기';

  @override
  String get roadmapArBody => '실제 공간에서 제품을 미리 보세요';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => 'Shopify 또는 WooCommerce와 연결합니다';

  @override
  String get roadmapCloudTitle => '클라우드 동기화';

  @override
  String get roadmapCloudBody => '여러 기기 간에 동기화합니다';

  @override
  String get voiceSearchHint => '검색... 예: \"오늘의 배경\"';

  @override
  String voiceListeningWith(String text) {
    return '듣는 중: \"$text\"';
  }

  @override
  String get voiceNoResults => '결과가 없습니다 — 다른 검색어를 시도하세요';

  @override
  String get aiDescriptionTitle => 'AI 설명';

  @override
  String aiDescriptionError(String message) {
    return '오류: $message';
  }

  @override
  String get aiDescTitleLabel => '제목';

  @override
  String get aiDescBodyLabel => '설명';

  @override
  String get aiDescTagsLabel => '태그';

  @override
  String get aiDescSwitchToEnglish => '영어로 전환';

  @override
  String get aiDescSwitchToArabic => '아랍어로 전환';

  @override
  String get copied => '복사했습니다';

  @override
  String get favoritesTitle => '즐겨찾기';

  @override
  String get favoritesEmptyTitle => '아직 즐겨찾기가 없습니다';

  @override
  String get favoritesEmptySub => '하트를 눌러 최고의 이미지를 저장하세요';

  @override
  String get voicePresetsEmptyTitle => '아직 프리셋이 없습니다';

  @override
  String get voicePresetsEmptySub => '자주 쓰는 음성 명령을 저장하세요';

  @override
  String get voicePresetsLoadDefaults => '기본값 불러오기';

  @override
  String get voicePresetNew => '새 음성 프리셋';

  @override
  String get voicePresetPhrase => '음성 문구';

  @override
  String get voicePresetPhraseHint => '배경 제거';

  @override
  String get voicePresetOperation => '작업';

  @override
  String get voiceFeedbackSub => '음성으로 작업을 확인합니다';

  @override
  String get voiceAutoSpeak => '결과 자동 읽기';

  @override
  String get voiceAutoSpeakSub => '결과를 소리 내어 읽습니다';

  @override
  String get voiceWakeWord => '호출어';

  @override
  String get voiceWakeWordSub => '곧 제공 예정';

  @override
  String get voiceSectionFeatures => '기능';

  @override
  String get voiceSectionLanguage => '언어';

  @override
  String get voiceSectionSpeech => '음성';

  @override
  String get voiceSectionTest => '테스트';

  @override
  String get voiceSectionAvailable => '사용 가능한 음성';

  @override
  String get voiceTestText => '테스트 텍스트';

  @override
  String get voiceTestHint => '읽을 내용을 입력하세요';

  @override
  String get tipsTitle => '팁과 요령';

  @override
  String get tipsGetStarted => '시작하기';

  @override
  String get tipsChatTitle => '이미지와 대화하세요';

  @override
  String get tipsChatBody => '\"배경 제거\" 또는 \"그림자 추가\"를 입력하면 AI가 나머지를 처리합니다.';

  @override
  String get tipsAnalysisTitle => 'AI가 개선안을 제안하게 하세요';

  @override
  String get tipsAnalysisBody => '이미지를 업로드하면 최대 5개의 제안과 함께 자동 분석됩니다.';

  @override
  String get tipsVoiceTitle => '음성 명령을 사용하세요';

  @override
  String get tipsVoiceBody => '마이크를 누르고 17개 언어로 명령을 말하세요.';

  @override
  String get tipsBatchTitle => '한 번에 100장의 이미지 처리';

  @override
  String get tipsBatchBody => '자동 배경 제거로 여러 이미지를 한 번에 처리하세요.';

  @override
  String get tipsBrandTitle => '브랜드를 저장하세요';

  @override
  String get tipsBrandBody => '로고, 색상, 글꼴을 모든 내보내기에 적용하세요.';

  @override
  String get tipsComplianceTitle => '마켓플레이스 규정 준수 확인';

  @override
  String get tipsComplianceBody => '이미지를 Amazon, Etsy, Shopify 요구사항과 대조하세요.';

  @override
  String get tipsModelsTitle => 'AI 모델 다운로드';

  @override
  String get tipsModelsBody => '배경 제거부터 텍스트 인식까지 필요한 팩을 설치하세요.';

  @override
  String get tipsPrivacyTitle => '사진은 비공개로 유지됩니다';

  @override
  String get tipsPrivacyBody => '모든 처리는 기기에서 이루어집니다. 아무것도 업로드되지 않습니다.';

  @override
  String get supportTitle => '지원';

  @override
  String get supportBeforeTitle => '지원에 문의하기 전에';

  @override
  String get supportBeforeBody =>
      '앱 버전, Android 버전, 기기 모델, 실행한 작업, 더 작은 이미지에서도 문제가 재현되는지 기록하세요.';

  @override
  String get supportPrivacyTitle => '개인정보 안내';

  @override
  String get supportPrivacyBody =>
      '개인정보 영향를 검토하기 전에는 지원 요청에 제품 이미지나 구매 토큰을 보내지 마세요.';

  @override
  String get faqTitle => '자주 묻는 질문';

  @override
  String get faqWhereTitle => '이미지는 어디에서 처리되나요?';

  @override
  String get faqWhereBody => '로컬 편집 작업은 기기에서 실행됩니다. 로컬 파이프라인은 이미지를 업로드하지 않습니다.';

  @override
  String get faqFreeTitle => '무료 요금제에는 무엇이 포함되나요?';

  @override
  String faqFreeBody(int count) {
    return '무료에서는 Pro 전용 두 가지를 제외한 모든 도구를 UTC 기준 월 $count장까지 워터마크와 함께 사용할 수 있습니다.';
  }

  @override
  String get faqRestoreTitle => '\"구매 복원\"은 무엇을 하나요?';

  @override
  String get faqRestoreBody =>
      '복원은 Google Play에 대상 구독 또는 평생 구매 이벤트를 다시 보내도록 요청합니다. 소모성 크레딧은 복원되지 않습니다.';

  @override
  String get legalTitle => '개인정보 및 약관';

  @override
  String get legalPrivacyPolicy => '개인정보 처리방침';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio는 로컬 AI 기능을 사용할 때 선택한 제품 이미지를 기기 자체에서 처리합니다. 로컬 편집 파이프라인은 이미지를 업로드하지 않습니다. 모델 다운로드는 설정된 모델 저장소를 사용합니다.';

  @override
  String legalPublicPolicy(String url) {
    return '공개 방침: $url';
  }

  @override
  String get legalTerms => '이용 약관';

  @override
  String get legalTermsBody =>
      '편집하고 내보내는 이미지에 대한 책임은 사용자에게 있습니다. AI 결과는 편집 보조 수단이며 상업적 사용 전에 검토해야 합니다. 구매가 활성화되면 결제 및 스토어 약관이 적용됩니다.';

  @override
  String get legalRetentionTitle => '데이터 보존';

  @override
  String get legalRetentionBody =>
      '선택한 이미지와 로컬 AI 출력은 직접 공유하거나 내보내지 않는 한 기기에 남습니다. 영구 설정과 제한된 로컬 기록은 버전이 지정된 메타데이터와 함께 기기에 저장됩니다. 기록 항목을 삭제하면 파일이 아직 있을 경우 기록된 출력도 삭제됩니다. 기록을 지우면 기록된 출력이 제거됩니다. 운영체제가 캐시 파일을 삭제할 수도 있습니다.';

  @override
  String get legalOpenPolicy => '공개 개인정보 처리방침 열기';

  @override
  String get updateTitle => '업데이트 확인';

  @override
  String get updateChecking => '업데이트 확인 중...';

  @override
  String get updateAvailable => '업데이트가 있습니다!';

  @override
  String get updateUpToDate => '최신 상태입니다';

  @override
  String updateAvailableBody(String latest, String current) {
    return '버전 $latest을 사용할 수 있습니다. 현재: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return '현재 버전: $current';
  }

  @override
  String get updateNow => '지금 업데이트';

  @override
  String get updateCheckAgain => '다시 확인';

  @override
  String get feedbackTitle => '피드백 보내기';

  @override
  String get feedbackIntro => '여러분의 의견이 개선에 도움이 됩니다';

  @override
  String get feedbackCategory => '분류';

  @override
  String get feedbackBug => '버그 신고';

  @override
  String get feedbackSuggestion => '기능 제안';

  @override
  String get feedbackUi => 'UI/UX 피드백';

  @override
  String get feedbackPerformance => '성능 문제';

  @override
  String get feedbackOther => '기타';

  @override
  String get feedbackRate => '경험을 평가하세요';

  @override
  String get feedbackMessage => '메시지';

  @override
  String get feedbackMessageHint => '의견을 자세히 적어 주세요...';

  @override
  String get feedbackEmail => '이메일(선택)';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackSubmit => '보내기';

  @override
  String get feedbackEmptyMessage => '의견을 입력해 주세요';

  @override
  String get feedbackThanks => '의견을 보내 주셔서 감사합니다!';

  @override
  String get referralTitle => '친구 초대';

  @override
  String get referralYourCode => '내 개인 코드';

  @override
  String get referralShare => '공유';

  @override
  String referralSuccesses(int count) {
    return '성공한 초대: $count';
  }

  @override
  String get referralApply => '적용';

  @override
  String referralShareMessage(String link) {
    return 'ProductChat Studio를 사용해 보세요! $link';
  }

  @override
  String get marketplaceTitle => '마켓플레이스 연동';

  @override
  String get marketplaceStoreUrl => '스토어 URL';

  @override
  String get marketplaceAccessToken => '액세스 토큰';

  @override
  String get marketplaceConsumerKey => '소비자 키';

  @override
  String get marketplaceConsumerSecret => '소비자 시크릿';

  @override
  String get marketplaceConnect => '연결';

  @override
  String get marketplaceDisconnect => '연결 해제';

  @override
  String marketplaceConnected(String name) {
    return '$name 연결됨';
  }

  @override
  String referralStatusSuccess(int count) {
    return '코드가 적용되었습니다. 크레딧 $count개를 추가했습니다.';
  }

  @override
  String get referralStatusInvalid => '해당 코드는 유효하지 않습니다.';

  @override
  String get referralStatusAlreadyUsed => '이미 사용한 코드입니다.';

  @override
  String get referralStatusOwnCode => '본인의 코드입니다.';

  @override
  String get referralStatusLimitReached => '추천 한도에 도달했습니다.';

  @override
  String get marketplaceConnectedState => '연결됨';

  @override
  String get marketplaceNotConnected => '연결 안 됨';

  @override
  String get marketplaceNote => '참고';

  @override
  String get marketplaceNoteBody =>
      '연결 후에는 편집기에서 바로 이미지를 업로드할 수 있습니다. 모든 자격 증명은 기기에만 로컬로 저장됩니다.';

  @override
  String get marketplaceSave => '저장';

  @override
  String get permPhotoTitle => '사진 접근 권한';

  @override
  String get permPhotoBody =>
      'ProductChat Studio가 사진에 접근해야 편집할 제품 이미지를 선택할 수 있습니다. 이 권한은 나중에 Android 설정에서 변경할 수 있습니다.';

  @override
  String get permNotNow => '나중에';

  @override
  String get permContinue => '계속';

  @override
  String get permDisabledTitle => '사진 접근 권한이 꺼져 있습니다';

  @override
  String get permDisabledBody => '제품 이미지를 선택하려면 Android 설정에서 사진 권한을 켜세요.';

  @override
  String get permOpenSettings => '설정 열기';

  @override
  String get smartStepRemoveBg => '배경 제거 중';

  @override
  String get smartStepReplaceBg => '배경 교체 중';

  @override
  String get smartStepInpaint => '마스크 영역 채우는 중';

  @override
  String get smartStepRelight => '조명 보정 중';

  @override
  String get smartStepShadow => '제품 그림자 생성 중';

  @override
  String get smartStepCrop => '제품 구도 조정 중';

  @override
  String get smartStepEnhance => '세부 묘사 개선 중';

  @override
  String get smartStepFidelity => '제품이 그대로인지 확인 중';

  @override
  String get smartStepCompliance => '마켓플레이스 요구사항 확인 중';

  @override
  String get smartStepExport => '결과 내보내는 중';

  @override
  String get smartErrCancelled => '작업이 취소되었습니다.';

  @override
  String get smartErrNoInput => '이미지를 열 수 없습니다. 다시 선택하세요.';

  @override
  String get smartErrAnalysis => '이미지를 분석할 수 없습니다.';

  @override
  String get smartErrFidelity => '결과가 제품을 너무 많이 바꿔 저장하지 않았습니다. 더 작은 편집을 시도하세요.';

  @override
  String get smartErrExport => '내보내기에서 파일이 생성되지 않았습니다.';

  @override
  String smartErrStep(String step) {
    return '처리 단계가 실패했습니다: $step';
  }

  @override
  String fidelityColor(int percent) {
    return '색상이 $percent% 변했습니다';
  }

  @override
  String fidelitySilhouette(int percent) {
    return '제품 윤곽이 $percent% 변했습니다';
  }

  @override
  String fidelityAspect(int percent) {
    return '제품 비율이 $percent% 변했습니다';
  }

  @override
  String fidelityEdges(int percent) {
    return '가장자리 세부가 $percent% 변했습니다';
  }

  @override
  String fidelityLighting(int percent) {
    return '조명이 $percent% 변했습니다';
  }

  @override
  String get fidelityDecode => '편집된 이미지를 읽을 수 없습니다.';

  @override
  String get fidelityFailed => '제품 확인을 실행할 수 없습니다.';

  @override
  String get fidelityOk => '제품이 그대로인 것으로 보입니다.';

  @override
  String get fidelityChangedTitle => '편집으로 제품이 변경되었습니다';

  @override
  String get complianceIssueDecode => '이미지를 읽을 수 없습니다.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return '현재 $width×$height. 최소 ${minSize}px 필요합니다.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return '권장: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare => '정사각형(1:1) 이미지를 권장합니다.';

  @override
  String get complianceIssueBgNotWhite => '배경이 순수 흰색(255,255,255)이 아닙니다.';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return '제품이 $percent%를 차지합니다. Amazon은 $required% 이상을 요구합니다.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return '파일이 $mb MB입니다. $limit MB 미만을 권장합니다.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return '$expected이(가) 필요하지만 $got입니다.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'PNG에 투명 영역이 있습니다. 흰색 배경에서는 허용되지 않습니다.';

  @override
  String complianceFixResize(int size) {
    return '$size×$size로 크기 조정';
  }

  @override
  String complianceFixUpscale(int size) {
    return '$size×$size로 확대';
  }

  @override
  String get complianceFixCropSquare => '정사각형으로 자르기';

  @override
  String get complianceFixReplaceBg => '배경을 제거하거나 교체하세요';

  @override
  String get complianceFixCropCloser => '더 가깝게 자르거나 제품을 확대하세요';

  @override
  String get complianceFixCompress => '이미지를 압축하세요';

  @override
  String complianceFixReformat(String format) {
    return '$format(으)로 내보내기';
  }

  @override
  String get complianceFixFlattenWhite => '흰색 배경에 합성하세요';

  @override
  String get fidelityTitle => '제품 확인';

  @override
  String get fidelityShowDetails => '세부 정보 보기';

  @override
  String complianceNeedsWork(String platform) {
    return '$platform에 맞게 수정할 항목이 있습니다';
  }

  @override
  String get compareTitle => '비교';

  @override
  String get filtersTitle => '필터';

  @override
  String get filtersIntensity => '강도';

  @override
  String get actionRemoveText => '텍스트 지우기';

  @override
  String get actionSearchableExport => '검색 가능한 이미지';

  @override
  String get homeSectionClean => '자르기 및 정리';

  @override
  String get homeSectionLight => '빛과 형태';

  @override
  String get homeSectionDetail => '세부와 선명도';

  @override
  String get homeSectionText => '텍스트와 점검';

  @override
  String get actionPortraitCutout => '인물 누끼';

  @override
  String get actionBeautyLight => '얼굴 조명';

  @override
  String get actionTapToSelect => '탭하여 선택';

  @override
  String get tapToSelectHint => '남기고 싶은 물체를 탭하세요. 탭한 부분만 잘립니다.';

  @override
  String get actionReplaceBg => '배경 바꾸기';

  @override
  String get backdropWhite => '흰색';

  @override
  String get backdropLightGrey => '연회색';

  @override
  String get backdropWarmGrey => '따뜻한 회색';

  @override
  String get backdropCream => '크림';

  @override
  String get backdropCharcoal => '차콜';

  @override
  String get backdropContactShadow => '접지 그림자';

  @override
  String get backdropContactShadowHint => '제품이 바닥에 놓인 것처럼 보이게 합니다';

  @override
  String get actionPublish => '판매용으로 준비';

  @override
  String get publishChoosePlatform => '어느 마켓에 올리시나요?';

  @override
  String get publishPrepare => '이미지 준비';

  @override
  String get publishWorking => '준비 중…';

  @override
  String publishRuleSize(int size) {
    return '긴 변 ${size}px 이상';
  }

  @override
  String get publishRuleSquare => '정사각형(1:1) 권장';

  @override
  String get publishRuleAnyShape => '어떤 비율도 허용';

  @override
  String publishRuleBackground(String hex) {
    return '배경 $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return '${limit}MB 이하';
  }

  @override
  String get publishOpenInEditor => '편집기에서 열기';

  @override
  String get actionExtend => '캔버스 확장';

  @override
  String get extendSquare => '정사각형';

  @override
  String get extendPortrait45 => '세로 4:5';

  @override
  String get extendStory => '스토리 9:16';

  @override
  String get extendWide => '가로 16:9';

  @override
  String get extendChooseShape => '필요한 비율을 선택하세요';

  @override
  String extendGenerated(int percent) {
    return '결과의 $percent%가 생성된 부분입니다';
  }

  @override
  String get extendAlreadyThisShape => '이 사진은 이미 이 비율입니다';

  @override
  String extendSize(int width, int height) {
    return '결과: $width × $height';
  }

  @override
  String get obSkip => '건너뛰기';

  @override
  String get obNext => '다음';

  @override
  String get obBack => '뒤로';

  @override
  String get obStart => '시작하기';

  @override
  String get obP1Title => '제품 사진을 제대로';

  @override
  String get obP1Body =>
      '한 앱에 스무 가지 도구. 제품 오리기, 배경 정리, 조명 보정, 라벨 읽기, 마켓플레이스용 크기 조정까지 디자인 지식 없이.';

  @override
  String get obP2Title => '사진을 고르고 도구를 누르세요';

  @override
  String get obP2Body =>
      '홈 화면에서 시작하세요. 각 버튼은 한 가지 작업을 하고 결과를 보여 주며 원본은 그대로 두어 비교하고 되돌릴 수 있습니다.';

  @override
  String get obP3Title => '인터넷 없이 작동합니다';

  @override
  String get obP3Body =>
      'AI 모델이 이 휴대폰에서 실행됩니다. 한 번만 내려받으면 비행기 안에서도, 가게 지하에서도 어디서든 편집됩니다. 신호가 끊겨도 작업이 멈추지 않습니다.';

  @override
  String get obP4Title => '필터가 아닌 실제 결과';

  @override
  String get obP4Body =>
      '오리기는 세그멘테이션 모델이 배경에서 분리하고, 배경 흐림은 실제 깊이를 따르며, 사진은 세부를 되살려 확대됩니다. 색을 덮는 처리만 하는 것이 아닙니다.';

  @override
  String get obP5Title => '사진은 휴대폰을 떠나지 않습니다';

  @override
  String get obP5Body =>
      '계정도, 업로드도, 서버도 없습니다. 이미지와 데이터를 수집·저장·판매하지 않습니다. 모든 것은 이 기기에 남으며 앱 데이터를 지우면 삭제됩니다.';

  @override
  String get obPrivB1 => '어떤 이미지도 이 기기를 떠나지 않습니다';

  @override
  String get obPrivB2 => '계정도 로그인도 필요 없습니다';

  @override
  String get obPrivB3 => '데이터를 판매하거나 공유하지 않습니다';

  @override
  String get obPrivB4 => '언제든 모두 삭제할 수 있습니다';

  @override
  String get obPrivReadFull => '개인정보 처리방침 전문 보기';

  @override
  String settingsFreeTierSub(int count) {
    return '모든 도구 사용, 월 $count장.';
  }

  @override
  String get chatNeedImage => '먼저 이미지를 업로드하세요';

  @override
  String get chatQuotaExhausted => '이번 달 무료 사용량을 모두 썼습니다. 계속하려면 Pro로 업그레이드하세요.';

  @override
  String chatNeedCredits(int cost, int have) {
    return '이 편집에는 $cost 크레딧이 필요합니다. 보유: $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return '$msms 만에 완료';
  }

  @override
  String get chatEditFailed => '이 편집을 완료하지 못했습니다.';

  @override
  String get chatConversationUnsupported => '대화형 편집은 오프라인에서 사용할 수 없습니다. 로컬 편집기 도구를 사용하세요.';

  @override
  String get chatMaskRequired => '먼저 변경할 영역을 표시하세요.';

  @override
  String get chatBatchUnsupported => '여기서는 일괄 편집을 사용할 수 없습니다. 메뉴에서 일괄을 여세요.';
}
