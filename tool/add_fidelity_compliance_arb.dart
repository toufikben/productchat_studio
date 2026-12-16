import 'dart:convert';
import 'dart:io';

/// Wording for the fidelity and compliance findings.
///
/// Both services used to return finished English sentences. They now return a
/// code plus the numbers behind the finding, and these are the sentences.
///
/// The numbers travel as data on purpose: "Product fills 62%. Amazon requires
/// 85%+" has two numbers in an order that differs by language, and a
/// pre-formatted string cannot be reordered.
void main() {
  const keys = <String, Map<String, String>>{
    // ── Fidelity deviations ──
    'fidelityColor': {
      'en': 'Colour shifted by {percent}%',
      'ar': 'تغيّر اللون بنسبة {percent}%',
      'de': 'Farbe um {percent}% verschoben',
      'es': 'El color cambió un {percent}%',
      'fa': 'رنگ {percent}% تغییر کرده است',
      'fr': 'Couleur décalée de {percent} %',
      'hi': 'रंग {percent}% बदला',
      'id': 'Warna bergeser {percent}%',
      'it': 'Colore variato del {percent}%',
      'ja': '色が {percent}% 変化しました',
      'ko': '색상이 {percent}% 변했습니다',
      'pt': 'A cor mudou {percent}%',
      'ru': 'Цвет изменился на {percent}%',
      'tr': 'Renk %{percent} kaydı',
      'ur': 'رنگ {percent}% بدل گیا',
      'zh': '颜色变化了 {percent}%',
    },
    'fidelitySilhouette': {
      'en': 'Product outline changed by {percent}%',
      'ar': 'تغيّر محيط المنتج بنسبة {percent}%',
      'de': 'Produktumriss um {percent}% verändert',
      'es': 'El contorno del producto cambió un {percent}%',
      'fa': 'خط دور محصول {percent}% تغییر کرده است',
      'fr': 'Contour du produit modifié de {percent} %',
      'hi': 'उत्पाद की रूपरेखा {percent}% बदली',
      'id': 'Garis luar produk berubah {percent}%',
      'it': 'Contorno del prodotto variato del {percent}%',
      'ja': '商品の輪郭が {percent}% 変化しました',
      'ko': '제품 윤곽이 {percent}% 변했습니다',
      'pt': 'O contorno do produto mudou {percent}%',
      'ru': 'Контур товара изменился на {percent}%',
      'tr': 'Ürün dış hattı %{percent} değişti',
      'ur': 'پروڈکٹ کا خاکہ {percent}% بدلا',
      'zh': '商品轮廓变化了 {percent}%',
    },
    'fidelityAspect': {
      'en': 'Product proportions changed by {percent}%',
      'ar': 'تغيّرت أبعاد المنتج بنسبة {percent}%',
      'de': 'Produktproportionen um {percent}% verändert',
      'es': 'Las proporciones del producto cambiaron un {percent}%',
      'fa': 'تناسب محصول {percent}% تغییر کرده است',
      'fr': 'Proportions du produit modifiées de {percent} %',
      'hi': 'उत्पाद का अनुपात {percent}% बदला',
      'id': 'Proporsi produk berubah {percent}%',
      'it': 'Proporzioni del prodotto variate del {percent}%',
      'ja': '商品の比率が {percent}% 変化しました',
      'ko': '제품 비율이 {percent}% 변했습니다',
      'pt': 'As proporções do produto mudaram {percent}%',
      'ru': 'Пропорции товара изменились на {percent}%',
      'tr': 'Ürün oranları %{percent} değişti',
      'ur': 'پروڈکٹ کے تناسب {percent}% بدلے',
      'zh': '商品比例变化了 {percent}%',
    },
    'fidelityEdges': {
      'en': 'Edge detail changed by {percent}%',
      'ar': 'تغيّرت تفاصيل الحواف بنسبة {percent}%',
      'de': 'Kantendetails um {percent}% verändert',
      'es': 'El detalle de los bordes cambió un {percent}%',
      'fa': 'جزئیات لبه‌ها {percent}% تغییر کرده است',
      'fr': 'Détail des bords modifié de {percent} %',
      'hi': 'किनारों का विवरण {percent}% बदला',
      'id': 'Detail tepi berubah {percent}%',
      'it': 'Dettaglio dei bordi variato del {percent}%',
      'ja': '輪郭のディテールが {percent}% 変化しました',
      'ko': '가장자리 세부가 {percent}% 변했습니다',
      'pt': 'O detalhe das bordas mudou {percent}%',
      'ru': 'Детализация краёв изменилась на {percent}%',
      'tr': 'Kenar ayrıntısı %{percent} değişti',
      'ur': 'کناروں کی تفصیل {percent}% بدلی',
      'zh': '边缘细节变化了 {percent}%',
    },
    'fidelityLighting': {
      'en': 'Lighting shifted by {percent}%',
      'ar': 'تغيّرت الإضاءة بنسبة {percent}%',
      'de': 'Beleuchtung um {percent}% verschoben',
      'es': 'La iluminación cambió un {percent}%',
      'fa': 'نورپردازی {percent}% تغییر کرده است',
      'fr': 'Éclairage décalé de {percent} %',
      'hi': 'प्रकाश {percent}% बदला',
      'id': 'Pencahayaan bergeser {percent}%',
      'it': 'Illuminazione variata del {percent}%',
      'ja': 'ライティングが {percent}% 変化しました',
      'ko': '조명이 {percent}% 변했습니다',
      'pt': 'A iluminação mudou {percent}%',
      'ru': 'Освещение изменилось на {percent}%',
      'tr': 'Aydınlatma %{percent} kaydı',
      'ur': 'روشنی {percent}% بدلی',
      'zh': '光照变化了 {percent}%',
    },
    'fidelityDecode': {
      'en': 'The edited image could not be read back.',
      'ar': 'تعذّرت قراءة الصورة المعدّلة.',
      'de': 'Das bearbeitete Bild konnte nicht gelesen werden.',
      'es': 'No se pudo leer la imagen editada.',
      'fa': 'تصویر ویرایش‌شده خوانده نشد.',
      'fr': 'L’image modifiée n’a pas pu être relue.',
      'hi': 'संपादित छवि पढ़ी नहीं जा सकी।',
      'id': 'Gambar hasil suntingan tidak dapat dibaca.',
      'it': 'Impossibile rileggere l’immagine modificata.',
      'ja': '編集後の画像を読み込めませんでした。',
      'ko': '편집된 이미지를 읽을 수 없습니다.',
      'pt': 'Não foi possível ler a imagem editada.',
      'ru': 'Не удалось прочитать изменённое изображение.',
      'tr': 'Düzenlenen görsel okunamadı.',
      'ur': 'ترمیم شدہ تصویر پڑھی نہیں جا سکی۔',
      'zh': '无法读取编辑后的图片。',
    },
    'fidelityFailed': {
      'en': 'The product check could not run.',
      'ar': 'تعذّر إجراء فحص المنتج.',
      'de': 'Die Produktprüfung konnte nicht laufen.',
      'es': 'No se pudo ejecutar la comprobación del producto.',
      'fa': 'بررسی محصول انجام نشد.',
      'fr': 'La vérification du produit n’a pas pu s’exécuter.',
      'hi': 'उत्पाद जाँच नहीं चल सकी।',
      'id': 'Pemeriksaan produk tidak dapat dijalankan.',
      'it': 'Impossibile eseguire il controllo del prodotto.',
      'ja': '商品チェックを実行できませんでした。',
      'ko': '제품 확인을 실행할 수 없습니다.',
      'pt': 'Não foi possível executar a verificação do produto.',
      'ru': 'Не удалось выполнить проверку товара.',
      'tr': 'Ürün denetimi çalıştırılamadı.',
      'ur': 'پروڈکٹ کی جانچ نہیں چل سکی۔',
      'zh': '无法执行商品检查。',
    },
    'fidelityOk': {
      'en': 'The product looks unchanged.',
      'ar': 'المنتج يبدو كما هو.',
      'de': 'Das Produkt sieht unverändert aus.',
      'es': 'El producto parece intacto.',
      'fa': 'محصول بدون تغییر به نظر می‌رسد.',
      'fr': 'Le produit semble inchangé.',
      'hi': 'उत्पाद अपरिवर्तित दिखता है।',
      'id': 'Produk tampak tidak berubah.',
      'it': 'Il prodotto sembra invariato.',
      'ja': '商品は変わっていないようです。',
      'ko': '제품이 그대로인 것으로 보입니다.',
      'pt': 'O produto parece inalterado.',
      'ru': 'Товар выглядит неизменным.',
      'tr': 'Ürün değişmemiş görünüyor.',
      'ur': 'پروڈکٹ ویسا ہی لگتا ہے۔',
      'zh': '商品看起来没有改变。',
    },
    'fidelityChangedTitle': {
      'en': 'The edit changed the product',
      'ar': 'التعديل غيّر المنتج',
      'de': 'Die Bearbeitung hat das Produkt verändert',
      'es': 'La edición cambió el producto',
      'fa': 'ویرایش محصول را تغییر داد',
      'fr': 'La retouche a modifié le produit',
      'hi': 'संपादन ने उत्पाद बदल दिया',
      'id': 'Suntingan mengubah produk',
      'it': 'La modifica ha cambiato il prodotto',
      'ja': '編集で商品が変わりました',
      'ko': '편집으로 제품이 변경되었습니다',
      'pt': 'A edição alterou o produto',
      'ru': 'Правка изменила товар',
      'tr': 'Düzenleme ürünü değiştirdi',
      'ur': 'ترمیم نے پروڈکٹ بدل دیا',
      'zh': '编辑改变了商品',
    },
    // ── Compliance issues ──
    'complianceIssueDecode': {
      'en': 'The image could not be read.',
      'ar': 'تعذّرت قراءة الصورة.',
      'de': 'Das Bild konnte nicht gelesen werden.',
      'es': 'No se pudo leer la imagen.',
      'fa': 'تصویر خوانده نشد.',
      'fr': 'L’image n’a pas pu être lue.',
      'hi': 'छवि पढ़ी नहीं जा सकी।',
      'id': 'Gambar tidak dapat dibaca.',
      'it': 'Impossibile leggere l’immagine.',
      'ja': '画像を読み込めませんでした。',
      'ko': '이미지를 읽을 수 없습니다.',
      'pt': 'Não foi possível ler a imagem.',
      'ru': 'Не удалось прочитать изображение.',
      'tr': 'Görsel okunamadı.',
      'ur': 'تصویر پڑھی نہیں جا سکی۔',
      'zh': '无法读取该图片。',
    },
    'complianceIssueDimensions': {
      'en': 'Current {width}×{height}. At least {minSize}px is required.',
      'ar': 'الحالي {width}×{height}. المطلوب {minSize} بكسل على الأقل.',
      'de': 'Aktuell {width}×{height}. Mindestens {minSize}px erforderlich.',
      'es': 'Actual {width}×{height}. Se requiere al menos {minSize}px.',
      'fa': 'فعلی {width}×{height}. حداقل {minSize} پیکسل لازم است.',
      'fr': 'Actuel {width}×{height}. Au moins {minSize} px requis.',
      'hi': 'वर्तमान {width}×{height}। कम से कम {minSize}px आवश्यक।',
      'id': 'Saat ini {width}×{height}. Minimal {minSize}px diperlukan.',
      'it': 'Attuale {width}×{height}. Richiesti almeno {minSize}px.',
      'ja': '現在 {width}×{height}。最低 {minSize}px 必要です。',
      'ko': '현재 {width}×{height}. 최소 {minSize}px 필요합니다.',
      'pt': 'Atual {width}×{height}. É necessário pelo menos {minSize}px.',
      'ru': 'Сейчас {width}×{height}. Требуется не менее {minSize}px.',
      'tr': 'Geçerli {width}×{height}. En az {minSize}px gerekir.',
      'ur': 'موجودہ {width}×{height}۔ کم از کم {minSize}px درکار ہے۔',
      'zh': '当前 {width}×{height}，至少需要 {minSize}px。',
    },
    'complianceIssueDimensionsSuboptimal': {
      'en': 'Recommended: {recommended}px.',
      'ar': 'المستحسن: {recommended} بكسل.',
      'de': 'Empfohlen: {recommended}px.',
      'es': 'Recomendado: {recommended}px.',
      'fa': 'پیشنهادی: {recommended} پیکسل.',
      'fr': 'Recommandé : {recommended} px.',
      'hi': 'अनुशंसित: {recommended}px।',
      'id': 'Disarankan: {recommended}px.',
      'it': 'Consigliato: {recommended}px.',
      'ja': '推奨: {recommended}px。',
      'ko': '권장: {recommended}px.',
      'pt': 'Recomendado: {recommended}px.',
      'ru': 'Рекомендуется: {recommended}px.',
      'tr': 'Önerilen: {recommended}px.',
      'ur': 'تجویز کردہ: {recommended}px۔',
      'zh': '建议 {recommended}px。',
    },
    'complianceIssueNotSquare': {
      'en': 'A square (1:1) image is preferred.',
      'ar': 'يُفضَّل استخدام صورة مربعة (1:1).',
      'de': 'Ein quadratisches Bild (1:1) wird bevorzugt.',
      'es': 'Se prefiere una imagen cuadrada (1:1).',
      'fa': 'تصویر مربعی (۱:۱) ترجیح داده می‌شود.',
      'fr': 'Une image carrée (1:1) est préférable.',
      'hi': 'वर्गाकार (1:1) छवि बेहतर है।',
      'id': 'Gambar persegi (1:1) lebih disarankan.',
      'it': 'È preferibile un’immagine quadrata (1:1).',
      'ja': '正方形（1:1）の画像が推奨されます。',
      'ko': '정사각형(1:1) 이미지를 권장합니다.',
      'pt': 'Prefere-se uma imagem quadrada (1:1).',
      'ru': 'Предпочтительно квадратное изображение (1:1).',
      'tr': 'Kare (1:1) görsel tercih edilir.',
      'ur': 'مربع (1:1) تصویر بہتر ہے۔',
      'zh': '建议使用正方形（1:1）图片。',
    },
    'complianceIssueBgNotWhite': {
      'en': 'The background is not pure white (255,255,255).',
      'ar': 'الخلفية ليست بيضاء نقية (255,255,255).',
      'de': 'Der Hintergrund ist nicht reinweiß (255,255,255).',
      'es': 'El fondo no es blanco puro (255,255,255).',
      'fa': 'پس‌زمینه سفید خالص (۲۵۵،۲۵۵،۲۵۵) نیست.',
      'fr': 'Le fond n’est pas blanc pur (255,255,255).',
      'hi': 'बैकग्राउंड शुद्ध सफ़ेद (255,255,255) नहीं है।',
      'id': 'Latar bukan putih murni (255,255,255).',
      'it': 'Lo sfondo non è bianco puro (255,255,255).',
      'ja': '背景が純白（255,255,255）ではありません。',
      'ko': '배경이 순수 흰색(255,255,255)이 아닙니다.',
      'pt': 'O fundo não é branco puro (255,255,255).',
      'ru': 'Фон не чисто белый (255,255,255).',
      'tr': 'Arka plan saf beyaz (255,255,255) değil.',
      'ur': 'پس منظر خالص سفید (255,255,255) نہیں ہے۔',
      'zh': '背景不是纯白色（255,255,255）。',
    },
    'complianceIssueLowCoverage': {
      'en': 'The product fills {percent}%. Amazon requires {required}%+.',
      'ar': 'المنتج يشغل {percent}%. Amazon تتطلب {required}% أو أكثر.',
      'de': 'Das Produkt füllt {percent}%. Amazon verlangt {required}%+.',
      'es': 'El producto ocupa el {percent}%. Amazon exige {required}%+.',
      'fa':
          'محصول {percent}% را پر کرده است. Amazon حداقل {required}% می‌خواهد.',
      'fr': 'Le produit occupe {percent} %. Amazon exige {required} %+.',
      'hi': 'उत्पाद {percent}% भरता है। Amazon को {required}%+ चाहिए।',
      'id': 'Produk mengisi {percent}%. Amazon meminta {required}%+.',
      'it': 'Il prodotto occupa il {percent}%. Amazon richiede {required}%+.',
      'ja': '商品が {percent}% を占めています。Amazon は {required}% 以上を要求します。',
      'ko': '제품이 {percent}%를 차지합니다. Amazon은 {required}% 이상을 요구합니다.',
      'pt': 'O produto ocupa {percent}%. A Amazon exige {required}%+.',
      'ru': 'Товар занимает {percent}%. Amazon требует {required}%+.',
      'tr': 'Ürün %{percent} dolduruyor. Amazon %{required}+ ister.',
      'ur': 'پروڈکٹ {percent}% بھرتی ہے۔ Amazon کو {required}%+ درکار ہے۔',
      'zh': '商品占 {percent}%。Amazon 要求 {required}% 以上。',
    },
    'complianceIssueFileSize': {
      'en': 'The file is {mb} MB. Under {limit} MB is recommended.',
      'ar': 'حجم الملف {mb} ميغابايت. المستحسن أقل من {limit} ميغابايت.',
      'de': 'Die Datei ist {mb} MB groß. Unter {limit} MB wird empfohlen.',
      'es': 'El archivo pesa {mb} MB. Se recomienda menos de {limit} MB.',
      'fa':
          'حجم فایل {mb} مگابایت است. کمتر از {limit} مگابایت پیشنهاد می‌شود.',
      'fr': 'Le fichier fait {mb} Mo. Moins de {limit} Mo est recommandé.',
      'hi': 'फ़ाइल {mb} MB है। {limit} MB से कम अनुशंसित है।',
      'id': 'Berkas {mb} MB. Disarankan di bawah {limit} MB.',
      'it': 'Il file è {mb} MB. Si consiglia meno di {limit} MB.',
      'ja': 'ファイルは {mb} MB です。{limit} MB 未満が推奨されます。',
      'ko': '파일이 {mb} MB입니다. {limit} MB 미만을 권장합니다.',
      'pt': 'O arquivo tem {mb} MB. Recomenda-se menos de {limit} MB.',
      'ru': 'Размер файла {mb} МБ. Рекомендуется меньше {limit} МБ.',
      'tr': 'Dosya {mb} MB. {limit} MB altı önerilir.',
      'ur': 'فائل {mb} MB ہے۔ {limit} MB سے کم تجویز کردہ ہے۔',
      'zh': '文件为 {mb} MB，建议小于 {limit} MB。',
    },
    'complianceIssueFormat': {
      'en': 'Expected {expected}, got {got}.',
      'ar': 'المتوقّع {expected}، والموجود {got}.',
      'de': 'Erwartet {expected}, erhalten {got}.',
      'es': 'Se esperaba {expected}, hay {got}.',
      'fa': 'انتظار {expected}، دریافت {got}.',
      'fr': 'Attendu {expected}, obtenu {got}.',
      'hi': '{expected} अपेक्षित, {got} मिला।',
      'id': 'Diharapkan {expected}, didapat {got}.',
      'it': 'Atteso {expected}, ottenuto {got}.',
      'ja': '{expected} が必要ですが {got} です。',
      'ko': '{expected}이(가) 필요하지만 {got}입니다.',
      'pt': 'Esperado {expected}, obtido {got}.',
      'ru': 'Ожидался {expected}, получен {got}.',
      'tr': '{expected} beklendi, {got} alındı.',
      'ur': '{expected} متوقع، {got} ملا۔',
      'zh': '需要 {expected}，实际为 {got}。',
    },
    'complianceIssueTransparentBg': {
      'en': 'The PNG has transparent areas, which a white background does not '
          'allow.',
      'ar': 'يحتوي ملف PNG على مناطق شفافة، وهو ما لا تسمح به الخلفية البيضاء.',
      'de': 'Das PNG hat transparente Bereiche — mit weißem Hintergrund nicht '
          'zulässig.',
      'es': 'El PNG tiene zonas transparentes, algo que un fondo blanco no '
          'permite.',
      'fa': 'فایل PNG نواحی شفاف دارد که پس‌زمینه سفید آن را مجاز نمی‌داند.',
      'fr': 'Le PNG comporte des zones transparentes, ce qu’un fond blanc '
          'n’autorise pas.',
      'hi':
          'PNG में पारदर्शी क्षेत्र हैं, जो सफ़ेद बैकग्राउंड में मान्य नहीं हैं।',
      'id':
          'PNG memiliki area transparan, yang tidak diperbolehkan latar putih.',
      'it': 'Il PNG ha aree trasparenti, cosa che uno sfondo bianco non '
          'consente.',
      'ja': 'PNG に透明部分があります。白背景では許可されません。',
      'ko': 'PNG에 투명 영역이 있습니다. 흰색 배경에서는 허용되지 않습니다.',
      'pt': 'O PNG tem áreas transparentes, o que um fundo branco não permite.',
      'ru': 'В PNG есть прозрачные области — с белым фоном это недопустимо.',
      'tr': 'PNG’de saydam alanlar var; beyaz arka plan buna izin vermez.',
      'ur': 'PNG میں شفاف حصے ہیں جو سفید پس منظر میں درست نہیں۔',
      'zh': 'PNG 包含透明区域，白色背景不允许这样。',
    },
    // ── Compliance fixes ──
    'complianceFixResize': {
      'en': 'Resize to {size}×{size}',
      'ar': 'غيّر الحجم إلى {size}×{size}',
      'de': 'Auf {size}×{size} skalieren',
      'es': 'Redimensiona a {size}×{size}',
      'fa': 'تغییر اندازه به {size}×{size}',
      'fr': 'Redimensionner en {size}×{size}',
      'hi': '{size}×{size} में आकार बदलें',
      'id': 'Ubah ukuran ke {size}×{size}',
      'it': 'Ridimensiona a {size}×{size}',
      'ja': '{size}×{size} にリサイズ',
      'ko': '{size}×{size}로 크기 조정',
      'pt': 'Redimensionar para {size}×{size}',
      'ru': 'Изменить размер до {size}×{size}',
      'tr': '{size}×{size} olarak yeniden boyutlandır',
      'ur': '{size}×{size} پر سائز بدلیں',
      'zh': '调整为 {size}×{size}',
    },
    'complianceFixUpscale': {
      'en': 'Upscale to {size}×{size}',
      'ar': 'كبّر إلى {size}×{size}',
      'de': 'Auf {size}×{size} hochskalieren',
      'es': 'Amplía a {size}×{size}',
      'fa': 'بزرگ‌نمایی به {size}×{size}',
      'fr': 'Agrandir en {size}×{size}',
      'hi': '{size}×{size} तक बड़ा करें',
      'id': 'Perbesar ke {size}×{size}',
      'it': 'Ingrandisci a {size}×{size}',
      'ja': '{size}×{size} に拡大',
      'ko': '{size}×{size}로 확대',
      'pt': 'Ampliar para {size}×{size}',
      'ru': 'Увеличить до {size}×{size}',
      'tr': '{size}×{size} olarak büyüt',
      'ur': '{size}×{size} تک بڑا کریں',
      'zh': '放大到 {size}×{size}',
    },
    'complianceFixCropSquare': {
      'en': 'Crop to a square',
      'ar': 'اقتطع إلى مربع',
      'de': 'Auf ein Quadrat zuschneiden',
      'es': 'Recorta a un cuadrado',
      'fa': 'برش به مربع',
      'fr': 'Recadrer en carré',
      'hi': 'वर्ग में क्रॉप करें',
      'id': 'Pangkas menjadi persegi',
      'it': 'Ritaglia in un quadrato',
      'ja': '正方形に切り抜く',
      'ko': '정사각형으로 자르기',
      'pt': 'Recortar em quadrado',
      'ru': 'Обрезать до квадрата',
      'tr': 'Kare olarak kırp',
      'ur': 'مربع میں کاٹیں',
      'zh': '裁剪为正方形',
    },
    'complianceFixReplaceBg': {
      'en': 'Remove or replace the background',
      'ar': 'أزل الخلفية أو استبدلها',
      'de': 'Hintergrund entfernen oder ersetzen',
      'es': 'Quita o reemplaza el fondo',
      'fa': 'پس‌زمینه را حذف یا جایگزین کنید',
      'fr': 'Supprimer ou remplacer le fond',
      'hi': 'बैकग्राउंड हटाएँ या बदलें',
      'id': 'Hapus atau ganti latar',
      'it': 'Rimuovi o sostituisci lo sfondo',
      'ja': '背景を削除または置き換える',
      'ko': '배경을 제거하거나 교체하세요',
      'pt': 'Remova ou substitua o fundo',
      'ru': 'Удалить или заменить фон',
      'tr': 'Arka planı kaldır veya değiştir',
      'ur': 'پس منظر ہٹائیں یا بدلیں',
      'zh': '移除或替换背景',
    },
    'complianceFixCropCloser': {
      'en': 'Crop closer or enlarge the product',
      'ar': 'اقترب في الاقتصاص أو كبّر المنتج',
      'de': 'Enger zuschneiden oder Produkt vergrößern',
      'es': 'Recorta más cerca o agranda el producto',
      'fa': 'نزدیک‌تر برش دهید یا محصول را بزرگ‌تر کنید',
      'fr': 'Recadrer plus près ou agrandir le produit',
      'hi': 'करीब से क्रॉप करें या उत्पाद बड़ा करें',
      'id': 'Pangkas lebih dekat atau perbesar produk',
      'it': 'Ritaglia più vicino o ingrandisci il prodotto',
      'ja': 'より近くで切り抜くか商品を大きくする',
      'ko': '더 가깝게 자르거나 제품을 확대하세요',
      'pt': 'Recorte mais perto ou aumente o produto',
      'ru': 'Обрезать ближе или увеличить товар',
      'tr': 'Daha yakın kırp veya ürünü büyüt',
      'ur': 'قریب سے کاٹیں یا پروڈکٹ بڑا کریں',
      'zh': '裁剪更近或放大商品',
    },
    'complianceFixCompress': {
      'en': 'Compress the image',
      'ar': 'اضغط الصورة',
      'de': 'Bild komprimieren',
      'es': 'Comprime la imagen',
      'fa': 'تصویر را فشرده کنید',
      'fr': 'Compresser l’image',
      'hi': 'छवि संपीड़ित करें',
      'id': 'Kompres gambar',
      'it': 'Comprimi l’immagine',
      'ja': '画像を圧縮する',
      'ko': '이미지를 압축하세요',
      'pt': 'Comprima a imagem',
      'ru': 'Сжать изображение',
      'tr': 'Görseli sıkıştır',
      'ur': 'تصویر کو کمپریس کریں',
      'zh': '压缩图片',
    },
    'complianceFixReformat': {
      'en': 'Export as {format}',
      'ar': 'صدّر بصيغة {format}',
      'de': 'Als {format} exportieren',
      'es': 'Exporta como {format}',
      'fa': 'خروجی با {format}',
      'fr': 'Exporter en {format}',
      'hi': '{format} के रूप में निर्यात करें',
      'id': 'Ekspor sebagai {format}',
      'it': 'Esporta come {format}',
      'ja': '{format} で書き出す',
      'ko': '{format}(으)로 내보내기',
      'pt': 'Exportar como {format}',
      'ru': 'Экспортировать в {format}',
      'tr': '{format} olarak dışa aktar',
      'ur': '{format} کے طور پر ایکسپورٹ کریں',
      'zh': '导出为 {format}',
    },
    'complianceFixFlattenWhite': {
      'en': 'Flatten onto a white background',
      'ar': 'ادمج على خلفية بيضاء',
      'de': 'Auf weißem Hintergrund zusammenführen',
      'es': 'Combina sobre un fondo blanco',
      'fa': 'روی پس‌زمینه سفید تخت کنید',
      'fr': 'Aplatir sur un fond blanc',
      'hi': 'सफ़ेद बैकग्राउंड पर समतल करें',
      'id': 'Ratakan ke latar putih',
      'it': 'Appiattisci su uno sfondo bianco',
      'ja': '白背景に合成する',
      'ko': '흰색 배경에 합성하세요',
      'pt': 'Combine sobre um fundo branco',
      'ru': 'Объединить с белым фоном',
      'tr': 'Beyaz arka plana düzleştir',
      'ur': 'سفید پس منظر پر ہموار کریں',
      'zh': '合成到白色背景上',
    },
    // ── Shared chrome ──
    'fidelityTitle': {
      'en': 'Product check',
      'ar': 'فحص المنتج',
      'de': 'Produktprüfung',
      'es': 'Comprobación del producto',
      'fa': 'بررسی محصول',
      'fr': 'Vérification du produit',
      'hi': 'उत्पाद जाँच',
      'id': 'Pemeriksaan produk',
      'it': 'Controllo del prodotto',
      'ja': '商品チェック',
      'ko': '제품 확인',
      'pt': 'Verificação do produto',
      'ru': 'Проверка товара',
      'tr': 'Ürün denetimi',
      'ur': 'پروڈکٹ کی جانچ',
      'zh': '商品检查',
    },
    'fidelityShowDetails': {
      'en': 'Show details',
      'ar': 'أظهر التفاصيل',
      'de': 'Details anzeigen',
      'es': 'Ver detalles',
      'fa': 'نمایش جزئیات',
      'fr': 'Afficher les détails',
      'hi': 'विवरण दिखाएँ',
      'id': 'Tampilkan detail',
      'it': 'Mostra dettagli',
      'ja': '詳細を表示',
      'ko': '세부 정보 보기',
      'pt': 'Ver detalhes',
      'ru': 'Показать подробности',
      'tr': 'Ayrıntıları göster',
      'ur': 'تفصیلات دکھائیں',
      'zh': '显示详情',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'fidelityColor': {
      'percent': {'type': 'int'}
    },
    'fidelitySilhouette': {
      'percent': {'type': 'int'}
    },
    'fidelityAspect': {
      'percent': {'type': 'int'}
    },
    'fidelityEdges': {
      'percent': {'type': 'int'}
    },
    'fidelityLighting': {
      'percent': {'type': 'int'}
    },
    'complianceIssueDimensions': {
      'width': {'type': 'int'},
      'height': {'type': 'int'},
      'minSize': {'type': 'int'},
    },
    'complianceIssueDimensionsSuboptimal': {
      'recommended': {'type': 'int'},
    },
    'complianceIssueLowCoverage': {
      'percent': {'type': 'int'},
      'required': {'type': 'int'},
    },
    'complianceIssueFileSize': {
      'mb': {'type': 'String'},
      'limit': {'type': 'int'},
    },
    'complianceIssueFormat': {
      'expected': {'type': 'String'},
      'got': {'type': 'String'},
    },
    'complianceFixResize': {
      'size': {'type': 'int'}
    },
    'complianceFixUpscale': {
      'size': {'type': 'int'}
    },
    'complianceFixReformat': {
      'format': {'type': 'String'}
    },
  };

  var added = 0;

  for (final locale in const [
    'en',
    'ar',
    'de',
    'es',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'ur',
    'zh',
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
