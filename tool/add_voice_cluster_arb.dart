import 'dart:convert';
import 'dart:io';

/// Strings for the voice cluster, voice search, the AI description screen and
/// favourites.
///
/// Chat Studio needed no new keys: `chatStudioTitle`, `chatStudioWelcome` and
/// `chatStudioType` already existed and the screen simply was not using them.
///
/// `voiceSettings`, `voiceFeedback`, `voiceLanguage`, `voiceSpeed`, `voicePitch`,
/// `voiceSpeak`, `voicePresets` and `voiceSearch` also already existed, so only
/// the labels that were missing are added here. Reusing the existing key is
/// better than a near-duplicate under a new name: two keys holding the same
/// English text drift apart in translation.
void main() {
  const keys = <String, Map<String, String>>{
    // ── Voice search ──
    'voiceSearchHint': {
      'en': 'Search... e.g. "background today"',
      'ar': 'ابحث... مثل «خلفية اليوم»',
      'de': 'Suchen... z. B. „Hintergrund heute“',
      'es': 'Buscar... p. ej. «fondo hoy»',
      'fa': 'جستجو... مثلاً «پس‌زمینه امروز»',
      'fr': 'Rechercher... ex. « fond aujourd’hui »',
      'hi': 'खोजें... जैसे "आज का बैकग्राउंड"',
      'id': 'Cari... mis. "latar hari ini"',
      'it': 'Cerca... es. «sfondo oggi»',
      'ja': '検索... 例:「今日の背景」',
      'ko': '검색... 예: "오늘의 배경"',
      'pt': 'Pesquisar... ex. «fundo hoje»',
      'ru': 'Поиск... например «фон сегодня»',
      'tr': 'Ara... ör. "bugünün arka planı"',
      'ur': 'تلاش کریں... مثلاً "آج کا پس منظر"',
      'zh': '搜索...例如"今天的背景"',
    },
    'voiceListeningWith': {
      'en': 'Listening: "{text}"',
      'ar': 'أستمع: «{text}»',
      'de': 'Höre zu: „{text}“',
      'es': 'Escuchando: «{text}»',
      'fa': 'در حال شنیدن: «{text}»',
      'fr': 'Écoute : « {text} »',
      'hi': 'सुन रहे हैं: "{text}"',
      'id': 'Mendengarkan: "{text}"',
      'it': 'In ascolto: «{text}»',
      'ja': '聞き取り中:「{text}」',
      'ko': '듣는 중: "{text}"',
      'pt': 'Ouvindo: «{text}»',
      'ru': 'Слушаю: «{text}»',
      'tr': 'Dinleniyor: "{text}"',
      'ur': 'سن رہے ہیں: "{text}"',
      'zh': '正在聆听："{text}"',
    },
    'voiceNoResults': {
      'en': 'No results — try a different search',
      'ar': 'لا نتائج — جرّب بحثاً آخر',
      'de': 'Keine Ergebnisse — versuche eine andere Suche',
      'es': 'Sin resultados: prueba otra búsqueda',
      'fa': 'نتیجه‌ای نیست — جستجوی دیگری را امتحان کنید',
      'fr': 'Aucun résultat — essayez une autre recherche',
      'hi': 'कोई परिणाम नहीं — दूसरी खोज आज़माएँ',
      'id': 'Tidak ada hasil — coba pencarian lain',
      'it': 'Nessun risultato: prova un’altra ricerca',
      'ja': '結果がありません — 別の検索をお試しください',
      'ko': '결과가 없습니다 — 다른 검색어를 시도하세요',
      'pt': 'Sem resultados — tente outra pesquisa',
      'ru': 'Ничего не найдено — попробуйте другой запрос',
      'tr': 'Sonuç yok — başka bir arama deneyin',
      'ur': 'کوئی نتیجہ نہیں — دوسری تلاش آزمائیں',
      'zh': '没有结果 — 试试其他搜索词',
    },
    // ── AI description ──
    'aiDescriptionTitle': {
      'en': 'AI Description',
      'ar': 'وصف بالذكاء الاصطناعي',
      'de': 'KI-Beschreibung',
      'es': 'Descripción con IA',
      'fa': 'توضیح با هوش مصنوعی',
      'fr': 'Description par IA',
      'hi': 'AI विवरण',
      'id': 'Deskripsi AI',
      'it': 'Descrizione IA',
      'ja': 'AI 説明文',
      'ko': 'AI 설명',
      'pt': 'Descrição com IA',
      'ru': 'Описание с ИИ',
      'tr': 'Yapay Zekâ Açıklaması',
      'ur': 'اے آئی تفصیل',
      'zh': 'AI 描述',
    },
    'aiDescriptionError': {
      'en': 'Error: {message}',
      'ar': 'خطأ: {message}',
      'de': 'Fehler: {message}',
      'es': 'Error: {message}',
      'fa': 'خطا: {message}',
      'fr': 'Erreur : {message}',
      'hi': 'त्रुटि: {message}',
      'id': 'Galat: {message}',
      'it': 'Errore: {message}',
      'ja': 'エラー: {message}',
      'ko': '오류: {message}',
      'pt': 'Erro: {message}',
      'ru': 'Ошибка: {message}',
      'tr': 'Hata: {message}',
      'ur': 'خرابی: {message}',
      'zh': '错误：{message}',
    },
    'aiDescTitleLabel': {
      'en': 'Title',
      'ar': 'العنوان',
      'de': 'Titel',
      'es': 'Título',
      'fa': 'عنوان',
      'fr': 'Titre',
      'hi': 'शीर्षक',
      'id': 'Judul',
      'it': 'Titolo',
      'ja': 'タイトル',
      'ko': '제목',
      'pt': 'Título',
      'ru': 'Заголовок',
      'tr': 'Başlık',
      'ur': 'عنوان',
      'zh': '标题',
    },
    'aiDescBodyLabel': {
      'en': 'Description',
      'ar': 'الوصف',
      'de': 'Beschreibung',
      'es': 'Descripción',
      'fa': 'توضیحات',
      'fr': 'Description',
      'hi': 'विवरण',
      'id': 'Deskripsi',
      'it': 'Descrizione',
      'ja': '説明',
      'ko': '설명',
      'pt': 'Descrição',
      'ru': 'Описание',
      'tr': 'Açıklama',
      'ur': 'تفصیل',
      'zh': '描述',
    },
    'aiDescTagsLabel': {
      'en': 'Tags',
      'ar': 'الوسوم',
      'de': 'Schlagwörter',
      'es': 'Etiquetas',
      'fa': 'برچسب‌ها',
      'fr': 'Mots-clés',
      'hi': 'टैग',
      'id': 'Tag',
      'it': 'Tag',
      'ja': 'タグ',
      'ko': '태그',
      'pt': 'Etiquetas',
      'ru': 'Теги',
      'tr': 'Etiketler',
      'ur': 'ٹیگز',
      'zh': '标签',
    },
    'aiDescSwitchToEnglish': {
      'en': 'Switch to English',
      'ar': 'التبديل للإنجليزية',
      'de': 'Auf Englisch umschalten',
      'es': 'Cambiar a inglés',
      'fa': 'تغییر به انگلیسی',
      'fr': 'Passer à l’anglais',
      'hi': 'अंग्रेज़ी में बदलें',
      'id': 'Ganti ke Inggris',
      'it': 'Passa all’inglese',
      'ja': '英語に切り替え',
      'ko': '영어로 전환',
      'pt': 'Mudar para inglês',
      'ru': 'Переключить на английский',
      'tr': 'İngilizceye geç',
      'ur': 'انگریزی میں بدلیں',
      'zh': '切换到英语',
    },
    'aiDescSwitchToArabic': {
      'en': 'Switch to Arabic',
      'ar': 'التبديل للعربية',
      'de': 'Auf Arabisch umschalten',
      'es': 'Cambiar a árabe',
      'fa': 'تغییر به عربی',
      'fr': 'Passer à l’arabe',
      'hi': 'अरबी में बदलें',
      'id': 'Ganti ke Arab',
      'it': 'Passa all’arabo',
      'ja': 'アラビア語に切り替え',
      'ko': '아랍어로 전환',
      'pt': 'Mudar para árabe',
      'ru': 'Переключить на арабский',
      'tr': 'Arapçaya geç',
      'ur': 'عربی میں بدلیں',
      'zh': '切换到阿拉伯语',
    },
    'copied': {
      'en': 'Copied',
      'ar': 'تم النسخ',
      'de': 'Kopiert',
      'es': 'Copiado',
      'fa': 'کپی شد',
      'fr': 'Copié',
      'hi': 'कॉपी किया गया',
      'id': 'Disalin',
      'it': 'Copiato',
      'ja': 'コピーしました',
      'ko': '복사했습니다',
      'pt': 'Copiado',
      'ru': 'Скопировано',
      'tr': 'Kopyalandı',
      'ur': 'نقل ہو گیا',
      'zh': '已复制',
    },
    // ── Favourites ──
    'favoritesTitle': {
      'en': 'Favorites',
      'ar': 'المفضلة',
      'de': 'Favoriten',
      'es': 'Favoritos',
      'fa': 'موردعلاقه‌ها',
      'fr': 'Favoris',
      'hi': 'पसंदीदा',
      'id': 'Favorit',
      'it': 'Preferiti',
      'ja': 'お気に入り',
      'ko': '즐겨찾기',
      'pt': 'Favoritos',
      'ru': 'Избранное',
      'tr': 'Favoriler',
      'ur': 'پسندیدہ',
      'zh': '收藏',
    },
    'favoritesEmptyTitle': {
      'en': 'No favorites yet',
      'ar': 'لا مفضلة بعد',
      'de': 'Noch keine Favoriten',
      'es': 'Aún no hay favoritos',
      'fa': 'هنوز موردعلاقه‌ای نیست',
      'fr': 'Aucun favori',
      'hi': 'अभी कोई पसंदीदा नहीं',
      'id': 'Belum ada favorit',
      'it': 'Nessun preferito',
      'ja': 'お気に入りはまだありません',
      'ko': '아직 즐겨찾기가 없습니다',
      'pt': 'Ainda sem favoritos',
      'ru': 'Пока ничего нет',
      'tr': 'Henüz favori yok',
      'ur': 'ابھی کوئی پسندیدہ نہیں',
      'zh': '还没有收藏',
    },
    'favoritesEmptySub': {
      'en': 'Tap the heart icon to save your best images',
      'ar': 'اضغط أيقونة القلب لحفظ أفضل صورك',
      'de': 'Tippe auf das Herz, um deine besten Bilder zu speichern',
      'es': 'Toca el corazón para guardar tus mejores imágenes',
      'fa': 'برای ذخیره بهترین تصاویر روی قلب بزنید',
      'fr': 'Touchez le cœur pour garder vos meilleures images',
      'hi': 'अपनी सबसे अच्छी छवियाँ सहेजने के लिए दिल पर टैप करें',
      'id': 'Ketuk ikon hati untuk menyimpan gambar terbaik Anda',
      'it': 'Tocca il cuore per salvare le tue immagini migliori',
      'ja': 'ハートをタップしてベストな画像を保存できます',
      'ko': '하트를 눌러 최고의 이미지를 저장하세요',
      'pt': 'Toque no coração para guardar suas melhores imagens',
      'ru': 'Нажмите на сердце, чтобы сохранить лучшие изображения',
      'tr': 'En iyi görsellerinizi kaydetmek için kalbe dokunun',
      'ur': 'اپنی بہترین تصاویر محفوظ کرنے کے لیے دل پر ٹیپ کریں',
      'zh': '点按爱心图标保存你最好的图片',
    },
    // ── Voice presets ──
    'voicePresetsEmptyTitle': {
      'en': 'No presets yet',
      'ar': 'لا قوالب بعد',
      'de': 'Noch keine Vorlagen',
      'es': 'Aún no hay presets',
      'fa': 'هنوز قالبی نیست',
      'fr': 'Aucun modèle',
      'hi': 'अभी कोई प्रीसेट नहीं',
      'id': 'Belum ada preset',
      'it': 'Nessun preset',
      'ja': 'プリセットはまだありません',
      'ko': '아직 프리셋이 없습니다',
      'pt': 'Ainda sem predefinições',
      'ru': 'Пока нет шаблонов',
      'tr': 'Henüz ön ayar yok',
      'ur': 'ابھی کوئی پیش سیٹ نہیں',
      'zh': '还没有预设',
    },
    'voicePresetsEmptySub': {
      'en': 'Save your common voice commands',
      'ar': 'احفظ أوامرك الصوتية المتكررة',
      'de': 'Speichere deine häufigen Sprachbefehle',
      'es': 'Guarda tus comandos de voz habituales',
      'fa': 'دستورهای صوتی پرکاربرد خود را ذخیره کنید',
      'fr': 'Enregistrez vos commandes vocales habituelles',
      'hi': 'अपने सामान्य वॉइस कमांड सहेजें',
      'id': 'Simpan perintah suara yang sering Anda pakai',
      'it': 'Salva i tuoi comandi vocali più usati',
      'ja': 'よく使う音声コマンドを保存できます',
      'ko': '자주 쓰는 음성 명령을 저장하세요',
      'pt': 'Guarde seus comandos de voz mais usados',
      'ru': 'Сохраняйте частые голосовые команды',
      'tr': 'Sık kullandığınız sesli komutları kaydedin',
      'ur': 'اپنے عام صوتی احکامات محفوظ کریں',
      'zh': '保存你常用的语音指令',
    },
    'voicePresetsLoadDefaults': {
      'en': 'Load Defaults',
      'ar': 'تحميل الافتراضي',
      'de': 'Standardwerte laden',
      'es': 'Cargar valores por defecto',
      'fa': 'بارگذاری پیش‌فرض‌ها',
      'fr': 'Charger les valeurs par défaut',
      'hi': 'डिफ़ॉल्ट लोड करें',
      'id': 'Muat Bawaan',
      'it': 'Carica predefiniti',
      'ja': '既定値を読み込む',
      'ko': '기본값 불러오기',
      'pt': 'Carregar padrões',
      'ru': 'Загрузить стандартные',
      'tr': 'Varsayılanları Yükle',
      'ur': 'ڈیفالٹ لوڈ کریں',
      'zh': '加载默认值',
    },
    'voicePresetNew': {
      'en': 'New Voice Preset',
      'ar': 'قالب صوتي جديد',
      'de': 'Neue Sprachvorlage',
      'es': 'Nuevo preset de voz',
      'fa': 'قالب صوتی جدید',
      'fr': 'Nouveau modèle vocal',
      'hi': 'नया वॉइस प्रीसेट',
      'id': 'Preset Suara Baru',
      'it': 'Nuovo preset vocale',
      'ja': '新しい音声プリセット',
      'ko': '새 음성 프리셋',
      'pt': 'Nova predefinição de voz',
      'ru': 'Новый голосовой шаблон',
      'tr': 'Yeni Ses Ön Ayarı',
      'ur': 'نیا صوتی پیش سیٹ',
      'zh': '新建语音预设',
    },
    'voicePresetPhrase': {
      'en': 'Voice phrase',
      'ar': 'العبارة الصوتية',
      'de': 'Sprachbefehl',
      'es': 'Frase de voz',
      'fa': 'عبارت صوتی',
      'fr': 'Phrase vocale',
      'hi': 'वॉइस वाक्यांश',
      'id': 'Frasa suara',
      'it': 'Frase vocale',
      'ja': '音声フレーズ',
      'ko': '음성 문구',
      'pt': 'Frase de voz',
      'ru': 'Голосовая фраза',
      'tr': 'Sesli ifade',
      'ur': 'صوتی جملہ',
      'zh': '语音短语',
    },
    'voicePresetPhraseHint': {
      'en': 'remove background',
      'ar': 'أزل الخلفية',
      'de': 'Hintergrund entfernen',
      'es': 'quitar el fondo',
      'fa': 'حذف پس‌زمینه',
      'fr': 'supprimer le fond',
      'hi': 'बैकग्राउंड हटाएँ',
      'id': 'hapus latar',
      'it': 'rimuovi sfondo',
      'ja': '背景を削除',
      'ko': '배경 제거',
      'pt': 'remover o fundo',
      'ru': 'удалить фон',
      'tr': 'arka planı kaldır',
      'ur': 'پس منظر ہٹائیں',
      'zh': '移除背景',
    },
    'voicePresetOperation': {
      'en': 'Operation',
      'ar': 'العملية',
      'de': 'Vorgang',
      'es': 'Operación',
      'fa': 'عملیات',
      'fr': 'Opération',
      'hi': 'प्रक्रिया',
      'id': 'Operasi',
      'it': 'Operazione',
      'ja': '操作',
      'ko': '작업',
      'pt': 'Operação',
      'ru': 'Операция',
      'tr': 'İşlem',
      'ur': 'عمل',
      'zh': '操作',
    },
    // ── Voice settings ──
    'voiceFeedbackSub': {
      'en': 'Confirm operations with voice',
      'ar': 'أكّد العمليات بالصوت',
      'de': 'Vorgänge per Stimme bestätigen',
      'es': 'Confirma las operaciones por voz',
      'fa': 'عملیات را با صدا تأیید کنید',
      'fr': 'Confirmez les opérations à la voix',
      'hi': 'संचालन की पुष्टि आवाज़ से करें',
      'id': 'Konfirmasi operasi dengan suara',
      'it': 'Conferma le operazioni a voce',
      'ja': '音声で操作を確認します',
      'ko': '음성으로 작업을 확인합니다',
      'pt': 'Confirme as operações por voz',
      'ru': 'Подтверждайте операции голосом',
      'tr': 'İşlemleri sesle onaylayın',
      'ur': 'آواز سے کارروائیوں کی تصدیق کریں',
      'zh': '用语音确认操作',
    },
    'voiceAutoSpeak': {
      'en': 'Auto-speak results',
      'ar': 'نطق النتائج تلقائياً',
      'de': 'Ergebnisse vorlesen',
      'es': 'Leer resultados en voz alta',
      'fa': 'خواندن خودکار نتایج',
      'fr': 'Lire les résultats à voix haute',
      'hi': 'परिणाम स्वतः बोलें',
      'id': 'Bacakan hasil otomatis',
      'it': 'Leggi i risultati ad alta voce',
      'ja': '結果を自動で読み上げ',
      'ko': '결과 자동 읽기',
      'pt': 'Ler resultados em voz alta',
      'ru': 'Озвучивать результаты',
      'tr': 'Sonuçları sesli oku',
      'ur': 'نتائج خودکار سنائیں',
      'zh': '自动朗读结果',
    },
    'voiceAutoSpeakSub': {
      'en': 'Read results out loud',
      'ar': 'اقرأ النتائج بصوت مسموع',
      'de': 'Ergebnisse laut vorlesen',
      'es': 'Lee los resultados en voz alta',
      'fa': 'نتایج را با صدای بلند بخوانید',
      'fr': 'Lisez les résultats à voix haute',
      'hi': 'परिणाम ज़ोर से पढ़ें',
      'id': 'Bacakan hasil dengan suara',
      'it': 'Leggi i risultati a voce alta',
      'ja': '結果を声に出して読み上げます',
      'ko': '결과를 소리 내어 읽습니다',
      'pt': 'Leia os resultados em voz alta',
      'ru': 'Читать результаты вслух',
      'tr': 'Sonuçları yüksek sesle oku',
      'ur': 'نتائج بلند آواز میں پڑھیں',
      'zh': '大声朗读结果',
    },
    'voiceWakeWord': {
      'en': 'Wake word',
      'ar': 'كلمة التنبيه',
      'de': 'Aktivierungswort',
      'es': 'Palabra de activación',
      'fa': 'کلمه فعال‌سازی',
      'fr': 'Mot d’activation',
      'hi': 'वेक वर्ड',
      'id': 'Kata bangun',
      'it': 'Parola di attivazione',
      'ja': 'ウェイクワード',
      'ko': '호출어',
      'pt': 'Palavra de ativação',
      'ru': 'Слово активации',
      'tr': 'Uyandırma sözcüğü',
      'ur': 'بیداری کا لفظ',
      'zh': '唤醒词',
    },
    'voiceWakeWordSub': {
      'en': 'Coming soon',
      'ar': 'قريباً',
      'de': 'Demnächst',
      'es': 'Próximamente',
      'fa': 'به‌زودی',
      'fr': 'Bientôt disponible',
      'hi': 'जल्द आ रहा है',
      'id': 'Segera hadir',
      'it': 'In arrivo',
      'ja': '近日公開',
      'ko': '곧 제공 예정',
      'pt': 'Em breve',
      'ru': 'Скоро',
      'tr': 'Yakında',
      'ur': 'جلد آ رہا ہے',
      'zh': '即将推出',
    },
    'voiceSectionFeatures': {
      'en': 'Features',
      'ar': 'الميزات',
      'de': 'Funktionen',
      'es': 'Funciones',
      'fa': 'ویژگی‌ها',
      'fr': 'Fonctions',
      'hi': 'सुविधाएँ',
      'id': 'Fitur',
      'it': 'Funzioni',
      'ja': '機能',
      'ko': '기능',
      'pt': 'Recursos',
      'ru': 'Функции',
      'tr': 'Özellikler',
      'ur': 'خصوصیات',
      'zh': '功能',
    },
    'voiceSectionLanguage': {
      'en': 'Language',
      'ar': 'اللغة',
      'de': 'Sprache',
      'es': 'Idioma',
      'fa': 'زبان',
      'fr': 'Langue',
      'hi': 'भाषा',
      'id': 'Bahasa',
      'it': 'Lingua',
      'ja': '言語',
      'ko': '언어',
      'pt': 'Idioma',
      'ru': 'Язык',
      'tr': 'Dil',
      'ur': 'زبان',
      'zh': '语言',
    },
    'voiceSectionSpeech': {
      'en': 'Speech',
      'ar': 'النطق',
      'de': 'Spracheinstellungen',
      'es': 'Habla',
      'fa': 'گفتار',
      'fr': 'Parole',
      'hi': 'वाणी',
      'id': 'Ucapan',
      'it': 'Voce',
      'ja': '音声',
      'ko': '음성',
      'pt': 'Fala',
      'ru': 'Речь',
      'tr': 'Konuşma',
      'ur': 'گفتار',
      'zh': '语音',
    },
    'voiceSectionTest': {
      'en': 'Test',
      'ar': 'اختبار',
      'de': 'Test',
      'es': 'Prueba',
      'fa': 'آزمایش',
      'fr': 'Test',
      'hi': 'परीक्षण',
      'id': 'Uji',
      'it': 'Prova',
      'ja': 'テスト',
      'ko': '테스트',
      'pt': 'Teste',
      'ru': 'Проверка',
      'tr': 'Test',
      'ur': 'آزمائش',
      'zh': '测试',
    },
    'voiceSectionAvailable': {
      'en': 'Available Voices',
      'ar': 'الأصوات المتاحة',
      'de': 'Verfügbare Stimmen',
      'es': 'Voces disponibles',
      'fa': 'صداهای موجود',
      'fr': 'Voix disponibles',
      'hi': 'उपलब्ध आवाज़ें',
      'id': 'Suara Tersedia',
      'it': 'Voci disponibili',
      'ja': '利用可能な音声',
      'ko': '사용 가능한 음성',
      'pt': 'Vozes disponíveis',
      'ru': 'Доступные голоса',
      'tr': 'Kullanılabilir Sesler',
      'ur': 'دستیاب آوازیں',
      'zh': '可用语音',
    },
    'voiceTestText': {
      'en': 'Test text',
      'ar': 'نص الاختبار',
      'de': 'Testtext',
      'es': 'Texto de prueba',
      'fa': 'متن آزمایشی',
      'fr': 'Texte de test',
      'hi': 'परीक्षण पाठ',
      'id': 'Teks uji',
      'it': 'Testo di prova',
      'ja': 'テスト用テキスト',
      'ko': '테스트 텍스트',
      'pt': 'Texto de teste',
      'ru': 'Тестовый текст',
      'tr': 'Test metni',
      'ur': 'آزمائشی متن',
      'zh': '测试文本',
    },
    'voiceTestHint': {
      'en': 'Type something to speak',
      'ar': 'اكتب شيئاً لنطقه',
      'de': 'Etwas zum Vorlesen eingeben',
      'es': 'Escribe algo para leerlo',
      'fa': 'چیزی برای خواندن بنویسید',
      'fr': 'Saisissez un texte à lire',
      'hi': 'बोलने के लिए कुछ लिखें',
      'id': 'Ketik sesuatu untuk dibacakan',
      'it': 'Scrivi qualcosa da leggere',
      'ja': '読み上げるテキストを入力',
      'ko': '읽을 내용을 입력하세요',
      'pt': 'Digite algo para ler',
      'ru': 'Введите текст для озвучивания',
      'tr': 'Okunacak bir şey yazın',
      'ur': 'سنانے کے لیے کچھ لکھیں',
      'zh': '输入要朗读的内容',
    },
    'voiceStop': {
      'en': 'Stop',
      'ar': 'إيقاف',
      'de': 'Stopp',
      'es': 'Detener',
      'fa': 'توقف',
      'fr': 'Arrêter',
      'hi': 'रोकें',
      'id': 'Hentikan',
      'it': 'Ferma',
      'ja': '停止',
      'ko': '중지',
      'pt': 'Parar',
      'ru': 'Остановить',
      'tr': 'Durdur',
      'ur': 'روکیں',
      'zh': '停止',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'voiceListeningWith': {
      'text': {'type': 'String'},
    },
    'aiDescriptionError': {
      'message': {'type': 'String'},
    },
  };

  var added = 0;

  for (final locale in const [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ]) {
    final file = File('lib/l10n/app_$locale.arb');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      continue;
    }

    final lines = file.readAsStringSync().split('\n');
    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) {
      stderr.writeln('no closing brace in ${file.path}');
      continue;
    }

    for (final entry in keys.entries) {
      if (lines.any((l) => l.trim().startsWith('"${entry.key}":'))) continue;
      final value = entry.value[locale];
      if (value == null) {
        stderr.writeln('no $locale translation for ${entry.key}');
        continue;
      }

      var last = close - 1;
      while (last >= 0 && lines[last].trim().isEmpty) {
        last--;
      }
      if (last >= 0) {
        final trimmed = lines[last].trimRight();
        if (!trimmed.endsWith(',')) lines[last] = '$trimmed,';
      }

      close = lines.lastIndexWhere((l) => l.trim() == '}');
      lines.insert(close, '  "${entry.key}": ${jsonEncode(value)},');
      added++;
    }

    close = lines.lastIndexWhere((l) => l.trim() == '}');
    var last = close - 1;
    while (last >= 0 && lines[last].trim().isEmpty) {
      last--;
    }
    if (last >= 0) {
      final trimmed = lines[last].trimRight();
      if (trimmed.endsWith(',')) {
        lines[last] = trimmed.substring(0, trimmed.length - 1);
      }
    }

    file.writeAsStringSync(lines.join('\n'));
  }

  stdout.writeln('keys written: $added');

  final enFile = File('lib/l10n/app_en.arb');
  final enLines = enFile.readAsStringSync().split('\n');
  for (final entry in placeholders.entries) {
    final metaKey = '@${entry.key}';
    if (enLines.any((l) => l.trim().startsWith('"$metaKey":'))) continue;

    var close = enLines.lastIndexWhere((l) => l.trim() == '}');
    var last = close - 1;
    while (last >= 0 && enLines[last].trim().isEmpty) {
      last--;
    }
    if (last >= 0) {
      final trimmed = enLines[last].trimRight();
      if (!trimmed.endsWith(',')) enLines[last] = '$trimmed,';
    }

    final block = StringBuffer('  "$metaKey": {\n');
    block.write('    "placeholders": ${jsonEncode(entry.value)}\n');
    block.write('  },');

    close = enLines.lastIndexOf('}');
    close = enLines.lastIndexWhere((l) => l.trim() == '}');
    enLines.insert(close, block.toString());
  }

  var enClose = enLines.lastIndexWhere((l) => l.trim() == '}');
  var enLast = enClose - 1;
  while (enLast >= 0 && enLines[enLast].trim().isEmpty) {
    enLast--;
  }
  if (enLast >= 0) {
    final trimmed = enLines[enLast].trimRight();
    if (trimmed.endsWith(',')) {
      enLines[enLast] = trimmed.substring(0, trimmed.length - 1);
    }
  }
  enFile.writeAsStringSync(enLines.join('\n'));

  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      stdout.writeln('${file.uri.pathSegments.last}: ${json.length}');
    } catch (e) {
      stdout.writeln('${file.uri.pathSegments.last}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs parse' : '$bad broken');
  exit(bad == 0 ? 0 : 1);
}
