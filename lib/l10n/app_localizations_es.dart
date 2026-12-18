// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'IA conversacional para fotos de productos';

  @override
  String get navHome => 'Inicio';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Lote';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get actionRemoveBg => 'Quitar fondo';

  @override
  String get actionEnhance => 'Mejorar';

  @override
  String get actionShadow => 'Sombra';

  @override
  String get actionRecipes => 'Recetas';

  @override
  String get actionCheck => 'Verificar';

  @override
  String get actionRelight => 'Iluminar';

  @override
  String get actionWhiteBalance => 'Balance de blancos';

  @override
  String get actionFaceBrighten => 'Iluminar rostro';

  @override
  String get actionInpaint => 'Quitar objeto';

  @override
  String get actionExport => 'Exportar';

  @override
  String get actionPortraitBlur => 'Desenfoque';

  @override
  String get actionDeblur => 'Nitidez';

  @override
  String get actionLowLight => 'Poca luz';

  @override
  String get actionUpscaleFaithful => 'Ampliar fiel';

  @override
  String get actionUpscaleCrisp => 'Ampliar nítido';

  @override
  String get actionModelPacks => 'Paquetes';

  @override
  String get homePickHint => 'Elige una foto y la acción se aplica a ella.';

  @override
  String get homeWorking => 'Procesando…';

  @override
  String get homeWelcome => 'Bienvenido';

  @override
  String get homeQuickActions => 'Acciones rápidas';

  @override
  String get homeRecent => 'Reciente';

  @override
  String get homeSeeAll => 'Ver todo';

  @override
  String get homeRemoveBg => 'Quitar fondo';

  @override
  String get homeEnhance => 'Mejorar';

  @override
  String get homeShadow => 'Sombra';

  @override
  String get emptyChat => 'Sube una foto de producto para empezar';

  @override
  String get emptyChatHint => 'O escribe tu comando directamente';

  @override
  String get uploadImage => 'Subir imagen';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get fromGallery => 'Desde galería';

  @override
  String get voiceInput => 'Entrada de voz';

  @override
  String get send => 'Enviar';

  @override
  String get typeMessage => 'Escribe tu comando...';

  @override
  String get chatStudioTitle => 'Estudio de chat';

  @override
  String get chatStudioWelcome =>
      '¡Bienvenido! Sube una imagen y escribe tu comando.';

  @override
  String get chatStudioType => 'Escribe tu comando...';

  @override
  String get processing => 'Procesando...';

  @override
  String get done => '¡Listo!';

  @override
  String get success => 'Éxito';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Cargando...';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Aplicar';

  @override
  String get clear => 'Limpiar';

  @override
  String get undo => 'Deshacer';

  @override
  String get redo => 'Rehacer';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Saltar';

  @override
  String get start => 'Empezar';

  @override
  String get outOfCredits => 'Sin créditos. Toca para actualizar.';

  @override
  String get featureProOnly =>
      'Esta función requiere Pro. Toca para actualizar.';

  @override
  String get featureDisabled => 'Esta función está en desarrollo';

  @override
  String get modelNotReady => 'Modelo no cargado. Descárgalo desde Ajustes.';

  @override
  String get downloadModel => 'Descargar modelo';

  @override
  String get creditsRefunded => 'Créditos reembolsados';

  @override
  String get voiceTitle => 'Comandos de voz';

  @override
  String get voiceStart => 'Iniciar escucha';

  @override
  String get voiceStop => 'Detener escucha';

  @override
  String get voiceSpeak => 'Hablar';

  @override
  String get voiceStopSpeak => 'Dejar de hablar';

  @override
  String get voiceListening => 'Escuchando...';

  @override
  String get voiceError => 'Error de voz';

  @override
  String get voiceSettings => 'Ajustes de voz';

  @override
  String get voiceFeedback => 'Respuesta de voz';

  @override
  String get voiceLanguage => 'Idioma de voz';

  @override
  String get voiceSpeed => 'Velocidad del habla';

  @override
  String get voicePitch => 'Tono';

  @override
  String get voicePresets => 'Ajustes de voz';

  @override
  String get voiceSearch => 'Búsqueda de voz';

  @override
  String get modelsTitle => 'Modelos IA';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready de $total listos';
  }

  @override
  String get modelsDownloadHint => 'Descarga solo lo que necesites';

  @override
  String get modelsDownload => 'Descargar';

  @override
  String get modelsCancel => 'Cancelar';

  @override
  String get modelsDelete => 'Eliminar';

  @override
  String get modelsReady => 'Listo';

  @override
  String get modelsFailed => 'Falló';

  @override
  String get modelsDownloading => 'Descargando...';

  @override
  String get modelsVerifying => 'Verificando...';

  @override
  String get maskPainterTitle => 'Dibujar máscara';

  @override
  String get maskPainterApply => 'Aplicar';

  @override
  String get maskPainterClear => 'Limpiar';

  @override
  String get maskPainterUndo => 'Deshacer';

  @override
  String get maskPainterBrushSize => 'Tamaño del pincel';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsPro => 'Actualizar a Pro';

  @override
  String get settingsProSub => 'Desde \$4.99/mes';

  @override
  String get settingsCredits => 'Comprar créditos';

  @override
  String get settingsCreditsSub => 'Añade créditos a tu cuenta';

  @override
  String get settingsModels => 'Modelos IA';

  @override
  String get settingsModelsSub => 'Descargar/eliminar modelos';

  @override
  String get settingsBrand => 'Identidad de marca';

  @override
  String get settingsBrandColor => 'Color de marca';

  @override
  String get settingsBrandFont => 'Fuente preferida';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsSound => 'Efectos de sonido';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsClearCache => 'Limpiar caché';

  @override
  String get settingsClearHistory => 'Borrar historial';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsSupport => 'Soporte';

  @override
  String get settingsFAQ => 'Preguntas frecuentes';

  @override
  String get settingsContact => 'Contáctanos';

  @override
  String get settingsRate => 'Calificar app';

  @override
  String get settingsShare => 'Compartir app';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsTerms => 'Términos de servicio';

  @override
  String get settingsDeveloper => 'Opciones de desarrollador';

  @override
  String get settingsMarketplace => 'Integración marketplace';

  @override
  String get settingsFavorites => 'Favoritos';

  @override
  String get settingsFeedback => 'Enviar comentarios';

  @override
  String get settingsUpdate => 'Buscar actualizaciones';

  @override
  String get settingsAnalytics => 'Estadísticas';

  @override
  String get settingsRoadmap => 'Hoja de ruta';

  @override
  String get billingTitle => 'Actualizar';

  @override
  String get billingUnlock => 'Desbloquear todo';

  @override
  String get billingSubtitle =>
      'Imágenes ilimitadas • Todos los modelos • Sin marca de agua';

  @override
  String get billingLifetime => 'De por vida';

  @override
  String get billingLifetimeDesc => 'Pago único, tuyo para siempre';

  @override
  String get billingMonthly => 'Pro mensual';

  @override
  String get billingYearly => 'Pro anual';

  @override
  String get billingYearlySave => 'Ahorra 50%';

  @override
  String get billingCredits => 'Créditos';

  @override
  String get billingRestore => 'Restaurar compras';

  @override
  String get billingTrial => 'Prueba Pro gratis 7 días';

  @override
  String get billingTrialSub => 'Sin tarjeta de crédito';

  @override
  String get billingStart => 'Empezar';

  @override
  String get billingPromoCode => '¿Tienes un código promocional?';

  @override
  String get billingSubscription => 'Estado de suscripción';

  @override
  String get billingPaymentHistory => 'Historial de pagos';

  @override
  String get billingNoPayments => 'Sin pagos aún';

  @override
  String get billingCancel => 'Cancelar suscripción';

  @override
  String get batchTitle => 'Procesamiento por lotes';

  @override
  String get batchSelect => 'Seleccionar';

  @override
  String get batchProcess => 'Procesar todo';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total procesados';
  }

  @override
  String get batchProOnly => 'El procesamiento por lotes es Pro';

  @override
  String get complianceTitle => 'Verificación de cumplimiento';

  @override
  String get complianceSelectPlatform => 'Seleccionar plataforma';

  @override
  String get complianceCheck => 'Verificar';

  @override
  String compliancePassed(String platform) {
    return 'Lista para $platform';
  }

  @override
  String get complianceIssues => 'Problemas encontrados';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyEmpty => 'Sin historial aún';

  @override
  String get historyEmptySub => 'Tus ediciones aparecerán aquí';

  @override
  String get brandTitle => 'Identidad de marca';

  @override
  String get brandLogo => 'Tu logo';

  @override
  String get brandColor => 'Color de marca';

  @override
  String get brandFont => 'Fuente';

  @override
  String get brandTagline => 'Lema (opcional)';

  @override
  String get brandWatermark => 'Mostrar marca de agua';

  @override
  String get brandPreview => 'Vista previa';

  @override
  String get brandSave => 'Guardar marca';

  @override
  String get errorNetwork => 'Sin conexión a internet';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get errorDecode => 'Error al decodificar imagen';

  @override
  String get errorModelMissing => 'Modelo no descargado';

  @override
  String get errorPermissionDenied => 'Permiso denegado';

  @override
  String get errorStorageFull => 'Almacenamiento lleno';

  @override
  String get confirmDelete => '¿Eliminar?';

  @override
  String get confirmDeleteMessage => 'Esta acción no se puede deshacer.';

  @override
  String get confirmClear => '¿Limpiar?';

  @override
  String get confirmClearMessage => 'Todos los elementos serán eliminados.';

  @override
  String get actionText => 'Texto';

  @override
  String get actionLayers => 'Capas';

  @override
  String get actionStraighten => 'Enderezar';

  @override
  String get actionFixAngle => 'Corregir ángulo';

  @override
  String get actionQuality => 'Calidad';

  @override
  String get actionAutoFrame => 'Encuadre automático';

  @override
  String get actionReadLabel => 'Leer etiqueta';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Restablecer';

  @override
  String get editorDone => 'Listo';

  @override
  String get editorNoImage => 'Primero sube una imagen desde el chat';

  @override
  String get editorNoText => 'No se encontró texto en esta foto.';

  @override
  String get editorExportFailed => 'Error al exportar. Inténtalo de nuevo.';

  @override
  String get editorExported => 'Exportado';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsTierLifetime => 'Lifetime activo';

  @override
  String get settingsTierPro => 'Pro activo';

  @override
  String get settingsTierFree => 'Plan gratuito';

  @override
  String get settingsTierLifetimeSub => 'Licencia local permanente.';

  @override
  String get settingsRestorePurchases => 'Restaurar compras';

  @override
  String get settingsViewPlans => 'Ver planes Pro y Lifetime';

  @override
  String get settingsSubscriptionStatus => 'Estado de la suscripción';

  @override
  String get settingsManagePlan => 'Gestiona tu plan';

  @override
  String get settingsPromoCode => 'Código promocional';

  @override
  String get settingsRedeemCode => 'Canjear un código';

  @override
  String get settingsLocalUsage => 'Estadísticas de uso locales';

  @override
  String get settingsInviteFriends => 'Invita a amigos';

  @override
  String get settingsEarnCredits => 'Gana créditos con referidos';

  @override
  String get settingsSeeUpcoming => 'Ver próximas funciones';

  @override
  String get settingsBatchProcessing => 'Procesamiento por lotes';

  @override
  String get settingsModelsAndCapabilities => 'Modelos y capacidades';

  @override
  String get settingsPrivacyAndTerms => 'Privacidad y términos';

  @override
  String get settingsReviewChecklist => 'Lista de revisión';

  @override
  String get settingsGettingStarted => 'Primeros pasos';

  @override
  String get settingsAboutSub => 'Versión, enlaces, créditos';

  @override
  String get settingsGetLatest => 'Obtén la última versión';

  @override
  String get settingsYourSavedImages => 'Tus imágenes guardadas';

  @override
  String get settingsHelpUsImprove => 'Ayúdanos a mejorar';

  @override
  String get settingsEditorPresets => 'Ajustes predefinidos';

  @override
  String get settingsSaveCombinations => 'Guarda combinaciones de operaciones';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Voz y audio';

  @override
  String get settingsVoiceSettings => 'Ajustes de voz';

  @override
  String get settingsLanguageSpeedPitch => 'Idioma, velocidad, tono';

  @override
  String get settingsVoicePresets => 'Preajustes de voz';

  @override
  String get settingsSavedVoiceCommands => 'Comandos de voz guardados';

  @override
  String get settingsVoiceSearch => 'Búsqueda por voz';

  @override
  String get settingsSearchByVoice => 'Busca el historial por voz';

  @override
  String get settingsConfigureLocally => 'Configurar localmente';

  @override
  String get settingsProRequired => 'Requiere Pro o Lifetime';

  @override
  String get settingsFullHistory => 'Historial completo de ediciones';

  @override
  String get settingsLatestFive => 'Últimas 5 ediciones correctas';

  @override
  String get settingsUpTo100 => 'Hasta 100 imágenes';

  @override
  String get settingsManagedByPlay => 'gestionado por Google Play';

  @override
  String get chatSelectImage => 'Elegir imagen del producto';

  @override
  String get chatChangeImage => 'Cambiar imagen';

  @override
  String get chatSmartSuggestions => 'Sugerencias inteligentes';

  @override
  String get chatProEnabled => 'Pro activo';

  @override
  String get chatProEnabledSub =>
      'Todas las operaciones locales están activas.';

  @override
  String chatFreeSub(int count) {
    return 'Todas las herramientas, $count fotos al mes • marca de agua';
  }

  @override
  String get chatRemoveBg => 'Quitar fondo';

  @override
  String get chatSmartProductPhoto => 'Foto de producto inteligente';

  @override
  String get chatOpenEditor => 'Abrir editor';

  @override
  String get chatSelectToBegin => 'Elige una imagen de producto para empezar';

  @override
  String get homeNoProjects => 'Aún no hay proyectos';

  @override
  String get homeCreateFirst => 'Crea tu primera foto de producto';

  @override
  String get homeWelcomeBack => 'Bienvenido';

  @override
  String get chatRemoveBgHint => 'Quitar el fondo de esta foto';

  @override
  String get chatSmartPhotoHint =>
      'Crear una foto de producto inteligente en este dispositivo';

  @override
  String get chatBgFailed => 'No se pudo quitar el fondo.';

  @override
  String get chatSmartFailed => 'Falló la foto de producto inteligente.';

  @override
  String get chatPickFailed => 'No se pudo abrir esa imagen.';

  @override
  String get suggestDarkTitle => 'La imagen está oscura';

  @override
  String get suggestDarkBody => 'El brillo es bajo. ¿Mejorar la iluminación?';

  @override
  String get suggestBrightTitle => 'La imagen está sobreexpuesta';

  @override
  String get suggestBrightBody => 'Demasiado brillo. ¿Reducir las luces altas?';

  @override
  String get suggestLowResTitle => 'Resolución baja';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. ¿Ampliar la imagen?';
  }

  @override
  String get suggestBusyBgTitle => 'Fondo complejo';

  @override
  String get suggestBusyBgBody =>
      '¿Quitar el fondo para un aspecto más limpio?';

  @override
  String get suggestFlatBgTitle => 'Fondo liso';

  @override
  String get suggestFlatBgBody => 'Recorte limpio disponible para esta foto';

  @override
  String get suggestNoShadowTitle => 'Sin sombra';

  @override
  String get suggestNoShadowBody =>
      '¿Añadir una sombra realista para dar profundidad?';

  @override
  String get suggestSmallTitle => 'El producto se ve pequeño';

  @override
  String suggestSmallBody(String percent) {
    return 'El producto ocupa el $percent% del encuadre. ¿Recortar más cerca?';
  }

  @override
  String get suggestAspectTitle => 'No es cuadrada';

  @override
  String get suggestAspectBody => 'Los marketplaces prefieren 1:1';

  @override
  String get splashTagline => 'IA en el dispositivo para fotos de producto';

  @override
  String get batchUnderDevelopment =>
      'El procesamiento por lotes aún no está disponible';

  @override
  String get batchEnabled => 'Lotes activados';

  @override
  String get batchRequiresPro => 'Los lotes requieren Pro o Lifetime';

  @override
  String get batchUpTo100 => 'Hasta 100 imágenes por operación.';

  @override
  String get batchChooseOperation => 'Elige una operación';

  @override
  String get batchSameOperation =>
      'Se aplica la misma operación local a todas las imágenes.';

  @override
  String get batchSelectImages => 'Elegir imágenes';

  @override
  String batchRetryFailed(int count) {
    return 'Reintentar las fallidas ($count)';
  }

  @override
  String get batchRetryItem => 'Reintentar esta imagen';

  @override
  String get batchPause => 'Pausar';

  @override
  String get batchResume => 'Reanudar';

  @override
  String get batchAddShadow => 'Añadir sombra';

  @override
  String get paywallTitle => 'Desbloquea ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Créditos disponibles';

  @override
  String get paywallFreeMonthly => 'Imágenes gratis al mes';

  @override
  String get paywallFreeAnyTool => 'Todas las herramientas, con marca de agua';

  @override
  String get paywallTrialTitle => 'Prueba Pro gratis 7 días';

  @override
  String get paywallTrialSub => 'No hace falta tarjeta';

  @override
  String get paywallStart => 'Empezar';

  @override
  String get paywallHavePromo => '¿Tienes un código promocional?';

  @override
  String get paywallSectionLifetime => 'De por vida';

  @override
  String get paywallSectionSubscriptions => 'Suscripciones';

  @override
  String get paywallSectionCredits => 'Créditos';

  @override
  String get paywallNotConfigured =>
      'Los productos aún no están disponibles en Google Play.';

  @override
  String get paywallRetryPlay => 'Reintentar la conexión con Google Play';

  @override
  String get paywallFinePrint =>
      'Los precios de Google Play se muestran cuando están disponibles. No se añaden créditos por compras pendientes, fallidas o restauradas. El acceso Pro requiere una compra verificada.';

  @override
  String get paywallLifetimeTitle => 'Pro de por vida';

  @override
  String get paywallLifetimeSub => 'Todas las funciones Pro, para siempre';

  @override
  String paywallSubTitle(String name) {
    return '$name — suscripción Pro';
  }

  @override
  String get paywallSubSub => 'Acceso Pro; verificado aparte';

  @override
  String paywallCreditsCount(int count) {
    return '$count créditos';
  }

  @override
  String get modelsPrivacy =>
      'Las mejoras se ejecutan en este teléfono. Nada se sube.';

  @override
  String get modelsAllOffline =>
      'Todas las funciones están disponibles sin conexión';

  @override
  String modelsMbLeft(int mb) {
    return 'Faltan $mb MB por instalar · descarga una vez y usa sin conexión';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count funciones · $mb MB';
  }

  @override
  String get modelsInstalled => 'Instalado';

  @override
  String get modelsInstalling => 'Instalando…';

  @override
  String modelsInstallMb(int mb) {
    return 'Instalar $mb MB';
  }

  @override
  String get modelsRetry => 'Reintentar';

  @override
  String get modelsInstall => 'Instalar';

  @override
  String modelsRemoveHint(String name) {
    return 'Quitar $name';
  }

  @override
  String get modelsDownloadFailed => 'Falló la descarga';

  @override
  String get modelsCorrupt =>
      'La descarga se corrompió. Pulsa instalar de nuevo.';

  @override
  String get modelsDownloadFailedHint =>
      'Falló la descarga. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get modelsPackCutClean =>
      'Quita fondos, borra objetos y selecciona productos tocando';

  @override
  String get modelsPackLightDepth =>
      'Profundidad real, sombras, luz de estudio, nota de calidad';

  @override
  String get modelsPackDetail =>
      'Ampliación fiel, reparación de detalle, reducción de ruido';

  @override
  String get modelsPackText =>
      'Leer la etiqueta, borrar texto, separar personas de productos';

  @override
  String get modelsPackNameCutClean => 'Recortar y limpiar';

  @override
  String get modelsPackNameLightDepth => 'Luz y forma';

  @override
  String get modelsPackNameDetail => 'Detalle y nitidez';

  @override
  String get modelsPackNameText => 'Texto y detección';

  @override
  String errModelMissingPack(String pack) {
    return 'Falta una descarga: $pack en Ajustes → Paquetes de modelos.';
  }

  @override
  String get errModelMissingGeneric =>
      'Esta herramienta necesita un paquete de modelos. Ajustes → Paquetes de modelos.';

  @override
  String get errShadow => 'No se pudo añadir la sombra a esta foto.';

  @override
  String get errRelight => 'No se pudo cambiar la iluminación de esta foto.';

  @override
  String get errPortraitBlur => 'No se pudo aplicar el desenfoque de fondo.';

  @override
  String get errRestore => 'No se pudo reparar la foto.';

  @override
  String get errUpscale => 'No se pudo ampliar la foto.';

  @override
  String get errInference => 'El modelo no pudo procesar esta foto.';

  @override
  String get errInpaint => 'No se pudo rellenar la zona borrada.';

  @override
  String get errDepth => 'No se pudo leer la profundidad de esta foto.';

  @override
  String get errOutputInvalid =>
      'El resultado salió vacío. Inténtalo de nuevo.';

  @override
  String get errOutputUnreadable =>
      'No se pudo abrir el resultado. Inténtalo de nuevo.';

  @override
  String get errRestoreOutputUnreadable =>
      'No se pudo abrir la imagen reparada.';

  @override
  String get errDecode => 'No se pudo abrir este formato de imagen.';

  @override
  String get errEncode => 'No se pudo guardar el resultado.';

  @override
  String get errNoStraightLines =>
      'Esta foto no tiene bordes rectos claros. Prueba con una mesa, una pared o el borde de un papel.';

  @override
  String get errAlreadyLevel => 'Esta foto ya está recta.';

  @override
  String get errNoQuadrilateral =>
      'No se encontraron cuatro esquinas. Encuadra la hoja o la caja completa e inténtalo de nuevo.';

  @override
  String get errSaliencyFailed => 'No se pudo determinar dónde está el sujeto.';

  @override
  String get errSaliencyUnreadable =>
      'No se pudo leer dónde está el sujeto. Inténtalo de nuevo.';

  @override
  String get errNoSalientRegion =>
      'No hay nada que destaque. Prueba una foto con un sujeto claro.';

  @override
  String get errNoColorCast =>
      'Los colores de esta foto ya parecen correctos, así que no se cambió nada.';

  @override
  String get errNoFaceFound =>
      'No se encontró ninguna cara. Esta herramienta es para fotos de personas.';

  @override
  String get errFaceFailed => 'No se pudo aclarar la cara en esta foto.';

  @override
  String get errOutOfMemory =>
      'Esta foto es demasiado grande para este teléfono. Prueba una más pequeña.';

  @override
  String get errDelegate =>
      'Este teléfono no pudo ejecutar el modelo. Puede funcionar con una foto más pequeña.';

  @override
  String get errPermission =>
      'La app necesita permiso para abrir este archivo.';

  @override
  String get errNoSpace => 'No hay espacio libre para guardar el resultado.';

  @override
  String get errFileGone => 'Esa foto ya no está disponible. Elígela otra vez.';

  @override
  String get errFallback => 'Eso no funcionó.';

  @override
  String get errGatePro =>
      'Esta herramienta requiere Pro. Toca la insignia para mejorar.';

  @override
  String errGateQuota(int count) {
    return 'Tus $count imágenes gratis de este mes se agotaron. Mejora a Pro para seguir.';
  }

  @override
  String get errGateCredits =>
      'No hay créditos suficientes. Abre la pantalla de créditos.';

  @override
  String get errWatermark =>
      'No se pudo aplicar la marca de agua gratuita, así que no se guardó nada.';

  @override
  String get errCreditsMoved =>
      'Tus créditos cambiaron antes de terminar. Inténtalo de nuevo.';

  @override
  String get errQuotaRace =>
      'Tus imágenes gratis se agotaron antes de terminar. Mejora a Pro.';

  @override
  String get chatHistoryTitle => 'Historial de chat';

  @override
  String get chatHistoryClearTitle => '¿Borrar el historial?';

  @override
  String get chatHistoryClearBody => 'No se puede deshacer';

  @override
  String get chatHistoryEmptyTitle => 'Aún no hay historial';

  @override
  String get chatHistoryEmptySub => 'Tus ediciones aparecerán aquí';

  @override
  String get historyOpRemoveBg => 'Fondo quitado';

  @override
  String get historyOpEnhance => 'Mejorada';

  @override
  String get historyOpShadow => 'Sombra añadida';

  @override
  String get historyOpRelight => 'Iluminación cambiada';

  @override
  String get historyOpWhiteBalance => 'Color equilibrado';

  @override
  String get historyOpInpaint => 'Objeto quitado';

  @override
  String get historyOpDeblur => 'Enfocada';

  @override
  String get historyOpLowLight => 'Aclarada';

  @override
  String get historyOpUpscale => 'Ampliada';

  @override
  String get historyOpPortraitBlur => 'Fondo desenfocado';

  @override
  String get historyOpFaceBrighten => 'Cara aclarada';

  @override
  String get historyOpStraighten => 'Enderezada';

  @override
  String get historyOpPerspectiveFix => 'Perspectiva corregida';

  @override
  String get historyOpAiEdit => 'Edición con IA';

  @override
  String get timeJustNow => 'Ahora mismo';

  @override
  String timeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'hace $count d';
  }

  @override
  String get smartAnalysisTitle => 'Análisis inteligente';

  @override
  String get ratingTitle => '¿Te gusta ProductChat?';

  @override
  String get ratingRateNow => 'Valorar ahora';

  @override
  String get errorBoundaryTitle => 'Algo salió mal';

  @override
  String get errorBoundaryBody =>
      'Registramos el error. Puedes intentarlo de nuevo o reiniciar la app.';

  @override
  String get betaGotIt => 'Entendido';

  @override
  String get later => 'Más tarde';

  @override
  String get ratingBody =>
      'Tu valoración nos ayuda a mejorar y llegar a más vendedores.';

  @override
  String get errorDetails => 'Detalles del error';

  @override
  String get debugDetails => 'Detalles';

  @override
  String get errorUnknown => 'Desconocido';

  @override
  String get errorNoStack => 'Sin traza de pila';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'PRONTO';

  @override
  String get betaFeatureTitle => 'Función en beta';

  @override
  String get betaFeatureBody =>
      'Esta función está en beta. Tus comentarios nos ayudan a mejorarla.';

  @override
  String get betaMiGan => 'El primer uso descarga un modelo de ~30 MB';

  @override
  String get betaRealEsrgan => 'El primer uso descarga un modelo de ~67 MB';

  @override
  String get betaBatch => 'Beta: se recomiendan lotes de hasta 50 imágenes';

  @override
  String get betaBrand => 'Beta: tus comentarios nos ayudan a mejorar';

  @override
  String get betaRecipes => 'Recetas con un toque — calidad beta';

  @override
  String get betaRelight => 'Iluminación avanzada: se agradece tu opinión';

  @override
  String get subTitle => 'Suscripción';

  @override
  String get subLifetimePro => 'Pro de por vida';

  @override
  String get subProActive => 'Pro activo';

  @override
  String get subFreeTrial => 'Prueba gratis';

  @override
  String get subFreeTier => 'Plan gratis';

  @override
  String get subForeverYours => 'Tuyo para siempre';

  @override
  String subRenewsIn(int count) {
    return 'Se renueva en $count días';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Quedan $count días';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining de $total imágenes gratis este mes';
  }

  @override
  String get subFreeQuota => 'Cuota gratis';

  @override
  String get subUsed => 'Usadas';

  @override
  String get subRemaining => 'Restantes';

  @override
  String get subNextReset => 'Próximo reinicio';

  @override
  String get subCreditsBalance => 'Saldo de créditos';

  @override
  String subCreditsCount(int count) {
    return '$count créditos';
  }

  @override
  String get subBuyMore => 'Comprar más';

  @override
  String get subUpgradeToPro => 'Pasar a Pro';

  @override
  String get subPaymentHistory => 'Historial de pagos';

  @override
  String get subNoPayments => 'Aún no hay pagos';

  @override
  String get subManage => 'Gestionar';

  @override
  String get subRestorePurchases => 'Restaurar compras';

  @override
  String get subPurchasesRestored => 'Compras restauradas';

  @override
  String get subRefundPolicy => 'Política de reembolso';

  @override
  String get subCancelSubscription => 'Cancelar suscripción';

  @override
  String get subCancelTitle => '¿Cancelar la suscripción?';

  @override
  String get subCancelBody =>
      'Para cancelar, entra en los ajustes de tu tienda de apps:\n\n• Google Play: Suscripciones\n• App Store: Suscripciones';

  @override
  String get promoTitle => 'Código promocional';

  @override
  String get promoHeading => '¿Tienes un código promocional?';

  @override
  String get promoSubheading => 'Ingrésalo abajo para desbloquear recompensas';

  @override
  String get promoRedeem => 'Canjear';

  @override
  String get promoDebugExamples =>
      'Códigos de ejemplo (solo compilaciones de depuración):';

  @override
  String promoCreditsAdded(int count) {
    return 'Se añadieron $count créditos';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro activado por $count días';
  }

  @override
  String promoDiscountApplied(int count) {
    return 'Se aplicó un $count% de descuento';
  }

  @override
  String get promoApplied => 'Código aplicado';

  @override
  String get promoEnterCode => 'Ingresa un código';

  @override
  String get promoAlreadyUsed => 'El código ya se usó';

  @override
  String get promoInvalid => 'Código no válido';

  @override
  String get promoExpired => 'El código caducó';

  @override
  String get refundTitle => 'Política de reembolso';

  @override
  String get refundUpdated => 'Última actualización: 15 de septiembre de 2026';

  @override
  String get refundPrecedence =>
      'Esta traducción se ofrece por comodidad. Si difiere de la versión en inglés, prevalece la versión en inglés.';

  @override
  String get refundS1Title => '1. Resumen';

  @override
  String get refundS1Body =>
      'Queremos que quedes completamente satisfecho con ProductChat Studio. Si no lo estás, esta política explica tus opciones.';

  @override
  String get refundS2Title => '2. Suscripciones';

  @override
  String get refundS2Body =>
      'Las suscripciones se gestionan a través de Google Play o el App Store.\n\nReembolsos de suscripciones:\n• Dentro de 48 horas: contacta directamente con la tienda\n• Después de 48 horas: el reembolso queda a criterio de la tienda\n• Cancelaciones: conservas Pro hasta el final del periodo de facturación';

  @override
  String get refundS3Title => '3. Créditos';

  @override
  String get refundS3Body =>
      'Los créditos se consumen en el primer uso.\n\nReembolsables:\n• Créditos sin usar dentro de los 14 días posteriores a la compra\n• Reembolso completo menos las comisiones de procesamiento de pago\n\nNo reembolsables:\n• Créditos ya usados en operaciones\n• Créditos pasado 14 días desde la compra';

  @override
  String get refundS4Title => '4. Compra de por vida';

  @override
  String get refundS4Body =>
      'Las compras de por vida son reembolsables dentro de los 14 días si no se han usado.\n\nDespués de 14 días, solo se reembolsa en caso de:\n• fallo técnico que impida el uso\n• compra duplicada accidental\n• transacción no autorizada verificada';

  @override
  String get refundS5Title => '5. Contracargos';

  @override
  String get refundS5Body =>
      'Si inicias un contracargo (disputa) con tu banco:\n• Tu acceso a Pro se suspenderá de inmediato\n• Tu cuenta quedará marcada\n• Los créditos restantes pueden perderse\n• Será necesario volver a comprar para restaurar el acceso\n\nTe recomendamos contactarnos primero en support@productchat.app';

  @override
  String get refundS6Title => '6. Prueba gratuita';

  @override
  String get refundS6Body =>
      'La prueba gratuita de 7 días está disponible una vez por usuario.\n\nPrueba:\n• Otorga acceso completo a Pro\n• Pasa al plan gratuito (sin cargo) si no te suscribes\n• No puede repetirse en la misma cuenta';

  @override
  String get refundS7Title => '7. Contacto';

  @override
  String get refundS7Body =>
      'Para solicitudes de reembolso:\nCorreo: refunds@productchat.app\nTiempo de respuesta: dentro de 48 horas\n\nIncluye:\n• Tu ID de pedido\n• Motivo del reembolso\n• Capturas de pantalla si aplica';

  @override
  String get onboardTitle => 'Primeros pasos';

  @override
  String get onboardHeading =>
      'Crea mejores fotos de producto en tu dispositivo';

  @override
  String get onboardBody =>
      'Elige una imagen, quita el fondo o mejora la luz y revisa cada resultado antes de exportar. Las operaciones locales no suben tus imágenes.';

  @override
  String get onboardStart => 'Empezar a editar';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutContact => 'Contacto';

  @override
  String get aboutPrivacy => 'Política de privacidad';

  @override
  String get aboutTerms => 'Términos del servicio';

  @override
  String get aboutOpenSource => 'Código abierto';

  @override
  String get aboutModelLicenses => 'Licencias de modelos';

  @override
  String get aboutView => 'Ver';

  @override
  String get aboutMadeWith => 'Hecho con cuidado por el equipo de ProductChat';

  @override
  String get routePageNotFound => 'Página no encontrada';

  @override
  String get routeGoHome => 'Ir al inicio';

  @override
  String get routeUnableToOpen => 'No se pudo abrir';

  @override
  String get routeImageRequired => 'Se requiere una imagen.';

  @override
  String get routeComparisonRequired =>
      'Se requieren dos imágenes para comparar.';

  @override
  String get historyClearTooltip => 'Borrar historial';

  @override
  String get historyEmptyEdits => 'Aún no hay ediciones correctas.';

  @override
  String get historyDeleteTooltip => 'Eliminar entrada del historial';

  @override
  String historyFreeLimit(int count) {
    return 'La versión gratis muestra las últimas $count ediciones correctas. Pro y de por vida desbloquean todo el historial.';
  }

  @override
  String get timelineTitle => 'Cronología';

  @override
  String get timelineAll => 'Todo';

  @override
  String get timelineEmptyTitle => 'Aún no hay actividad';

  @override
  String get timelineEmptySub =>
      'Tus ediciones aparecerán aquí en orden cronológico';

  @override
  String get timelineToday => 'Hoy';

  @override
  String get timelineYesterday => 'Ayer';

  @override
  String get timelineUnknownDate => 'Fecha desconocida';

  @override
  String get recipesTitle => 'Recetas';

  @override
  String get recipeCleanTitle => 'Fondo limpio';

  @override
  String get recipeCleanBody =>
      'Quita el fondo en tu dispositivo y revisa el resultado transparente.';

  @override
  String get recipeShadowTitle => 'Sombra del producto';

  @override
  String get recipeShadowBody =>
      'Asienta el producto con una sombra derivada de su propia profundidad. Requiere Pro o de por vida.';

  @override
  String get recipeExportTitle => 'Preparar para exportar';

  @override
  String get recipeExportBody =>
      'Elige el formato y el tamaño de salida tras revisar la edición.';

  @override
  String get presetsTitle => 'Ajustes predefinidos';

  @override
  String get presetsEmptyTitle => 'Aún no hay ajustes';

  @override
  String get presetsEmptySub =>
      'Guarda tus combinaciones de operaciones favoritas';

  @override
  String get presetsNew => 'Nuevo ajuste';

  @override
  String get presetsNameHint => 'Nombre del ajuste';

  @override
  String presetsCount(int count) {
    return '$count operaciones';
  }

  @override
  String get brandPrimaryColor => 'Color primario';

  @override
  String get brandSecondaryColor => 'Color secundario';

  @override
  String get brandSaved => 'Marca guardada';

  @override
  String get brandUpload => 'Subir';

  @override
  String get complianceReviewTitle => 'Lista de revisión';

  @override
  String get complianceGuidelinesOnly =>
      'Solo orientación: no es una certificación legal';

  @override
  String get complianceReviewBeforeUse => 'Revisa antes del uso comercial';

  @override
  String get complianceItemOwnership =>
      'Confirma que eres dueño de la imagen original o puedes editarla.';

  @override
  String get complianceItemEdges =>
      'Revisa bordes, texto, logotipos y sombras generadas.';

  @override
  String get complianceItemLicence =>
      'Confirma que el modelo y el resultado están permitidos para tu uso.';

  @override
  String get complianceDisclaimer =>
      'Esta lista es orientativa y no constituye asesoramiento legal. La app no certifica derechos, licencias ni cumplimiento normativo.';

  @override
  String get analyticsTitle => 'Estadísticas';

  @override
  String get analyticsTotalEvents => 'Eventos totales';

  @override
  String get analyticsEventTypes => 'Tipos de evento';

  @override
  String get analyticsTopEvents => 'Eventos principales';

  @override
  String get analyticsEmptyTitle => 'Aún no hay eventos';

  @override
  String get analyticsEmptySub => 'Las estadísticas de uso aparecerán aquí';

  @override
  String get roadmapTitle => 'Hoja de ruta del producto';

  @override
  String get roadmapComingSoon => 'Próximamente';

  @override
  String get roadmapComingSoonSub =>
      'Funciones en las que trabajamos para futuras versiones';

  @override
  String roadmapPhase(int count) {
    return 'Fase $count';
  }

  @override
  String get roadmapPlanned => 'Planeado';

  @override
  String get roadmapVirtualModelsTitle => 'Modelos virtuales con IA';

  @override
  String get roadmapVirtualModelsBody =>
      'Sustituye el maniquí por un modelo humano generado';

  @override
  String get roadmapImageToVideoTitle => 'Imagen a vídeo';

  @override
  String get roadmapImageToVideoBody =>
      'Convierte una foto de producto en un vídeo corto';

  @override
  String get roadmapColorChangeTitle => 'Cambiar el color del producto';

  @override
  String get roadmapColorChangeBody =>
      'Cambia los colores del producto sin volver a fotografiar';

  @override
  String get roadmapLifestyleTitle => 'Escenas de estilo de vida';

  @override
  String get roadmapLifestyleBody =>
      'Coloca el producto sobre madera, mármol y más';

  @override
  String get roadmapAbTestingTitle => 'Pruebas A/B';

  @override
  String get roadmapAbTestingBody => 'Compara dos imágenes y elige la mejor';

  @override
  String get roadmapCompetitorTitle => 'Análisis de la competencia';

  @override
  String get roadmapCompetitorBody =>
      'Descubre cómo se comparan tus imágenes con la competencia';

  @override
  String get roadmap3dTitle => 'Visualización 3D del producto';

  @override
  String get roadmap3dBody => 'Convierte una foto en un modelo 3D';

  @override
  String get roadmapArTitle => 'Vista previa AR';

  @override
  String get roadmapArBody => 'Previsualiza el producto en un espacio real';

  @override
  String get roadmapB2bTitle => 'API para empresas';

  @override
  String get roadmapB2bBody => 'Conéctate con Shopify o WooCommerce';

  @override
  String get roadmapCloudTitle => 'Sincronización en la nube';

  @override
  String get roadmapCloudBody => 'Sincroniza entre tus dispositivos';

  @override
  String get voiceSearchHint => 'Buscar... p. ej. «fondo hoy»';

  @override
  String voiceListeningWith(String text) {
    return 'Escuchando: «$text»';
  }

  @override
  String get voiceNoResults => 'Sin resultados: prueba otra búsqueda';

  @override
  String get aiDescriptionTitle => 'Descripción con IA';

  @override
  String aiDescriptionError(String message) {
    return 'Error: $message';
  }

  @override
  String get aiDescTitleLabel => 'Título';

  @override
  String get aiDescBodyLabel => 'Descripción';

  @override
  String get aiDescTagsLabel => 'Etiquetas';

  @override
  String get aiDescSwitchToEnglish => 'Cambiar a inglés';

  @override
  String get aiDescSwitchToArabic => 'Cambiar a árabe';

  @override
  String get copied => 'Copiado';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesEmptyTitle => 'Aún no hay favoritos';

  @override
  String get favoritesEmptySub =>
      'Toca el corazón para guardar tus mejores imágenes';

  @override
  String get voicePresetsEmptyTitle => 'Aún no hay presets';

  @override
  String get voicePresetsEmptySub => 'Guarda tus comandos de voz habituales';

  @override
  String get voicePresetsLoadDefaults => 'Cargar valores por defecto';

  @override
  String get voicePresetNew => 'Nuevo preset de voz';

  @override
  String get voicePresetPhrase => 'Frase de voz';

  @override
  String get voicePresetPhraseHint => 'quitar el fondo';

  @override
  String get voicePresetOperation => 'Operación';

  @override
  String get voiceFeedbackSub => 'Confirma las operaciones por voz';

  @override
  String get voiceAutoSpeak => 'Leer resultados en voz alta';

  @override
  String get voiceAutoSpeakSub => 'Lee los resultados en voz alta';

  @override
  String get voiceWakeWord => 'Palabra de activación';

  @override
  String get voiceWakeWordSub => 'Próximamente';

  @override
  String get voiceSectionFeatures => 'Funciones';

  @override
  String get voiceSectionLanguage => 'Idioma';

  @override
  String get voiceSectionSpeech => 'Habla';

  @override
  String get voiceSectionTest => 'Prueba';

  @override
  String get voiceSectionAvailable => 'Voces disponibles';

  @override
  String get voiceTestText => 'Texto de prueba';

  @override
  String get voiceTestHint => 'Escribe algo para leerlo';

  @override
  String get tipsTitle => 'Consejos y trucos';

  @override
  String get tipsGetStarted => 'Empezar';

  @override
  String get tipsChatTitle => 'Habla con tu imagen';

  @override
  String get tipsChatBody =>
      'Escribe «quitar el fondo» o «añadir sombra» y la IA hace el resto.';

  @override
  String get tipsAnalysisTitle => 'Deja que la IA sugiera mejoras';

  @override
  String get tipsAnalysisBody =>
      'Sube una imagen y se analiza automáticamente con hasta 5 sugerencias.';

  @override
  String get tipsVoiceTitle => 'Usa comandos de voz';

  @override
  String get tipsVoiceBody =>
      'Toca el micrófono y di tu comando en 17 idiomas.';

  @override
  String get tipsBatchTitle => 'Procesa 100 imágenes a la vez';

  @override
  String get tipsBatchBody =>
      'Procesa muchas imágenes de una vez con eliminación de fondo automática.';

  @override
  String get tipsBrandTitle => 'Guarda tu marca';

  @override
  String get tipsBrandBody =>
      'Aplica tu logo, colores y fuentes a cada exportación.';

  @override
  String get tipsComplianceTitle =>
      'Comprueba el cumplimiento para marketplaces';

  @override
  String get tipsComplianceBody =>
      'Revisa tu imagen frente a los requisitos de Amazon, Etsy y Shopify.';

  @override
  String get tipsModelsTitle => 'Descarga modelos de IA';

  @override
  String get tipsModelsBody =>
      'Instala los paquetes que necesites, desde quitar el fondo hasta reconocer texto.';

  @override
  String get tipsPrivacyTitle => 'Tus fotos se quedan privadas';

  @override
  String get tipsPrivacyBody =>
      'Todo el procesamiento ocurre en tu dispositivo. Nada se sube.';

  @override
  String get supportTitle => 'Soporte';

  @override
  String get supportBeforeTitle => 'Antes de contactar con soporte';

  @override
  String get supportBeforeBody =>
      'Anota la versión de la app, la de Android, el modelo del dispositivo, la operación realizada y si el problema sigue con una imagen más pequeña.';

  @override
  String get supportPrivacyTitle => 'Nota de privacidad';

  @override
  String get supportPrivacyBody =>
      'No envíes imágenes de producto ni tokens de compra en una solicitud de soporte sin haber revisado las implicaciones de privacidad.';

  @override
  String get faqTitle => 'Preguntas frecuentes';

  @override
  String get faqWhereTitle => '¿Dónde se procesan las imágenes?';

  @override
  String get faqWhereBody =>
      'Las operaciones de edición local se ejecutan en el dispositivo. El flujo local no sube imágenes.';

  @override
  String get faqFreeTitle => '¿Qué incluye la versión gratuita?';

  @override
  String faqFreeBody(int count) {
    return 'Gratis incluye cualquier herramienta salvo las dos exclusivas de Pro, para $count imágenes por mes UTC, con marca de agua.';
  }

  @override
  String get faqRestoreTitle => '¿Qué hace «Restaurar compras»?';

  @override
  String get faqRestoreBody =>
      'Restaurar pide a Google Play que reenvíe las compras de suscripción o de por vida elegibles. Los créditos consumibles no se restauran.';

  @override
  String get legalTitle => 'Privacidad y condiciones';

  @override
  String get legalPrivacyPolicy => 'Política de privacidad';

  @override
  String get legalPrivacyBody =>
      'ProductChat Studio procesa en el propio dispositivo las imágenes de producto que seleccionas cuando usas funciones de IA local. El flujo de edición local no sube imágenes. Las descargas de modelos usan el repositorio de modelos configurado.';

  @override
  String legalPublicPolicy(String url) {
    return 'Política pública: $url';
  }

  @override
  String get legalTerms => 'Condiciones de uso';

  @override
  String get legalTermsBody =>
      'Eres responsable de las imágenes que editas y exportas. Los resultados de IA son una ayuda de edición y deben revisarse antes del uso comercial. Se aplican las condiciones de facturación y de la tienda cuando las compras estén habilitadas.';

  @override
  String get legalRetentionTitle => 'Conservación de datos';

  @override
  String get legalRetentionBody =>
      'Las imágenes seleccionadas y los resultados de IA local permanecen en el dispositivo salvo que los compartas o exportes explícitamente. Los ajustes duraderos y un historial local acotado se guardan en el dispositivo con metadatos versionados. Eliminar un elemento del historial borra su resultado registrado si el archivo sigue disponible; vaciar el historial elimina los resultados registrados. El sistema operativo también puede borrar archivos de caché.';

  @override
  String get legalOpenPolicy => 'Abrir la política de privacidad pública';

  @override
  String get updateTitle => 'Buscar actualizaciones';

  @override
  String get updateChecking => 'Buscando actualizaciones...';

  @override
  String get updateAvailable => '¡Actualización disponible!';

  @override
  String get updateUpToDate => 'Estás al día';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'La versión $latest está disponible. Actual: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Versión actual: $current';
  }

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateCheckAgain => 'Comprobar de nuevo';

  @override
  String get feedbackTitle => 'Enviar comentarios';

  @override
  String get feedbackIntro => 'Tus comentarios nos ayudan a mejorar';

  @override
  String get feedbackCategory => 'Categoría';

  @override
  String get feedbackBug => 'Informe de error';

  @override
  String get feedbackSuggestion => 'Sugerencia de función';

  @override
  String get feedbackUi => 'Comentarios de IU/UX';

  @override
  String get feedbackPerformance => 'Problema de rendimiento';

  @override
  String get feedbackOther => 'Otro';

  @override
  String get feedbackRate => 'Valora tu experiencia';

  @override
  String get feedbackMessage => 'Tu mensaje';

  @override
  String get feedbackMessageHint => 'Describe tus comentarios en detalle...';

  @override
  String get feedbackEmail => 'Correo (opcional)';

  @override
  String get feedbackEmailHint => 'tu@ejemplo.com';

  @override
  String get feedbackSubmit => 'Enviar';

  @override
  String get feedbackEmptyMessage => 'Escribe tus comentarios';

  @override
  String get feedbackThanks => '¡Gracias por tus comentarios!';

  @override
  String get referralTitle => 'Invita a tus amigos';

  @override
  String get referralYourCode => 'Tu código personal';

  @override
  String get referralShare => 'Compartir';

  @override
  String referralSuccesses(int count) {
    return 'Invitaciones exitosas: $count';
  }

  @override
  String get referralApply => 'Aplicar';

  @override
  String referralShareMessage(String link) {
    return '¡Prueba ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Integración con marketplaces';

  @override
  String get marketplaceStoreUrl => 'URL de la tienda';

  @override
  String get marketplaceAccessToken => 'Token de acceso';

  @override
  String get marketplaceConsumerKey => 'Clave de consumidor';

  @override
  String get marketplaceConsumerSecret => 'Secreto de consumidor';

  @override
  String get marketplaceConnect => 'Conectar';

  @override
  String get marketplaceDisconnect => 'Desconectar';

  @override
  String marketplaceConnected(String name) {
    return '$name conectado';
  }

  @override
  String referralStatusSuccess(int count) {
    return 'Código aplicado. Se añadieron $count créditos.';
  }

  @override
  String get referralStatusInvalid => 'Ese código no es válido.';

  @override
  String get referralStatusAlreadyUsed => 'Ya usaste ese código.';

  @override
  String get referralStatusOwnCode => 'Ese es tu propio código.';

  @override
  String get referralStatusLimitReached =>
      'Has alcanzado el límite de referidos.';

  @override
  String get marketplaceConnectedState => 'Conectado';

  @override
  String get marketplaceNotConnected => 'Sin conectar';

  @override
  String get marketplaceNote => 'Nota';

  @override
  String get marketplaceNoteBody =>
      'Tras conectar, puedes subir imágenes directamente desde el editor. Todas las credenciales se guardan solo localmente en tu dispositivo.';

  @override
  String get marketplaceSave => 'Guardar';

  @override
  String get permPhotoTitle => 'Acceso a fotos';

  @override
  String get permPhotoBody =>
      'ProductChat Studio necesita acceso a tus fotos para que puedas elegir una imagen de producto y editarla. Puedes cambiar este permiso más tarde en los Ajustes de Android.';

  @override
  String get permNotNow => 'Ahora no';

  @override
  String get permContinue => 'Continuar';

  @override
  String get permDisabledTitle => 'El acceso a fotos está desactivado';

  @override
  String get permDisabledBody =>
      'Activa el permiso de Fotos en los Ajustes de Android para elegir imágenes de producto.';

  @override
  String get permOpenSettings => 'Abrir ajustes';

  @override
  String get smartStepRemoveBg => 'Quitando el fondo';

  @override
  String get smartStepReplaceBg => 'Reemplazando el fondo';

  @override
  String get smartStepInpaint => 'Rellenando la zona marcada';

  @override
  String get smartStepRelight => 'Corrigiendo la iluminación';

  @override
  String get smartStepShadow => 'Creando la sombra del producto';

  @override
  String get smartStepCrop => 'Encuadrando el producto';

  @override
  String get smartStepEnhance => 'Mejorando el detalle';

  @override
  String get smartStepFidelity => 'Comprobando que el producto siga igual';

  @override
  String get smartStepCompliance =>
      'Comprobando los requisitos del marketplace';

  @override
  String get smartStepExport => 'Exportando el resultado';

  @override
  String get smartErrCancelled => 'Se canceló el proceso.';

  @override
  String get smartErrNoInput =>
      'No se pudo abrir la imagen. Vuelve a elegirla.';

  @override
  String get smartErrAnalysis => 'No se pudo analizar la imagen.';

  @override
  String get smartErrFidelity =>
      'El resultado cambió demasiado el producto, así que no se guardó. Prueba una edición más pequeña.';

  @override
  String get smartErrExport => 'La exportación no generó ningún archivo.';

  @override
  String smartErrStep(String step) {
    return 'Falló un paso del proceso: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'El color cambió un $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'El contorno del producto cambió un $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'Las proporciones del producto cambiaron un $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'El detalle de los bordes cambió un $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'La iluminación cambió un $percent%';
  }

  @override
  String get fidelityDecode => 'No se pudo leer la imagen editada.';

  @override
  String get fidelityFailed =>
      'No se pudo ejecutar la comprobación del producto.';

  @override
  String get fidelityOk => 'El producto parece intacto.';

  @override
  String get fidelityChangedTitle => 'La edición cambió el producto';

  @override
  String get complianceIssueDecode => 'No se pudo leer la imagen.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Actual $width×$height. Se requiere al menos ${minSize}px.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Recomendado: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Se prefiere una imagen cuadrada (1:1).';

  @override
  String get complianceIssueBgNotWhite =>
      'El fondo no es blanco puro (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'El producto ocupa el $percent%. Amazon exige $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'El archivo pesa $mb MB. Se recomienda menos de $limit MB.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Se esperaba $expected, hay $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'El PNG tiene zonas transparentes, algo que un fondo blanco no permite.';

  @override
  String complianceFixResize(int size) {
    return 'Redimensiona a $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Amplía a $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Recorta a un cuadrado';

  @override
  String get complianceFixReplaceBg => 'Quita o reemplaza el fondo';

  @override
  String get complianceFixCropCloser =>
      'Recorta más cerca o agranda el producto';

  @override
  String get complianceFixCompress => 'Comprime la imagen';

  @override
  String complianceFixReformat(String format) {
    return 'Exporta como $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Combina sobre un fondo blanco';

  @override
  String get fidelityTitle => 'Comprobación del producto';

  @override
  String get fidelityShowDetails => 'Ver detalles';

  @override
  String complianceNeedsWork(String platform) {
    return 'Hay cosas que corregir para $platform';
  }

  @override
  String get compareTitle => 'Comparar';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String get filtersIntensity => 'Intensidad';

  @override
  String get actionRemoveText => 'Borrar texto';

  @override
  String get actionSearchableExport => 'Imagen con búsqueda';

  @override
  String get homeSectionClean => 'Recortar y limpiar';

  @override
  String get homeSectionLight => 'Luz y forma';

  @override
  String get homeSectionDetail => 'Detalle y nitidez';

  @override
  String get homeSectionText => 'Texto y comprobaciones';

  @override
  String get actionPortraitCutout => 'Recortar persona';

  @override
  String get actionBeautyLight => 'Luz de rostro';

  @override
  String get actionTapToSelect => 'Toca para seleccionar';

  @override
  String get tapToSelectHint =>
      'Toca el objeto que quieres conservar. Solo se recorta lo que tocas.';

  @override
  String get actionReplaceBg => 'Reemplazar fondo';

  @override
  String get backdropWhite => 'Blanco';

  @override
  String get backdropLightGrey => 'Gris claro';

  @override
  String get backdropWarmGrey => 'Gris cálido';

  @override
  String get backdropCream => 'Crema';

  @override
  String get backdropCharcoal => 'Carbón';

  @override
  String get backdropContactShadow => 'Sombra de contacto';

  @override
  String get backdropContactShadowHint =>
      'Hace que el producto parezca apoyado en una superficie';

  @override
  String get actionPublish => 'Preparar para vender';

  @override
  String get publishChoosePlatform => '¿En qué mercado vas a publicar?';

  @override
  String get publishPrepare => 'Preparar la imagen';

  @override
  String get publishWorking => 'Preparando…';

  @override
  String publishRuleSize(int size) {
    return 'Al menos ${size}px en el lado más largo';
  }

  @override
  String get publishRuleSquare => 'Se prefiere cuadrado (1:1)';

  @override
  String get publishRuleAnyShape => 'Cualquier forma es válida';

  @override
  String publishRuleBackground(String hex) {
    return 'Fondo $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Menos de $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Abrir en el editor';

  @override
  String get actionExtend => 'Ampliar lienzo';

  @override
  String get extendSquare => 'Cuadrado';

  @override
  String get extendPortrait45 => 'Vertical 4:5';

  @override
  String get extendStory => 'Historia 9:16';

  @override
  String get extendWide => 'Ancho 16:9';

  @override
  String get extendChooseShape => 'Elige la forma que necesitas';

  @override
  String extendGenerated(int percent) {
    return 'El $percent% del resultado es generado';
  }

  @override
  String get extendAlreadyThisShape => 'Esta foto ya tiene esta forma';

  @override
  String extendSize(int width, int height) {
    return 'Resultado: $width × $height';
  }

  @override
  String get obSkip => 'Omitir';

  @override
  String get obNext => 'Siguiente';

  @override
  String get obBack => 'Atrás';

  @override
  String get obStart => 'Empezar';

  @override
  String get obP1Title => 'Tus fotos de producto, bien hechas';

  @override
  String get obP1Body =>
      'Veinte herramientas en una app: recorta el producto, limpia el fondo, corrige la luz, lee una etiqueta o ajusta el tamaño para una tienda, sin saber de diseño.';

  @override
  String get obP2Title => 'Elige una foto y toca una herramienta';

  @override
  String get obP2Body =>
      'Empieza en la pantalla de inicio. Cada botón hace una tarea, muestra el resultado y mantiene el original intacto, para comparar y deshacer.';

  @override
  String get obP3Title => 'Funciona sin internet';

  @override
  String get obP3Body =>
      'Los modelos de IA funcionan en este teléfono. Tras la descarga única, puedes editar en un avión, en un sótano o donde sea, sin que un corte de señal detenga el trabajo.';

  @override
  String get obP4Title => 'Resultados reales, no filtros';

  @override
  String get obP4Body =>
      'El recorte lo separa un modelo de segmentación, el desenfoque sigue la profundidad real y las fotos se amplían recuperando detalle. Nada de esto es una capa de color.';

  @override
  String get obP5Title => 'Tus fotos nunca salen del teléfono';

  @override
  String get obP5Body =>
      'Sin cuenta, sin subida, sin servidor. No recopilamos, guardamos ni vendemos tus imágenes ni tus datos. Todo se queda en este dispositivo y puedes borrarlo limpiando la app.';

  @override
  String get obPrivB1 => 'Ninguna imagen sale de este dispositivo';

  @override
  String get obPrivB2 => 'Sin cuenta y sin inicio de sesión';

  @override
  String get obPrivB3 => 'No vendemos ni compartimos tus datos';

  @override
  String get obPrivB4 => 'Puedes borrarlo todo cuando quieras';

  @override
  String get obPrivReadFull => 'Leer la política de privacidad completa';

  @override
  String settingsFreeTierSub(int count) {
    return 'Cualquier herramienta, con $count imágenes al mes.';
  }

  @override
  String get chatNeedImage => 'Sube una imagen primero';

  @override
  String get chatQuotaExhausted => 'Se agotó la cuota mensual gratuita. Pasa a Pro para continuar.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Esta edición necesita $cost créditos. Tienes $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Listo en $ms ms';
  }

  @override
  String get chatEditFailed => 'No se pudo completar la edición.';

  @override
  String get chatConversationUnsupported => 'La edición conversacional no está disponible sin conexión. Usa las herramientas del editor local.';

  @override
  String get chatMaskRequired => 'Marca primero la zona que quieres cambiar.';

  @override
  String get chatBatchUnsupported => 'La edición por lotes no está disponible aquí. Abre Lote desde el menú.';
}
