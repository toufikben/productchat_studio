import 'dart:convert';
import 'dart:io';

/// Strings for the local history screen, the timeline, recipes and presets.
///
/// These four screens are the app's memory of what the user did, and all of
/// them were English. The timeline was also stale in a way that matters: its
/// filter menu still offered Shadow, Relight and Colorize, none of which the
/// app can produce any more, so a user could filter for an operation that no
/// newer entry will ever have and conclude their edits had been lost.
///
/// `historyOp*` labels already existed from the chat work and are reused
/// rather than duplicated; see `lib/features/history/history_l10n.dart`.
void main() {
  const keys = <String, Map<String, String>>{
    'historyClearTooltip': {
      'en': 'Clear history',
      'ar': 'مسح السجل',
      'de': 'Verlauf löschen',
      'es': 'Borrar historial',
      'fa': 'پاک کردن تاریخچه',
      'fr': "Effacer l'historique",
      'hi': 'इतिहास साफ़ करें',
      'id': 'Hapus riwayat',
      'it': 'Cancella cronologia',
      'ja': '履歴を消去',
      'ko': '기록 지우기',
      'pt': 'Limpar histórico',
      'ru': 'Очистить историю',
      'tr': 'Geçmişi temizle',
      'ur': 'تاریخچہ صاف کریں',
      'zh': '清除历史',
    },
    'historyEmptyEdits': {
      'en': 'No successful edits yet.',
      'ar': 'لا توجد تعديلات ناجحة بعد.',
      'de': 'Noch keine erfolgreichen Bearbeitungen.',
      'es': 'Aún no hay ediciones correctas.',
      'fa': 'هنوز ویرایش موفقیت‌آمیزی نیست.',
      'fr': 'Aucune modification réussie pour le moment.',
      'hi': 'अभी कोई सफल संपादन नहीं।',
      'id': 'Belum ada suntingan yang berhasil.',
      'it': 'Nessuna modifica riuscita finora.',
      'ja': '成功した編集はまだありません。',
      'ko': '아직 성공한 편집이 없습니다.',
      'pt': 'Ainda não há edições bem-sucedidas.',
      'ru': 'Успешных правок пока нет.',
      'tr': 'Henüz başarılı düzenleme yok.',
      'ur': 'ابھی کوئی کامیاب ترمیم نہیں۔',
      'zh': '还没有成功的编辑。',
    },
    'historyDeleteTooltip': {
      'en': 'Delete history item',
      'ar': 'حذف عنصر من السجل',
      'de': 'Eintrag löschen',
      'es': 'Eliminar entrada del historial',
      'fa': 'حذف مورد از تاریخچه',
      'fr': "Supprimer l'élément",
      'hi': 'इतिहास आइटम हटाएँ',
      'id': 'Hapus item riwayat',
      'it': 'Elimina voce',
      'ja': '履歴項目を削除',
      'ko': '기록 항목 삭제',
      'pt': 'Excluir item do histórico',
      'ru': 'Удалить запись',
      'tr': 'Geçmiş öğesini sil',
      'ur': 'تاریخچے کا آئٹم حذف کریں',
      'zh': '删除历史项',
    },
    'historyFreeLimit': {
      'en': 'Free shows the latest {count} successful edits. Pro and Lifetime unlock full history.',
      'ar': 'الخطة المجانية تعرض آخر {count} تعديلات ناجحة. برو ومدى الحياة يفتحان السجل كاملاً.',
      'de': 'Kostenlos zeigt die letzten {count} erfolgreichen Bearbeitungen. Pro und Lifetime schalten den vollen Verlauf frei.',
      'es': 'La versión gratis muestra las últimas {count} ediciones correctas. Pro y de por vida desbloquean todo el historial.',
      'fa': 'نسخه رایگان {count} ویرایش موفق آخر را نشان می‌دهد. پرو و مادام‌العمر تاریخچه کامل را باز می‌کنند.',
      'fr': 'La version gratuite affiche les {count} dernières modifications réussies. Pro et À vie débloquent tout l’historique.',
      'hi': 'निःशुल्क संस्करण अंतिम {count} सफल संपादन दिखाता है। प्रो और लाइफ़टाइम पूरा इतिहास खोलते हैं।',
      'id': 'Versi gratis menampilkan {count} suntingan berhasil terakhir. Pro dan Seumur Hidup membuka seluruh riwayat.',
      'it': 'La versione gratuita mostra le ultime {count} modifiche riuscite. Pro e A vita sbloccano tutta la cronologia.',
      'ja': '無料版では直近{count}件の成功した編集を表示します。Pro と永久版で全履歴を解放します。',
      'ko': '무료 버전은 최근 성공한 편집 {count}개를 표시합니다. 프로와 평생 이용권은 전체 기록을 엽니다.',
      'pt': 'O plano grátis mostra as últimas {count} edições bem-sucedidas. Pro e Vitalício liberam o histórico completo.',
      'ru': 'Бесплатная версия показывает последние {count} успешных правок. Pro и «Навсегда» открывают всю историю.',
      'tr': 'Ücretsiz sürüm son {count} başarılı düzenlemeyi gösterir. Pro ve Ömür Boyu tüm geçmişi açar.',
      'ur': 'مفت ورژن آخری {count} کامیاب ترامیم دکھاتا ہے۔ پرو اور لائف ٹائم پورا تاریخچہ کھولتے ہیں۔',
      'zh': '免费版显示最近 {count} 次成功的编辑。Pro 和永久版可解锁完整历史。',
    },
    'timelineTitle': {
      'en': 'Timeline',
      'ar': 'الخط الزمني',
      'de': 'Zeitleiste',
      'es': 'Cronología',
      'fa': 'خط زمانی',
      'fr': 'Chronologie',
      'hi': 'समयरेखा',
      'id': 'Lini Masa',
      'it': 'Cronologia',
      'ja': 'タイムライン',
      'ko': '타임라인',
      'pt': 'Linha do tempo',
      'ru': 'Хронология',
      'tr': 'Zaman Çizelgesi',
      'ur': 'ٹائم لائن',
      'zh': '时间线',
    },
    'timelineAll': {
      'en': 'All',
      'ar': 'الكل',
      'de': 'Alle',
      'es': 'Todo',
      'fa': 'همه',
      'fr': 'Tout',
      'hi': 'सभी',
      'id': 'Semua',
      'it': 'Tutti',
      'ja': 'すべて',
      'ko': '전체',
      'pt': 'Tudo',
      'ru': 'Все',
      'tr': 'Tümü',
      'ur': 'سب',
      'zh': '全部',
    },
    'timelineEmptyTitle': {
      'en': 'No activity yet',
      'ar': 'لا يوجد نشاط بعد',
      'de': 'Noch keine Aktivität',
      'es': 'Aún no hay actividad',
      'fa': 'هنوز فعالیتی نیست',
      'fr': 'Aucune activité pour le moment',
      'hi': 'अभी कोई गतिविधि नहीं',
      'id': 'Belum ada aktivitas',
      'it': 'Nessuna attività',
      'ja': 'まだアクティビティがありません',
      'ko': '아직 활동이 없습니다',
      'pt': 'Ainda sem atividade',
      'ru': 'Активности пока нет',
      'tr': 'Henüz etkinlik yok',
      'ur': 'ابھی کوئی سرگرمی نہیں',
      'zh': '还没有活动',
    },
    'timelineEmptySub': {
      'en': 'Your edits will appear here in chronological order',
      'ar': 'ستظهر تعديلاتك هنا بترتيب زمني',
      'de': 'Deine Bearbeitungen erscheinen hier chronologisch',
      'es': 'Tus ediciones aparecerán aquí en orden cronológico',
      'fa': 'ویرایش‌های شما به ترتیب زمانی اینجا نمایش داده می‌شوند',
      'fr': 'Vos modifications apparaîtront ici par ordre chronologique',
      'hi': 'आपके संपादन यहाँ समय के क्रम में दिखेंगे',
      'id': 'Suntingan Anda akan muncul di sini secara kronologis',
      'it': 'Le tue modifiche appariranno qui in ordine cronologico',
      'ja': '編集内容が時系列でここに表示されます',
      'ko': '편집 내역이 시간순으로 여기에 표시됩니다',
      'pt': 'Suas edições aparecerão aqui em ordem cronológica',
      'ru': 'Ваши правки появятся здесь в хронологическом порядке',
      'tr': 'Düzenlemeleriniz burada kronolojik sırayla görünecek',
      'ur': 'آپ کی ترامیم یہاں زمانی ترتیب میں ظاہر ہوں گی',
      'zh': '你的编辑将按时间顺序显示在这里',
    },
    'timelineToday': {
      'en': 'Today',
      'ar': 'اليوم',
      'de': 'Heute',
      'es': 'Hoy',
      'fa': 'امروز',
      'fr': "Aujourd'hui",
      'hi': 'आज',
      'id': 'Hari ini',
      'it': 'Oggi',
      'ja': '今日',
      'ko': '오늘',
      'pt': 'Hoje',
      'ru': 'Сегодня',
      'tr': 'Bugün',
      'ur': 'آج',
      'zh': '今天',
    },
    'timelineYesterday': {
      'en': 'Yesterday',
      'ar': 'أمس',
      'de': 'Gestern',
      'es': 'Ayer',
      'fa': 'دیروز',
      'fr': 'Hier',
      'hi': 'कल',
      'id': 'Kemarin',
      'it': 'Ieri',
      'ja': '昨日',
      'ko': '어제',
      'pt': 'Ontem',
      'ru': 'Вчера',
      'tr': 'Dün',
      'ur': 'کل',
      'zh': '昨天',
    },
    'timelineUnknownDate': {
      'en': 'Unknown date',
      'ar': 'تاريخ غير معروف',
      'de': 'Unbekanntes Datum',
      'es': 'Fecha desconocida',
      'fa': 'تاریخ نامشخص',
      'fr': 'Date inconnue',
      'hi': 'अज्ञात तिथि',
      'id': 'Tanggal tidak diketahui',
      'it': 'Data sconosciuta',
      'ja': '不明な日付',
      'ko': '알 수 없는 날짜',
      'pt': 'Data desconhecida',
      'ru': 'Дата неизвестна',
      'tr': 'Bilinmeyen tarih',
      'ur': 'نامعلوم تاریخ',
      'zh': '日期未知',
    },
    'recipesTitle': {
      'en': 'Recipes',
      'ar': 'الوصفات',
      'de': 'Rezepte',
      'es': 'Recetas',
      'fa': 'دستورها',
      'fr': 'Recettes',
      'hi': 'रेसिपी',
      'id': 'Resep',
      'it': 'Ricette',
      'ja': 'レシピ',
      'ko': '레시피',
      'pt': 'Receitas',
      'ru': 'Рецепты',
      'tr': 'Tarifler',
      'ur': 'ترکیبیں',
      'zh': '配方',
    },
    'recipeCleanTitle': {
      'en': 'Clean background',
      'ar': 'خلفية نظيفة',
      'de': 'Sauberer Hintergrund',
      'es': 'Fondo limpio',
      'fa': 'پس‌زمینه تمیز',
      'fr': 'Fond net',
      'hi': 'साफ़ पृष्ठभूमि',
      'id': 'Latar bersih',
      'it': 'Sfondo pulito',
      'ja': '背景を整える',
      'ko': '배경 정리',
      'pt': 'Fundo limpo',
      'ru': 'Чистый фон',
      'tr': 'Temiz arka plan',
      'ur': 'صاف پس منظر',
      'zh': '干净背景',
    },
    'recipeCleanBody': {
      'en': 'Remove the background locally, then review the transparent output.',
      'ar': 'أزل الخلفية على جهازك، ثم راجع الناتج الشفاف.',
      'de': 'Entferne den Hintergrund lokal und prüfe dann das transparente Ergebnis.',
      'es': 'Quita el fondo en tu dispositivo y revisa el resultado transparente.',
      'fa': 'پس‌زمینه را روی دستگاه حذف کنید و سپس خروجی شفاف را بررسی کنید.',
      'fr': 'Retirez le fond sur votre appareil, puis vérifiez le résultat transparent.',
      'hi': 'पृष्ठभूमि को डिवाइस पर हटाएँ, फिर पारदर्शी परिणाम की जाँच करें।',
      'id': 'Hapus latar di perangkat, lalu tinjau hasil transparannya.',
      'it': 'Rimuovi lo sfondo sul dispositivo, poi controlla il risultato trasparente.',
      'ja': '端末上で背景を削除し、透過した結果を確認します。',
      'ko': '기기에서 배경을 지운 뒤 투명한 결과를 확인하세요.',
      'pt': 'Remova o fundo no dispositivo e revise o resultado transparente.',
      'ru': 'Удалите фон на устройстве, затем проверьте прозрачный результат.',
      'tr': 'Arka planı cihazınızda kaldırın, ardından saydam sonucu inceleyin.',
      'ur': 'پس منظر اپنے ڈیوائس پر ہٹائیں، پھر شفاف نتیجہ دیکھیں۔',
      'zh': '在设备上去除背景，然后检查透明结果。',
    },
    'recipeShadowTitle': {
      'en': 'Product shadow',
      'ar': 'ظل المنتج',
      'de': 'Produktschatten',
      'es': 'Sombra del producto',
      'fa': 'سایه محصول',
      'fr': 'Ombre du produit',
      'hi': 'उत्पाद छाया',
      'id': 'Bayangan produk',
      'it': 'Ombra del prodotto',
      'ja': '商品の影',
      'ko': '제품 그림자',
      'pt': 'Sombra do produto',
      'ru': 'Тень товара',
      'tr': 'Ürün gölgesi',
      'ur': 'پروڈکٹ کا سایہ',
      'zh': '商品阴影',
    },
    'recipeShadowBody': {
      'en': 'Ground the product with a shadow derived from its own depth. Pro or Lifetime required.',
      'ar': 'ثبّت المنتج بظل مشتق من عمقه. يتطلب برو أو مدى الحياة.',
      'de': 'Verankere das Produkt mit einem aus seiner Tiefe abgeleiteten Schatten. Pro oder Lifetime erforderlich.',
      'es': 'Asienta el producto con una sombra derivada de su propia profundidad. Requiere Pro o de por vida.',
      'fa': 'محصول را با سایه‌ای برگرفته از عمق خودش روی زمین بنشانید. پرو یا مادام‌العمر لازم است.',
      'fr': 'Ancrez le produit avec une ombre tirée de sa propre profondeur. Pro ou À vie requis.',
      'hi': 'उत्पाद को उसकी गहराई से बनी छाया से ज़मीन पर टिकाएँ। प्रो या लाइफ़टाइम आवश्यक।',
      'id': 'Letakkan produk dengan bayangan dari kedalamannya sendiri. Perlu Pro atau Seumur Hidup.',
      'it': 'Ancora il prodotto con un’ombra ricavata dalla sua profondità. Richiede Pro o A vita.',
      'ja': '商品自身の奥行きから作った影で地面に置きます。Pro または永久版が必要です。',
      'ko': '제품 자체의 깊이에서 만든 그림자로 바닥에 놓습니다. 프로 또는 평생 이용권이 필요합니다.',
      'pt': 'Assente o produto com uma sombra derivada da própria profundidade. Requer Pro ou Vitalício.',
      'ru': 'Поставьте товар на поверхность с тенью, построенной по его глубине. Нужен Pro или «Навсегда».',
      'tr': 'Ürünü kendi derinliğinden türetilen bir gölgeyle zemine oturtun. Pro veya Ömür Boyu gerekir.',
      'ur': 'پروڈکٹ کو اس کی گہرائی سے بنے سائے کے ساتھ زمین پر رکھیں۔ پرو یا لائف ٹائم درکار ہے۔',
      'zh': '用根据商品自身深度生成的阴影把它放到地面上。需要 Pro 或永久版。',
    },
    'recipeExportTitle': {
      'en': 'Prepare for export',
      'ar': 'جهّز للتصدير',
      'de': 'Für den Export vorbereiten',
      'es': 'Preparar para exportar',
      'fa': 'آماده‌سازی برای خروجی',
      'fr': "Préparer l'export",
      'hi': 'निर्यात के लिए तैयार करें',
      'id': 'Siapkan untuk ekspor',
      'it': "Prepara per l'esportazione",
      'ja': '書き出しの準備',
      'ko': '내보내기 준비',
      'pt': 'Preparar para exportar',
      'ru': 'Подготовка к экспорту',
      'tr': 'Dışa aktarmaya hazırla',
      'ur': 'ایکسپورٹ کے لیے تیار کریں',
      'zh': '准备导出',
    },
    'recipeExportBody': {
      'en': 'Choose output format and size after reviewing the edit.',
      'ar': 'اختر صيغة وحجم الإخراج بعد مراجعة التعديل.',
      'de': 'Wähle Format und Größe der Ausgabe, nachdem du die Bearbeitung geprüft hast.',
      'es': 'Elige el formato y el tamaño de salida tras revisar la edición.',
      'fa': 'پس از بررسی ویرایش، قالب و اندازه خروجی را انتخاب کنید.',
      'fr': 'Choisissez le format et la taille de sortie après avoir vérifié la modification.',
      'hi': 'संपादन की जाँच के बाद आउटपुट प्रारूप और आकार चुनें।',
      'id': 'Pilih format dan ukuran keluaran setelah meninjau suntingan.',
      'it': 'Scegli formato e dimensione di output dopo aver controllato la modifica.',
      'ja': '編集結果を確認してから、出力形式とサイズを選びます。',
      'ko': '편집 결과를 확인한 뒤 출력 형식과 크기를 선택하세요.',
      'pt': 'Escolha o formato e o tamanho de saída após revisar a edição.',
      'ru': 'Выберите формат и размер вывода после проверки правки.',
      'tr': 'Düzenlemeyi inceledikten sonra çıktı biçimini ve boyutunu seçin.',
      'ur': 'ترمیم کا جائزہ لینے کے بعد آؤٹ پٹ فارمیٹ اور سائز منتخب کریں۔',
      'zh': '检查编辑结果后选择输出格式和尺寸。',
    },
    'presetsTitle': {
      'en': 'Editor Presets',
      'ar': 'إعدادات المحرر المسبقة',
      'de': 'Editor-Voreinstellungen',
      'es': 'Ajustes predefinidos',
      'fa': 'پیش‌تنظیم‌های ویرایشگر',
      'fr': "Préréglages de l'éditeur",
      'hi': 'एडिटर प्रीसेट',
      'id': 'Preset Editor',
      'it': 'Preimpostazioni editor',
      'ja': 'エディタのプリセット',
      'ko': '편집기 프리셋',
      'pt': 'Predefinições do editor',
      'ru': 'Пресеты редактора',
      'tr': 'Düzenleyici Ön Ayarları',
      'ur': 'ایڈیٹر پریسیٹس',
      'zh': '编辑器预设',
    },
    'presetsEmptyTitle': {
      'en': 'No presets yet',
      'ar': 'لا توجد إعدادات محفوظة بعد',
      'de': 'Noch keine Voreinstellungen',
      'es': 'Aún no hay ajustes',
      'fa': 'هنوز پیش‌تنظیمی نیست',
      'fr': 'Aucun préréglage',
      'hi': 'अभी कोई प्रीसेट नहीं',
      'id': 'Belum ada preset',
      'it': 'Nessuna preimpostazione',
      'ja': 'プリセットはまだありません',
      'ko': '아직 프리셋이 없습니다',
      'pt': 'Ainda sem predefinições',
      'ru': 'Пресетов пока нет',
      'tr': 'Henüz ön ayar yok',
      'ur': 'ابھی کوئی پریسیٹ نہیں',
      'zh': '还没有预设',
    },
    'presetsEmptySub': {
      'en': 'Save your favourite combinations of operations',
      'ar': 'احفظ توليفاتك المفضلة من العمليات',
      'de': 'Speichere deine liebsten Kombinationen von Vorgängen',
      'es': 'Guarda tus combinaciones de operaciones favoritas',
      'fa': 'ترکیب‌های موردعلاقه خود از عملیات را ذخیره کنید',
      'fr': 'Enregistrez vos combinaisons d’opérations préférées',
      'hi': 'अपने पसंदीदा संचालन संयोजन सहेजें',
      'id': 'Simpan kombinasi operasi favorit Anda',
      'it': 'Salva le tue combinazioni di operazioni preferite',
      'ja': 'よく使う操作の組み合わせを保存できます',
      'ko': '자주 쓰는 작업 조합을 저장하세요',
      'pt': 'Salve suas combinações de operações favoritas',
      'ru': 'Сохраняйте любимые сочетания операций',
      'tr': 'En sevdiğiniz işlem kombinasyonlarını kaydedin',
      'ur': 'اپنے پسندیدہ آپریشنز کے امتزاج محفوظ کریں',
      'zh': '保存你常用的操作组合',
    },
    'presetsNew': {
      'en': 'New Preset',
      'ar': 'إعداد مسبق جديد',
      'de': 'Neue Voreinstellung',
      'es': 'Nuevo ajuste',
      'fa': 'پیش‌تنظیم جدید',
      'fr': 'Nouveau préréglage',
      'hi': 'नया प्रीसेट',
      'id': 'Preset Baru',
      'it': 'Nuova preimpostazione',
      'ja': '新しいプリセット',
      'ko': '새 프리셋',
      'pt': 'Nova predefinição',
      'ru': 'Новый пресет',
      'tr': 'Yeni Ön Ayar',
      'ur': 'نیا پریسیٹ',
      'zh': '新建预设',
    },
    'presetsNameHint': {
      'en': 'Preset name',
      'ar': 'اسم الإعداد المسبق',
      'de': 'Name der Voreinstellung',
      'es': 'Nombre del ajuste',
      'fa': 'نام پیش‌تنظیم',
      'fr': 'Nom du préréglage',
      'hi': 'प्रीसेट का नाम',
      'id': 'Nama preset',
      'it': 'Nome della preimpostazione',
      'ja': 'プリセット名',
      'ko': '프리셋 이름',
      'pt': 'Nome da predefinição',
      'ru': 'Название пресета',
      'tr': 'Ön ayar adı',
      'ur': 'پریسیٹ کا نام',
      'zh': '预设名称',
    },
    'presetsCount': {
      'en': '{count} operations',
      'ar': '{count} عملية',
      'de': '{count} Vorgänge',
      'es': '{count} operaciones',
      'fa': '{count} عملیات',
      'fr': '{count} opérations',
      'hi': '{count} संचालन',
      'id': '{count} operasi',
      'it': '{count} operazioni',
      'ja': '{count}個の操作',
      'ko': '작업 {count}개',
      'pt': '{count} operações',
      'ru': 'Операций: {count}',
      'tr': '{count} işlem',
      'ur': '{count} آپریشنز',
      'zh': '{count} 个操作',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'historyFreeLimit': {
      'count': {'type': 'int'},
    },
    'presetsCount': {
      'count': {'type': 'int'},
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
