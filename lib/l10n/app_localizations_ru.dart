// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'Разговорный ИИ для фотографий товаров';

  @override
  String get navHome => 'Главная';

  @override
  String get navChat => 'Чат';

  @override
  String get navEditor => 'Редактор';

  @override
  String get navBatch => 'Пакет';

  @override
  String get navSettings => 'Настройки';

  @override
  String get actionRemoveBg => 'Удалить фон';

  @override
  String get actionEnhance => 'Улучшить';

  @override
  String get actionShadow => 'Тень';

  @override
  String get actionRecipes => 'Рецепты';

  @override
  String get actionCheck => 'Проверить';

  @override
  String get actionRelight => 'Освещение';

  @override
  String get actionWhiteBalance => 'Баланс белого';

  @override
  String get actionFaceBrighten => 'Осветлить лицо';

  @override
  String get actionInpaint => 'Удалить объект';

  @override
  String get actionExport => 'Экспорт';

  @override
  String get actionPortraitBlur => 'Размытие фона';

  @override
  String get actionDeblur => 'Убрать смаз';

  @override
  String get actionLowLight => 'Мало света';

  @override
  String get actionUpscaleFaithful => 'Точное увеличение';

  @override
  String get actionUpscaleCrisp => 'Резкое увеличение';

  @override
  String get actionModelPacks => 'Пакеты моделей';

  @override
  String get homePickHint => 'Выберите фото — действие применится к нему.';

  @override
  String get homeWorking => 'Обработка…';

  @override
  String get homeWelcome => 'Добро пожаловать';

  @override
  String get homeQuickActions => 'Быстрые действия';

  @override
  String get homeRecent => 'Недавние';

  @override
  String get homeSeeAll => 'Смотреть все';

  @override
  String get homeRemoveBg => 'Удалить фон';

  @override
  String get homeEnhance => 'Улучшить';

  @override
  String get homeShadow => 'Тень';

  @override
  String get emptyChat => 'Загрузите фото товара для начала';

  @override
  String get emptyChatHint => 'Или введите команду напрямую';

  @override
  String get uploadImage => 'Загрузить изображение';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get fromGallery => 'Из галереи';

  @override
  String get voiceInput => 'Голосовой ввод';

  @override
  String get send => 'Отправить';

  @override
  String get typeMessage => 'Введите команду...';

  @override
  String get chatStudioTitle => 'Студия чата';

  @override
  String get chatStudioWelcome =>
      'Добро пожаловать! Загрузите изображение и введите команду.';

  @override
  String get chatStudioType => 'Введите команду...';

  @override
  String get processing => 'Обработка...';

  @override
  String get done => 'Готово!';

  @override
  String get success => 'Успех';

  @override
  String get error => 'Ошибка';

  @override
  String get loading => 'Загрузка...';

  @override
  String get retry => 'Повторить';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get ok => 'ОК';

  @override
  String get apply => 'Применить';

  @override
  String get clear => 'Очистить';

  @override
  String get undo => 'Отменить';

  @override
  String get redo => 'Повторить';

  @override
  String get close => 'Закрыть';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get skip => 'Пропустить';

  @override
  String get start => 'Начать';

  @override
  String get outOfCredits => 'Кредиты закончились. Нажмите для обновления.';

  @override
  String get featureProOnly => 'Требуется Pro. Нажмите для обновления.';

  @override
  String get featureDisabled => 'Функция в разработке';

  @override
  String get modelNotReady => 'Модель не загружена. Загрузите в Настройках.';

  @override
  String get downloadModel => 'Загрузить модель';

  @override
  String get creditsRefunded => 'Кредиты возвращены';

  @override
  String get voiceTitle => 'Голосовые команды';

  @override
  String get voiceStart => 'Начать прослушивание';

  @override
  String get voiceStop => 'Остановить прослушивание';

  @override
  String get voiceSpeak => 'Говорить';

  @override
  String get voiceStopSpeak => 'Прекратить говорить';

  @override
  String get voiceListening => 'Слушаю...';

  @override
  String get voiceError => 'Голосовая ошибка';

  @override
  String get voiceSettings => 'Настройки голоса';

  @override
  String get voiceFeedback => 'Голосовой отклик';

  @override
  String get voiceLanguage => 'Язык голоса';

  @override
  String get voiceSpeed => 'Скорость речи';

  @override
  String get voicePitch => 'Тон';

  @override
  String get voicePresets => 'Голосовые настройки';

  @override
  String get voiceSearch => 'Голосовой поиск';

  @override
  String get modelsTitle => 'Модели ИИ';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready из $total готовы';
  }

  @override
  String get modelsDownloadHint => 'Загружайте только необходимое';

  @override
  String get modelsDownload => 'Загрузить';

  @override
  String get modelsCancel => 'Отмена';

  @override
  String get modelsDelete => 'Удалить';

  @override
  String get modelsReady => 'Готово';

  @override
  String get modelsFailed => 'Ошибка';

  @override
  String get modelsDownloading => 'Загрузка...';

  @override
  String get modelsVerifying => 'Проверка...';

  @override
  String get maskPainterTitle => 'Нарисовать маску';

  @override
  String get maskPainterApply => 'Применить';

  @override
  String get maskPainterClear => 'Очистить';

  @override
  String get maskPainterUndo => 'Отменить';

  @override
  String get maskPainterBrushSize => 'Размер кисти';

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String get settingsPro => 'Обновить до Pro';

  @override
  String get settingsProSub => 'От \$4.99/месяц';

  @override
  String get settingsCredits => 'Купить кредиты';

  @override
  String get settingsCreditsSub => 'Добавьте кредиты на счёт';

  @override
  String get settingsModels => 'Модели ИИ';

  @override
  String get settingsModelsSub => 'Загрузить/удалить модели';

  @override
  String get settingsBrand => 'Идентичность бренда';

  @override
  String get settingsBrandColor => 'Цвет бренда';

  @override
  String get settingsBrandFont => 'Предпочитаемый шрифт';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeAuto => 'Авто';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsSound => 'Звуковые эффекты';

  @override
  String get settingsHaptics => 'Вибрация';

  @override
  String get settingsGeneral => 'Общие';

  @override
  String get settingsClearCache => 'Очистить кэш';

  @override
  String get settingsClearHistory => 'Очистить историю';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsSupport => 'Поддержка';

  @override
  String get settingsFAQ => 'Вопросы';

  @override
  String get settingsContact => 'Связаться с нами';

  @override
  String get settingsRate => 'Оценить';

  @override
  String get settingsShare => 'Поделиться';

  @override
  String get settingsPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsTerms => 'Условия использования';

  @override
  String get settingsDeveloper => 'Опции разработчика';

  @override
  String get settingsMarketplace => 'Интеграция с маркетплейсами';

  @override
  String get settingsFavorites => 'Избранное';

  @override
  String get settingsFeedback => 'Отправить отзыв';

  @override
  String get settingsUpdate => 'Проверить обновления';

  @override
  String get settingsAnalytics => 'Статистика';

  @override
  String get settingsRoadmap => 'План развития';

  @override
  String get billingTitle => 'Обновить';

  @override
  String get billingUnlock => 'Разблокировать всё';

  @override
  String get billingSubtitle =>
      'Неограниченные изображения • Все модели • Без водяных знаков';

  @override
  String get billingLifetime => 'Навсегда';

  @override
  String get billingLifetimeDesc => 'Единый платёж, навсегда ваш';

  @override
  String get billingMonthly => 'Pro ежемесячно';

  @override
  String get billingYearly => 'Pro ежегодно';

  @override
  String get billingYearlySave => 'Экономия 50%';

  @override
  String get billingCredits => 'Кредиты';

  @override
  String get billingRestore => 'Восстановить покупки';

  @override
  String get billingTrial => 'Попробуйте Pro бесплатно 7 дней';

  @override
  String get billingTrialSub => 'Без кредитной карты';

  @override
  String get billingStart => 'Начать';

  @override
  String get billingPromoCode => 'Есть промокод?';

  @override
  String get billingSubscription => 'Статус подписки';

  @override
  String get billingPaymentHistory => 'История платежей';

  @override
  String get billingNoPayments => 'Платежей пока нет';

  @override
  String get billingCancel => 'Отменить подписку';

  @override
  String get batchTitle => 'Пакетная обработка';

  @override
  String get batchSelect => 'Выбрать';

  @override
  String get batchProcess => 'Обработать всё';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total обработано';
  }

  @override
  String get batchProOnly => 'Пакетная обработка — Pro';

  @override
  String get complianceTitle => 'Проверка соответствия';

  @override
  String get complianceSelectPlatform => 'Выберите платформу';

  @override
  String get complianceCheck => 'Проверить';

  @override
  String compliancePassed(String platform) {
    return 'Готово для $platform';
  }

  @override
  String get complianceIssues => 'Найдены проблемы';

  @override
  String get historyTitle => 'История';

  @override
  String get historyEmpty => 'История пуста';

  @override
  String get historyEmptySub => 'Здесь появятся ваши правки';

  @override
  String get brandTitle => 'Идентичность бренда';

  @override
  String get brandLogo => 'Ваш логотип';

  @override
  String get brandColor => 'Цвет бренда';

  @override
  String get brandFont => 'Шрифт';

  @override
  String get brandTagline => 'Слоган (необязательно)';

  @override
  String get brandWatermark => 'Показать водяной знак';

  @override
  String get brandPreview => 'Предпросмотр';

  @override
  String get brandSave => 'Сохранить бренд';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorGeneric => 'Что-то пошло не так';

  @override
  String get errorDecode => 'Не удалось декодировать изображение';

  @override
  String get errorModelMissing => 'Модель не загружена';

  @override
  String get errorPermissionDenied => 'Доступ запрещён';

  @override
  String get errorStorageFull => 'Хранилище заполнено';

  @override
  String get confirmDelete => 'Удалить?';

  @override
  String get confirmDeleteMessage => 'Это действие нельзя отменить.';

  @override
  String get confirmClear => 'Очистить?';

  @override
  String get confirmClearMessage => 'Все элементы будут удалены.';

  @override
  String get actionText => 'Текст';

  @override
  String get actionLayers => 'Слои';

  @override
  String get actionStraighten => 'Выровнять';

  @override
  String get actionFixAngle => 'Исправить угол';

  @override
  String get actionQuality => 'Качество';

  @override
  String get actionAutoFrame => 'Автокадрирование';

  @override
  String get actionReadLabel => 'Прочитать этикетку';

  @override
  String get editorTitle => 'Редактор';

  @override
  String get editorReset => 'Сбросить';

  @override
  String get editorDone => 'Готово';

  @override
  String get editorNoImage => 'Сначала загрузите изображение из чата';

  @override
  String get editorNoText => 'В этом фото текст не найден.';

  @override
  String get editorExportFailed =>
      'Не удалось экспортировать. Попробуйте снова.';

  @override
  String get editorExported => 'Экспортировано';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsTierLifetime => 'Пожизненная версия активна';

  @override
  String get settingsTierPro => 'Pro активна';

  @override
  String get settingsTierFree => 'Бесплатно';

  @override
  String get settingsTierLifetimeSub => 'Постоянная локальная лицензия.';

  @override
  String get settingsRestorePurchases => 'Восстановить покупки';

  @override
  String get settingsViewPlans => 'Посмотреть тарифы Pro и пожизненный';

  @override
  String get settingsSubscriptionStatus => 'Статус подписки';

  @override
  String get settingsManagePlan => 'Управление тарифом';

  @override
  String get settingsPromoCode => 'Промокод';

  @override
  String get settingsRedeemCode => 'Активировать код';

  @override
  String get settingsLocalUsage => 'Локальная статистика использования';

  @override
  String get settingsInviteFriends => 'Пригласить друзей';

  @override
  String get settingsEarnCredits => 'Получайте кредиты за приглашения';

  @override
  String get settingsSeeUpcoming => 'Будущие возможности';

  @override
  String get settingsBatchProcessing => 'Пакетная обработка';

  @override
  String get settingsModelsAndCapabilities => 'Модели и возможности';

  @override
  String get settingsPrivacyAndTerms => 'Конфиденциальность и условия';

  @override
  String get settingsReviewChecklist => 'Контрольный список';

  @override
  String get settingsGettingStarted => 'Начало работы';

  @override
  String get settingsAboutSub => 'Версия, ссылки, кредиты';

  @override
  String get settingsGetLatest => 'Получить последнюю версию';

  @override
  String get settingsYourSavedImages => 'Ваши сохранённые изображения';

  @override
  String get settingsHelpUsImprove => 'Помогите нам стать лучше';

  @override
  String get settingsEditorPresets => 'Пресеты редактора';

  @override
  String get settingsSaveCombinations => 'Сохранять комбинации операций';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Голос и звук';

  @override
  String get settingsVoiceSettings => 'Настройки голоса';

  @override
  String get settingsLanguageSpeedPitch => 'Язык, скорость, тембр';

  @override
  String get settingsVoicePresets => 'Голосовые пресеты';

  @override
  String get settingsSavedVoiceCommands => 'Сохранённые голосовые команды';

  @override
  String get settingsVoiceSearch => 'Голосовой поиск';

  @override
  String get settingsSearchByVoice => 'Поиск по истории голосом';

  @override
  String get settingsConfigureLocally => 'Настроить локально';

  @override
  String get settingsProRequired => 'Требуется Pro или пожизненная';

  @override
  String get settingsFullHistory => 'Полная история изменений';

  @override
  String get settingsLatestFive => 'Последние 5 изменений';

  @override
  String get settingsUpTo100 => 'До 100 изображений';

  @override
  String get settingsManagedByPlay => 'управляется Google Play';

  @override
  String get chatSelectImage => 'Выбрать фото товара';

  @override
  String get chatChangeImage => 'Изменить фото';

  @override
  String get chatSmartSuggestions => 'Умные подсказки';

  @override
  String get chatProEnabled => 'Pro включена';

  @override
  String get chatProEnabledSub => 'Все доступные локальные операции включены.';

  @override
  String chatFreeSub(int count) {
    return 'Все инструменты, $count фото в месяц • водяной знак';
  }

  @override
  String get chatRemoveBg => 'Убрать фон';

  @override
  String get chatSmartProductPhoto => 'Умное фото товара';

  @override
  String get chatOpenEditor => 'Открыть редактор';

  @override
  String get chatSelectToBegin => 'Выберите фото товара, чтобы начать';

  @override
  String get homeNoProjects => 'Пока нет проектов';

  @override
  String get homeCreateFirst => 'Создайте первое фото товара';

  @override
  String get homeWelcomeBack => 'Добро пожаловать';

  @override
  String get chatRemoveBgHint => 'Убрать фон с этого фото';

  @override
  String get chatSmartPhotoHint =>
      'Создать умное фото товара на этом устройстве';

  @override
  String get chatBgFailed => 'Не удалось убрать фон.';

  @override
  String get chatSmartFailed => 'Не удалось создать умное фото товара.';

  @override
  String get chatPickFailed => 'Не удалось открыть это изображение.';

  @override
  String get suggestDarkTitle => 'Фото слишком тёмное';

  @override
  String get suggestDarkBody => 'Яркость низкая. Улучшить освещение?';

  @override
  String get suggestBrightTitle => 'Фото пересвечено';

  @override
  String get suggestBrightBody => 'Слишком ярко. Уменьшить светлые участки?';

  @override
  String get suggestLowResTitle => 'Низкое разрешение';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Увеличить фото?';
  }

  @override
  String get suggestBusyBgTitle => 'Пёстрый фон';

  @override
  String get suggestBusyBgBody => 'Убрать фон, чтобы было чище?';

  @override
  String get suggestFlatBgTitle => 'Однотонный фон';

  @override
  String get suggestFlatBgBody => 'Это фото можно чисто вырезать';

  @override
  String get suggestNoShadowTitle => 'Нет тени';

  @override
  String get suggestNoShadowBody => 'Добавить реалистичную тень для объёма?';

  @override
  String get suggestSmallTitle => 'Товар выглядит мелко';

  @override
  String suggestSmallBody(String percent) {
    return 'Товар занимает $percent% кадра. Обрезать ближе?';
  }

  @override
  String get suggestAspectTitle => 'Не квадрат';

  @override
  String get suggestAspectBody => 'Маркетплейсы предпочитают 1:1';

  @override
  String get splashTagline => 'ИИ на устройстве для фото товаров';

  @override
  String get batchUnderDevelopment => 'Пакетная обработка пока недоступна';

  @override
  String get batchEnabled => 'Пакетная обработка включена';

  @override
  String get batchRequiresPro => 'Пакетная обработка требует Pro или Lifetime';

  @override
  String get batchUpTo100 => 'До 100 изображений за операцию.';

  @override
  String get batchChooseOperation => 'Выберите операцию';

  @override
  String get batchSameOperation =>
      'Ко всем выбранным фото применяется одна и та же операция.';

  @override
  String get batchSelectImages => 'Выбрать фото';

  @override
  String batchRetryFailed(int count) {
    return 'Повторить неудачные ($count)';
  }

  @override
  String get batchRetryItem => 'Повторить это фото';

  @override
  String get batchPause => 'Приостановить';

  @override
  String get batchResume => 'Продолжить';

  @override
  String get batchAddShadow => 'Добавить тень';

  @override
  String get paywallTitle => 'Открыть ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Доступные кредиты';

  @override
  String get paywallFreeMonthly => 'Бесплатные фото в месяц';

  @override
  String get paywallFreeAnyTool => 'Все инструменты, с водяным знаком';

  @override
  String get paywallTrialTitle => 'Попробуйте Pro 7 дней бесплатно';

  @override
  String get paywallTrialSub => 'Без банковской карты';

  @override
  String get paywallStart => 'Начать';

  @override
  String get paywallHavePromo => 'Есть промокод?';

  @override
  String get paywallSectionLifetime => 'Навсегда';

  @override
  String get paywallSectionSubscriptions => 'Подписки';

  @override
  String get paywallSectionCredits => 'Кредиты';

  @override
  String get paywallNotConfigured => 'Товары пока недоступны в Google Play.';

  @override
  String get paywallRetryPlay => 'Повторить подключение к Google Play';

  @override
  String get paywallFinePrint =>
      'Цены Google Play показываются, когда доступны. Кредиты не начисляются за ожидающие, неудачные или восстановленные покупки. Для доступа к Pro нужен подтверждённый статус.';

  @override
  String get paywallLifetimeTitle => 'Pro навсегда';

  @override
  String get paywallLifetimeSub => 'Все функции Pro навсегда';

  @override
  String paywallSubTitle(String name) {
    return '$name — подписка Pro';
  }

  @override
  String get paywallSubSub => 'Доступ Pro; подтверждается отдельно';

  @override
  String paywallCreditsCount(int count) {
    return '$count кредитов';
  }

  @override
  String get modelsPrivacy =>
      'Улучшения выполняются на этом телефоне. Ничего не загружается.';

  @override
  String get modelsAllOffline => 'Все функции доступны без интернета';

  @override
  String modelsMbLeft(int mb) {
    return 'Осталось $mb МБ · скачать раз и работать офлайн';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count функций · $mb МБ';
  }

  @override
  String get modelsInstalled => 'Установлено';

  @override
  String get modelsInstalling => 'Установка…';

  @override
  String modelsInstallMb(int mb) {
    return 'Установить $mb МБ';
  }

  @override
  String get modelsRetry => 'Повторить';

  @override
  String get modelsInstall => 'Установить';

  @override
  String modelsRemoveHint(String name) {
    return 'Удалить $name';
  }

  @override
  String get modelsDownloadFailed => 'Не удалось скачать';

  @override
  String get modelsCorrupt => 'Файл повреждён. Нажмите «Установить» ещё раз.';

  @override
  String get modelsDownloadFailedHint =>
      'Не удалось скачать. Проверьте соединение и повторите.';

  @override
  String get modelsPackCutClean =>
      'Убрать фон, стереть объекты, выбрать касанием';

  @override
  String get modelsPackLightDepth =>
      'Реальная глубина, тени, студийный свет, оценка качества';

  @override
  String get modelsPackDetail =>
      'Точное увеличение, восстановление деталей, шумоподавление';

  @override
  String get modelsPackText =>
      'Прочитать этикетку, стереть текст, отделить людей от товара';

  @override
  String get modelsPackNameCutClean => 'Вырезать и очистить';

  @override
  String get modelsPackNameLightDepth => 'Свет и форма';

  @override
  String get modelsPackNameDetail => 'Детали и резкость';

  @override
  String get modelsPackNameText => 'Текст и распознавание';

  @override
  String errModelMissingPack(String pack) {
    return 'Нужна ещё одна загрузка — $pack в Настройки → Пакеты моделей.';
  }

  @override
  String get errModelMissingGeneric =>
      'Этому инструменту нужен пакет моделей. Настройки → Пакеты моделей.';

  @override
  String get errShadow => 'Не удалось добавить тень на это фото.';

  @override
  String get errRelight => 'Не удалось изменить освещение на этом фото.';

  @override
  String get errPortraitBlur => 'Не удалось размыть фон.';

  @override
  String get errRestore => 'Не удалось восстановить фото.';

  @override
  String get errUpscale => 'Не удалось увеличить фото.';

  @override
  String get errInference => 'Модель не смогла обработать это фото.';

  @override
  String get errInpaint => 'Не удалось заполнить стёртую область.';

  @override
  String get errDepth => 'Не удалось прочитать глубину этого фото.';

  @override
  String get errOutputInvalid => 'Результат пустой. Попробуйте ещё раз.';

  @override
  String get errOutputUnreadable =>
      'Не удалось открыть результат. Попробуйте ещё раз.';

  @override
  String get errRestoreOutputUnreadable =>
      'Не удалось открыть восстановленное изображение.';

  @override
  String get errDecode => 'Не удалось открыть этот формат изображения.';

  @override
  String get errEncode => 'Не удалось сохранить результат.';

  @override
  String get errNoStraightLines =>
      'На этом фото нет чётких прямых краёв. Попробуйте фото с краем стола, стены или листа.';

  @override
  String get errAlreadyLevel => 'Это фото уже выровнено.';

  @override
  String get errNoQuadrilateral =>
      'Не удалось найти четыре угла. Снимите лист или коробку целиком и повторите.';

  @override
  String get errSaliencyFailed =>
      'Не удалось определить, где находится объект съёмки.';

  @override
  String get errSaliencyUnreadable =>
      'Не удалось прочитать положение объекта. Попробуйте ещё раз.';

  @override
  String get errNoSalientRegion =>
      'На этом фото нечему выделяться. Попробуйте снимок с ясным объектом.';

  @override
  String get errNoColorCast =>
      'Цвета на этом фото уже выглядят верно, поэтому ничего не изменено.';

  @override
  String get errNoFaceFound =>
      'На этом фото не найдено лицо. Инструмент предназначен для портретов.';

  @override
  String get errFaceFailed => 'Не удалось осветлить лицо на этом фото.';

  @override
  String get errOutOfMemory =>
      'Это фото слишком велико для этого телефона. Попробуйте меньшее.';

  @override
  String get errDelegate =>
      'Этот телефон не смог запустить модель. Возможно, сработает на меньшем фото.';

  @override
  String get errPermission =>
      'Приложению нужно разрешение, чтобы открыть этот файл.';

  @override
  String get errNoSpace => 'Нет свободного места для сохранения результата.';

  @override
  String get errFileGone => 'Это фото больше недоступно. Выберите его снова.';

  @override
  String get errFallback => 'Это не сработало.';

  @override
  String get errGatePro =>
      'Для этого инструмента нужен Pro. Нажмите на значок, чтобы обновиться.';

  @override
  String errGateQuota(int count) {
    return 'Ваши $count бесплатных фото в этом месяце закончились. Оформите Pro, чтобы продолжить.';
  }

  @override
  String get errGateCredits =>
      'Недостаточно кредитов для этого инструмента. Откройте экран кредитов.';

  @override
  String get errWatermark =>
      'Не удалось нанести бесплатный водяной знак, поэтому ничего не сохранено.';

  @override
  String get errCreditsMoved =>
      'Кредиты изменились до завершения. Попробуйте ещё раз.';

  @override
  String get errQuotaRace =>
      'Бесплатные фото закончились до завершения. Оформите Pro.';

  @override
  String get chatHistoryTitle => 'История чата';

  @override
  String get chatHistoryClearTitle => 'Очистить историю?';

  @override
  String get chatHistoryClearBody => 'Отменить это нельзя';

  @override
  String get chatHistoryEmptyTitle => 'Истории пока нет';

  @override
  String get chatHistoryEmptySub => 'Здесь появятся ваши правки';

  @override
  String get historyOpRemoveBg => 'Фон удалён';

  @override
  String get historyOpEnhance => 'Улучшено';

  @override
  String get historyOpShadow => 'Тень добавлена';

  @override
  String get historyOpRelight => 'Освещение изменено';

  @override
  String get historyOpWhiteBalance => 'Цвет сбалансирован';

  @override
  String get historyOpInpaint => 'Объект удалён';

  @override
  String get historyOpDeblur => 'Повышена резкость';

  @override
  String get historyOpLowLight => 'Осветлено';

  @override
  String get historyOpUpscale => 'Увеличено';

  @override
  String get historyOpPortraitBlur => 'Фон размыт';

  @override
  String get historyOpFaceBrighten => 'Лицо осветлено';

  @override
  String get historyOpStraighten => 'Выровнено';

  @override
  String get historyOpPerspectiveFix => 'Перспектива исправлена';

  @override
  String get historyOpAiEdit => 'ИИ-правка';

  @override
  String get timeJustNow => 'Только что';

  @override
  String timeMinutesAgo(int count) {
    return '$count мин назад';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count ч назад';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count дн назад';
  }

  @override
  String get smartAnalysisTitle => 'Умный анализ';

  @override
  String get ratingTitle => 'Нравится ProductChat?';

  @override
  String get ratingRateNow => 'Оценить сейчас';

  @override
  String get errorBoundaryTitle => 'Что-то пошло не так';

  @override
  String get errorBoundaryBody =>
      'Ошибка записана. Попробуйте ещё раз или перезапустите приложение.';

  @override
  String get betaGotIt => 'Понятно';

  @override
  String get later => 'Позже';

  @override
  String get ratingBody =>
      'Ваша оценка помогает нам стать лучше и охватить больше продавцов.';

  @override
  String get errorDetails => 'Подробности ошибки';

  @override
  String get debugDetails => 'Подробности';

  @override
  String get errorUnknown => 'Неизвестно';

  @override
  String get errorNoStack => 'Нет трассировки стека';

  @override
  String get betaBadge => 'БЕТА';

  @override
  String get soonBadge => 'СКОРО';

  @override
  String get betaFeatureTitle => 'Бета-функция';

  @override
  String get betaFeatureBody =>
      'Эта функция в бете. Ваш отзыв помогает нам её улучшить.';

  @override
  String get betaMiGan => 'При первом запуске скачивается модель ~30 МБ';

  @override
  String get betaRealEsrgan => 'При первом запуске скачивается модель ~67 МБ';

  @override
  String get betaBatch => 'Бета: рекомендуются пакеты до 50 изображений';

  @override
  String get betaBrand => 'Бета — ваш отзыв помогает нам стать лучше';

  @override
  String get betaRecipes => 'Рецепты в одно касание — бета-качество';

  @override
  String get betaRelight => 'Продвинутое освещение — ждём ваших отзывов';

  @override
  String get subTitle => 'Подписка';

  @override
  String get subLifetimePro => 'Pro навсегда';

  @override
  String get subProActive => 'Pro активен';

  @override
  String get subFreeTrial => 'Пробный период';

  @override
  String get subFreeTier => 'Бесплатный план';

  @override
  String get subForeverYours => 'Навсегда ваше';

  @override
  String subRenewsIn(int count) {
    return 'Продлится через $count дн.';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Осталось $count дн.';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining из $total бесплатных изображений в этом месяце';
  }

  @override
  String get subFreeQuota => 'Бесплатная квота';

  @override
  String get subUsed => 'Использовано';

  @override
  String get subRemaining => 'Осталось';

  @override
  String get subNextReset => 'Следующий сброс';

  @override
  String get subCreditsBalance => 'Баланс кредитов';

  @override
  String subCreditsCount(int count) {
    return '$count кредитов';
  }

  @override
  String get subBuyMore => 'Купить ещё';

  @override
  String get subUpgradeToPro => 'Перейти на Pro';

  @override
  String get subPaymentHistory => 'История платежей';

  @override
  String get subNoPayments => 'Платежей пока нет';

  @override
  String get subManage => 'Управление';

  @override
  String get subRestorePurchases => 'Восстановить покупки';

  @override
  String get subPurchasesRestored => 'Покупки восстановлены';

  @override
  String get subRefundPolicy => 'Политика возврата';

  @override
  String get subCancelSubscription => 'Отменить подписку';

  @override
  String get subCancelTitle => 'Отменить подписку?';

  @override
  String get subCancelBody =>
      'Чтобы отменить, зайдите в настройки магазина приложений:\n\n• Google Play: Подписки\n• App Store: Подписки';

  @override
  String get promoTitle => 'Промокод';

  @override
  String get promoHeading => 'Есть промокод?';

  @override
  String get promoSubheading => 'Введите его ниже, чтобы получить награды';

  @override
  String get promoRedeem => 'Активировать';

  @override
  String get promoDebugExamples => 'Примеры кодов (только отладочные сборки):';

  @override
  String promoCreditsAdded(int count) {
    return 'Добавлено $count кредитов';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro активирован на $count дн.';
  }

  @override
  String promoDiscountApplied(int count) {
    return 'Применена скидка $count%';
  }

  @override
  String get promoApplied => 'Код применён';

  @override
  String get promoEnterCode => 'Введите код';

  @override
  String get promoAlreadyUsed => 'Код уже использован';

  @override
  String get promoInvalid => 'Неверный код';

  @override
  String get promoExpired => 'Срок действия кода истёк';

  @override
  String get refundTitle => 'Политика возврата средств';

  @override
  String get refundUpdated => 'Последнее обновление: 15 сентября 2026 г.';

  @override
  String get refundPrecedence =>
      'Этот перевод предоставлен для удобства. В случае расхождений приоритет имеет английская версия.';

  @override
  String get refundS1Title => '1. Обзор';

  @override
  String get refundS1Body =>
      'Мы хотим, чтобы вы были полностью довольны ProductChat Studio. Если это не так, в этой политике описаны ваши возможности.';

  @override
  String get refundS2Title => '2. Подписки';

  @override
  String get refundS2Body =>
      'Подписки управляются через Google Play или App Store.\n\nВозврат за подписки:\n• В течение 48 часов: обратитесь напрямую в магазин\n• После 48 часов: возврат на усмотрение магазина\n• Отмена: Pro остаётся до конца оплаченного периода';

  @override
  String get refundS3Title => '3. Кредиты';

  @override
  String get refundS3Body =>
      'Кредиты списываются при первом использовании.\n\nВозврату подлежат:\n• Неиспользованные кредиты в течение 14 дней после покупки\n• Полный возврат за вычетом комиссии за обработку платежа\n\nВозврату не подлежат:\n• Кредиты, уже потраченные на операции\n• Кредиты по истечении 14 дней после покупки';

  @override
  String get refundS4Title => '4. Покупка навсегда';

  @override
  String get refundS4Body =>
      'Покупки навсегда подлежат возврату в течение 14 дней, если не использовались.\n\nПосле 14 дней возврат возможен только в случаях:\n• технической неисправности, мешающей использованию\n• случайной повторной покупки\n• подтверждённой несанкционированной операции';

  @override
  String get refundS5Title => '5. Возвратные платежи (chargeback)';

  @override
  String get refundS5Body =>
      'Если вы инициируете возвратный платёж (спор) в своём банке:\n• Доступ к Pro будет немедленно приостановлен\n• Ваша учётная запись будет помечена\n• Оставшиеся кредиты могут быть аннулированы\n• Для восстановления доступа потребуется повторная покупка\n\nРекомендуем сначала связаться с нами: support@productchat.app';

  @override
  String get refundS6Title => '6. Пробный период';

  @override
  String get refundS6Body =>
      '7-дневный пробный период доступен один раз на пользователя.\n\nПробный период:\n• Даёт полный доступ к Pro\n• Без списаний переходит на бесплатный план, если вы не оформите подписку\n• Не может быть повторён на том же аккаунте';

  @override
  String get refundS7Title => '7. Контакты';

  @override
  String get refundS7Body =>
      'Запросы на возврат:\nЭл. почта: refunds@productchat.app\nВремя ответа: в течение 48 часов\n\nУкажите:\n• Номер заказа\n• Причину возврата\n• Скриншоты, если есть';

  @override
  String get onboardTitle => 'Начало работы';

  @override
  String get onboardHeading =>
      'Создавайте лучшие фото товаров на своём устройстве';

  @override
  String get onboardBody =>
      'Выберите изображение, удалите фон или улучшите освещение и проверьте результат перед экспортом. Локальные операции не загружают ваши изображения.';

  @override
  String get onboardStart => 'Начать редактирование';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Сайт';

  @override
  String get aboutContact => 'Контакты';

  @override
  String get aboutPrivacy => 'Политика конфиденциальности';

  @override
  String get aboutTerms => 'Условия использования';

  @override
  String get aboutOpenSource => 'Открытый код';

  @override
  String get aboutModelLicenses => 'Лицензии моделей';

  @override
  String get aboutView => 'Открыть';

  @override
  String get aboutMadeWith => 'Сделано с заботой командой ProductChat';

  @override
  String get routePageNotFound => 'Страница не найдена';

  @override
  String get routeGoHome => 'На главную';

  @override
  String get routeUnableToOpen => 'Не удалось открыть';

  @override
  String get routeImageRequired => 'Требуется изображение.';

  @override
  String get routeComparisonRequired => 'Для сравнения нужны два изображения.';

  @override
  String get historyClearTooltip => 'Очистить историю';

  @override
  String get historyEmptyEdits => 'Успешных правок пока нет.';

  @override
  String get historyDeleteTooltip => 'Удалить запись';

  @override
  String historyFreeLimit(int count) {
    return 'Бесплатная версия показывает последние $count успешных правок. Pro и «Навсегда» открывают всю историю.';
  }

  @override
  String get timelineTitle => 'Хронология';

  @override
  String get timelineAll => 'Все';

  @override
  String get timelineEmptyTitle => 'Активности пока нет';

  @override
  String get timelineEmptySub =>
      'Ваши правки появятся здесь в хронологическом порядке';

  @override
  String get timelineToday => 'Сегодня';

  @override
  String get timelineYesterday => 'Вчера';

  @override
  String get timelineUnknownDate => 'Дата неизвестна';

  @override
  String get recipesTitle => 'Рецепты';

  @override
  String get recipeCleanTitle => 'Чистый фон';

  @override
  String get recipeCleanBody =>
      'Удалите фон на устройстве, затем проверьте прозрачный результат.';

  @override
  String get recipeShadowTitle => 'Тень товара';

  @override
  String get recipeShadowBody =>
      'Поставьте товар на поверхность с тенью, построенной по его глубине. Нужен Pro или «Навсегда».';

  @override
  String get recipeExportTitle => 'Подготовка к экспорту';

  @override
  String get recipeExportBody =>
      'Выберите формат и размер вывода после проверки правки.';

  @override
  String get presetsTitle => 'Пресеты редактора';

  @override
  String get presetsEmptyTitle => 'Пресетов пока нет';

  @override
  String get presetsEmptySub => 'Сохраняйте любимые сочетания операций';

  @override
  String get presetsNew => 'Новый пресет';

  @override
  String get presetsNameHint => 'Название пресета';

  @override
  String presetsCount(int count) {
    return 'Операций: $count';
  }

  @override
  String get brandPrimaryColor => 'Основной цвет';

  @override
  String get brandSecondaryColor => 'Дополнительный цвет';

  @override
  String get brandSaved => 'Бренд сохранён';

  @override
  String get brandUpload => 'Загрузить';

  @override
  String get complianceReviewTitle => 'Контрольный список';

  @override
  String get complianceGuidelinesOnly =>
      'Только рекомендации — не юридическая сертификация';

  @override
  String get complianceReviewBeforeUse =>
      'Проверьте перед коммерческим использованием';

  @override
  String get complianceItemOwnership =>
      'Подтвердите, что изображение принадлежит вам или вы вправе его изменять.';

  @override
  String get complianceItemEdges =>
      'Проверьте края, текст, логотипы и созданные тени.';

  @override
  String get complianceItemLicence =>
      'Подтвердите, что выбранная модель и результат допустимы для вашего использования.';

  @override
  String get complianceDisclaimer =>
      'Этот список носит рекомендательный характер и не является юридической консультацией. Приложение не подтверждает права, лицензии или соответствие требованиям.';

  @override
  String get analyticsTitle => 'Статистика';

  @override
  String get analyticsTotalEvents => 'Всего событий';

  @override
  String get analyticsEventTypes => 'Типы событий';

  @override
  String get analyticsTopEvents => 'Частые события';

  @override
  String get analyticsEmptyTitle => 'Событий пока нет';

  @override
  String get analyticsEmptySub => 'Здесь появится статистика использования';

  @override
  String get roadmapTitle => 'План развития';

  @override
  String get roadmapComingSoon => 'Скоро';

  @override
  String get roadmapComingSoonSub =>
      'Функции, над которыми мы работаем для будущих версий';

  @override
  String roadmapPhase(int count) {
    return 'Этап $count';
  }

  @override
  String get roadmapPlanned => 'Запланировано';

  @override
  String get roadmapVirtualModelsTitle => 'ИИ-модели';

  @override
  String get roadmapVirtualModelsBody =>
      'Замените манекен сгенерированной моделью человека';

  @override
  String get roadmapImageToVideoTitle => 'Изображение в видео';

  @override
  String get roadmapImageToVideoBody =>
      'Превратите фото товара в короткое видео';

  @override
  String get roadmapColorChangeTitle => 'Смена цвета товара';

  @override
  String get roadmapColorChangeBody => 'Меняйте цвета товара без пересъёмки';

  @override
  String get roadmapLifestyleTitle => 'Сцены образа жизни';

  @override
  String get roadmapLifestyleBody =>
      'Размещайте товар на дереве, мраморе и другом фоне';

  @override
  String get roadmapAbTestingTitle => 'A/B-тестирование';

  @override
  String get roadmapAbTestingBody =>
      'Сравните два изображения и выберите лучшее';

  @override
  String get roadmapCompetitorTitle => 'Анализ конкурентов';

  @override
  String get roadmapCompetitorBody =>
      'Сравните свои изображения с конкурентами';

  @override
  String get roadmap3dTitle => '3D-визуализация товара';

  @override
  String get roadmap3dBody => 'Преобразуйте фото в 3D-модель';

  @override
  String get roadmapArTitle => 'AR-просмотр';

  @override
  String get roadmapArBody => 'Посмотрите товар в реальном пространстве';

  @override
  String get roadmapB2bTitle => 'B2B API';

  @override
  String get roadmapB2bBody => 'Подключение к Shopify или WooCommerce';

  @override
  String get roadmapCloudTitle => 'Облачная синхронизация';

  @override
  String get roadmapCloudBody => 'Синхронизация между устройствами';

  @override
  String get voiceSearchHint => 'Поиск... например «фон сегодня»';

  @override
  String voiceListeningWith(String text) {
    return 'Слушаю: «$text»';
  }

  @override
  String get voiceNoResults => 'Ничего не найдено — попробуйте другой запрос';

  @override
  String get aiDescriptionTitle => 'Описание с ИИ';

  @override
  String aiDescriptionError(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get aiDescTitleLabel => 'Заголовок';

  @override
  String get aiDescBodyLabel => 'Описание';

  @override
  String get aiDescTagsLabel => 'Теги';

  @override
  String get aiDescSwitchToEnglish => 'Переключить на английский';

  @override
  String get aiDescSwitchToArabic => 'Переключить на арабский';

  @override
  String get copied => 'Скопировано';

  @override
  String get favoritesTitle => 'Избранное';

  @override
  String get favoritesEmptyTitle => 'Пока ничего нет';

  @override
  String get favoritesEmptySub =>
      'Нажмите на сердце, чтобы сохранить лучшие изображения';

  @override
  String get voicePresetsEmptyTitle => 'Пока нет шаблонов';

  @override
  String get voicePresetsEmptySub => 'Сохраняйте частые голосовые команды';

  @override
  String get voicePresetsLoadDefaults => 'Загрузить стандартные';

  @override
  String get voicePresetNew => 'Новый голосовой шаблон';

  @override
  String get voicePresetPhrase => 'Голосовая фраза';

  @override
  String get voicePresetPhraseHint => 'удалить фон';

  @override
  String get voicePresetOperation => 'Операция';

  @override
  String get voiceFeedbackSub => 'Подтверждайте операции голосом';

  @override
  String get voiceAutoSpeak => 'Озвучивать результаты';

  @override
  String get voiceAutoSpeakSub => 'Читать результаты вслух';

  @override
  String get voiceWakeWord => 'Слово активации';

  @override
  String get voiceWakeWordSub => 'Скоро';

  @override
  String get voiceSectionFeatures => 'Функции';

  @override
  String get voiceSectionLanguage => 'Язык';

  @override
  String get voiceSectionSpeech => 'Речь';

  @override
  String get voiceSectionTest => 'Проверка';

  @override
  String get voiceSectionAvailable => 'Доступные голоса';

  @override
  String get voiceTestText => 'Тестовый текст';

  @override
  String get voiceTestHint => 'Введите текст для озвучивания';

  @override
  String get tipsTitle => 'Советы и приёмы';

  @override
  String get tipsGetStarted => 'Начать';

  @override
  String get tipsChatTitle => 'Общайтесь с изображением';

  @override
  String get tipsChatBody =>
      'Введите «удалить фон» или «добавить тень» — остальное сделает ИИ.';

  @override
  String get tipsAnalysisTitle => 'Позвольте ИИ предложить улучшения';

  @override
  String get tipsAnalysisBody =>
      'Загрузите изображение — оно автоматически проанализируется с подсказками до 5.';

  @override
  String get tipsVoiceTitle => 'Используйте голосовые команды';

  @override
  String get tipsVoiceBody =>
      'Нажмите на микрофон и произнесите команду на 17 языках.';

  @override
  String get tipsBatchTitle => 'Обрабатывайте 100 изображений за раз';

  @override
  String get tipsBatchBody =>
      'Обрабатывайте много изображений сразу с автоудалением фона.';

  @override
  String get tipsBrandTitle => 'Сохраните свой бренд';

  @override
  String get tipsBrandBody =>
      'Применяйте логотип, цвета и шрифты к каждому экспорту.';

  @override
  String get tipsComplianceTitle =>
      'Проверяйте соответствие требованиям маркетплейсов';

  @override
  String get tipsComplianceBody =>
      'Сверьте изображение с требованиями Amazon, Etsy и Shopify.';

  @override
  String get tipsModelsTitle => 'Загрузите ИИ-модели';

  @override
  String get tipsModelsBody =>
      'Устанавливайте нужные пакеты — от удаления фона до распознавания текста.';

  @override
  String get tipsPrivacyTitle => 'Ваши фото остаются приватными';

  @override
  String get tipsPrivacyBody =>
      'Вся обработка идёт на вашем устройстве. Ничего не загружается.';

  @override
  String get supportTitle => 'Поддержка';

  @override
  String get supportBeforeTitle => 'Перед обращением в поддержку';

  @override
  String get supportBeforeBody =>
      'Запишите версию приложения, версию Android, модель устройства, выполненную операцию и повторяется ли проблема на меньшем изображении.';

  @override
  String get supportPrivacyTitle => 'О конфиденциальности';

  @override
  String get supportPrivacyBody =>
      'Не отправляйте изображения товаров или токены покупок в запросе в поддержку, не оценив последствия для конфиденциальности.';

  @override
  String get faqTitle => 'Частые вопросы';

  @override
  String get faqWhereTitle => 'Где обрабатываются изображения?';

  @override
  String get faqWhereBody =>
      'Локальные операции выполняются на устройстве. Локальный конвейер не загружает изображения.';

  @override
  String get faqFreeTitle => 'Что входит в бесплатный план?';

  @override
  String faqFreeBody(int count) {
    return 'Бесплатный план включает все инструменты, кроме двух Pro, для $count изображений в месяц по UTC, с водяным знаком.';
  }

  @override
  String get faqRestoreTitle => 'Что делает «Восстановить покупки»?';

  @override
  String get faqRestoreBody =>
      '«Восстановить» просит Google Play повторно отправить подходящие события подписки или пожизненной покупки. Расходуемые кредиты не восстанавливаются.';

  @override
  String get legalTitle => 'Конфиденциальность и условия';

  @override
  String get legalPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio обрабатывает выбранные вами изображения товаров на самом устройстве при использовании локальных функций ИИ. Локальный конвейер редактирования не загружает изображения. Загрузка моделей идёт через настроенный репозиторий моделей.';

  @override
  String legalPublicPolicy(String url) {
    return 'Публичная версия: $url';
  }

  @override
  String get legalTerms => 'Условия использования';

  @override
  String get legalTermsBody =>
      'Вы отвечаете за изображения, которые редактируете и экспортируете. Результаты ИИ — это помощь в редактировании, их следует проверять перед коммерческим использованием. При включённых покупках действуют условия оплаты и магазина.';

  @override
  String get legalRetentionTitle => 'Хранение данных';

  @override
  String get legalRetentionBody =>
      'Выбранные изображения и локальные результаты ИИ остаются на устройстве, если вы явно не поделитесь ими или не экспортируете их. Постоянные настройки и ограниченная локальная история хранятся на устройстве с версионированными метаданными. Удаление записи истории удаляет её сохранённый результат, если файл ещё доступен; очистка истории удаляет сохранённые результаты. Операционная система также может удалять файлы кэша.';

  @override
  String get legalOpenPolicy => 'Открыть публичную политику конфиденциальности';

  @override
  String get updateTitle => 'Проверить обновления';

  @override
  String get updateChecking => 'Проверка обновлений...';

  @override
  String get updateAvailable => 'Доступно обновление!';

  @override
  String get updateUpToDate => 'У вас последняя версия';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'Доступна версия $latest. Текущая: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Текущая версия: $current';
  }

  @override
  String get updateNow => 'Обновить сейчас';

  @override
  String get updateCheckAgain => 'Проверить снова';

  @override
  String get feedbackTitle => 'Отправить отзыв';

  @override
  String get feedbackIntro => 'Ваш отзыв помогает нам стать лучше';

  @override
  String get feedbackCategory => 'Категория';

  @override
  String get feedbackBug => 'Сообщить об ошибке';

  @override
  String get feedbackSuggestion => 'Предложить функцию';

  @override
  String get feedbackUi => 'Отзыв об интерфейсе';

  @override
  String get feedbackPerformance => 'Проблема с производительностью';

  @override
  String get feedbackOther => 'Другое';

  @override
  String get feedbackRate => 'Оцените свой опыт';

  @override
  String get feedbackMessage => 'Ваше сообщение';

  @override
  String get feedbackMessageHint => 'Опишите ваш отзыв подробно...';

  @override
  String get feedbackEmail => 'Эл. почта (необязательно)';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackSubmit => 'Отправить';

  @override
  String get feedbackEmptyMessage => 'Введите ваш отзыв';

  @override
  String get feedbackThanks => 'Спасибо за ваш отзыв!';

  @override
  String get referralTitle => 'Пригласите друзей';

  @override
  String get referralYourCode => 'Ваш личный код';

  @override
  String get referralShare => 'Поделиться';

  @override
  String referralSuccesses(int count) {
    return 'Успешных приглашений: $count';
  }

  @override
  String get referralApply => 'Применить';

  @override
  String referralShareMessage(String link) {
    return 'Попробуйте ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Интеграция с маркетплейсами';

  @override
  String get marketplaceStoreUrl => 'URL магазина';

  @override
  String get marketplaceAccessToken => 'Токен доступа';

  @override
  String get marketplaceConsumerKey => 'Ключ потребителя';

  @override
  String get marketplaceConsumerSecret => 'Секрет потребителя';

  @override
  String get marketplaceConnect => 'Подключить';

  @override
  String get marketplaceDisconnect => 'Отключить';

  @override
  String marketplaceConnected(String name) {
    return '$name подключён';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Код применён. Добавлено кредитов: $count.';
  }

  @override
  String get referralStatusInvalid => 'Этот код недействителен.';

  @override
  String get referralStatusAlreadyUsed => 'Вы уже использовали этот код.';

  @override
  String get referralStatusOwnCode => 'Это ваш собственный код.';

  @override
  String get referralStatusLimitReached => 'Вы достигли предела приглашений.';

  @override
  String get marketplaceConnectedState => 'Подключено';

  @override
  String get marketplaceNotConnected => 'Не подключено';

  @override
  String get marketplaceNote => 'Примечание';

  @override
  String get marketplaceNoteBody =>
      'После подключения можно загружать изображения прямо из редактора. Все учётные данные хранятся только локально на вашем устройстве.';

  @override
  String get marketplaceSave => 'Сохранить';

  @override
  String get permPhotoTitle => 'Доступ к фото';

  @override
  String get permPhotoBody =>
      'ProductChat Studio нужен доступ к вашим фото, чтобы вы могли выбрать изображение товара для редактирования. Это разрешение можно изменить позже в настройках Android.';

  @override
  String get permNotNow => 'Не сейчас';

  @override
  String get permContinue => 'Продолжить';

  @override
  String get permDisabledTitle => 'Доступ к фото отключён';

  @override
  String get permDisabledBody =>
      'Включите разрешение «Фото» в настройках Android, чтобы выбирать изображения товаров.';

  @override
  String get permOpenSettings => 'Открыть настройки';

  @override
  String get smartStepRemoveBg => 'Удаление фона';

  @override
  String get smartStepReplaceBg => 'Замена фона';

  @override
  String get smartStepInpaint => 'Заполнение области маски';

  @override
  String get smartStepRelight => 'Коррекция освещения';

  @override
  String get smartStepShadow => 'Создание тени товара';

  @override
  String get smartStepCrop => 'Кадрирование товара';

  @override
  String get smartStepEnhance => 'Улучшение деталей';

  @override
  String get smartStepFidelity => 'Проверка, что товар не изменился';

  @override
  String get smartStepCompliance => 'Проверка требований маркетплейса';

  @override
  String get smartStepExport => 'Экспорт результата';

  @override
  String get smartErrCancelled => 'Обработка отменена.';

  @override
  String get smartErrNoInput =>
      'Не удалось открыть изображение. Выберите его снова.';

  @override
  String get smartErrAnalysis => 'Не удалось проанализировать изображение.';

  @override
  String get smartErrFidelity =>
      'Результат слишком сильно изменил товар, поэтому не сохранён. Попробуйте более мягкую правку.';

  @override
  String get smartErrExport => 'Экспорт не создал файл.';

  @override
  String smartErrStep(String step) {
    return 'Один из этапов обработки не удался: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'Цвет изменился на $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'Контур товара изменился на $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Пропорции товара изменились на $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'Детализация краёв изменилась на $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'Освещение изменилось на $percent%';
  }

  @override
  String get fidelityDecode => 'Не удалось прочитать изменённое изображение.';

  @override
  String get fidelityFailed => 'Не удалось выполнить проверку товара.';

  @override
  String get fidelityOk => 'Товар выглядит неизменным.';

  @override
  String get fidelityChangedTitle => 'Правка изменила товар';

  @override
  String get complianceIssueDecode => 'Не удалось прочитать изображение.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Сейчас $width×$height. Требуется не менее ${minSize}px.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Рекомендуется: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Предпочтительно квадратное изображение (1:1).';

  @override
  String get complianceIssueBgNotWhite => 'Фон не чисто белый (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'Товар занимает $percent%. Amazon требует $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'Размер файла $mb МБ. Рекомендуется меньше $limit МБ.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Ожидался $expected, получен $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'В PNG есть прозрачные области — с белым фоном это недопустимо.';

  @override
  String complianceFixResize(int size) {
    return 'Изменить размер до $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Увеличить до $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Обрезать до квадрата';

  @override
  String get complianceFixReplaceBg => 'Удалить или заменить фон';

  @override
  String get complianceFixCropCloser => 'Обрезать ближе или увеличить товар';

  @override
  String get complianceFixCompress => 'Сжать изображение';

  @override
  String complianceFixReformat(String format) {
    return 'Экспортировать в $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Объединить с белым фоном';

  @override
  String get fidelityTitle => 'Проверка товара';

  @override
  String get fidelityShowDetails => 'Показать подробности';

  @override
  String complianceNeedsWork(String platform) {
    return 'Есть что исправить для $platform';
  }

  @override
  String get compareTitle => 'Сравнить';

  @override
  String get filtersTitle => 'Фильтры';

  @override
  String get filtersIntensity => 'Интенсивность';

  @override
  String get actionRemoveText => 'Стереть текст';

  @override
  String get actionSearchableExport => 'Изображение с текстом';

  @override
  String get homeSectionClean => 'Вырезать и очистить';

  @override
  String get homeSectionLight => 'Свет и форма';

  @override
  String get homeSectionDetail => 'Детали и резкость';

  @override
  String get homeSectionText => 'Текст и проверки';

  @override
  String get actionPortraitCutout => 'Вырезать человека';

  @override
  String get actionBeautyLight => 'Свет лица';

  @override
  String get actionTapToSelect => 'Нажмите, чтобы выбрать';

  @override
  String get tapToSelectHint =>
      'Нажмите на объект, который нужно оставить. Вырезается только он.';

  @override
  String get actionReplaceBg => 'Заменить фон';

  @override
  String get backdropWhite => 'Белый';

  @override
  String get backdropLightGrey => 'Светло-серый';

  @override
  String get backdropWarmGrey => 'Тёплый серый';

  @override
  String get backdropCream => 'Кремовый';

  @override
  String get backdropCharcoal => 'Угольный';

  @override
  String get backdropContactShadow => 'Контактная тень';

  @override
  String get backdropContactShadowHint =>
      'Создаёт впечатление, что товар стоит на поверхности';

  @override
  String get actionPublish => 'Подготовить к продаже';

  @override
  String get publishChoosePlatform => 'На какой площадке вы публикуете?';

  @override
  String get publishPrepare => 'Подготовить изображение';

  @override
  String get publishWorking => 'Подготовка…';

  @override
  String publishRuleSize(int size) {
    return 'Не менее ${size}px по длинной стороне';
  }

  @override
  String get publishRuleSquare => 'Предпочтительно квадрат (1:1)';

  @override
  String get publishRuleAnyShape => 'Любая форма подходит';

  @override
  String publishRuleBackground(String hex) {
    return 'Фон $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Менее $limit МБ';
  }

  @override
  String get publishOpenInEditor => 'Открыть в редакторе';

  @override
  String get actionExtend => 'Расширить холст';

  @override
  String get extendSquare => 'Квадрат';

  @override
  String get extendPortrait45 => 'Портрет 4:5';

  @override
  String get extendStory => 'История 9:16';

  @override
  String get extendWide => 'Широкий 16:9';

  @override
  String get extendChooseShape => 'Выберите нужную форму';

  @override
  String extendGenerated(int percent) {
    return '$percent% результата сгенерировано';
  }

  @override
  String get extendAlreadyThisShape => 'У этого фото уже такая форма';

  @override
  String extendSize(int width, int height) {
    return 'Результат: $width × $height';
  }

  @override
  String get obSkip => 'Пропустить';

  @override
  String get obNext => 'Далее';

  @override
  String get obBack => 'Назад';

  @override
  String get obStart => 'Начать';

  @override
  String get obP1Title => 'Фотографии товара — как надо';

  @override
  String get obP1Body =>
      'Двадцать инструментов в одном приложении: вырезать товар, очистить фон, исправить свет, прочитать этикетку или подогнать размер под маркетплейс — без навыков дизайна.';

  @override
  String get obP2Title => 'Выберите фото и нажмите инструмент';

  @override
  String get obP2Body =>
      'Начните с главного экрана. Каждая кнопка делает одно дело, показывает результат и сохраняет оригинал — можно сравнить и отменить.';

  @override
  String get obP3Title => 'Работает без интернета';

  @override
  String get obP3Body =>
      'Модели ИИ работают на этом телефоне. После однократной загрузки редактирование работает в самолёте, в подвале магазина, где угодно — потеря сигнала не остановит работу.';

  @override
  String get obP4Title => 'Настоящий результат, а не фильтры';

  @override
  String get obP4Body =>
      'Вырезание делает модель сегментации, размытие следует реальной глубине, а фото увеличиваются с восстановлением деталей. Ничего из этого не цветная плёнка.';

  @override
  String get obP5Title => 'Ваши фото не покидают телефон';

  @override
  String get obP5Body =>
      'Без аккаунта, без загрузки, без сервера. Мы не собираем, не храним и не продаём ваши изображения и данные. Всё остаётся на этом устройстве и удаляется очисткой данных приложения.';

  @override
  String get obPrivB1 => 'Ни одно изображение не покидает это устройство';

  @override
  String get obPrivB2 => 'Без аккаунта и без входа';

  @override
  String get obPrivB3 => 'Мы не продаём и не передаём ваши данные';

  @override
  String get obPrivB4 => 'Вы можете удалить всё в любой момент';

  @override
  String get obPrivReadFull => 'Читать полную политику конфиденциальности';

  @override
  String settingsFreeTierSub(int count) {
    return 'Все инструменты, $count изображений в месяц.';
  }

  @override
  String get chatNeedImage => 'Сначала загрузите изображение';

  @override
  String get chatQuotaExhausted => 'Бесплатный месячный лимит исчерпан. Перейдите на Pro, чтобы продолжить.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Для этой правки нужно $cost кредитов. У вас $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Готово за $ms мс';
  }

  @override
  String get chatEditFailed => 'Не удалось завершить правку.';

  @override
  String get chatConversationUnsupported => 'Редактирование в диалоге недоступно без интернета. Используйте инструменты локального редактора.';

  @override
  String get chatMaskRequired => 'Сначала отметьте область, которую нужно изменить.';

  @override
  String get chatBatchUnsupported => 'Пакетное редактирование здесь недоступно. Откройте «Пакет» в меню.';
}
