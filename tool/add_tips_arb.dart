import 'dart:convert';
import 'dart:io';

/// Strings for the Tips & Tricks walkthrough.
///
/// The tip list is a `const` data table with an `id` per entry, so - like the
/// roadmap and the Smart Analysis suggestions - the wording is resolved by id
/// in the UI layer rather than baked into the data. The English in the table
/// stays as the fallback.
///
/// `models` tip body changed: it used to say "Get LaMa and Real-ESRGAN". LaMa
/// was retired from the app entirely (MI-GAN is the single inpaint path now),
/// so the tip was advertising a model that is no longer downloadable. It now
/// names the packs as they actually exist.
void main() {
  const keys = <String, Map<String, String>>{
    'tipsTitle': {
      'en': 'Tips & Tricks',
      'ar': 'نصائح وحيل',
      'de': 'Tipps & Tricks',
      'es': 'Consejos y trucos',
      'fa': 'نکته‌ها و ترفندها',
      'fr': 'Astuces',
      'hi': 'टिप्स और ट्रिक्स',
      'id': 'Tips & Trik',
      'it': 'Consigli e trucchi',
      'ja': 'ヒントとコツ',
      'ko': '팁과 요령',
      'pt': 'Dicas e truques',
      'ru': 'Советы и приёмы',
      'tr': 'İpuçları',
      'ur': 'نصائح و ترکیبیں',
      'zh': '技巧与提示',
    },
    'tipsGetStarted': {
      'en': 'Get Started',
      'ar': 'ابدأ الآن',
      'de': 'Loslegen',
      'es': 'Empezar',
      'fa': 'شروع کنید',
      'fr': 'Commencer',
      'hi': 'शुरू करें',
      'id': 'Mulai',
      'it': 'Inizia',
      'ja': 'はじめる',
      'ko': '시작하기',
      'pt': 'Começar',
      'ru': 'Начать',
      'tr': 'Başla',
      'ur': 'شروع کریں',
      'zh': '开始体验',
    },
    'tipsChatTitle': {
      'en': 'Chat with your image',
      'ar': 'تحدّث مع صورتك',
      'de': 'Chatte mit deinem Bild',
      'es': 'Habla con tu imagen',
      'fa': 'با تصویر خود گفت‌وگو کنید',
      'fr': 'Discutez avec votre image',
      'hi': 'अपनी छवि से बात करें',
      'id': 'Mengobrol dengan gambar Anda',
      'it': 'Parla con la tua immagine',
      'ja': '画像と会話できます',
      'ko': '이미지와 대화하세요',
      'pt': 'Converse com sua imagem',
      'ru': 'Общайтесь с изображением',
      'tr': 'Görselinizle konuşun',
      'ur': 'اپنی تصویر سے بات کریں',
      'zh': '和你的图片对话',
    },
    'tipsChatBody': {
      'en': 'Type "remove background" or "add shadow" and the AI does the rest.',
      'ar': 'اكتب «أزل الخلفية» أو «أضف ظلاً» والذكاء الاصطناعي يفعل الباقي.',
      'de': 'Tippe „Hintergrund entfernen“ oder „Schatten hinzufügen“ — den Rest erledigt die KI.',
      'es': 'Escribe «quitar el fondo» o «añadir sombra» y la IA hace el resto.',
      'fa': 'بنویسید «حذف پس‌زمینه» یا «افزودن سایه» و بقیه را هوش مصنوعی انجام می‌دهد.',
      'fr': 'Tapez « supprimer le fond » ou « ajouter une ombre » : l’IA fait le reste.',
      'hi': '"बैकग्राउंड हटाएँ" या "छाया जोड़ें" लिखें, बाकी AI कर देगा।',
      'id': 'Ketik "hapus latar" atau "tambah bayangan" dan AI mengerjakan sisanya.',
      'it': 'Scrivi «rimuovi sfondo» o «aggiungi ombra» e l’IA fa il resto.',
      'ja': '「背景を削除」「影を追加」と入力するだけで、あとは AI が行います。',
      'ko': '"배경 제거" 또는 "그림자 추가"를 입력하면 AI가 나머지를 처리합니다.',
      'pt': 'Digite «remover o fundo» ou «adicionar sombra» e a IA faz o resto.',
      'ru': 'Введите «удалить фон» или «добавить тень» — остальное сделает ИИ.',
      'tr': '"arka planı kaldır" veya "gölge ekle" yazın, gerisini yapay zekâ yapar.',
      'ur': '"پس منظر ہٹائیں" یا "سایہ شامل کریں" لکھیں، باقی اے آئی کر دے گا۔',
      'zh': '输入"移除背景"或"添加阴影"，剩下的交给 AI。',
    },
    'tipsAnalysisTitle': {
      'en': 'Let AI suggest improvements',
      'ar': 'دع الذكاء الاصطناعي يقترح تحسينات',
      'de': 'Lass dir Verbesserungen vorschlagen',
      'es': 'Deja que la IA sugiera mejoras',
      'fa': 'بگذارید هوش مصنوعی بهبود پیشنهاد دهد',
      'fr': 'Laissez l’IA suggérer des améliorations',
      'hi': 'AI को सुधार सुझाने दें',
      'id': 'Biarkan AI menyarankan perbaikan',
      'it': 'Lascia che l’IA suggerisca miglioramenti',
      'ja': 'AI に改善案を提案させましょう',
      'ko': 'AI가 개선안을 제안하게 하세요',
      'pt': 'Deixe a IA sugerir melhorias',
      'ru': 'Позвольте ИИ предложить улучшения',
      'tr': 'Yapay zekâ iyileştirme önersin',
      'ur': 'اے آئی کو بہتری تجویز کرنے دیں',
      'zh': '让 AI 给出改进建议',
    },
    'tipsAnalysisBody': {
      'en': 'Upload an image and it is analyzed automatically with up to 5 suggestions.',
      'ar': 'ارفع صورة ليُحلَّل تلقائياً حتى 5 اقتراحات.',
      'de': 'Lade ein Bild hoch — es wird automatisch mit bis zu 5 Vorschlägen analysiert.',
      'es': 'Sube una imagen y se analiza automáticamente con hasta 5 sugerencias.',
      'fa': 'تصویری بارگذاری کنید تا به‌طور خودکار با حداکثر ۵ پیشنهاد تحلیل شود.',
      'fr': 'Importez une image : elle est analysée automatiquement avec jusqu’à 5 suggestions.',
      'hi': 'छवि अपलोड करें, इसे 5 सुझावों तक के साथ स्वतः विश्लेषित किया जाएगा।',
      'id': 'Unggah gambar dan gambar dianalisis otomatis dengan hingga 5 saran.',
      'it': 'Carica un’immagine: viene analizzata automaticamente con fino a 5 suggerimenti.',
      'ja': '画像をアップロードすると、最大5件の提案つきで自動分析されます。',
      'ko': '이미지를 업로드하면 최대 5개의 제안과 함께 자동 분석됩니다.',
      'pt': 'Envie uma imagem e ela é analisada automaticamente com até 5 sugestões.',
      'ru': 'Загрузите изображение — оно автоматически проанализируется с подсказками до 5.',
      'tr': 'Bir görsel yükleyin; 5 öneriye kadar otomatik analiz edilir.',
      'ur': 'تصویر اپ لوڈ کریں، اسے خودکار طور پر 5 تجاویز تک کے ساتھ تجزیہ کیا جائے گا۔',
      'zh': '上传图片，自动分析并给出最多 5 条建议。',
    },
    'tipsVoiceTitle': {
      'en': 'Use voice commands',
      'ar': 'استخدم الأوامر الصوتية',
      'de': 'Nutze Sprachbefehle',
      'es': 'Usa comandos de voz',
      'fa': 'از دستورهای صوتی استفاده کنید',
      'fr': 'Utilisez les commandes vocales',
      'hi': 'वॉइस कमांड का उपयोग करें',
      'id': 'Gunakan perintah suara',
      'it': 'Usa i comandi vocali',
      'ja': '音声コマンドを使えます',
      'ko': '음성 명령을 사용하세요',
      'pt': 'Use comandos de voz',
      'ru': 'Используйте голосовые команды',
      'tr': 'Sesli komutları kullanın',
      'ur': 'صوتی احکامات استعمال کریں',
      'zh': '使用语音指令',
    },
    'tipsVoiceBody': {
      'en': 'Tap the mic and speak your command in 17 languages.',
      'ar': 'اضغط الميكروفون وتحدّث بأمرك بـ 17 لغة.',
      'de': 'Tippe auf das Mikrofon und sprich deinen Befehl in 17 Sprachen.',
      'es': 'Toca el micrófono y di tu comando en 17 idiomas.',
      'fa': 'روی میکروفون بزنید و دستور خود را به ۱۷ زبان بگویید.',
      'fr': 'Touchez le micro et dictez votre commande en 17 langues.',
      'hi': 'माइक पर टैप करें और 17 भाषाओं में अपना आदेश बोलें।',
      'id': 'Ketuk mikrofon dan ucapkan perintah dalam 17 bahasa.',
      'it': 'Tocca il microfono e pronuncia il comando in 17 lingue.',
      'ja': 'マイクをタップして、17 言語で指示を話してください。',
      'ko': '마이크를 누르고 17개 언어로 명령을 말하세요.',
      'pt': 'Toque no microfone e diga o comando em 17 idiomas.',
      'ru': 'Нажмите на микрофон и произнесите команду на 17 языках.',
      'tr': 'Mikrofona dokunun ve komutunuzu 17 dilde söyleyin.',
      'ur': 'مائیک پر ٹیپ کریں اور اپنا حکم 17 زبانوں میں بولیں۔',
      'zh': '点按麦克风，用 17 种语言说出指令。',
    },
    'tipsBatchTitle': {
      'en': 'Process 100 images at once',
      'ar': 'عالج 100 صورة دفعة واحدة',
      'de': 'Bearbeite 100 Bilder auf einmal',
      'es': 'Procesa 100 imágenes a la vez',
      'fa': '۱۰۰ تصویر را یک‌جا پردازش کنید',
      'fr': 'Traitez 100 images à la fois',
      'hi': 'एक बार में 100 छवियाँ प्रोसेस करें',
      'id': 'Proses 100 gambar sekaligus',
      'it': 'Elabora 100 immagini alla volta',
      'ja': '100 枚の画像を一度に処理',
      'ko': '한 번에 100장의 이미지 처리',
      'pt': 'Processe 100 imagens de uma vez',
      'ru': 'Обрабатывайте 100 изображений за раз',
      'tr': 'Tek seferde 100 görsel işleyin',
      'ur': 'ایک وقت میں 100 تصاویر پر کارروائی کریں',
      'zh': '一次处理 100 张图片',
    },
    'tipsBatchBody': {
      'en': 'Process many images in one go with automatic background removal.',
      'ar': 'عالج صوراً كثيرة دفعة واحدة مع إزالة خلفية تلقائية.',
      'de': 'Bearbeite viele Bilder auf einmal mit automatischer Hintergrundentfernung.',
      'es': 'Procesa muchas imágenes de una vez con eliminación de fondo automática.',
      'fa': 'تصاویر زیادی را یک‌جا با حذف خودکار پس‌زمینه پردازش کنید.',
      'fr': 'Traitez de nombreuses images d’un coup avec suppression automatique du fond.',
      'hi': 'स्वचालित बैकग्राउंड हटाने के साथ एक बार में कई छवियाँ प्रोसेस करें।',
      'id': 'Proses banyak gambar sekaligus dengan penghapusan latar otomatis.',
      'it': 'Elabora molte immagini insieme con rimozione automatica dello sfondo.',
      'ja': '自動背景除去で、多くの画像をまとめて処理できます。',
      'ko': '자동 배경 제거로 여러 이미지를 한 번에 처리하세요.',
      'pt': 'Processe muitas imagens de uma vez com remoção automática de fundo.',
      'ru': 'Обрабатывайте много изображений сразу с автоудалением фона.',
      'tr': 'Otomatik arka plan kaldırma ile çok sayıda görseli tek seferde işleyin.',
      'ur': 'خودکار پس منظر ہٹانے کے ساتھ بہت سی تصاویر ایک ساتھ پر کارروائی کریں۔',
      'zh': '自动移除背景，一次处理多张图片。',
    },
    'tipsBrandTitle': {
      'en': 'Save your brand',
      'ar': 'احفظ هويتك التجارية',
      'de': 'Speichere deine Marke',
      'es': 'Guarda tu marca',
      'fa': 'برند خود را ذخیره کنید',
      'fr': 'Enregistrez votre marque',
      'hi': 'अपना ब्रांड सहेजें',
      'id': 'Simpan merek Anda',
      'it': 'Salva il tuo marchio',
      'ja': 'ブランドを保存できます',
      'ko': '브랜드를 저장하세요',
      'pt': 'Guarde sua marca',
      'ru': 'Сохраните свой бренд',
      'tr': 'Markanızı kaydedin',
      'ur': 'اپنا برانڈ محفوظ کریں',
      'zh': '保存你的品牌',
    },
    'tipsBrandBody': {
      'en': 'Apply your logo, colors, and fonts to every export.',
      'ar': 'طبّق شعارك وألوانك وخطوطك على كل تصدير.',
      'de': 'Wende Logo, Farben und Schriften auf jeden Export an.',
      'es': 'Aplica tu logo, colores y fuentes a cada exportación.',
      'fa': 'لوگو، رنگ‌ها و فونت خود را روی هر خروجی اعمال کنید.',
      'fr': 'Appliquez votre logo, vos couleurs et vos polices à chaque export.',
      'hi': 'अपना लोगो, रंग और फ़ॉन्ट हर निर्यात पर लागू करें।',
      'id': 'Terapkan logo, warna, dan font Anda ke setiap ekspor.',
      'it': 'Applica logo, colori e font a ogni esportazione.',
      'ja': 'ロゴ・色・フォントを書き出しごとに適用します。',
      'ko': '로고, 색상, 글꼴을 모든 내보내기에 적용하세요.',
      'pt': 'Aplique seu logo, cores e fontes a cada exportação.',
      'ru': 'Применяйте логотип, цвета и шрифты к каждому экспорту.',
      'tr': 'Logonuzu, renklerinizi ve yazı tiplerinizi her dışa aktarıma uygulayın.',
      'ur': 'اپنا لوگو، رنگ اور فونٹ ہر ایکسپورٹ پر لاگو کریں۔',
      'zh': '把标志、颜色和字体应用到每次导出。',
    },
    'tipsComplianceTitle': {
      'en': 'Check marketplace compliance',
      'ar': 'تحقّق من توافق المتاجر',
      'de': 'Prüfe die Marktplatz-Konformität',
      'es': 'Comprueba el cumplimiento para marketplaces',
      'fa': 'انطباق با بازارها را بررسی کنید',
      'fr': 'Vérifiez la conformité marketplace',
      'hi': 'मार्केटप्लेस अनुपालन जाँचें',
      'id': 'Periksa kepatuhan marketplace',
      'it': 'Verifica la conformità ai marketplace',
      'ja': 'マーケットプレイス要件を確認',
      'ko': '마켓플레이스 규정 준수 확인',
      'pt': 'Verifique a conformidade com marketplaces',
      'ru': 'Проверяйте соответствие требованиям маркетплейсов',
      'tr': 'Pazar yeri uyumluluğunu denetleyin',
      'ur': 'مارکیٹ پلیس کی تعمیل جانچیں',
      'zh': '检查电商平台要求',
    },
    'tipsComplianceBody': {
      'en': 'Review your image against Amazon, Etsy, and Shopify requirements.',
      'ar': 'راجع صورتك مقابل متطلبات Amazon وEtsy وShopify.',
      'de': 'Prüfe dein Bild gegen die Anforderungen von Amazon, Etsy und Shopify.',
      'es': 'Revisa tu imagen frente a los requisitos de Amazon, Etsy y Shopify.',
      'fa': 'تصویر خود را با الزامات Amazon، Etsy و Shopify بسنجید.',
      'fr': 'Vérifiez votre image au regard des exigences d’Amazon, Etsy et Shopify.',
      'hi': 'अपनी छवि को Amazon, Etsy और Shopify की आवश्यकताओं पर जाँचें।',
      'id': 'Tinjau gambar Anda terhadap persyaratan Amazon, Etsy, dan Shopify.',
      'it': 'Verifica la tua immagine rispetto ai requisiti di Amazon, Etsy e Shopify.',
      'ja': 'Amazon・Etsy・Shopify の要件と画像を照らし合わせます。',
      'ko': '이미지를 Amazon, Etsy, Shopify 요구사항과 대조하세요.',
      'pt': 'Revise sua imagem frente aos requisitos de Amazon, Etsy e Shopify.',
      'ru': 'Сверьте изображение с требованиями Amazon, Etsy и Shopify.',
      'tr': 'Görselinizi Amazon, Etsy ve Shopify gereksinimlerine göre denetleyin.',
      'ur': 'اپنی تصویر کو Amazon، Etsy اور Shopify کی شرائط پر جانچیں۔',
      'zh': '对照 Amazon、Etsy 和 Shopify 的要求检查图片。',
    },
    'tipsModelsTitle': {
      'en': 'Download AI models',
      'ar': 'نزّل نماذج الذكاء الاصطناعي',
      'de': 'KI-Modelle herunterladen',
      'es': 'Descarga modelos de IA',
      'fa': 'مدل‌های هوش مصنوعی را دانلود کنید',
      'fr': 'Téléchargez les modèles d’IA',
      'hi': 'AI मॉडल डाउनलोड करें',
      'id': 'Unduh model AI',
      'it': 'Scarica i modelli IA',
      'ja': 'AI モデルをダウンロード',
      'ko': 'AI 모델 다운로드',
      'pt': 'Baixe os modelos de IA',
      'ru': 'Загрузите ИИ-модели',
      'tr': 'Yapay zekâ modellerini indirin',
      'ur': 'اے آئی ماڈلز ڈاؤن لوڈ کریں',
      'zh': '下载 AI 模型',
    },
    'tipsModelsBody': {
      'en': 'Install the packs you need, from background removal to text recognition.',
      'ar': 'ثبّت الحزم التي تحتاجها، من إزالة الخلفية إلى التعرف على النصوص.',
      'de': 'Installiere die Pakete, die du brauchst — von Hintergrundentfernung bis Texterkennung.',
      'es': 'Instala los paquetes que necesites, desde quitar el fondo hasta reconocer texto.',
      'fa': 'بسته‌های موردنیاز را نصب کنید، از حذف پس‌زمینه تا تشخیص متن.',
      'fr': 'Installez les packs dont vous avez besoin, de la suppression du fond à la reconnaissance de texte.',
      'hi': 'ज़रूरत के पैक इंस्टॉल करें, बैकग्राउंड हटाने से लेकर टेक्स्ट पहचान तक।',
      'id': 'Pasang paket yang Anda butuhkan, dari hapus latar hingga pengenalan teks.',
      'it': 'Installa i pacchetti che ti servono, dalla rimozione dello sfondo al riconoscimento del testo.',
      'ja': '背景除去から文字認識まで、必要なパックをインストールできます。',
      'ko': '배경 제거부터 텍스트 인식까지 필요한 팩을 설치하세요.',
      'pt': 'Instale os pacotes que precisar, de remoção de fundo a reconhecimento de texto.',
      'ru': 'Устанавливайте нужные пакеты — от удаления фона до распознавания текста.',
      'tr': 'Arka plan kaldırmadan metin tanımaya kadar ihtiyacınız olan paketleri kurun.',
      'ur': 'پس منظر ہٹانے سے متن کی شناخت تک ضروری پیک انسٹال کریں۔',
      'zh': '安装你需要的模型包，从移除背景到文字识别。',
    },
    'tipsPrivacyTitle': {
      'en': 'Your photos stay private',
      'ar': 'صورك تبقى خاصة',
      'de': 'Deine Fotos bleiben privat',
      'es': 'Tus fotos se quedan privadas',
      'fa': 'تصاویر شما خصوصی می‌مانند',
      'fr': 'Vos photos restent privées',
      'hi': 'आपकी तस्वीरें निजी रहती हैं',
      'id': 'Foto Anda tetap privat',
      'it': 'Le tue foto restano private',
      'ja': '写真は非公開のままです',
      'ko': '사진은 비공개로 유지됩니다',
      'pt': 'Suas fotos ficam privadas',
      'ru': 'Ваши фото остаются приватными',
      'tr': 'Fotoğraflarınız gizli kalır',
      'ur': 'آپ کی تصاویر نجی رہتی ہیں',
      'zh': '你的照片保持私密',
    },
    'tipsPrivacyBody': {
      'en': 'All processing happens on your device. Nothing is uploaded.',
      'ar': 'كل المعالجة تحدث على جهازك. لا شيء يُرفع.',
      'de': 'Die gesamte Verarbeitung läuft auf deinem Gerät. Nichts wird hochgeladen.',
      'es': 'Todo el procesamiento ocurre en tu dispositivo. Nada se sube.',
      'fa': 'همه پردازش روی دستگاه شما انجام می‌شود. چیزی بارگذاری نمی‌شود.',
      'fr': 'Tout le traitement se fait sur votre appareil. Rien n’est envoyé.',
      'hi': 'सारी प्रोसेसिंग आपके डिवाइस पर होती है। कुछ भी अपलोड नहीं होता।',
      'id': 'Semua pemrosesan terjadi di perangkat Anda. Tidak ada yang diunggah.',
      'it': 'Tutta l’elaborazione avviene sul tuo dispositivo. Niente viene caricato.',
      'ja': '処理はすべて端末上で行われます。アップロードはありません。',
      'ko': '모든 처리는 기기에서 이루어집니다. 아무것도 업로드되지 않습니다.',
      'pt': 'Todo o processamento acontece no seu dispositivo. Nada é enviado.',
      'ru': 'Вся обработка идёт на вашем устройстве. Ничего не загружается.',
      'tr': 'Tüm işleme cihazınızda yapılır. Hiçbir şey yüklenmez.',
      'ur': 'تمام پروسیسنگ آپ کے ڈیوائس پر ہوتی ہے۔ کچھ اپ لوڈ نہیں ہوتا۔',
      'zh': '所有处理都在你的设备上完成，不会上传任何内容。',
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
