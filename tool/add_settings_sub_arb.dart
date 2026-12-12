import 'dart:convert';
import 'dart:io';

/// Strings for the brand screen, the review checklist, analytics and the roadmap.
///
/// The roadmap needed the same treatment as the Smart Analysis suggestions: its
/// titles and descriptions live in `FeatureRoadmapService`, which has no
/// BuildContext. Rather than push `AppLocalizations` into a static const list of
/// data, the screen looks the wording up by `id` and falls back to the service's
/// English when an id is unknown - so adding a roadmap entry still works before
/// its translation lands, and a typo shows the English rather than a blank row.
///
/// `brandTitle`, `brandLogo`, `brandFont`, `brandTagline` and `brandWatermark`
/// already existed and were unused: the brand screen had been written with
/// literals beside a set of translations nobody wired up. They are used now
/// instead of being duplicated under new names.
void main() {
  const keys = <String, Map<String, String>>{
    // ── Brand ──
    'brandPrimaryColor': {
      'en': 'Primary Color',
      'ar': 'اللون الأساسي',
      'de': 'Primärfarbe',
      'es': 'Color primario',
      'fa': 'رنگ اصلی',
      'fr': 'Couleur principale',
      'hi': 'प्राथमिक रंग',
      'id': 'Warna Utama',
      'it': 'Colore primario',
      'ja': 'メインカラー',
      'ko': '기본 색상',
      'pt': 'Cor principal',
      'ru': 'Основной цвет',
      'tr': 'Ana Renk',
      'ur': 'بنیادی رنگ',
      'zh': '主色',
    },
    'brandSecondaryColor': {
      'en': 'Secondary Color',
      'ar': 'اللون الثانوي',
      'de': 'Sekundärfarbe',
      'es': 'Color secundario',
      'fa': 'رنگ ثانویه',
      'fr': 'Couleur secondaire',
      'hi': 'द्वितीयक रंग',
      'id': 'Warna Sekunder',
      'it': 'Colore secondario',
      'ja': 'サブカラー',
      'ko': '보조 색상',
      'pt': 'Cor secundária',
      'ru': 'Дополнительный цвет',
      'tr': 'İkincil Renk',
      'ur': 'ثانوی رنگ',
      'zh': '辅色',
    },
    'brandSaved': {
      'en': 'Brand saved',
      'ar': 'تم حفظ الهوية',
      'de': 'Marke gespeichert',
      'es': 'Marca guardada',
      'fa': 'برند ذخیره شد',
      'fr': 'Marque enregistrée',
      'hi': 'ब्रांड सहेजा गया',
      'id': 'Merek disimpan',
      'it': 'Marchio salvato',
      'ja': 'ブランドを保存しました',
      'ko': '브랜드를 저장했습니다',
      'pt': 'Marca salva',
      'ru': 'Бренд сохранён',
      'tr': 'Marka kaydedildi',
      'ur': 'برانڈ محفوظ ہو گیا',
      'zh': '品牌已保存',
    },
    'brandUpload': {
      'en': 'Upload',
      'ar': 'رفع',
      'de': 'Hochladen',
      'es': 'Subir',
      'fa': 'بارگذاری',
      'fr': 'Importer',
      'hi': 'अपलोड करें',
      'id': 'Unggah',
      'it': 'Carica',
      'ja': 'アップロード',
      'ko': '업로드',
      'pt': 'Enviar',
      'ru': 'Загрузить',
      'tr': 'Yükle',
      'ur': 'اپ لوڈ کریں',
      'zh': '上传',
    },
    // ── Review checklist ──
    'complianceReviewTitle': {
      'en': 'Review Checklist',
      'ar': 'قائمة المراجعة',
      'de': 'Prüfliste',
      'es': 'Lista de revisión',
      'fa': 'چک‌لیست بازبینی',
      'fr': 'Liste de vérification',
      'hi': 'समीक्षा सूची',
      'id': 'Daftar Periksa',
      'it': 'Lista di controllo',
      'ja': '確認チェックリスト',
      'ko': '검토 체크리스트',
      'pt': 'Lista de verificação',
      'ru': 'Контрольный список',
      'tr': 'İnceleme Listesi',
      'ur': 'جائزہ فہرست',
      'zh': '检查清单',
    },
    'complianceGuidelinesOnly': {
      'en': 'Guidelines only — not legal certification',
      'ar': 'إرشادات فقط — ليست شهادة قانونية',
      'de': 'Nur Richtlinien — keine rechtliche Zertifizierung',
      'es': 'Solo orientación: no es una certificación legal',
      'fa': 'فقط راهنما — نه گواهی حقوقی',
      'fr': 'Indications seulement — pas une certification juridique',
      'hi': 'केवल दिशानिर्देश — कानूनी प्रमाणन नहीं',
      'id': 'Hanya panduan — bukan sertifikasi hukum',
      'it': 'Solo linee guida: non è una certificazione legale',
      'ja': 'ガイドラインのみ — 法的認証ではありません',
      'ko': '안내일 뿐 — 법적 인증이 아닙니다',
      'pt': 'Apenas orientações — não é certificação legal',
      'ru': 'Только рекомендации — не юридическая сертификация',
      'tr': 'Yalnızca yönergeler — hukuki sertifika değildir',
      'ur': 'صرف رہنمائی — قانونی تصدیق نہیں',
      'zh': '仅供参考 — 并非法律认证',
    },
    'complianceReviewBeforeUse': {
      'en': 'Review before commercial use',
      'ar': 'راجع قبل الاستخدام التجاري',
      'de': 'Vor kommerzieller Nutzung prüfen',
      'es': 'Revisa antes del uso comercial',
      'fa': 'پیش از استفاده تجاری بازبینی کنید',
      'fr': 'À vérifier avant tout usage commercial',
      'hi': 'व्यावसायिक उपयोग से पहले जाँचें',
      'id': 'Tinjau sebelum penggunaan komersial',
      'it': 'Verifica prima dell’uso commerciale',
      'ja': '商用利用の前に確認してください',
      'ko': '상업적 사용 전에 검토하세요',
      'pt': 'Revise antes do uso comercial',
      'ru': 'Проверьте перед коммерческим использованием',
      'tr': 'Ticari kullanımdan önce inceleyin',
      'ur': 'تجارتی استعمال سے پہلے جائزہ لیں',
      'zh': '商业使用前请检查',
    },
    'complianceItemOwnership': {
      'en': 'Confirm you own or may edit the source image.',
      'ar': 'تأكّد أنك تملك الصورة الأصلية أو يحق لك تعديلها.',
      'de': 'Bestätige, dass du das Ausgangsbild besitzt oder bearbeiten darfst.',
      'es': 'Confirma que eres dueño de la imagen original o puedes editarla.',
      'fa': 'تأیید کنید که مالک تصویر اصلی هستید یا اجازه ویرایش آن را دارید.',
      'fr': 'Confirmez que vous possédez l’image source ou que vous pouvez la modifier.',
      'hi': 'पुष्टि करें कि मूल छवि आपकी है या आप उसे संपादित कर सकते हैं।',
      'id': 'Pastikan Anda memiliki gambar asli atau berhak menyuntingnya.',
      'it': 'Conferma di possedere l’immagine originale o di poterla modificare.',
      'ja': '元画像を所有しているか、編集する権利があることを確認してください。',
      'ko': '원본 이미지를 소유했거나 편집할 권한이 있는지 확인하세요.',
      'pt': 'Confirme que você é dono da imagem original ou pode editá-la.',
      'ru': 'Подтвердите, что изображение принадлежит вам или вы вправе его изменять.',
      'tr': 'Kaynak görsele sahip olduğunuzu veya düzenleme hakkınız olduğunu doğrulayın.',
      'ur': 'تصدیق کریں کہ اصل تصویر آپ کی ہے یا آپ اس میں ترمیم کر سکتے ہیں۔',
      'zh': '确认你拥有原图或有权编辑它。',
    },
    'complianceItemEdges': {
      'en': 'Review edges, text, logos, and generated shadows.',
      'ar': 'راجع الحواف والنصوص والشعارات والظلال المولّدة.',
      'de': 'Prüfe Kanten, Text, Logos und erzeugte Schatten.',
      'es': 'Revisa bordes, texto, logotipos y sombras generadas.',
      'fa': 'لبه‌ها، متن، لوگوها و سایه‌های تولیدشده را بررسی کنید.',
      'fr': 'Vérifiez les bords, le texte, les logos et les ombres générées.',
      'hi': 'किनारों, टेक्स्ट, लोगो और बनाई गई छाया की जाँच करें।',
      'id': 'Periksa tepi, teks, logo, dan bayangan yang dihasilkan.',
      'it': 'Controlla bordi, testo, loghi e ombre generate.',
      'ja': '輪郭、文字、ロゴ、生成された影を確認してください。',
      'ko': '가장자리, 텍스트, 로고, 생성된 그림자를 확인하세요.',
      'pt': 'Revise bordas, texto, logotipos e sombras geradas.',
      'ru': 'Проверьте края, текст, логотипы и созданные тени.',
      'tr': 'Kenarları, metni, logoları ve oluşturulan gölgeleri inceleyin.',
      'ur': 'کنارے، متن، لوگو اور بنائے گئے سائے کا جائزہ لیں۔',
      'zh': '检查边缘、文字、标志和生成的阴影。',
    },
    'complianceItemLicence': {
      'en': 'Confirm the selected model and output are permitted for your use.',
      'ar': 'تأكّد أن النموذج المختار والناتج مسموح باستخدامهما لديك.',
      'de': 'Bestätige, dass Modell und Ergebnis für deine Nutzung zulässig sind.',
      'es': 'Confirma que el modelo y el resultado están permitidos para tu uso.',
      'fa': 'تأیید کنید که مدل انتخاب‌شده و خروجی برای استفاده شما مجاز است.',
      'fr': 'Confirmez que le modèle choisi et le résultat sont autorisés pour votre usage.',
      'hi': 'पुष्टि करें कि चुना गया मॉडल और आउटपुट आपके उपयोग के लिए अनुमत हैं।',
      'id': 'Pastikan model yang dipilih dan hasilnya diizinkan untuk penggunaan Anda.',
      'it': 'Conferma che il modello scelto e il risultato siano consentiti per il tuo uso.',
      'ja': '選択したモデルと出力が利用目的に許容されていることを確認してください。',
      'ko': '선택한 모델과 결과물이 사용 목적에 허용되는지 확인하세요.',
      'pt': 'Confirme que o modelo escolhido e o resultado são permitidos para o seu uso.',
      'ru': 'Подтвердите, что выбранная модель и результат допустимы для вашего использования.',
      'tr': 'Seçilen modelin ve çıktının kullanımınıza uygun olduğunu doğrulayın.',
      'ur': 'تصدیق کریں کہ منتخب ماڈل اور نتیجہ آپ کے استعمال کے لیے جائز ہیں۔',
      'zh': '确认所选模型和输出在你的使用范围内被允许。',
    },
    'complianceDisclaimer': {
      'en': 'This checklist is guidance, not legal advice. The app does not certify rights, licenses, or regulatory compliance.',
      'ar': 'هذه القائمة إرشادية وليست استشارة قانونية. لا يمنح التطبيق أي شهادة بالحقوق أو التراخيص أو الامتثال التنظيمي.',
      'de': 'Diese Prüfliste ist eine Orientierung, keine Rechtsberatung. Die App bescheinigt keine Rechte, Lizenzen oder behördliche Konformität.',
      'es': 'Esta lista es orientativa y no constituye asesoramiento legal. La app no certifica derechos, licencias ni cumplimiento normativo.',
      'fa': 'این چک‌لیست راهنماست و مشاوره حقوقی نیست. برنامه هیچ گواهی‌ای برای حقوق، مجوزها یا انطباق مقرراتی صادر نمی‌کند.',
      'fr': 'Cette liste est indicative et ne constitue pas un conseil juridique. L’application ne certifie ni droits, ni licences, ni conformité réglementaire.',
      'hi': 'यह सूची मार्गदर्शन है, कानूनी सलाह नहीं। ऐप अधिकारों, लाइसेंस या नियामक अनुपालन का प्रमाणन नहीं करता।',
      'id': 'Daftar ini hanya panduan, bukan nasihat hukum. Aplikasi tidak mensertifikasi hak, lisensi, atau kepatuhan regulasi.',
      'it': 'Questa lista è indicativa e non è consulenza legale. L’app non certifica diritti, licenze o conformità normativa.',
      'ja': 'このチェックリストは指針であり、法的助言ではありません。権利・ライセンス・規制遵守を認証するものではありません。',
      'ko': '이 체크리스트는 안내이며 법률 자문이 아닙니다. 권리, 라이선스, 규제 준수를 인증하지 않습니다.',
      'pt': 'Esta lista é orientativa e não é aconselhamento jurídico. O app não certifica direitos, licenças ou conformidade regulatória.',
      'ru': 'Этот список носит рекомендательный характер и не является юридической консультацией. Приложение не подтверждает права, лицензии или соответствие требованиям.',
      'tr': 'Bu liste yol göstericidir, hukuki tavsiye değildir. Uygulama hakları, lisansları veya mevzuata uygunluğu belgelemez.',
      'ur': 'یہ فہرست رہنمائی ہے، قانونی مشورہ نہیں۔ ایپ حقوق، لائسنس یا ضابطوں کی تعمیل کی تصدیق نہیں کرتی۔',
      'zh': '本清单仅供参考，不构成法律意见。应用不认证权利、许可或法规合规性。',
    },
    // ── Analytics ──
    'analyticsTitle': {
      'en': 'Analytics',
      'ar': 'الإحصاءات',
      'de': 'Statistiken',
      'es': 'Estadísticas',
      'fa': 'آمار',
      'fr': 'Statistiques',
      'hi': 'आँकड़े',
      'id': 'Statistik',
      'it': 'Statistiche',
      'ja': '統計',
      'ko': '통계',
      'pt': 'Estatísticas',
      'ru': 'Статистика',
      'tr': 'İstatistikler',
      'ur': 'اعداد و شمار',
      'zh': '统计',
    },
    'analyticsTotalEvents': {
      'en': 'Total events',
      'ar': 'إجمالي الأحداث',
      'de': 'Ereignisse gesamt',
      'es': 'Eventos totales',
      'fa': 'کل رویدادها',
      'fr': 'Événements au total',
      'hi': 'कुल घटनाएँ',
      'id': 'Total peristiwa',
      'it': 'Eventi totali',
      'ja': '総イベント数',
      'ko': '전체 이벤트',
      'pt': 'Total de eventos',
      'ru': 'Всего событий',
      'tr': 'Toplam olay',
      'ur': 'کل واقعات',
      'zh': '事件总数',
    },
    'analyticsEventTypes': {
      'en': 'Event types',
      'ar': 'أنواع الأحداث',
      'de': 'Ereignistypen',
      'es': 'Tipos de evento',
      'fa': 'انواع رویداد',
      'fr': 'Types d’événement',
      'hi': 'घटना प्रकार',
      'id': 'Jenis peristiwa',
      'it': 'Tipi di evento',
      'ja': 'イベントの種類',
      'ko': '이벤트 유형',
      'pt': 'Tipos de evento',
      'ru': 'Типы событий',
      'tr': 'Olay türleri',
      'ur': 'واقعات کی اقسام',
      'zh': '事件类型',
    },
    'analyticsTopEvents': {
      'en': 'Top events',
      'ar': 'الأحداث الأكثر',
      'de': 'Häufigste Ereignisse',
      'es': 'Eventos principales',
      'fa': 'رویدادهای برتر',
      'fr': 'Événements principaux',
      'hi': 'शीर्ष घटनाएँ',
      'id': 'Peristiwa teratas',
      'it': 'Eventi principali',
      'ja': '上位イベント',
      'ko': '상위 이벤트',
      'pt': 'Principais eventos',
      'ru': 'Частые события',
      'tr': 'En sık olaylar',
      'ur': 'اہم واقعات',
      'zh': '高频事件',
    },
    'analyticsEmptyTitle': {
      'en': 'No events yet',
      'ar': 'لا توجد أحداث بعد',
      'de': 'Noch keine Ereignisse',
      'es': 'Aún no hay eventos',
      'fa': 'هنوز رویدادی نیست',
      'fr': 'Aucun événement',
      'hi': 'अभी कोई घटना नहीं',
      'id': 'Belum ada peristiwa',
      'it': 'Nessun evento',
      'ja': 'イベントはまだありません',
      'ko': '아직 이벤트가 없습니다',
      'pt': 'Ainda sem eventos',
      'ru': 'Событий пока нет',
      'tr': 'Henüz olay yok',
      'ur': 'ابھی کوئی واقعہ نہیں',
      'zh': '还没有事件',
    },
    'analyticsEmptySub': {
      'en': 'Usage statistics will appear here',
      'ar': 'ستظهر إحصاءات الاستخدام هنا',
      'de': 'Nutzungsstatistiken erscheinen hier',
      'es': 'Las estadísticas de uso aparecerán aquí',
      'fa': 'آمار استفاده اینجا نمایش داده می‌شود',
      'fr': 'Les statistiques d’usage apparaîtront ici',
      'hi': 'उपयोग के आँकड़े यहाँ दिखेंगे',
      'id': 'Statistik penggunaan akan muncul di sini',
      'it': 'Le statistiche d’uso appariranno qui',
      'ja': '使用状況の統計がここに表示されます',
      'ko': '사용 통계가 여기에 표시됩니다',
      'pt': 'As estatísticas de uso aparecerão aqui',
      'ru': 'Здесь появится статистика использования',
      'tr': 'Kullanım istatistikleri burada görünecek',
      'ur': 'استعمال کے اعداد و شمار یہاں ظاہر ہوں گے',
      'zh': '使用统计将显示在这里',
    },
    // ── Roadmap ──
    'roadmapTitle': {
      'en': 'Product Roadmap',
      'ar': 'خطة المنتج',
      'de': 'Produkt-Roadmap',
      'es': 'Hoja de ruta del producto',
      'fa': 'نقشه راه محصول',
      'fr': 'Feuille de route produit',
      'hi': 'उत्पाद रोडमैप',
      'id': 'Peta Jalan Produk',
      'it': 'Roadmap del prodotto',
      'ja': '製品ロードマップ',
      'ko': '제품 로드맵',
      'pt': 'Roteiro do produto',
      'ru': 'План развития',
      'tr': 'Ürün Yol Haritası',
      'ur': 'پروڈکٹ روڈ میپ',
      'zh': '产品路线图',
    },
    'roadmapComingSoon': {
      'en': 'Coming Soon',
      'ar': 'قريباً',
      'de': 'Demnächst',
      'es': 'Próximamente',
      'fa': 'به‌زودی',
      'fr': 'Bientôt disponible',
      'hi': 'जल्द आ रहा है',
      'id': 'Segera Hadir',
      'it': 'In arrivo',
      'ja': '近日公開',
      'ko': '곧 제공 예정',
      'pt': 'Em breve',
      'ru': 'Скоро',
      'tr': 'Yakında',
      'ur': 'جلد آ رہا ہے',
      'zh': '即将推出',
    },
    'roadmapComingSoonSub': {
      'en': 'Features we are working on for future releases',
      'ar': 'ميزات نعمل عليها لإصدارات قادمة',
      'de': 'Funktionen, an denen wir für kommende Versionen arbeiten',
      'es': 'Funciones en las que trabajamos para futuras versiones',
      'fa': 'ویژگی‌هایی که برای نسخه‌های بعدی روی آن‌ها کار می‌کنیم',
      'fr': 'Fonctionnalités en préparation pour de futures versions',
      'hi': 'आने वाले संस्करणों के लिए जिन पर हम काम कर रहे हैं',
      'id': 'Fitur yang sedang kami kerjakan untuk rilis mendatang',
      'it': 'Funzioni su cui stiamo lavorando per le prossime versioni',
      'ja': '今後のリリースに向けて開発中の機能',
      'ko': '다음 릴리스를 위해 준비 중인 기능',
      'pt': 'Recursos em desenvolvimento para versões futuras',
      'ru': 'Функции, над которыми мы работаем для будущих версий',
      'tr': 'Gelecek sürümler için üzerinde çalıştığımız özellikler',
      'ur': 'وہ خصوصیات جن پر ہم آئندہ ریلیز کے لیے کام کر رہے ہیں',
      'zh': '我们正在为后续版本开发的功能',
    },
    'roadmapPhase': {
      'en': 'Phase {count}',
      'ar': 'المرحلة {count}',
      'de': 'Phase {count}',
      'es': 'Fase {count}',
      'fa': 'مرحله {count}',
      'fr': 'Phase {count}',
      'hi': 'चरण {count}',
      'id': 'Fase {count}',
      'it': 'Fase {count}',
      'ja': 'フェーズ{count}',
      'ko': '{count}단계',
      'pt': 'Fase {count}',
      'ru': 'Этап {count}',
      'tr': 'Aşama {count}',
      'ur': 'مرحلہ {count}',
      'zh': '第 {count} 阶段',
    },
    'roadmapPlanned': {
      'en': 'Planned',
      'ar': 'مخطط',
      'de': 'Geplant',
      'es': 'Planeado',
      'fa': 'برنامه‌ریزی‌شده',
      'fr': 'Prévu',
      'hi': 'नियोजित',
      'id': 'Direncanakan',
      'it': 'Pianificato',
      'ja': '予定',
      'ko': '예정',
      'pt': 'Planejado',
      'ru': 'Запланировано',
      'tr': 'Planlandı',
      'ur': 'منصوبہ بند',
      'zh': '计划中',
    },
    'roadmapVirtualModelsTitle': {
      'en': 'AI Virtual Models',
      'ar': 'عارضون افتراضيون',
      'de': 'KI-Models',
      'es': 'Modelos virtuales con IA',
      'fa': 'مدل‌های مجازی هوش مصنوعی',
      'fr': 'Mannequins virtuels par IA',
      'hi': 'AI वर्चुअल मॉडल',
      'id': 'Model Virtual AI',
      'it': 'Modelli virtuali IA',
      'ja': 'AI バーチャルモデル',
      'ko': 'AI 가상 모델',
      'pt': 'Modelos virtuais com IA',
      'ru': 'ИИ-модели',
      'tr': 'Yapay Zekâ Sanal Modeller',
      'ur': 'اے آئی ورچوئل ماڈلز',
      'zh': 'AI 虚拟模特',
    },
    'roadmapVirtualModelsBody': {
      'en': 'Replace mannequin with AI-generated human model',
      'ar': 'استبدل المانيكان بجسم بشري مولّد',
      'de': 'Ersetze die Schaufensterpuppe durch ein KI-generiertes Modell',
      'es': 'Sustituye el maniquí por un modelo humano generado',
      'fa': 'مانکن را با مدل انسانی تولیدشده جایگزین کنید',
      'fr': 'Remplacez le mannequin par un modèle humain généré',
      'hi': 'मैनेक्विन को AI-निर्मित मानव मॉडल से बदलें',
      'id': 'Ganti manekin dengan model manusia hasil AI',
      'it': 'Sostituisci il manichino con un modello umano generato',
      'ja': 'マネキンを AI 生成の人物モデルに置き換えます',
      'ko': '마네킹을 AI로 생성한 사람 모델로 교체합니다',
      'pt': 'Substitua o manequim por um modelo humano gerado',
      'ru': 'Замените манекен сгенерированной моделью человека',
      'tr': 'Mankenin yerine yapay zekâ ile üretilmiş insan modeli koyun',
      'ur': 'مینیکن کو اے آئی سے بنائے گئے انسانی ماڈل سے بدلیں',
      'zh': '用人像生成模型替换假人模特',
    },
    'roadmapImageToVideoTitle': {
      'en': 'Image to Video',
      'ar': 'من صورة إلى فيديو',
      'de': 'Bild zu Video',
      'es': 'Imagen a vídeo',
      'fa': 'تصویر به ویدیو',
      'fr': 'Image en vidéo',
      'hi': 'छवि से वीडियो',
      'id': 'Gambar ke Video',
      'it': 'Immagine in video',
      'ja': '画像から動画',
      'ko': '이미지를 동영상으로',
      'pt': 'Imagem para vídeo',
      'ru': 'Изображение в видео',
      'tr': 'Görselden Video',
      'ur': 'تصویر سے ویڈیو',
      'zh': '图片转视频',
    },
    'roadmapImageToVideoBody': {
      'en': 'Turn a product photo into a short video',
      'ar': 'حوّل صورة المنتج إلى فيديو قصير',
      'de': 'Mach aus einem Produktfoto ein kurzes Video',
      'es': 'Convierte una foto de producto en un vídeo corto',
      'fa': 'عکس محصول را به ویدیویی کوتاه تبدیل کنید',
      'fr': 'Transformez une photo produit en courte vidéo',
      'hi': 'उत्पाद फ़ोटो को छोटे वीडियो में बदलें',
      'id': 'Ubah foto produk menjadi video pendek',
      'it': 'Trasforma una foto prodotto in un breve video',
      'ja': '商品写真を短い動画にします',
      'ko': '제품 사진을 짧은 동영상으로 만듭니다',
      'pt': 'Transforme uma foto de produto em vídeo curto',
      'ru': 'Превратите фото товара в короткое видео',
      'tr': 'Ürün fotoğrafını kısa videoya dönüştürün',
      'ur': 'پروڈکٹ تصویر کو مختصر ویڈیو میں بدلیں',
      'zh': '把商品照片变成短视频',
    },
    'roadmapColorChangeTitle': {
      'en': 'Product Color Change',
      'ar': 'تغيير لون المنتج',
      'de': 'Produktfarbe ändern',
      'es': 'Cambiar el color del producto',
      'fa': 'تغییر رنگ محصول',
      'fr': 'Changer la couleur du produit',
      'hi': 'उत्पाद का रंग बदलें',
      'id': 'Ubah Warna Produk',
      'it': 'Cambia il colore del prodotto',
      'ja': '商品の色を変更',
      'ko': '제품 색상 변경',
      'pt': 'Alterar a cor do produto',
      'ru': 'Смена цвета товара',
      'tr': 'Ürün Rengini Değiştir',
      'ur': 'پروڈکٹ کا رنگ بدلیں',
      'zh': '更换商品颜色',
    },
    'roadmapColorChangeBody': {
      'en': 'Change product colors without re-shooting',
      'ar': 'غيّر ألوان المنتج دون إعادة التصوير',
      'de': 'Ändere Produktfarben, ohne neu zu fotografieren',
      'es': 'Cambia los colores del producto sin volver a fotografiar',
      'fa': 'رنگ محصول را بدون عکاسی دوباره تغییر دهید',
      'fr': 'Changez les couleurs du produit sans re-photographier',
      'hi': 'बिना दोबारा फ़ोटो खींचे उत्पाद का रंग बदलें',
      'id': 'Ubah warna produk tanpa memotret ulang',
      'it': 'Cambia i colori del prodotto senza rifare le foto',
      'ja': '撮り直さずに商品の色を変更できます',
      'ko': '다시 촬영하지 않고 제품 색상을 바꿉니다',
      'pt': 'Mude as cores do produto sem fotografar de novo',
      'ru': 'Меняйте цвета товара без пересъёмки',
      'tr': 'Yeniden çekim yapmadan ürün renklerini değiştirin',
      'ur': 'دوبارہ تصویر لیے بغیر پروڈکٹ کے رنگ بدلیں',
      'zh': '无需重新拍摄即可更换商品颜色',
    },
    'roadmapLifestyleTitle': {
      'en': 'Lifestyle Scenes',
      'ar': 'مشاهد حياتية',
      'de': 'Lifestyle-Szenen',
      'es': 'Escenas de estilo de vida',
      'fa': 'صحنه‌های سبک زندگی',
      'fr': 'Scènes de vie',
      'hi': 'लाइफ़स्टाइल दृश्य',
      'id': 'Adegan Gaya Hidup',
      'it': 'Scene lifestyle',
      'ja': 'ライフスタイルシーン',
      'ko': '라이프스타일 장면',
      'pt': 'Cenas de estilo de vida',
      'ru': 'Сцены образа жизни',
      'tr': 'Yaşam Tarzı Sahneleri',
      'ur': 'لائف اسٹائل مناظر',
      'zh': '生活场景',
    },
    'roadmapLifestyleBody': {
      'en': 'Place the product on a wooden table, marble and more',
      'ar': 'ضع المنتج على طاولة خشبية أو رخام وغير ذلك',
      'de': 'Platziere das Produkt auf Holz, Marmor und mehr',
      'es': 'Coloca el producto sobre madera, mármol y más',
      'fa': 'محصول را روی چوب، سنگ مرمر و بیشتر قرار دهید',
      'fr': 'Placez le produit sur du bois, du marbre et plus',
      'hi': 'उत्पाद को लकड़ी, संगमरमर और अन्य सतहों पर रखें',
      'id': 'Letakkan produk di kayu, marmer, dan lainnya',
      'it': 'Colloca il prodotto su legno, marmo e altro',
      'ja': '商品を木材や大理石などの上に置けます',
      'ko': '제품을 나무, 대리석 등 위에 배치합니다',
      'pt': 'Coloque o produto em madeira, mármore e mais',
      'ru': 'Размещайте товар на дереве, мраморе и другом фоне',
      'tr': 'Ürünü ahşap, mermer ve daha fazlasının üzerine yerleştirin',
      'ur': 'پروڈکٹ کو لکڑی، سنگ مرمر وغیرہ پر رکھیں',
      'zh': '把商品放在木桌、大理石等材质上',
    },
    'roadmapAbTestingTitle': {
      'en': 'A/B Testing',
      'ar': 'اختبار أ/ب',
      'de': 'A/B-Tests',
      'es': 'Pruebas A/B',
      'fa': 'آزمون A/B',
      'fr': 'Tests A/B',
      'hi': 'A/B परीक्षण',
      'id': 'Pengujian A/B',
      'it': 'Test A/B',
      'ja': 'A/B テスト',
      'ko': 'A/B 테스트',
      'pt': 'Testes A/B',
      'ru': 'A/B-тестирование',
      'tr': 'A/B Testi',
      'ur': 'اے/بی ٹیسٹنگ',
      'zh': 'A/B 测试',
    },
    'roadmapAbTestingBody': {
      'en': 'Compare two images to find the better one',
      'ar': 'قارن صورتين لمعرفة الأفضل',
      'de': 'Vergleiche zwei Bilder und finde das bessere',
      'es': 'Compara dos imágenes y elige la mejor',
      'fa': 'دو تصویر را مقایسه کنید تا بهتر را بیابید',
      'fr': 'Comparez deux images pour trouver la meilleure',
      'hi': 'दो छवियों की तुलना करके बेहतर चुनें',
      'id': 'Bandingkan dua gambar untuk memilih yang lebih baik',
      'it': 'Confronta due immagini per trovare la migliore',
      'ja': '2枚の画像を比べて良い方を選びます',
      'ko': '두 이미지를 비교해 더 나은 쪽을 고릅니다',
      'pt': 'Compare duas imagens para escolher a melhor',
      'ru': 'Сравните два изображения и выберите лучшее',
      'tr': 'İki görseli karşılaştırıp daha iyisini bulun',
      'ur': 'دو تصاویر موازنہ کر کے بہتر منتخب کریں',
      'zh': '对比两张图片，挑出更好的那张',
    },
    'roadmapCompetitorTitle': {
      'en': 'Competitor Analysis',
      'ar': 'تحليل المنافسين',
      'de': 'Wettbewerbsanalyse',
      'es': 'Análisis de la competencia',
      'fa': 'تحلیل رقبا',
      'fr': 'Analyse concurrentielle',
      'hi': 'प्रतिस्पर्धी विश्लेषण',
      'id': 'Analisis Pesaing',
      'it': 'Analisi dei concorrenti',
      'ja': '競合分析',
      'ko': '경쟁사 분석',
      'pt': 'Análise da concorrência',
      'ru': 'Анализ конкурентов',
      'tr': 'Rakip Analizi',
      'ur': 'حریفوں کا تجزیہ',
      'zh': '竞品分析',
    },
    'roadmapCompetitorBody': {
      'en': 'See how your images compare to competitors',
      'ar': 'اعرف كيف تُقارن صورك بصور المنافسين',
      'de': 'Sieh, wie deine Bilder im Vergleich zu Wettbewerbern stehen',
      'es': 'Descubre cómo se comparan tus imágenes con la competencia',
      'fa': 'ببینید تصاویر شما در مقایسه با رقبا چگونه است',
      'fr': 'Voyez comment vos images se comparent à la concurrence',
      'hi': 'देखें आपकी छवियाँ प्रतिस्पर्धियों से कैसी हैं',
      'id': 'Lihat bagaimana gambar Anda dibanding pesaing',
      'it': 'Scopri come le tue immagini si confrontano con i concorrenti',
      'ja': 'あなたの画像を競合と比較できます',
      'ko': '내 이미지를 경쟁사와 비교해 보세요',
      'pt': 'Veja como suas imagens se comparam à concorrência',
      'ru': 'Сравните свои изображения с конкурентами',
      'tr': 'Görsellerinizin rakiplerle nasıl kıyaslandığını görün',
      'ur': 'دیکھیں آپ کی تصاویر حریفوں سے کیسی ہیں',
      'zh': '看看你的图片与竞品的差距',
    },
    'roadmap3dTitle': {
      'en': '3D Product Visualization',
      'ar': 'عرض ثلاثي الأبعاد للمنتج',
      'de': '3D-Produktvisualisierung',
      'es': 'Visualización 3D del producto',
      'fa': 'نمایش سه‌بعدی محصول',
      'fr': 'Visualisation 3D du produit',
      'hi': '3D उत्पाद दृश्य',
      'id': 'Visualisasi Produk 3D',
      'it': 'Visualizzazione 3D del prodotto',
      'ja': '商品の3D表示',
      'ko': '3D 제품 시각화',
      'pt': 'Visualização 3D do produto',
      'ru': '3D-визуализация товара',
      'tr': '3D Ürün Görselleştirme',
      'ur': 'تھری ڈی پروڈکٹ نمائش',
      'zh': '3D 商品展示',
    },
    'roadmap3dBody': {
      'en': 'Convert a photo into a 3D model',
      'ar': 'حوّل صورة إلى نموذج ثلاثي الأبعاد',
      'de': 'Wandle ein Foto in ein 3D-Modell um',
      'es': 'Convierte una foto en un modelo 3D',
      'fa': 'یک عکس را به مدل سه‌بعدی تبدیل کنید',
      'fr': 'Convertissez une photo en modèle 3D',
      'hi': 'फ़ोटो को 3D मॉडल में बदलें',
      'id': 'Ubah foto menjadi model 3D',
      'it': 'Converti una foto in un modello 3D',
      'ja': '写真を3Dモデルに変換します',
      'ko': '사진을 3D 모델로 변환합니다',
      'pt': 'Converta uma foto em modelo 3D',
      'ru': 'Преобразуйте фото в 3D-модель',
      'tr': 'Bir fotoğrafı 3D modele dönüştürün',
      'ur': 'تصویر کو تھری ڈی ماڈل میں بدلیں',
      'zh': '把照片转成 3D 模型',
    },
    'roadmapArTitle': {
      'en': 'AR Preview',
      'ar': 'معاينة بالواقع المعزز',
      'de': 'AR-Vorschau',
      'es': 'Vista previa AR',
      'fa': 'پیش‌نمایش واقعیت افزوده',
      'fr': 'Aperçu en RA',
      'hi': 'AR पूर्वावलोकन',
      'id': 'Pratinjau AR',
      'it': 'Anteprima AR',
      'ja': 'AR プレビュー',
      'ko': 'AR 미리보기',
      'pt': 'Prévia em RA',
      'ru': 'AR-просмотр',
      'tr': 'AR Önizleme',
      'ur': 'اے آر پیش نظارہ',
      'zh': 'AR 预览',
    },
    'roadmapArBody': {
      'en': 'Preview the product in a real space',
      'ar': 'عاين المنتج في مساحة حقيقية',
      'de': 'Zeige das Produkt in einem echten Raum',
      'es': 'Previsualiza el producto en un espacio real',
      'fa': 'محصول را در فضای واقعی ببینید',
      'fr': 'Prévisualisez le produit dans un espace réel',
      'hi': 'उत्पाद को वास्तविक स्थान में देखें',
      'id': 'Pratinjau produk di ruang nyata',
      'it': 'Anteprima il prodotto in uno spazio reale',
      'ja': '実際の空間で商品を確認できます',
      'ko': '실제 공간에서 제품을 미리 보세요',
      'pt': 'Pré-visualize o produto em um espaço real',
      'ru': 'Посмотрите товар в реальном пространстве',
      'tr': 'Ürünü gerçek bir mekânda önizleyin',
      'ur': 'پروڈکٹ کو حقیقی جگہ میں دیکھیں',
      'zh': '在真实空间里预览商品',
    },
    'roadmapB2bTitle': {
      'en': 'B2B API',
      'ar': 'واجهة برمجية للأعمال',
      'de': 'B2B-API',
      'es': 'API para empresas',
      'fa': 'API کسب‌وکار',
      'fr': 'API B2B',
      'hi': 'B2B API',
      'id': 'API B2B',
      'it': 'API B2B',
      'ja': 'B2B API',
      'ko': 'B2B API',
      'pt': 'API B2B',
      'ru': 'B2B API',
      'tr': 'B2B API',
      'ur': 'بی ٹو بی اے پی آئی',
      'zh': 'B2B API',
    },
    'roadmapB2bBody': {
      'en': 'Connect with Shopify or WooCommerce',
      'ar': 'اتصل بـ Shopify أو WooCommerce',
      'de': 'Verbinde dich mit Shopify oder WooCommerce',
      'es': 'Conéctate con Shopify o WooCommerce',
      'fa': 'به Shopify یا WooCommerce متصل شوید',
      'fr': 'Connectez-vous à Shopify ou WooCommerce',
      'hi': 'Shopify या WooCommerce से जुड़ें',
      'id': 'Terhubung dengan Shopify atau WooCommerce',
      'it': 'Collegati a Shopify o WooCommerce',
      'ja': 'Shopify や WooCommerce と連携します',
      'ko': 'Shopify 또는 WooCommerce와 연결합니다',
      'pt': 'Conecte-se ao Shopify ou WooCommerce',
      'ru': 'Подключение к Shopify или WooCommerce',
      'tr': 'Shopify veya WooCommerce ile bağlanın',
      'ur': 'شاپیفائی یا ووکامرس سے جڑیں',
      'zh': '连接 Shopify 或 WooCommerce',
    },
    'roadmapCloudTitle': {
      'en': 'Cloud Sync',
      'ar': 'مزامنة سحابية',
      'de': 'Cloud-Sync',
      'es': 'Sincronización en la nube',
      'fa': 'همگام‌سازی ابری',
      'fr': 'Synchro cloud',
      'hi': 'क्लाउड सिंक',
      'id': 'Sinkronisasi Cloud',
      'it': 'Sincronizzazione cloud',
      'ja': 'クラウド同期',
      'ko': '클라우드 동기화',
      'pt': 'Sincronização na nuvem',
      'ru': 'Облачная синхронизация',
      'tr': 'Bulut Eşitleme',
      'ur': 'کلاؤڈ ہم آہنگی',
      'zh': '云端同步',
    },
    'roadmapCloudBody': {
      'en': 'Sync between your devices',
      'ar': 'زامن بين أجهزتك',
      'de': 'Zwischen deinen Geräten synchronisieren',
      'es': 'Sincroniza entre tus dispositivos',
      'fa': 'بین دستگاه‌های خود همگام‌سازی کنید',
      'fr': 'Synchronisez entre vos appareils',
      'hi': 'अपने डिवाइस के बीच सिंक करें',
      'id': 'Sinkronkan antar perangkat Anda',
      'it': 'Sincronizza tra i tuoi dispositivi',
      'ja': '複数の端末間で同期します',
      'ko': '여러 기기 간에 동기화합니다',
      'pt': 'Sincronize entre seus dispositivos',
      'ru': 'Синхронизация между устройствами',
      'tr': 'Cihazlarınız arasında eşitleyin',
      'ur': 'اپنے ڈیوائسز کے درمیان ہم آہنگ کریں',
      'zh': '在你的设备之间同步',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'roadmapPhase': {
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
