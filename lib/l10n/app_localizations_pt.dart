// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'ProductChat Studio';

  @override
  String get appTagline => 'IA conversacional para fotos de produtos';

  @override
  String get navHome => 'Início';

  @override
  String get navChat => 'Chat';

  @override
  String get navEditor => 'Editor';

  @override
  String get navBatch => 'Lote';

  @override
  String get navSettings => 'Configurações';

  @override
  String get actionRemoveBg => 'Remover fundo';

  @override
  String get actionEnhance => 'Melhorar';

  @override
  String get actionShadow => 'Sombra';

  @override
  String get actionRecipes => 'Receitas';

  @override
  String get actionCheck => 'Verificar';

  @override
  String get actionRelight => 'Iluminar';

  @override
  String get actionWhiteBalance => 'Balanço de branco';

  @override
  String get actionFaceBrighten => 'Iluminar rosto';

  @override
  String get actionInpaint => 'Remover objeto';

  @override
  String get actionExport => 'Exportar';

  @override
  String get actionPortraitBlur => 'Desfoque retrato';

  @override
  String get actionDeblur => 'Nitidez';

  @override
  String get actionLowLight => 'Pouca luz';

  @override
  String get actionUpscaleFaithful => 'Ampliar fiel';

  @override
  String get actionUpscaleCrisp => 'Ampliar nítido';

  @override
  String get actionModelPacks => 'Pacotes de modelos';

  @override
  String get homePickHint => 'Escolha uma foto e a ação será aplicada a ela.';

  @override
  String get homeWorking => 'Processando…';

  @override
  String get homeWelcome => 'Bem-vindo';

  @override
  String get homeQuickActions => 'Ações rápidas';

  @override
  String get homeRecent => 'Recentes';

  @override
  String get homeSeeAll => 'Ver tudo';

  @override
  String get homeRemoveBg => 'Remover fundo';

  @override
  String get homeEnhance => 'Melhorar';

  @override
  String get homeShadow => 'Sombra';

  @override
  String get emptyChat => 'Carregue uma foto do produto para começar';

  @override
  String get emptyChatHint => 'Ou digite seu comando diretamente';

  @override
  String get uploadImage => 'Carregar imagem';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get fromGallery => 'Da galeria';

  @override
  String get voiceInput => 'Entrada de voz';

  @override
  String get send => 'Enviar';

  @override
  String get typeMessage => 'Digite seu comando...';

  @override
  String get chatStudioTitle => 'Estúdio de chat';

  @override
  String get chatStudioWelcome =>
      'Bem-vindo! Carregue uma imagem e digite seu comando.';

  @override
  String get chatStudioType => 'Digite seu comando...';

  @override
  String get processing => 'Processando...';

  @override
  String get done => 'Pronto!';

  @override
  String get success => 'Sucesso';

  @override
  String get error => 'Erro';

  @override
  String get loading => 'Carregando...';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get confirm => 'Confirmar';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Aplicar';

  @override
  String get clear => 'Limpar';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get close => 'Fechar';

  @override
  String get back => 'Voltar';

  @override
  String get next => 'Próximo';

  @override
  String get skip => 'Pular';

  @override
  String get start => 'Começar';

  @override
  String get outOfCredits => 'Sem créditos. Toque para atualizar.';

  @override
  String get featureProOnly => 'Este recurso requer Pro. Toque para atualizar.';

  @override
  String get featureDisabled => 'Este recurso está em desenvolvimento';

  @override
  String get modelNotReady => 'Modelo não carregado. Baixe nas Configurações.';

  @override
  String get downloadModel => 'Baixar modelo';

  @override
  String get creditsRefunded => 'Créditos reembolsados';

  @override
  String get voiceTitle => 'Comandos de voz';

  @override
  String get voiceStart => 'Iniciar escuta';

  @override
  String get voiceStop => 'Parar escuta';

  @override
  String get voiceSpeak => 'Falar';

  @override
  String get voiceStopSpeak => 'Parar de falar';

  @override
  String get voiceListening => 'Ouvindo...';

  @override
  String get voiceError => 'Erro de voz';

  @override
  String get voiceSettings => 'Configurações de voz';

  @override
  String get voiceFeedback => 'Feedback de voz';

  @override
  String get voiceLanguage => 'Idioma de voz';

  @override
  String get voiceSpeed => 'Velocidade da fala';

  @override
  String get voicePitch => 'Tom';

  @override
  String get voicePresets => 'Predefinições de voz';

  @override
  String get voiceSearch => 'Busca por voz';

  @override
  String get modelsTitle => 'Modelos IA';

  @override
  String modelsReadyCount(int ready, int total) {
    return '$ready de $total prontos';
  }

  @override
  String get modelsDownloadHint => 'Baixe apenas o que precisar';

  @override
  String get modelsDownload => 'Baixar';

  @override
  String get modelsCancel => 'Cancelar';

  @override
  String get modelsDelete => 'Excluir';

  @override
  String get modelsReady => 'Pronto';

  @override
  String get modelsFailed => 'Falhou';

  @override
  String get modelsDownloading => 'Baixando...';

  @override
  String get modelsVerifying => 'Verificando...';

  @override
  String get maskPainterTitle => 'Desenhar máscara';

  @override
  String get maskPainterApply => 'Aplicar';

  @override
  String get maskPainterClear => 'Limpar';

  @override
  String get maskPainterUndo => 'Desfazer';

  @override
  String get maskPainterBrushSize => 'Tamanho do pincel';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsPro => 'Atualizar para Pro';

  @override
  String get settingsProSub => 'A partir de \$4,99/mês';

  @override
  String get settingsCredits => 'Comprar créditos';

  @override
  String get settingsCreditsSub => 'Adicione créditos à sua conta';

  @override
  String get settingsModels => 'Modelos IA';

  @override
  String get settingsModelsSub => 'Baixar/excluir modelos';

  @override
  String get settingsBrand => 'Identidade da marca';

  @override
  String get settingsBrandColor => 'Cor da marca';

  @override
  String get settingsBrandFont => 'Fonte preferida';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeAuto => 'Auto';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsSound => 'Efeitos sonoros';

  @override
  String get settingsHaptics => 'Feedback tátil';

  @override
  String get settingsGeneral => 'Geral';

  @override
  String get settingsClearCache => 'Limpar cache';

  @override
  String get settingsClearHistory => 'Limpar histórico';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsSupport => 'Suporte';

  @override
  String get settingsFAQ => 'Perguntas frequentes';

  @override
  String get settingsContact => 'Fale conosco';

  @override
  String get settingsRate => 'Avaliar app';

  @override
  String get settingsShare => 'Compartilhar app';

  @override
  String get settingsPrivacy => 'Política de Privacidade';

  @override
  String get settingsTerms => 'Termos de Serviço';

  @override
  String get settingsDeveloper => 'Opções de desenvolvedor';

  @override
  String get settingsMarketplace => 'Integração marketplace';

  @override
  String get settingsFavorites => 'Favoritos';

  @override
  String get settingsFeedback => 'Enviar feedback';

  @override
  String get settingsUpdate => 'Verificar atualizações';

  @override
  String get settingsAnalytics => 'Estatísticas';

  @override
  String get settingsRoadmap => 'Roadmap';

  @override
  String get billingTitle => 'Atualizar';

  @override
  String get billingUnlock => 'Desbloquear tudo';

  @override
  String get billingSubtitle =>
      'Imagens ilimitadas • Todos os modelos • Sem marca d\'água';

  @override
  String get billingLifetime => 'Vitalício';

  @override
  String get billingLifetimeDesc => 'Pagamento único, seu para sempre';

  @override
  String get billingMonthly => 'Pro mensal';

  @override
  String get billingYearly => 'Pro anual';

  @override
  String get billingYearlySave => 'Economize 50%';

  @override
  String get billingCredits => 'Créditos';

  @override
  String get billingRestore => 'Restaurar compras';

  @override
  String get billingTrial => 'Teste o Pro grátis por 7 dias';

  @override
  String get billingTrialSub => 'Sem cartão de crédito';

  @override
  String get billingStart => 'Começar';

  @override
  String get billingPromoCode => 'Tem um código promocional?';

  @override
  String get billingSubscription => 'Status da assinatura';

  @override
  String get billingPaymentHistory => 'Histórico de pagamentos';

  @override
  String get billingNoPayments => 'Nenhum pagamento ainda';

  @override
  String get billingCancel => 'Cancelar assinatura';

  @override
  String get batchTitle => 'Processamento em lote';

  @override
  String get batchSelect => 'Selecionar';

  @override
  String get batchProcess => 'Processar tudo';

  @override
  String batchProgress(int done, int total) {
    return '$done/$total processados';
  }

  @override
  String get batchProOnly => 'O processamento em lote é Pro';

  @override
  String get complianceTitle => 'Verificação de conformidade';

  @override
  String get complianceSelectPlatform => 'Selecionar plataforma';

  @override
  String get complianceCheck => 'Verificar';

  @override
  String compliancePassed(String platform) {
    return 'Pronta para $platform';
  }

  @override
  String get complianceIssues => 'Problemas encontrados';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyEmpty => 'Nenhum histórico ainda';

  @override
  String get historyEmptySub => 'Suas edições aparecerão aqui';

  @override
  String get brandTitle => 'Identidade da marca';

  @override
  String get brandLogo => 'Seu logo';

  @override
  String get brandColor => 'Cor da marca';

  @override
  String get brandFont => 'Fonte';

  @override
  String get brandTagline => 'Slogan (opcional)';

  @override
  String get brandWatermark => 'Mostrar marca d\'água';

  @override
  String get brandPreview => 'Pré-visualização';

  @override
  String get brandSave => 'Salvar marca';

  @override
  String get errorNetwork => 'Sem conexão à internet';

  @override
  String get errorGeneric => 'Algo deu errado';

  @override
  String get errorDecode => 'Falha ao decodificar imagem';

  @override
  String get errorModelMissing => 'Modelo não baixado';

  @override
  String get errorPermissionDenied => 'Permissão negada';

  @override
  String get errorStorageFull => 'Armazenamento cheio';

  @override
  String get confirmDelete => 'Excluir?';

  @override
  String get confirmDeleteMessage => 'Esta ação não pode ser desfeita.';

  @override
  String get confirmClear => 'Limpar?';

  @override
  String get confirmClearMessage => 'Todos os itens serão removidos.';

  @override
  String get actionText => 'Texto';

  @override
  String get actionLayers => 'Camadas';

  @override
  String get actionStraighten => 'Endireitar';

  @override
  String get actionFixAngle => 'Corrigir ângulo';

  @override
  String get actionQuality => 'Qualidade';

  @override
  String get actionAutoFrame => 'Enquadramento auto';

  @override
  String get actionReadLabel => 'Ler rótulo';

  @override
  String get editorTitle => 'Editor';

  @override
  String get editorReset => 'Redefinir';

  @override
  String get editorDone => 'Concluído';

  @override
  String get editorNoImage => 'Primeiro envie uma imagem do chat';

  @override
  String get editorNoText => 'Nenhum texto encontrado nesta foto.';

  @override
  String get editorExportFailed => 'Falha ao exportar. Tente novamente.';

  @override
  String get editorExported => 'Exportado';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsTierLifetime => 'Vitalício ativo';

  @override
  String get settingsTierPro => 'Pro ativo';

  @override
  String get settingsTierFree => 'Gratuito';

  @override
  String get settingsTierLifetimeSub => 'Licença local permanente.';

  @override
  String get settingsRestorePurchases => 'Restaurar compras';

  @override
  String get settingsViewPlans => 'Ver planos Pro e Vitalício';

  @override
  String get settingsSubscriptionStatus => 'Status da assinatura';

  @override
  String get settingsManagePlan => 'Gerencie seu plano';

  @override
  String get settingsPromoCode => 'Código promocional';

  @override
  String get settingsRedeemCode => 'Resgatar um código';

  @override
  String get settingsLocalUsage => 'Estatísticas de uso locais';

  @override
  String get settingsInviteFriends => 'Convidar amigos';

  @override
  String get settingsEarnCredits => 'Ganhe créditos com indicações';

  @override
  String get settingsSeeUpcoming => 'Ver recursos futuros';

  @override
  String get settingsBatchProcessing => 'Processamento em lote';

  @override
  String get settingsModelsAndCapabilities => 'Modelos e recursos';

  @override
  String get settingsPrivacyAndTerms => 'Privacidade e termos';

  @override
  String get settingsReviewChecklist => 'Lista de verificação';

  @override
  String get settingsGettingStarted => 'Primeiros passos';

  @override
  String get settingsAboutSub => 'Versão, links, créditos';

  @override
  String get settingsGetLatest => 'Obter a versão mais recente';

  @override
  String get settingsYourSavedImages => 'Suas imagens salvas';

  @override
  String get settingsHelpUsImprove => 'Ajude-nos a melhorar';

  @override
  String get settingsEditorPresets => 'Predefinições do editor';

  @override
  String get settingsSaveCombinations => 'Salvar combinações de operações';

  @override
  String get settingsMarketplaceSub => 'Shopify, WooCommerce';

  @override
  String get settingsVoiceAndAudio => 'Voz e áudio';

  @override
  String get settingsVoiceSettings => 'Configurações de voz';

  @override
  String get settingsLanguageSpeedPitch => 'Idioma, velocidade, tom';

  @override
  String get settingsVoicePresets => 'Predefinições de voz';

  @override
  String get settingsSavedVoiceCommands => 'Comandos de voz salvos';

  @override
  String get settingsVoiceSearch => 'Pesquisa por voz';

  @override
  String get settingsSearchByVoice => 'Pesquisar histórico por voz';

  @override
  String get settingsConfigureLocally => 'Configurar localmente';

  @override
  String get settingsProRequired => 'Requer Pro ou Vitalício';

  @override
  String get settingsFullHistory => 'Histórico completo de edições';

  @override
  String get settingsLatestFive => 'Últimas 5 edições';

  @override
  String get settingsUpTo100 => 'Até 100 imagens';

  @override
  String get settingsManagedByPlay => 'gerenciado pelo Google Play';

  @override
  String get chatSelectImage => 'Escolher imagem do produto';

  @override
  String get chatChangeImage => 'Trocar imagem';

  @override
  String get chatSmartSuggestions => 'Sugestões inteligentes';

  @override
  String get chatProEnabled => 'Pro ativo';

  @override
  String get chatProEnabledSub => 'Todas as operações locais estão ativas.';

  @override
  String chatFreeSub(int count) {
    return 'Todas as ferramentas, $count fotos por mês • marca d’água';
  }

  @override
  String get chatRemoveBg => 'Remover fundo';

  @override
  String get chatSmartProductPhoto => 'Foto de produto inteligente';

  @override
  String get chatOpenEditor => 'Abrir editor';

  @override
  String get chatSelectToBegin => 'Escolha uma imagem de produto para começar';

  @override
  String get homeNoProjects => 'Ainda sem projetos';

  @override
  String get homeCreateFirst => 'Crie sua primeira foto de produto';

  @override
  String get homeWelcomeBack => 'Bem-vindo';

  @override
  String get chatRemoveBgHint => 'Remover o fundo desta foto';

  @override
  String get chatSmartPhotoHint =>
      'Criar uma foto de produto inteligente neste aparelho';

  @override
  String get chatBgFailed => 'Não foi possível remover o fundo.';

  @override
  String get chatSmartFailed => 'Falha na foto de produto inteligente.';

  @override
  String get chatPickFailed => 'Não foi possível abrir essa imagem.';

  @override
  String get suggestDarkTitle => 'A imagem está escura';

  @override
  String get suggestDarkBody => 'O brilho está baixo. Melhorar a iluminação?';

  @override
  String get suggestBrightTitle => 'A imagem está superexposta';

  @override
  String get suggestBrightBody => 'Brilho excessivo. Reduzir as luzes altas?';

  @override
  String get suggestLowResTitle => 'Resolução baixa';

  @override
  String suggestLowResBody(int width, int height) {
    return '$width×$height. Ampliar a imagem?';
  }

  @override
  String get suggestBusyBgTitle => 'Fundo complexo';

  @override
  String get suggestBusyBgBody => 'Remover o fundo para um visual mais limpo?';

  @override
  String get suggestFlatBgTitle => 'Fundo liso';

  @override
  String get suggestFlatBgBody => 'Recorte limpo disponível para esta foto';

  @override
  String get suggestNoShadowTitle => 'Sem sombra';

  @override
  String get suggestNoShadowBody =>
      'Adicionar uma sombra realista para dar profundidade?';

  @override
  String get suggestSmallTitle => 'O produto parece pequeno';

  @override
  String suggestSmallBody(String percent) {
    return 'O produto ocupa $percent% do enquadramento. Recortar mais perto?';
  }

  @override
  String get suggestAspectTitle => 'Não é quadrada';

  @override
  String get suggestAspectBody => 'Os marketplaces preferem 1:1';

  @override
  String get splashTagline => 'IA no aparelho para fotos de produto';

  @override
  String get batchUnderDevelopment =>
      'O processamento em lote ainda não está disponível';

  @override
  String get batchEnabled => 'Lote ativado';

  @override
  String get batchRequiresPro => 'O lote exige Pro ou Vitalício';

  @override
  String get batchUpTo100 => 'Até 100 imagens por operação.';

  @override
  String get batchChooseOperation => 'Escolher operação';

  @override
  String get batchSameOperation =>
      'A mesma operação local é aplicada a todas as imagens.';

  @override
  String get batchSelectImages => 'Escolher imagens';

  @override
  String batchRetryFailed(int count) {
    return 'Repetir as falhadas ($count)';
  }

  @override
  String get batchRetryItem => 'Repetir esta imagem';

  @override
  String get batchPause => 'Pausar';

  @override
  String get batchResume => 'Retomar';

  @override
  String get batchAddShadow => 'Adicionar sombra';

  @override
  String get paywallTitle => 'Desbloquear o ProductChat Studio';

  @override
  String get paywallAvailableCredits => 'Créditos disponíveis';

  @override
  String get paywallFreeMonthly => 'Imagens grátis por mês';

  @override
  String get paywallFreeAnyTool => 'Todas as ferramentas, com marca d\'água';

  @override
  String get paywallTrialTitle => 'Experimente o Pro grátis por 7 dias';

  @override
  String get paywallTrialSub => 'Sem cartão de crédito';

  @override
  String get paywallStart => 'Começar';

  @override
  String get paywallHavePromo => 'Tem um código promocional?';

  @override
  String get paywallSectionLifetime => 'Vitalício';

  @override
  String get paywallSectionSubscriptions => 'Assinaturas';

  @override
  String get paywallSectionCredits => 'Créditos';

  @override
  String get paywallNotConfigured =>
      'Os produtos ainda não estão disponíveis no Google Play.';

  @override
  String get paywallRetryPlay => 'Repetir a conexão com o Google Play';

  @override
  String get paywallFinePrint =>
      'Os preços do Google Play aparecem quando disponíveis. Créditos não são adicionados para compras pendentes, falhadas ou restauradas. O acesso Pro exige uma compra verificada.';

  @override
  String get paywallLifetimeTitle => 'Pro vitalício';

  @override
  String get paywallLifetimeSub => 'Todas as funções Pro, para sempre';

  @override
  String paywallSubTitle(String name) {
    return '$name — assinatura Pro';
  }

  @override
  String get paywallSubSub => 'Acesso Pro; verificado separadamente';

  @override
  String paywallCreditsCount(int count) {
    return '$count créditos';
  }

  @override
  String get modelsPrivacy =>
      'As melhorias rodam neste aparelho. Nada é enviado.';

  @override
  String get modelsAllOffline => 'Todas as funções estão disponíveis offline';

  @override
  String modelsMbLeft(int mb) {
    return 'Faltam $mb MB · baixe uma vez e use offline';
  }

  @override
  String modelsFeaturesMb(int count, String mb) {
    return '$count funções · $mb MB';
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
  String get modelsRetry => 'Tentar de novo';

  @override
  String get modelsInstall => 'Instalar';

  @override
  String modelsRemoveHint(String name) {
    return 'Remover $name';
  }

  @override
  String get modelsDownloadFailed => 'Falha no download';

  @override
  String get modelsCorrupt => 'O download corrompeu. Toque em instalar.';

  @override
  String get modelsDownloadFailedHint =>
      'Falha no download. Verifique a conexão e tente de novo.';

  @override
  String get modelsPackCutClean =>
      'Remova fundos, apague objetos, selecione tocando';

  @override
  String get modelsPackLightDepth =>
      'Profundidade real, sombras, luz de estúdio, nota de qualidade';

  @override
  String get modelsPackDetail =>
      'Ampliação fiel, reparo de detalhe, remoção de ruído';

  @override
  String get modelsPackText =>
      'Ler o rótulo, apagar texto impresso, separar pessoas de produtos';

  @override
  String get modelsPackNameCutClean => 'Recortar e limpar';

  @override
  String get modelsPackNameLightDepth => 'Luz e forma';

  @override
  String get modelsPackNameDetail => 'Detalhe e nitidez';

  @override
  String get modelsPackNameText => 'Texto e detecção';

  @override
  String errModelMissingPack(String pack) {
    return 'Falta mais um download — $pack em Ajustes → Pacotes de modelos.';
  }

  @override
  String get errModelMissingGeneric =>
      'Esta ferramenta precisa de um pacote de modelos. Ajustes → Pacotes de modelos.';

  @override
  String get errShadow => 'Não foi possível adicionar a sombra a esta foto.';

  @override
  String get errRelight => 'Não foi possível alterar a iluminação desta foto.';

  @override
  String get errPortraitBlur => 'Não foi possível aplicar o desfoque de fundo.';

  @override
  String get errRestore => 'Não foi possível reparar a foto.';

  @override
  String get errUpscale => 'Não foi possível ampliar a foto.';

  @override
  String get errInference => 'O modelo não conseguiu processar esta foto.';

  @override
  String get errInpaint => 'Não foi possível preencher a área apagada.';

  @override
  String get errDepth => 'Não foi possível ler a profundidade desta foto.';

  @override
  String get errOutputInvalid => 'O resultado veio vazio. Tente de novo.';

  @override
  String get errOutputUnreadable =>
      'Não foi possível abrir o resultado. Tente de novo.';

  @override
  String get errRestoreOutputUnreadable =>
      'Não foi possível abrir a imagem reparada.';

  @override
  String get errDecode => 'Não foi possível abrir este formato de imagem.';

  @override
  String get errEncode => 'Não foi possível salvar o resultado.';

  @override
  String get errNoStraightLines =>
      'Esta foto não tem bordas retas nítidas. Tente uma com mesa, parede ou borda de papel.';

  @override
  String get errAlreadyLevel => 'Esta foto já está reta.';

  @override
  String get errNoQuadrilateral =>
      'Não foram encontrados quatro cantos. Enquadre a folha ou a caixa inteira e tente de novo.';

  @override
  String get errSaliencyFailed =>
      'Não foi possível descobrir onde está o assunto.';

  @override
  String get errSaliencyUnreadable =>
      'Não foi possível ler onde está o assunto. Tente de novo.';

  @override
  String get errNoSalientRegion =>
      'Nada se destaca nesta foto. Tente uma com assunto claro.';

  @override
  String get errNoColorCast =>
      'As cores desta foto já parecem corretas, então nada foi alterado.';

  @override
  String get errNoFaceFound =>
      'Nenhum rosto encontrado. Esta ferramenta é para fotos de pessoas.';

  @override
  String get errFaceFailed => 'Não foi possível clarear o rosto nesta foto.';

  @override
  String get errOutOfMemory =>
      'Esta foto é grande demais para este aparelho. Tente uma menor.';

  @override
  String get errDelegate =>
      'Este aparelho não conseguiu rodar o modelo. Uma foto menor pode funcionar.';

  @override
  String get errPermission =>
      'O app precisa de permissão para abrir este arquivo.';

  @override
  String get errNoSpace => 'Não há espaço livre para salvar o resultado.';

  @override
  String get errFileGone =>
      'Essa foto não está mais disponível. Escolha de novo.';

  @override
  String get errFallback => 'Não funcionou.';

  @override
  String get errGatePro =>
      'Esta ferramenta exige Pro. Toque no selo para melhorar.';

  @override
  String errGateQuota(int count) {
    return 'Suas $count imagens grátis do mês acabaram. Melhore para Pro para continuar.';
  }

  @override
  String get errGateCredits =>
      'Créditos insuficientes para esta ferramenta. Abra a tela de Créditos.';

  @override
  String get errWatermark =>
      'Não foi possível aplicar a marca d\'água gratuita, então nada foi salvo.';

  @override
  String get errCreditsMoved =>
      'Seus créditos mudaram antes de terminar. Tente de novo.';

  @override
  String get errQuotaRace =>
      'Suas imagens grátis acabaram antes de terminar. Melhore para Pro.';

  @override
  String get chatHistoryTitle => 'Histórico do chat';

  @override
  String get chatHistoryClearTitle => 'Limpar o histórico?';

  @override
  String get chatHistoryClearBody => 'Não pode ser desfeito';

  @override
  String get chatHistoryEmptyTitle => 'Ainda sem histórico';

  @override
  String get chatHistoryEmptySub => 'Suas edições aparecerão aqui';

  @override
  String get historyOpRemoveBg => 'Fundo removido';

  @override
  String get historyOpEnhance => 'Melhorada';

  @override
  String get historyOpShadow => 'Sombra adicionada';

  @override
  String get historyOpRelight => 'Iluminação alterada';

  @override
  String get historyOpWhiteBalance => 'Cor equilibrada';

  @override
  String get historyOpInpaint => 'Objeto removido';

  @override
  String get historyOpDeblur => 'Nítida';

  @override
  String get historyOpLowLight => 'Clareada';

  @override
  String get historyOpUpscale => 'Ampliada';

  @override
  String get historyOpPortraitBlur => 'Fundo desfocado';

  @override
  String get historyOpFaceBrighten => 'Rosto clareado';

  @override
  String get historyOpStraighten => 'Endireitada';

  @override
  String get historyOpPerspectiveFix => 'Perspectiva corrigida';

  @override
  String get historyOpAiEdit => 'Edição com IA';

  @override
  String get timeJustNow => 'Agora mesmo';

  @override
  String timeMinutesAgo(int count) {
    return 'há $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'há $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'há $count d';
  }

  @override
  String get smartAnalysisTitle => 'Análise inteligente';

  @override
  String get ratingTitle => 'Gostando do ProductChat?';

  @override
  String get ratingRateNow => 'Avaliar agora';

  @override
  String get errorBoundaryTitle => 'Algo deu errado';

  @override
  String get errorBoundaryBody =>
      'Registramos o erro. Tente de novo ou reinicie o app.';

  @override
  String get betaGotIt => 'Entendi';

  @override
  String get later => 'Depois';

  @override
  String get ratingBody =>
      'Sua avaliação nos ajuda a melhorar e a alcançar mais vendedores.';

  @override
  String get errorDetails => 'Detalhes do erro';

  @override
  String get debugDetails => 'Detalhes';

  @override
  String get errorUnknown => 'Desconhecido';

  @override
  String get errorNoStack => 'Sem rastreamento de pilha';

  @override
  String get betaBadge => 'BETA';

  @override
  String get soonBadge => 'EM BREVE';

  @override
  String get betaFeatureTitle => 'Recurso em beta';

  @override
  String get betaFeatureBody =>
      'Este recurso está em beta. Seu retorno nos ajuda a melhorá-lo.';

  @override
  String get betaMiGan => 'O primeiro uso baixa um modelo de ~30 MB';

  @override
  String get betaRealEsrgan => 'O primeiro uso baixa um modelo de ~67 MB';

  @override
  String get betaBatch => 'Beta: recomendados lotes de até 50 imagens';

  @override
  String get betaBrand => 'Beta — seu retorno nos ajuda a melhorar';

  @override
  String get betaRecipes => 'Receitas com um toque — qualidade beta';

  @override
  String get betaRelight => 'Iluminação avançada — seu retorno é bem-vindo';

  @override
  String get subTitle => 'Assinatura';

  @override
  String get subLifetimePro => 'Pro vitalício';

  @override
  String get subProActive => 'Pro ativo';

  @override
  String get subFreeTrial => 'Teste grátis';

  @override
  String get subFreeTier => 'Plano grátis';

  @override
  String get subForeverYours => 'Seu para sempre';

  @override
  String subRenewsIn(int count) {
    return 'Renova em $count dias';
  }

  @override
  String subDaysRemaining(int count) {
    return 'Restam $count dias';
  }

  @override
  String subFreeImagesLeft(int remaining, int total) {
    return '$remaining de $total imagens grátis neste mês';
  }

  @override
  String get subFreeQuota => 'Cota grátis';

  @override
  String get subUsed => 'Usadas';

  @override
  String get subRemaining => 'Restantes';

  @override
  String get subNextReset => 'Próxima renovação';

  @override
  String get subCreditsBalance => 'Saldo de créditos';

  @override
  String subCreditsCount(int count) {
    return '$count créditos';
  }

  @override
  String get subBuyMore => 'Comprar mais';

  @override
  String get subUpgradeToPro => 'Mudar para Pro';

  @override
  String get subPaymentHistory => 'Histórico de pagamentos';

  @override
  String get subNoPayments => 'Ainda sem pagamentos';

  @override
  String get subManage => 'Gerenciar';

  @override
  String get subRestorePurchases => 'Restaurar compras';

  @override
  String get subPurchasesRestored => 'Compras restauradas';

  @override
  String get subRefundPolicy => 'Política de reembolso';

  @override
  String get subCancelSubscription => 'Cancelar assinatura';

  @override
  String get subCancelTitle => 'Cancelar a assinatura?';

  @override
  String get subCancelBody =>
      'Para cancelar, acesse as configurações da sua loja de apps:\n\n• Google Play: Assinaturas\n• App Store: Assinaturas';

  @override
  String get promoTitle => 'Código promocional';

  @override
  String get promoHeading => 'Tem um código promocional?';

  @override
  String get promoSubheading => 'Digite abaixo para desbloquear recompensas';

  @override
  String get promoRedeem => 'Resgatar';

  @override
  String get promoDebugExamples =>
      'Códigos de exemplo (apenas builds de depuração):';

  @override
  String promoCreditsAdded(int count) {
    return '$count créditos adicionados';
  }

  @override
  String promoProActivated(int count) {
    return 'Pro ativado por $count dias';
  }

  @override
  String promoDiscountApplied(int count) {
    return '$count% de desconto aplicado';
  }

  @override
  String get promoApplied => 'Código aplicado';

  @override
  String get promoEnterCode => 'Digite um código';

  @override
  String get promoAlreadyUsed => 'Código já utilizado';

  @override
  String get promoInvalid => 'Código inválido';

  @override
  String get promoExpired => 'Código expirado';

  @override
  String get refundTitle => 'Política de reembolso';

  @override
  String get refundUpdated => 'Última atualização: 15 de setembro de 2026';

  @override
  String get refundPrecedence =>
      'Esta tradução é fornecida por conveniência. Se divergir da versão em inglês, prevalece a versão em inglês.';

  @override
  String get refundS1Title => '1. Visão geral';

  @override
  String get refundS1Body =>
      'Queremos que você fique totalmente satisfeito com o ProductChat Studio. Se não estiver, esta política explica suas opções.';

  @override
  String get refundS2Title => '2. Assinaturas';

  @override
  String get refundS2Body =>
      'As assinaturas são gerenciadas pelo Google Play ou pela App Store.\n\nReembolso de assinaturas:\n• Em até 48 horas: contate a loja diretamente\n• Após 48 horas: o reembolso fica a critério da loja\n• Cancelamento: você mantém o Pro até o fim do período de cobrança';

  @override
  String get refundS3Title => '3. Créditos';

  @override
  String get refundS3Body =>
      'Os créditos são consumidos no primeiro uso.\n\nReembolsáveis:\n• Créditos não usados em até 14 dias após a compra\n• Reembolso integral menos as taxas de processamento de pagamento\n\nNão reembolsáveis:\n• Créditos já usados em operações\n• Créditos após 14 dias da compra';

  @override
  String get refundS4Title => '4. Compra vitalícia';

  @override
  String get refundS4Body =>
      'As compras vitalícias são reembolsáveis em até 14 dias se não usadas.\n\nApós 14 dias, o reembolso ocorre apenas em caso de:\n• falha técnica que impeça o uso\n• compra duplicada acidental\n• transação não autorizada comprovada';

  @override
  String get refundS5Title => '5. Estorno (chargeback)';

  @override
  String get refundS5Body =>
      'Se você abrir um estorno (contestação) no seu banco:\n• Seu acesso Pro será suspenso imediatamente\n• Sua conta será sinalizada\n• Os créditos restantes podem ser perdidos\n• Será necessário comprar novamente para restaurar o acesso\n\nRecomendamos falar conosco primeiro em support@productchat.app';

  @override
  String get refundS6Title => '6. Teste grátis';

  @override
  String get refundS6Body =>
      'O teste grátis de 7 dias está disponível uma vez por usuário.\n\nTeste:\n• Concede acesso Pro completo\n• Passa para o plano grátis (sem cobrança) se você não assinar\n• Não pode ser repetido na mesma conta';

  @override
  String get refundS7Title => '7. Contato';

  @override
  String get refundS7Body =>
      'Para pedidos de reembolso:\nE-mail: refunds@productchat.app\nPrazo de resposta: em até 48 horas\n\nInclua:\n• Seu ID de pedido\n• Motivo do reembolso\n• Capturas de tela, se aplicável';

  @override
  String get onboardTitle => 'Primeiros passos';

  @override
  String get onboardHeading =>
      'Crie fotos de produto melhores no seu dispositivo';

  @override
  String get onboardBody =>
      'Escolha uma imagem, remova o fundo ou melhore a luz e revise cada resultado antes de exportar. As operações locais não enviam suas imagens.';

  @override
  String get onboardStart => 'Começar a editar';

  @override
  String aboutVersion(String version, String build) {
    return 'v$version ($build)';
  }

  @override
  String get aboutWebsite => 'Site';

  @override
  String get aboutContact => 'Contato';

  @override
  String get aboutPrivacy => 'Política de privacidade';

  @override
  String get aboutTerms => 'Termos de serviço';

  @override
  String get aboutOpenSource => 'Código aberto';

  @override
  String get aboutModelLicenses => 'Licenças de modelos';

  @override
  String get aboutView => 'Ver';

  @override
  String get aboutMadeWith => 'Feito com cuidado pela equipe ProductChat';

  @override
  String get routePageNotFound => 'Página não encontrada';

  @override
  String get routeGoHome => 'Ir para o início';

  @override
  String get routeUnableToOpen => 'Não foi possível abrir';

  @override
  String get routeImageRequired => 'É necessária uma imagem.';

  @override
  String get routeComparisonRequired =>
      'São necessárias duas imagens para comparar.';

  @override
  String get historyClearTooltip => 'Limpar histórico';

  @override
  String get historyEmptyEdits => 'Ainda não há edições bem-sucedidas.';

  @override
  String get historyDeleteTooltip => 'Excluir item do histórico';

  @override
  String historyFreeLimit(int count) {
    return 'O plano grátis mostra as últimas $count edições bem-sucedidas. Pro e Vitalício liberam o histórico completo.';
  }

  @override
  String get timelineTitle => 'Linha do tempo';

  @override
  String get timelineAll => 'Tudo';

  @override
  String get timelineEmptyTitle => 'Ainda sem atividade';

  @override
  String get timelineEmptySub =>
      'Suas edições aparecerão aqui em ordem cronológica';

  @override
  String get timelineToday => 'Hoje';

  @override
  String get timelineYesterday => 'Ontem';

  @override
  String get timelineUnknownDate => 'Data desconhecida';

  @override
  String get recipesTitle => 'Receitas';

  @override
  String get recipeCleanTitle => 'Fundo limpo';

  @override
  String get recipeCleanBody =>
      'Remova o fundo no dispositivo e revise o resultado transparente.';

  @override
  String get recipeShadowTitle => 'Sombra do produto';

  @override
  String get recipeShadowBody =>
      'Assente o produto com uma sombra derivada da própria profundidade. Requer Pro ou Vitalício.';

  @override
  String get recipeExportTitle => 'Preparar para exportar';

  @override
  String get recipeExportBody =>
      'Escolha o formato e o tamanho de saída após revisar a edição.';

  @override
  String get presetsTitle => 'Predefinições do editor';

  @override
  String get presetsEmptyTitle => 'Ainda sem predefinições';

  @override
  String get presetsEmptySub => 'Salve suas combinações de operações favoritas';

  @override
  String get presetsNew => 'Nova predefinição';

  @override
  String get presetsNameHint => 'Nome da predefinição';

  @override
  String presetsCount(int count) {
    return '$count operações';
  }

  @override
  String get brandPrimaryColor => 'Cor principal';

  @override
  String get brandSecondaryColor => 'Cor secundária';

  @override
  String get brandSaved => 'Marca salva';

  @override
  String get brandUpload => 'Enviar';

  @override
  String get complianceReviewTitle => 'Lista de verificação';

  @override
  String get complianceGuidelinesOnly =>
      'Apenas orientações — não é certificação legal';

  @override
  String get complianceReviewBeforeUse => 'Revise antes do uso comercial';

  @override
  String get complianceItemOwnership =>
      'Confirme que você é dono da imagem original ou pode editá-la.';

  @override
  String get complianceItemEdges =>
      'Revise bordas, texto, logotipos e sombras geradas.';

  @override
  String get complianceItemLicence =>
      'Confirme que o modelo escolhido e o resultado são permitidos para o seu uso.';

  @override
  String get complianceDisclaimer =>
      'Esta lista é orientativa e não é aconselhamento jurídico. O app não certifica direitos, licenças ou conformidade regulatória.';

  @override
  String get analyticsTitle => 'Estatísticas';

  @override
  String get analyticsTotalEvents => 'Total de eventos';

  @override
  String get analyticsEventTypes => 'Tipos de evento';

  @override
  String get analyticsTopEvents => 'Principais eventos';

  @override
  String get analyticsEmptyTitle => 'Ainda sem eventos';

  @override
  String get analyticsEmptySub => 'As estatísticas de uso aparecerão aqui';

  @override
  String get roadmapTitle => 'Roteiro do produto';

  @override
  String get roadmapComingSoon => 'Em breve';

  @override
  String get roadmapComingSoonSub =>
      'Recursos em desenvolvimento para versões futuras';

  @override
  String roadmapPhase(int count) {
    return 'Fase $count';
  }

  @override
  String get roadmapPlanned => 'Planejado';

  @override
  String get roadmapVirtualModelsTitle => 'Modelos virtuais com IA';

  @override
  String get roadmapVirtualModelsBody =>
      'Substitua o manequim por um modelo humano gerado';

  @override
  String get roadmapImageToVideoTitle => 'Imagem para vídeo';

  @override
  String get roadmapImageToVideoBody =>
      'Transforme uma foto de produto em vídeo curto';

  @override
  String get roadmapColorChangeTitle => 'Alterar a cor do produto';

  @override
  String get roadmapColorChangeBody =>
      'Mude as cores do produto sem fotografar de novo';

  @override
  String get roadmapLifestyleTitle => 'Cenas de estilo de vida';

  @override
  String get roadmapLifestyleBody =>
      'Coloque o produto em madeira, mármore e mais';

  @override
  String get roadmapAbTestingTitle => 'Testes A/B';

  @override
  String get roadmapAbTestingBody =>
      'Compare duas imagens para escolher a melhor';

  @override
  String get roadmapCompetitorTitle => 'Análise da concorrência';

  @override
  String get roadmapCompetitorBody =>
      'Veja como suas imagens se comparam à concorrência';

  @override
  String get roadmap3dTitle => 'Visualização 3D do produto';

  @override
  String get roadmap3dBody => 'Converta uma foto em modelo 3D';

  @override
  String get roadmapArTitle => 'Prévia em RA';

  @override
  String get roadmapArBody => 'Pré-visualize o produto em um espaço real';

  @override
  String get roadmapB2bTitle => 'API B2B';

  @override
  String get roadmapB2bBody => 'Conecte-se ao Shopify ou WooCommerce';

  @override
  String get roadmapCloudTitle => 'Sincronização na nuvem';

  @override
  String get roadmapCloudBody => 'Sincronize entre seus dispositivos';

  @override
  String get voiceSearchHint => 'Pesquisar... ex. «fundo hoje»';

  @override
  String voiceListeningWith(String text) {
    return 'Ouvindo: «$text»';
  }

  @override
  String get voiceNoResults => 'Sem resultados — tente outra pesquisa';

  @override
  String get aiDescriptionTitle => 'Descrição com IA';

  @override
  String aiDescriptionError(String message) {
    return 'Erro: $message';
  }

  @override
  String get aiDescTitleLabel => 'Título';

  @override
  String get aiDescBodyLabel => 'Descrição';

  @override
  String get aiDescTagsLabel => 'Etiquetas';

  @override
  String get aiDescSwitchToEnglish => 'Mudar para inglês';

  @override
  String get aiDescSwitchToArabic => 'Mudar para árabe';

  @override
  String get copied => 'Copiado';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesEmptyTitle => 'Ainda sem favoritos';

  @override
  String get favoritesEmptySub =>
      'Toque no coração para guardar suas melhores imagens';

  @override
  String get voicePresetsEmptyTitle => 'Ainda sem predefinições';

  @override
  String get voicePresetsEmptySub => 'Guarde seus comandos de voz mais usados';

  @override
  String get voicePresetsLoadDefaults => 'Carregar padrões';

  @override
  String get voicePresetNew => 'Nova predefinição de voz';

  @override
  String get voicePresetPhrase => 'Frase de voz';

  @override
  String get voicePresetPhraseHint => 'remover o fundo';

  @override
  String get voicePresetOperation => 'Operação';

  @override
  String get voiceFeedbackSub => 'Confirme as operações por voz';

  @override
  String get voiceAutoSpeak => 'Ler resultados em voz alta';

  @override
  String get voiceAutoSpeakSub => 'Leia os resultados em voz alta';

  @override
  String get voiceWakeWord => 'Palavra de ativação';

  @override
  String get voiceWakeWordSub => 'Em breve';

  @override
  String get voiceSectionFeatures => 'Recursos';

  @override
  String get voiceSectionLanguage => 'Idioma';

  @override
  String get voiceSectionSpeech => 'Fala';

  @override
  String get voiceSectionTest => 'Teste';

  @override
  String get voiceSectionAvailable => 'Vozes disponíveis';

  @override
  String get voiceTestText => 'Texto de teste';

  @override
  String get voiceTestHint => 'Digite algo para ler';

  @override
  String get tipsTitle => 'Dicas e truques';

  @override
  String get tipsGetStarted => 'Começar';

  @override
  String get tipsChatTitle => 'Converse com sua imagem';

  @override
  String get tipsChatBody =>
      'Digite «remover o fundo» ou «adicionar sombra» e a IA faz o resto.';

  @override
  String get tipsAnalysisTitle => 'Deixe a IA sugerir melhorias';

  @override
  String get tipsAnalysisBody =>
      'Envie uma imagem e ela é analisada automaticamente com até 5 sugestões.';

  @override
  String get tipsVoiceTitle => 'Use comandos de voz';

  @override
  String get tipsVoiceBody =>
      'Toque no microfone e diga o comando em 17 idiomas.';

  @override
  String get tipsBatchTitle => 'Processe 100 imagens de uma vez';

  @override
  String get tipsBatchBody =>
      'Processe muitas imagens de uma vez com remoção automática de fundo.';

  @override
  String get tipsBrandTitle => 'Guarde sua marca';

  @override
  String get tipsBrandBody =>
      'Aplique seu logo, cores e fontes a cada exportação.';

  @override
  String get tipsComplianceTitle => 'Verifique a conformidade com marketplaces';

  @override
  String get tipsComplianceBody =>
      'Revise sua imagem frente aos requisitos de Amazon, Etsy e Shopify.';

  @override
  String get tipsModelsTitle => 'Baixe os modelos de IA';

  @override
  String get tipsModelsBody =>
      'Instale os pacotes que precisar, de remoção de fundo a reconhecimento de texto.';

  @override
  String get tipsPrivacyTitle => 'Suas fotos ficam privadas';

  @override
  String get tipsPrivacyBody =>
      'Todo o processamento acontece no seu dispositivo. Nada é enviado.';

  @override
  String get supportTitle => 'Suporte';

  @override
  String get supportBeforeTitle => 'Antes de contatar o suporte';

  @override
  String get supportBeforeBody =>
      'Anote a versão do app, a do Android, o modelo do aparelho, a operação executada e se o problema persiste com uma imagem menor.';

  @override
  String get supportPrivacyTitle => 'Nota de privacidade';

  @override
  String get supportPrivacyBody =>
      'Não envie imagens de produto nem tokens de compra em um pedido de suporte sem ter avaliado as implicações de privacidade.';

  @override
  String get faqTitle => 'Perguntas frequentes';

  @override
  String get faqWhereTitle => 'Onde as imagens são processadas?';

  @override
  String get faqWhereBody =>
      'As operações de edição local rodam no aparelho. O fluxo local não envia imagens.';

  @override
  String get faqFreeTitle => 'O que o plano gratuito inclui?';

  @override
  String faqFreeBody(int count) {
    return 'O gratuito inclui todas as ferramentas exceto as duas exclusivas do Pro, para $count imagens por mês UTC, com marca d’água.';
  }

  @override
  String get faqRestoreTitle => 'O que faz «Restaurar compras»?';

  @override
  String get faqRestoreBody =>
      'Restaurar pede ao Google Play para reenviar compras de assinatura ou vitalícias elegíveis. Créditos consumíveis não são restaurados.';

  @override
  String get legalTitle => 'Privacidade e termos';

  @override
  String get legalPrivacyPolicy => 'Política de privacidade';

  @override
  String get legalPrivacyBody =>
      'O ProductChat Studio processa no próprio aparelho as imagens de produto que você seleciona ao usar recursos de IA local. O fluxo de edição local não envia imagens. Os downloads de modelos usam o repositório de modelos configurado.';

  @override
  String legalPublicPolicy(String url) {
    return 'Política pública: $url';
  }

  @override
  String get legalTerms => 'Termos de uso';

  @override
  String get legalTermsBody =>
      'Você é responsável pelas imagens que edita e exporta. Os resultados de IA são auxílio de edição e devem ser revisados antes do uso comercial. Aplicam-se os termos de cobrança e da loja quando as compras estão ativas.';

  @override
  String get legalRetentionTitle => 'Retenção de dados';

  @override
  String get legalRetentionBody =>
      'As imagens selecionadas e os resultados de IA local ficam no aparelho a menos que você os compartilhe ou exporte explicitamente. Configurações duradouras e um Histórico local limitado são guardados no aparelho com metadados versionados. Excluir um item do Histórico apaga seu resultado registrado se o arquivo ainda existir; limpar o Histórico remove os resultados registrados. O sistema operacional também pode apagar arquivos de cache.';

  @override
  String get legalOpenPolicy => 'Abrir a política de privacidade pública';

  @override
  String get updateTitle => 'Verificar atualizações';

  @override
  String get updateChecking => 'Verificando atualizações...';

  @override
  String get updateAvailable => 'Atualização disponível!';

  @override
  String get updateUpToDate => 'Você está atualizado';

  @override
  String updateAvailableBody(String latest, String current) {
    return 'A versão $latest está disponível. Atual: $current';
  }

  @override
  String updateCurrentVersion(String current) {
    return 'Versão atual: $current';
  }

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get updateCheckAgain => 'Verificar de novo';

  @override
  String get feedbackTitle => 'Enviar comentários';

  @override
  String get feedbackIntro => 'Seus comentários nos ajudam a melhorar';

  @override
  String get feedbackCategory => 'Categoria';

  @override
  String get feedbackBug => 'Relatar bug';

  @override
  String get feedbackSuggestion => 'Sugerir recurso';

  @override
  String get feedbackUi => 'Comentários de UI/UX';

  @override
  String get feedbackPerformance => 'Problema de desempenho';

  @override
  String get feedbackOther => 'Outro';

  @override
  String get feedbackRate => 'Avalie sua experiência';

  @override
  String get feedbackMessage => 'Sua mensagem';

  @override
  String get feedbackMessageHint => 'Descreva seus comentários em detalhe...';

  @override
  String get feedbackEmail => 'E-mail (opcional)';

  @override
  String get feedbackEmailHint => 'voce@exemplo.com';

  @override
  String get feedbackSubmit => 'Enviar';

  @override
  String get feedbackEmptyMessage => 'Digite seus comentários';

  @override
  String get feedbackThanks => 'Obrigado pelos seus comentários!';

  @override
  String get referralTitle => 'Convide amigos';

  @override
  String get referralYourCode => 'Seu código pessoal';

  @override
  String get referralShare => 'Compartilhar';

  @override
  String referralSuccesses(int count) {
    return 'Convites bem-sucedidos: $count';
  }

  @override
  String get referralApply => 'Aplicar';

  @override
  String referralShareMessage(String link) {
    return 'Experimente o ProductChat Studio! $link';
  }

  @override
  String get marketplaceTitle => 'Integração com marketplaces';

  @override
  String get marketplaceStoreUrl => 'URL da loja';

  @override
  String get marketplaceAccessToken => 'Token de acesso';

  @override
  String get marketplaceConsumerKey => 'Chave do consumidor';

  @override
  String get marketplaceConsumerSecret => 'Segredo do consumidor';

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
    return 'Código aplicado. $count créditos adicionados.';
  }

  @override
  String get referralStatusInvalid => 'Esse código não é válido.';

  @override
  String get referralStatusAlreadyUsed => 'Você já usou esse código.';

  @override
  String get referralStatusOwnCode => 'Esse é o seu próprio código.';

  @override
  String get referralStatusLimitReached =>
      'Você atingiu o limite de indicações.';

  @override
  String get marketplaceConnectedState => 'Conectado';

  @override
  String get marketplaceNotConnected => 'Não conectado';

  @override
  String get marketplaceNote => 'Observação';

  @override
  String get marketplaceNoteBody =>
      'Depois de conectar, você pode enviar imagens direto do editor. Todas as credenciais são guardadas apenas localmente no aparelho.';

  @override
  String get marketplaceSave => 'Salvar';

  @override
  String get permPhotoTitle => 'Acesso às fotos';

  @override
  String get permPhotoBody =>
      'O ProductChat Studio precisa de acesso às suas fotos para que você possa escolher uma imagem de produto para editar. Você pode alterar essa permissão depois nas Configurações do Android.';

  @override
  String get permNotNow => 'Agora não';

  @override
  String get permContinue => 'Continuar';

  @override
  String get permDisabledTitle => 'O acesso às fotos está desativado';

  @override
  String get permDisabledBody =>
      'Ative a permissão de Fotos nas Configurações do Android para escolher imagens de produto.';

  @override
  String get permOpenSettings => 'Abrir configurações';

  @override
  String get smartStepRemoveBg => 'Removendo o fundo';

  @override
  String get smartStepReplaceBg => 'Substituindo o fundo';

  @override
  String get smartStepInpaint => 'Preenchendo a área mascarada';

  @override
  String get smartStepRelight => 'Corrigindo a iluminação';

  @override
  String get smartStepShadow => 'Criando a sombra do produto';

  @override
  String get smartStepCrop => 'Enquadrando o produto';

  @override
  String get smartStepEnhance => 'Melhorando o detalhe';

  @override
  String get smartStepFidelity => 'Verificando se o produto continua igual';

  @override
  String get smartStepCompliance => 'Verificando os requisitos do marketplace';

  @override
  String get smartStepExport => 'Exportando o resultado';

  @override
  String get smartErrCancelled => 'O processamento foi cancelado.';

  @override
  String get smartErrNoInput =>
      'Não foi possível abrir a imagem. Escolha novamente.';

  @override
  String get smartErrAnalysis => 'Não foi possível analisar a imagem.';

  @override
  String get smartErrFidelity =>
      'O resultado alterou demais o produto, então não foi guardado. Tente uma edição menor.';

  @override
  String get smartErrExport => 'A exportação não gerou nenhum arquivo.';

  @override
  String smartErrStep(String step) {
    return 'Uma etapa do processamento falhou: $step';
  }

  @override
  String fidelityColor(int percent) {
    return 'A cor mudou $percent%';
  }

  @override
  String fidelitySilhouette(int percent) {
    return 'O contorno do produto mudou $percent%';
  }

  @override
  String fidelityAspect(int percent) {
    return 'As proporções do produto mudaram $percent%';
  }

  @override
  String fidelityEdges(int percent) {
    return 'O detalhe das bordas mudou $percent%';
  }

  @override
  String fidelityLighting(int percent) {
    return 'A iluminação mudou $percent%';
  }

  @override
  String get fidelityDecode => 'Não foi possível ler a imagem editada.';

  @override
  String get fidelityFailed =>
      'Não foi possível executar a verificação do produto.';

  @override
  String get fidelityOk => 'O produto parece inalterado.';

  @override
  String get fidelityChangedTitle => 'A edição alterou o produto';

  @override
  String get complianceIssueDecode => 'Não foi possível ler a imagem.';

  @override
  String complianceIssueDimensions(int width, int height, int minSize) {
    return 'Atual $width×$height. É necessário pelo menos ${minSize}px.';
  }

  @override
  String complianceIssueDimensionsSuboptimal(int recommended) {
    return 'Recomendado: ${recommended}px.';
  }

  @override
  String get complianceIssueNotSquare =>
      'Prefere-se uma imagem quadrada (1:1).';

  @override
  String get complianceIssueBgNotWhite =>
      'O fundo não é branco puro (255,255,255).';

  @override
  String complianceIssueLowCoverage(int percent, int required) {
    return 'O produto ocupa $percent%. A Amazon exige $required%+.';
  }

  @override
  String complianceIssueFileSize(String mb, int limit) {
    return 'O arquivo tem $mb MB. Recomenda-se menos de $limit MB.';
  }

  @override
  String complianceIssueFormat(String expected, String got) {
    return 'Esperado $expected, obtido $got.';
  }

  @override
  String get complianceIssueTransparentBg =>
      'O PNG tem áreas transparentes, o que um fundo branco não permite.';

  @override
  String complianceFixResize(int size) {
    return 'Redimensionar para $size×$size';
  }

  @override
  String complianceFixUpscale(int size) {
    return 'Ampliar para $size×$size';
  }

  @override
  String get complianceFixCropSquare => 'Recortar em quadrado';

  @override
  String get complianceFixReplaceBg => 'Remova ou substitua o fundo';

  @override
  String get complianceFixCropCloser =>
      'Recorte mais perto ou aumente o produto';

  @override
  String get complianceFixCompress => 'Comprima a imagem';

  @override
  String complianceFixReformat(String format) {
    return 'Exportar como $format';
  }

  @override
  String get complianceFixFlattenWhite => 'Combine sobre um fundo branco';

  @override
  String get fidelityTitle => 'Verificação do produto';

  @override
  String get fidelityShowDetails => 'Ver detalhes';

  @override
  String complianceNeedsWork(String platform) {
    return 'Há coisas a corrigir para $platform';
  }

  @override
  String get compareTitle => 'Comparar';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String get filtersIntensity => 'Intensidade';

  @override
  String get actionRemoveText => 'Apagar texto';

  @override
  String get actionSearchableExport => 'Imagem pesquisável';

  @override
  String get homeSectionClean => 'Recortar e limpar';

  @override
  String get homeSectionLight => 'Luz e forma';

  @override
  String get homeSectionDetail => 'Detalhe e nitidez';

  @override
  String get homeSectionText => 'Texto e verificações';

  @override
  String get actionPortraitCutout => 'Recortar pessoa';

  @override
  String get actionBeautyLight => 'Luz do rosto';

  @override
  String get actionTapToSelect => 'Toque para selecionar';

  @override
  String get tapToSelectHint =>
      'Toque no objeto que deseja manter. Só o que você toca é recortado.';

  @override
  String get actionReplaceBg => 'Substituir fundo';

  @override
  String get backdropWhite => 'Branco';

  @override
  String get backdropLightGrey => 'Cinza claro';

  @override
  String get backdropWarmGrey => 'Cinza quente';

  @override
  String get backdropCream => 'Creme';

  @override
  String get backdropCharcoal => 'Carvão';

  @override
  String get backdropContactShadow => 'Sombra de contato';

  @override
  String get backdropContactShadowHint =>
      'Faz o produto parecer apoiado numa superfície';

  @override
  String get actionPublish => 'Preparar para venda';

  @override
  String get publishChoosePlatform => 'Em qual marketplace você vai publicar?';

  @override
  String get publishPrepare => 'Preparar a imagem';

  @override
  String get publishWorking => 'Preparando…';

  @override
  String publishRuleSize(int size) {
    return 'Pelo menos ${size}px no lado maior';
  }

  @override
  String get publishRuleSquare => 'Quadrado (1:1) preferido';

  @override
  String get publishRuleAnyShape => 'Qualquer formato é aceito';

  @override
  String publishRuleBackground(String hex) {
    return 'Fundo $hex';
  }

  @override
  String publishRuleFileSize(int limit) {
    return 'Menos de $limit MB';
  }

  @override
  String get publishOpenInEditor => 'Abrir no editor';

  @override
  String get actionExtend => 'Expandir tela';

  @override
  String get extendSquare => 'Quadrado';

  @override
  String get extendPortrait45 => 'Retrato 4:5';

  @override
  String get extendStory => 'Story 9:16';

  @override
  String get extendWide => 'Largo 16:9';

  @override
  String get extendChooseShape => 'Escolha o formato que precisa';

  @override
  String extendGenerated(int percent) {
    return '$percent% do resultado é gerado';
  }

  @override
  String get extendAlreadyThisShape => 'Esta foto já tem este formato';

  @override
  String extendSize(int width, int height) {
    return 'Resultado: $width × $height';
  }

  @override
  String get obSkip => 'Pular';

  @override
  String get obNext => 'Próximo';

  @override
  String get obBack => 'Voltar';

  @override
  String get obStart => 'Começar';

  @override
  String get obP1Title => 'Suas fotos de produto, bem feitas';

  @override
  String get obP1Body =>
      'Vinte ferramentas num só app: recorte o produto, limpe o fundo, corrija a luz, leia um rótulo ou ajuste o tamanho para um marketplace — sem saber design.';

  @override
  String get obP2Title => 'Escolha uma foto e toque numa ferramenta';

  @override
  String get obP2Body =>
      'Comece na tela inicial. Cada botão faz uma tarefa, mostra o resultado e mantém o original intacto, para comparar e desfazer.';

  @override
  String get obP3Title => 'Funciona sem internet';

  @override
  String get obP3Body =>
      'Os modelos de IA rodam neste telefone. Depois do download único, você edita no avião, num subsolo, em qualquer lugar — sem que a falta de sinal pare o trabalho.';

  @override
  String get obP4Title => 'Resultados reais, não filtros';

  @override
  String get obP4Body =>
      'O recorte é separado por um modelo de segmentação, o desfoque segue a profundidade real e as fotos são ampliadas com detalhe restaurado. Nada aqui é uma camada de cor.';

  @override
  String get obP5Title => 'Suas fotos nunca saem do telefone';

  @override
  String get obP5Body =>
      'Sem conta, sem envio, sem servidor. Não recolhemos, guardamos nem vendemos suas imagens ou seus dados. Tudo fica neste dispositivo e pode ser apagado limpando os dados do app.';

  @override
  String get obPrivB1 => 'Nenhuma imagem sai deste dispositivo';

  @override
  String get obPrivB2 => 'Sem conta e sem início de sessão';

  @override
  String get obPrivB3 => 'Não vendemos nem partilhamos os seus dados';

  @override
  String get obPrivB4 => 'Pode apagar tudo a qualquer momento';

  @override
  String get obPrivReadFull => 'Ler a política de privacidade completa';

  @override
  String settingsFreeTierSub(int count) {
    return 'Todas as ferramentas, com $count imagens por mês.';
  }

  @override
  String get chatNeedImage => 'Carregue uma imagem primeiro';

  @override
  String get chatQuotaExhausted => 'A cota gratuita mensal esgotou. Mude para Pro para continuar.';

  @override
  String chatNeedCredits(int cost, int have) {
    return 'Esta edição precisa de $cost créditos. Você tem $have.';
  }

  @override
  String chatDoneIn(int ms) {
    return 'Pronto em $ms ms';
  }

  @override
  String get chatEditFailed => 'Não foi possível concluir essa edição.';

  @override
  String get chatConversationUnsupported => 'A edição por conversa não está disponível offline. Use as ferramentas do editor local.';

  @override
  String get chatMaskRequired => 'Marque primeiro a área que deseja alterar.';

  @override
  String get chatBatchUnsupported => 'A edição em lote não está disponível aqui. Abra Lote no menu.';
}
