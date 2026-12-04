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
  String modelsReadyCount(Object ready, Object total) {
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
  String batchProgress(Object done, Object total) {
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
  String get compliancePassed => '통과';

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
}
