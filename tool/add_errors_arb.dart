import 'dart:convert';
import 'dart:io';

/// Adds the error sentences.
///
/// Every failure in the app travels to the user as an `EditResult.error` string,
/// and `error_messages.dart` used to hold twenty-seven finished English
/// sentences to turn internal labels into. Those sentences were the last large
/// English surface in the app, and the one users hit when something goes wrong -
/// exactly the moment they most need to understand what happened.
///
/// The sentences are unchanged in English. Translating an error message is not
/// the place to rewrite the product's voice.
void main() {
  const keys = <String, Map<String, String>>{
    'errModelMissingPack': {
      'en': 'One more download needed — {pack} in Settings → Model packs.',
      'ar': 'يلزم تنزيل إضافي — {pack} في الإعدادات ← حزم النماذج.',
      'de': 'Noch ein Download nötig — {pack} unter Einstellungen → Modellpakete.',
      'es': 'Falta una descarga: {pack} en Ajustes → Paquetes de modelos.',
      'fa': 'یک دانلود دیگر لازم است — {pack} در تنظیمات ← بسته‌های مدل.',
      'fr': 'Un téléchargement de plus : {pack} dans Réglages → Packs de modèles.',
      'hi': 'एक और डाउनलोड चाहिए — सेटिंग्स → मॉडल पैक में {pack}।',
      'id': 'Perlu satu unduhan lagi — {pack} di Setelan → Paket model.',
      'it': 'Serve un altro download — {pack} in Impostazioni → Pacchetti modelli.',
      'ja': 'もう1つダウンロードが必要です — 設定 → モデルパックの「{pack}」。',
      'ko': '다운로드가 하나 더 필요합니다 — 설정 → 모델 팩에서 {pack}.',
      'pt': 'Falta mais um download — {pack} em Ajustes → Pacotes de modelos.',
      'ru': 'Нужна ещё одна загрузка — {pack} в Настройки → Пакеты моделей.',
      'tr': 'Bir indirme daha gerekli — Ayarlar → Model paketleri içinde {pack}.',
      'ur': 'ایک اور ڈاؤن لوڈ درکار — سیٹنگز → ماڈل پیکس میں {pack}۔',
      'zh': '还需再下载一次 — 设置 → 模型包中的「{pack}」。',
    },
    'errModelMissingGeneric': {
      'en': 'This tool needs a model pack. Open Settings → Model packs.',
      'ar': 'هذه الأداة تحتاج حزمة نماذج. افتح الإعدادات ← حزم النماذج.',
      'de': 'Dieses Werkzeug braucht ein Modellpaket. Einstellungen → Modellpakete.',
      'es': 'Esta herramienta necesita un paquete de modelos. Ajustes → Paquetes de modelos.',
      'fa': 'این ابزار به یک بسته مدل نیاز دارد. تنظیمات ← بسته‌های مدل.',
      'fr': 'Cet outil a besoin d\'un pack de modèles. Réglages → Packs de modèles.',
      'hi': 'इस टूल के लिए मॉडल पैक चाहिए। सेटिंग्स → मॉडल पैक खोलें।',
      'id': 'Alat ini memerlukan paket model. Setelan → Paket model.',
      'it': 'Questo strumento richiede un pacchetto modelli. Impostazioni → Pacchetti modelli.',
      'ja': 'このツールにはモデルパックが必要です。設定 → モデルパックを開いてください。',
      'ko': '이 도구에는 모델 팩이 필요합니다. 설정 → 모델 팩을 여세요.',
      'pt': 'Esta ferramenta precisa de um pacote de modelos. Ajustes → Pacotes de modelos.',
      'ru': 'Этому инструменту нужен пакет моделей. Настройки → Пакеты моделей.',
      'tr': 'Bu araç bir model paketi gerektiriyor. Ayarlar → Model paketleri.',
      'ur': 'اس اوزار کے لیے ماڈل پیک درکار ہے۔ سیٹنگز → ماڈل پیکس کھولیں۔',
      'zh': '此工具需要模型包。请打开 设置 → 模型包。',
    },
    'errShadow': {
      'en': 'The shadow could not be added to this photo.',
      'ar': 'تعذّرت إضافة الظل إلى هذه الصورة.',
      'de': 'Der Schatten konnte nicht hinzugefügt werden.',
      'es': 'No se pudo añadir la sombra a esta foto.',
      'fa': 'سایه به این عکس اضافه نشد.',
      'fr': 'L\'ombre n\'a pas pu être ajoutée à cette photo.',
      'hi': 'इस तस्वीर में छाया नहीं जोड़ी जा सकी।',
      'id': 'Bayangan tidak dapat ditambahkan ke foto ini.',
      'it': 'Non è stato possibile aggiungere l\'ombra.',
      'ja': 'この写真に影を追加できませんでした。',
      'ko': '이 사진에 그림자를 추가할 수 없습니다.',
      'pt': 'Não foi possível adicionar a sombra a esta foto.',
      'ru': 'Не удалось добавить тень на это фото.',
      'tr': 'Bu fotoğrafa gölge eklenemedi.',
      'ur': 'اس تصویر میں سایہ شامل نہیں ہو سکا۔',
      'zh': '无法为这张图片添加阴影。',
    },
    'errRelight': {
      'en': 'The lighting could not be changed on this photo.',
      'ar': 'تعذّر تغيير الإضاءة في هذه الصورة.',
      'de': 'Die Beleuchtung konnte nicht geändert werden.',
      'es': 'No se pudo cambiar la iluminación de esta foto.',
      'fa': 'نور این عکس تغییر نکرد.',
      'fr': 'L\'éclairage n\'a pas pu être modifié sur cette photo.',
      'hi': 'इस तस्वीर की रोशनी नहीं बदली जा सकी।',
      'id': 'Pencahayaan tidak dapat diubah pada foto ini.',
      'it': 'Non è stato possibile cambiare l\'illuminazione.',
      'ja': 'この写真の照明を変更できませんでした。',
      'ko': '이 사진의 조명을 바꿀 수 없습니다.',
      'pt': 'Não foi possível alterar a iluminação desta foto.',
      'ru': 'Не удалось изменить освещение на этом фото.',
      'tr': 'Bu fotoğrafın ışığı değiştirilemedi.',
      'ur': 'اس تصویر کی روشنی تبدیل نہیں ہو سکی۔',
      'zh': '无法更改这张图片的光线。',
    },
    'errPortraitBlur': {
      'en': 'The background blur could not be applied.',
      'ar': 'تعذّر تطبيق ضبابية الخلفية.',
      'de': 'Die Hintergrundunschärfe konnte nicht angewandt werden.',
      'es': 'No se pudo aplicar el desenfoque de fondo.',
      'fa': 'محو کردن پس‌زمینه اعمال نشد.',
      'fr': 'Le flou d\'arrière-plan n\'a pas pu être appliqué.',
      'hi': 'पृष्ठभूमि धुंधलापन लागू नहीं हो सका।',
      'id': 'Buram latar tidak dapat diterapkan.',
      'it': 'Non è stato possibile applicare la sfocatura.',
      'ja': '背景のぼかしを適用できませんでした。',
      'ko': '배경 흐림을 적용할 수 없습니다.',
      'pt': 'Não foi possível aplicar o desfoque de fundo.',
      'ru': 'Не удалось размыть фон.',
      'tr': 'Arka plan bulanıklığı uygulanamadı.',
      'ur': 'پس منظر کی دھندلاہٹ لاگو نہیں ہو سکی۔',
      'zh': '无法应用背景虚化。',
    },
    'errRestore': {
      'en': 'The photo could not be repaired.',
      'ar': 'تعذّر إصلاح الصورة.',
      'de': 'Das Foto konnte nicht repariert werden.',
      'es': 'No se pudo reparar la foto.',
      'fa': 'عکس ترمیم نشد.',
      'fr': 'La photo n\'a pas pu être réparée.',
      'hi': 'तस्वीर ठीक नहीं की जा सकी।',
      'id': 'Foto tidak dapat diperbaiki.',
      'it': 'Non è stato possibile riparare la foto.',
      'ja': '写真を修復できませんでした。',
      'ko': '사진을 복원할 수 없습니다.',
      'pt': 'Não foi possível reparar a foto.',
      'ru': 'Не удалось восстановить фото.',
      'tr': 'Fotoğraf onarılamadı.',
      'ur': 'تصویر کی مرمت نہیں ہو سکی۔',
      'zh': '无法修复这张图片。',
    },
    'errUpscale': {
      'en': 'The photo could not be enlarged.',
      'ar': 'تعذّر تكبير الصورة.',
      'de': 'Das Foto konnte nicht vergrößert werden.',
      'es': 'No se pudo ampliar la foto.',
      'fa': 'عکس بزرگ نشد.',
      'fr': 'La photo n\'a pas pu être agrandie.',
      'hi': 'तस्वीर बड़ी नहीं की जा सकी।',
      'id': 'Foto tidak dapat diperbesar.',
      'it': 'Non è stato possibile ingrandire la foto.',
      'ja': '写真を拡大できませんでした。',
      'ko': '사진을 확대할 수 없습니다.',
      'pt': 'Não foi possível ampliar a foto.',
      'ru': 'Не удалось увеличить фото.',
      'tr': 'Fotoğraf büyütülemedi.',
      'ur': 'تصویر بڑی نہیں ہو سکی۔',
      'zh': '无法放大这张图片。',
    },
    'errInference': {
      'en': 'The model could not process this photo.',
      'ar': 'تعذّر على النموذج معالجة هذه الصورة.',
      'de': 'Das Modell konnte dieses Foto nicht verarbeiten.',
      'es': 'El modelo no pudo procesar esta foto.',
      'fa': 'مدل نتوانست این عکس را پردازش کند.',
      'fr': 'Le modèle n\'a pas pu traiter cette photo.',
      'hi': 'मॉडल इस तस्वीर को प्रोसेस नहीं कर सका।',
      'id': 'Model tidak dapat memproses foto ini.',
      'it': 'Il modello non ha potuto elaborare questa foto.',
      'ja': 'モデルがこの写真を処理できませんでした。',
      'ko': '모델이 이 사진을 처리할 수 없습니다.',
      'pt': 'O modelo não conseguiu processar esta foto.',
      'ru': 'Модель не смогла обработать это фото.',
      'tr': 'Model bu fotoğrafı işleyemedi.',
      'ur': 'ماڈل اس تصویر کو پروسیس نہیں کر سکا۔',
      'zh': '模型无法处理这张图片。',
    },
    'errInpaint': {
      'en': 'The erased area could not be filled.',
      'ar': 'تعذّر ملء المنطقة الممسوحة.',
      'de': 'Die gelöschte Fläche konnte nicht gefüllt werden.',
      'es': 'No se pudo rellenar la zona borrada.',
      'fa': 'ناحیه پاک‌شده پر نشد.',
      'fr': 'La zone effacée n\'a pas pu être comblée.',
      'hi': 'मिटाया गया हिस्सा भरा नहीं जा सका।',
      'id': 'Area yang dihapus tidak dapat diisi.',
      'it': 'Non è stato possibile riempire l\'area cancellata.',
      'ja': '消した部分を埋められませんでした。',
      'ko': '지운 영역을 채울 수 없습니다.',
      'pt': 'Não foi possível preencher a área apagada.',
      'ru': 'Не удалось заполнить стёртую область.',
      'tr': 'Silinen alan doldurulamadı.',
      'ur': 'مٹایا گیا حصہ بھرا نہیں جا سکا۔',
      'zh': '无法填充擦除的区域。',
    },
    'errDepth': {
      'en': 'The depth of this photo could not be read.',
      'ar': 'تعذّرت قراءة عمق هذه الصورة.',
      'de': 'Die Tiefe dieses Fotos konnte nicht gelesen werden.',
      'es': 'No se pudo leer la profundidad de esta foto.',
      'fa': 'عمق این عکس خوانده نشد.',
      'fr': 'La profondeur de cette photo n\'a pas pu être lue.',
      'hi': 'इस तस्वीर की गहराई पढ़ी नहीं जा सकी।',
      'id': 'Kedalaman foto ini tidak dapat dibaca.',
      'it': 'Non è stato possibile leggere la profondità.',
      'ja': 'この写真の奥行きを読み取れませんでした。',
      'ko': '이 사진의 깊이를 읽을 수 없습니다.',
      'pt': 'Não foi possível ler a profundidade desta foto.',
      'ru': 'Не удалось прочитать глубину этого фото.',
      'tr': 'Bu fotoğrafın derinliği okunamadı.',
      'ur': 'اس تصویر کی گہرائی پڑھی نہیں جا سکی۔',
      'zh': '无法读取这张图片的景深。',
    },
    'errOutputInvalid': {
      'en': 'The result was empty. Try again.',
      'ar': 'كانت النتيجة فارغة. حاول مجدداً.',
      'de': 'Das Ergebnis war leer. Bitte erneut versuchen.',
      'es': 'El resultado salió vacío. Inténtalo de nuevo.',
      'fa': 'نتیجه خالی بود. دوباره تلاش کنید.',
      'fr': 'Le résultat était vide. Réessayez.',
      'hi': 'नतीजा ख़ाली था। फिर कोशिश करें।',
      'id': 'Hasilnya kosong. Coba lagi.',
      'it': 'Il risultato era vuoto. Riprova.',
      'ja': '結果が空でした。もう一度お試しください。',
      'ko': '결과가 비어 있습니다. 다시 시도하세요.',
      'pt': 'O resultado veio vazio. Tente de novo.',
      'ru': 'Результат пустой. Попробуйте ещё раз.',
      'tr': 'Sonuç boştu. Tekrar deneyin.',
      'ur': 'نتیجہ خالی تھا۔ دوبارہ کوشش کریں۔',
      'zh': '结果为空，请重试。',
    },
    'errOutputUnreadable': {
      'en': 'The result could not be opened. Try again.',
      'ar': 'تعذّر فتح النتيجة. حاول مجدداً.',
      'de': 'Das Ergebnis konnte nicht geöffnet werden. Bitte erneut versuchen.',
      'es': 'No se pudo abrir el resultado. Inténtalo de nuevo.',
      'fa': 'نتیجه باز نشد. دوباره تلاش کنید.',
      'fr': 'Le résultat n\'a pas pu être ouvert. Réessayez.',
      'hi': 'नतीजा खोला नहीं जा सका। फिर कोशिश करें।',
      'id': 'Hasilnya tidak dapat dibuka. Coba lagi.',
      'it': 'Non è stato possibile aprire il risultato. Riprova.',
      'ja': '結果を開けませんでした。もう一度お試しください。',
      'ko': '결과를 열 수 없습니다. 다시 시도하세요.',
      'pt': 'Não foi possível abrir o resultado. Tente de novo.',
      'ru': 'Не удалось открыть результат. Попробуйте ещё раз.',
      'tr': 'Sonuç açılamadı. Tekrar deneyin.',
      'ur': 'نتیجہ کھولا نہیں جا سکا۔ دوبارہ کوشش کریں۔',
      'zh': '无法打开结果，请重试。',
    },
    'errRestoreOutputUnreadable': {
      'en': 'The repaired image could not be opened.',
      'ar': 'تعذّر فتح الصورة المُصلَحة.',
      'de': 'Das reparierte Bild konnte nicht geöffnet werden.',
      'es': 'No se pudo abrir la imagen reparada.',
      'fa': 'عکس ترمیم‌شده باز نشد.',
      'fr': 'L\'image réparée n\'a pas pu être ouverte.',
      'hi': 'मरम्मत की गई तस्वीर खोली नहीं जा सकी।',
      'id': 'Gambar yang diperbaiki tidak dapat dibuka.',
      'it': 'Non è stato possibile aprire l\'immagine riparata.',
      'ja': '修復した画像を開けませんでした。',
      'ko': '복원된 이미지를 열 수 없습니다.',
      'pt': 'Não foi possível abrir a imagem reparada.',
      'ru': 'Не удалось открыть восстановленное изображение.',
      'tr': 'Onarılan görsel açılamadı.',
      'ur': 'مرمت شدہ تصویر کھولی نہیں جا سکی۔',
      'zh': '无法打开修复后的图片。',
    },
    'errDecode': {
      'en': 'This image format could not be opened.',
      'ar': 'تعذّر فتح صيغة الصورة هذه.',
      'de': 'Dieses Bildformat konnte nicht geöffnet werden.',
      'es': 'No se pudo abrir este formato de imagen.',
      'fa': 'این قالب تصویر باز نشد.',
      'fr': 'Ce format d\'image n\'a pas pu être ouvert.',
      'hi': 'यह तस्वीर फ़ॉर्मैट खोला नहीं जा सका।',
      'id': 'Format gambar ini tidak dapat dibuka.',
      'it': 'Non è stato possibile aprire questo formato.',
      'ja': 'この画像形式を開けませんでした。',
      'ko': '이 이미지 형식을 열 수 없습니다.',
      'pt': 'Não foi possível abrir este formato de imagem.',
      'ru': 'Не удалось открыть этот формат изображения.',
      'tr': 'Bu görsel biçimi açılamadı.',
      'ur': 'یہ تصویر فارمیٹ کھولا نہیں جا سکا۔',
      'zh': '无法打开这种图片格式。',
    },
    'errEncode': {
      'en': 'The result could not be saved.',
      'ar': 'تعذّر حفظ النتيجة.',
      'de': 'Das Ergebnis konnte nicht gespeichert werden.',
      'es': 'No se pudo guardar el resultado.',
      'fa': 'نتیجه ذخیره نشد.',
      'fr': 'Le résultat n\'a pas pu être enregistré.',
      'hi': 'नतीजा सहेजा नहीं जा सका।',
      'id': 'Hasilnya tidak dapat disimpan.',
      'it': 'Non è stato possibile salvare il risultato.',
      'ja': '結果を保存できませんでした。',
      'ko': '결과를 저장할 수 없습니다.',
      'pt': 'Não foi possível salvar o resultado.',
      'ru': 'Не удалось сохранить результат.',
      'tr': 'Sonuç kaydedilemedi.',
      'ur': 'نتیجہ محفوظ نہیں ہو سکا۔',
      'zh': '无法保存结果。',
    },
    'errNoStraightLines': {
      'en': 'This photo has no clear straight edges to line up. Try a photo with a table, wall or paper edge in it.',
      'ar': 'لا توجد حواف مستقيمة واضحة في هذه الصورة لمحاذاتها. جرّب صورة تظهر فيها حافة طاولة أو جدار أو ورقة.',
      'de': 'Dieses Foto hat keine klaren geraden Kanten. Versuche es mit einem Tisch, einer Wand oder einer Papierkante.',
      'es': 'Esta foto no tiene bordes rectos claros. Prueba con una mesa, una pared o el borde de un papel.',
      'fa': 'این عکس لبه مستقیم واضحی برای تراز کردن ندارد. عکسی با لبه میز، دیوار یا کاغذ امتحان کنید.',
      'fr': 'Cette photo n\'a pas de bords droits nets. Essayez avec une table, un mur ou le bord d\'une feuille.',
      'hi': 'इस तस्वीर में सीधे किनारे नहीं हैं। मेज़, दीवार या कागज़ के किनारे वाली तस्वीर आज़माएँ।',
      'id': 'Foto ini tidak punya tepi lurus yang jelas. Coba foto dengan tepi meja, dinding, atau kertas.',
      'it': 'Questa foto non ha bordi dritti netti. Prova con un tavolo, una parete o il bordo di un foglio.',
      'ja': 'この写真にはまっすぐな辺が見つかりません。机や壁、紙の端が写った写真をお試しください。',
      'ko': '이 사진에는 맞출 직선 모서리가 없습니다. 책상, 벽, 종이 가장자리가 보이는 사진을 사용해 보세요.',
      'pt': 'Esta foto não tem bordas retas nítidas. Tente uma com mesa, parede ou borda de papel.',
      'ru': 'На этом фото нет чётких прямых краёв. Попробуйте фото с краем стола, стены или листа.',
      'tr': 'Bu fotoğrafta hizalanacak net düz kenar yok. Masa, duvar veya kâğıt kenarı olan bir fotoğraf deneyin.',
      'ur': 'اس تصویر میں سیدھے واضح کنارے نہیں۔ میز، دیوار یا کاغذ کے کنارے والی تصویر آزمائیں۔',
      'zh': '这张图片没有可对齐的清晰直边。请换一张有桌子、墙壁或纸张边缘的图片。',
    },
    'errAlreadyLevel': {
      'en': 'This photo is already straight.',
      'ar': 'هذه الصورة مستقيمة بالفعل.',
      'de': 'Dieses Foto ist bereits gerade.',
      'es': 'Esta foto ya está recta.',
      'fa': 'این عکس از قبل صاف است.',
      'fr': 'Cette photo est déjà droite.',
      'hi': 'यह तस्वीर पहले से सीधी है।',
      'id': 'Foto ini sudah lurus.',
      'it': 'Questa foto è già dritta.',
      'ja': 'この写真はすでに水平です。',
      'ko': '이 사진은 이미 수평입니다.',
      'pt': 'Esta foto já está reta.',
      'ru': 'Это фото уже выровнено.',
      'tr': 'Bu fotoğraf zaten düz.',
      'ur': 'یہ تصویر پہلے ہی سیدھی ہے۔',
      'zh': '这张图片已经是正的。',
    },
    'errNoQuadrilateral': {
      'en': 'Could not find four corners in this photo. Frame the whole sheet or box and try again.',
      'ar': 'تعذّر العثور على أربع زوايا في هذه الصورة. صوّر الورقة أو الصندوق كاملاً وأعد المحاولة.',
      'de': 'Es wurden keine vier Ecken gefunden. Fotografiere das ganze Blatt oder die Schachtel.',
      'es': 'No se encontraron cuatro esquinas. Encuadra la hoja o la caja completa e inténtalo de nuevo.',
      'fa': 'چهار گوشه در این عکس پیدا نشد. کل برگه یا جعبه را در کادر بگیرید و دوباره تلاش کنید.',
      'fr': 'Quatre coins n\'ont pas été trouvés. Cadrez toute la feuille ou la boîte et réessayez.',
      'hi': 'इस तस्वीर में चार कोने नहीं मिले। पूरी शीट या डिब्बा फ़्रेम करके फिर कोशिश करें।',
      'id': 'Tidak ditemukan empat sudut. Bingkai seluruh lembar atau kotak lalu coba lagi.',
      'it': 'Non sono stati trovati quattro angoli. Inquadra tutto il foglio o la scatola e riprova.',
      'ja': '四隅が見つかりませんでした。用紙や箱全体が入るように撮り直してください。',
      'ko': '네 모서리를 찾지 못했습니다. 종이나 상자 전체가 들어오게 다시 찍어 주세요.',
      'pt': 'Não foram encontrados quatro cantos. Enquadre a folha ou a caixa inteira e tente de novo.',
      'ru': 'Не удалось найти четыре угла. Снимите лист или коробку целиком и повторите.',
      'tr': 'Dört köşe bulunamadı. Kâğıdın veya kutunun tamamını çerçeveye alıp tekrar deneyin.',
      'ur': 'اس تصویر میں چار کونے نہیں ملے۔ پوری شیٹ یا ڈبہ فریم کریں اور دوبارہ کوشش کریں۔',
      'zh': '未能找到四个角。请把整张纸或整个盒子拍进画面后重试。',
    },
    'errSaliencyFailed': {
      'en': 'Could not work out where the subject is in this photo.',
      'ar': 'تعذّر تحديد موضع العنصر الرئيسي في هذه الصورة.',
      'de': 'Das Motiv konnte in diesem Foto nicht gefunden werden.',
      'es': 'No se pudo determinar dónde está el sujeto.',
      'fa': 'جای سوژه در این عکس مشخص نشد.',
      'fr': 'Impossible de déterminer où se trouve le sujet.',
      'hi': 'इस तस्वीर में मुख्य वस्तु कहाँ है, पता नहीं चला।',
      'id': 'Tidak dapat menentukan posisi subjek di foto ini.',
      'it': 'Non è stato possibile capire dov\'è il soggetto.',
      'ja': 'この写真の被写体の位置を特定できませんでした。',
      'ko': '이 사진에서 피사체 위치를 파악할 수 없습니다.',
      'pt': 'Não foi possível descobrir onde está o assunto.',
      'ru': 'Не удалось определить, где находится объект съёмки.',
      'tr': 'Bu fotoğrafta konunun nerede olduğu belirlenemedi.',
      'ur': 'اس تصویر میں موضوع کہاں ہے، معلوم نہیں ہو سکا۔',
      'zh': '无法判断这张图片的主体位置。',
    },
    'errSaliencyUnreadable': {
      'en': 'Could not read where the subject is. Try again.',
      'ar': 'تعذّرت قراءة موضع العنصر الرئيسي. حاول مجدداً.',
      'de': 'Die Motivlage konnte nicht gelesen werden. Bitte erneut versuchen.',
      'es': 'No se pudo leer dónde está el sujeto. Inténtalo de nuevo.',
      'fa': 'جای سوژه خوانده نشد. دوباره تلاش کنید.',
      'fr': 'Impossible de lire où se trouve le sujet. Réessayez.',
      'hi': 'मुख्य वस्तु की जगह पढ़ी नहीं जा सकी। फिर कोशिश करें।',
      'id': 'Posisi subjek tidak dapat dibaca. Coba lagi.',
      'it': 'Non è stato possibile leggere dov\'è il soggetto. Riprova.',
      'ja': '被写体の位置を読み取れませんでした。もう一度お試しください。',
      'ko': '피사체 위치를 읽을 수 없습니다. 다시 시도하세요.',
      'pt': 'Não foi possível ler onde está o assunto. Tente de novo.',
      'ru': 'Не удалось прочитать положение объекта. Попробуйте ещё раз.',
      'tr': 'Konunun yeri okunamadı. Tekrar deneyin.',
      'ur': 'موضوع کی جگہ پڑھی نہیں جا سکی۔ دوبارہ کوشش کریں۔',
      'zh': '无法读取主体位置，请重试。',
    },
    'errNoSalientRegion': {
      'en': 'This photo has nothing standing out to frame. Try a photo with a clear subject.',
      'ar': 'لا شيء بارزاً في هذه الصورة لتأطيره. جرّب صورة بعنصر واضح.',
      'de': 'In diesem Foto hebt sich nichts ab. Versuche es mit einem klaren Motiv.',
      'es': 'No hay nada que destaque. Prueba una foto con un sujeto claro.',
      'fa': 'چیز برجسته‌ای در این عکس نیست. عکسی با سوژه واضح امتحان کنید.',
      'fr': 'Rien ne ressort dans cette photo. Essayez avec un sujet net.',
      'hi': 'इस तस्वीर में कुछ उभरता नहीं है। स्पष्ट विषय वाली तस्वीर आज़माएँ।',
      'id': 'Tidak ada yang menonjol di foto ini. Coba foto dengan subjek jelas.',
      'it': 'In questa foto non risalta nulla. Prova con un soggetto chiaro.',
      'ja': 'この写真には切り取れるほど目立つものがありません。被写体がはっきりした写真をお試しください。',
      'ko': '이 사진에는 돋보이는 것이 없습니다. 피사체가 분명한 사진을 사용해 보세요.',
      'pt': 'Nada se destaca nesta foto. Tente uma com assunto claro.',
      'ru': 'На этом фото нечему выделяться. Попробуйте снимок с ясным объектом.',
      'tr': 'Bu fotoğrafta öne çıkan bir şey yok. Konusu net bir fotoğraf deneyin.',
      'ur': 'اس تصویر میں کوئی نمایاں چیز نہیں۔ واضح موضوع والی تصویر آزمائیں۔',
      'zh': '这张图片没有突出的主体。请换一张主体清晰的图片。',
    },
    'errNoColorCast': {
      'en': 'The colours in this photo already look correct, so nothing was changed.',
      'ar': 'الألوان في هذه الصورة تبدو صحيحة بالفعل، لذا لم يُغيَّر شيء.',
      'de': 'Die Farben dieses Fotos wirken bereits korrekt, daher wurde nichts geändert.',
      'es': 'Los colores de esta foto ya parecen correctos, así que no se cambió nada.',
      'fa': 'رنگ‌های این عکس از قبل درست به نظر می‌رسند، بنابراین چیزی تغییر نکرد.',
      'fr': 'Les couleurs de cette photo semblent déjà justes, rien n\'a été modifié.',
      'hi': 'इस तस्वीर के रंग पहले से सही लगते हैं, इसलिए कुछ नहीं बदला गया।',
      'id': 'Warna foto ini sudah terlihat benar, jadi tidak ada yang diubah.',
      'it': 'I colori di questa foto sembrano già corretti, quindi non è cambiato nulla.',
      'ja': 'この写真の色はすでに適切に見えるため、変更していません。',
      'ko': '이 사진의 색은 이미 올바르게 보여 아무것도 바꾸지 않았습니다.',
      'pt': 'As cores desta foto já parecem corretas, então nada foi alterado.',
      'ru': 'Цвета на этом фото уже выглядят верно, поэтому ничего не изменено.',
      'tr': 'Bu fotoğrafın renkleri zaten doğru görünüyor, bu yüzden bir şey değiştirilmedi.',
      'ur': 'اس تصویر کے رنگ پہلے ہی درست لگتے ہیں، اس لیے کچھ تبدیل نہیں ہوا۔',
      'zh': '这张图片的颜色看起来已经正常，因此没有做任何更改。',
    },
    'errNoFaceFound': {
      'en': 'No face was found in this photo. This tool is for photos of people.',
      'ar': 'لم يُعثر على وجه في هذه الصورة. هذه الأداة لصور الأشخاص.',
      'de': 'In diesem Foto wurde kein Gesicht gefunden. Dieses Werkzeug ist für Personenaufnahmen.',
      'es': 'No se encontró ninguna cara. Esta herramienta es para fotos de personas.',
      'fa': 'چهره‌ای در این عکس پیدا نشد. این ابزار برای عکس‌های افراد است.',
      'fr': 'Aucun visage trouvé. Cet outil sert aux photos de personnes.',
      'hi': 'इस तस्वीर में कोई चेहरा नहीं मिला। यह टूल लोगों की तस्वीरों के लिए है।',
      'id': 'Tidak ada wajah di foto ini. Alat ini untuk foto orang.',
      'it': 'Nessun volto trovato. Questo strumento serve per le foto di persone.',
      'ja': 'この写真には顔が見つかりません。このツールは人物写真用です。',
      'ko': '이 사진에서 얼굴을 찾지 못했습니다. 이 도구는 인물 사진용입니다.',
      'pt': 'Nenhum rosto encontrado. Esta ferramenta é para fotos de pessoas.',
      'ru': 'На этом фото не найдено лицо. Инструмент предназначен для портретов.',
      'tr': 'Bu fotoğrafta yüz bulunamadı. Bu araç kişi fotoğrafları içindir.',
      'ur': 'اس تصویر میں کوئی چہرہ نہیں ملا۔ یہ اوزار لوگوں کی تصاویر کے لیے ہے۔',
      'zh': '这张图片中没有找到人脸。此工具适用于人物照片。',
    },
    'errFaceFailed': {
      'en': 'The face could not be brightened in this photo.',
      'ar': 'تعذّر تفتيح الوجه في هذه الصورة.',
      'de': 'Das Gesicht konnte in diesem Foto nicht aufgehellt werden.',
      'es': 'No se pudo aclarar la cara en esta foto.',
      'fa': 'چهره در این عکس روشن نشد.',
      'fr': 'Le visage n\'a pas pu être éclairci sur cette photo.',
      'hi': 'इस तस्वीर में चेहरा उजला नहीं किया जा सका।',
      'id': 'Wajah tidak dapat dicerahkan di foto ini.',
      'it': 'Non è stato possibile schiarire il volto.',
      'ja': 'この写真の顔を明るくできませんでした。',
      'ko': '이 사진의 얼굴을 밝게 할 수 없습니다.',
      'pt': 'Não foi possível clarear o rosto nesta foto.',
      'ru': 'Не удалось осветлить лицо на этом фото.',
      'tr': 'Bu fotoğrafta yüz aydınlatılamadı.',
      'ur': 'اس تصویر میں چہرہ روشن نہیں ہو سکا۔',
      'zh': '无法提亮这张图片中的面部。',
    },
    'errOutOfMemory': {
      'en': 'This photo is too large for this phone. Try a smaller one.',
      'ar': 'هذه الصورة كبيرة على هذا الهاتف. جرّب صورة أصغر.',
      'de': 'Dieses Foto ist zu groß für dieses Telefon. Versuche ein kleineres.',
      'es': 'Esta foto es demasiado grande para este teléfono. Prueba una más pequeña.',
      'fa': 'این عکس برای این گوشی بزرگ است. عکس کوچک‌تری امتحان کنید.',
      'fr': 'Cette photo est trop lourde pour ce téléphone. Essayez-en une plus petite.',
      'hi': 'यह तस्वीर इस फ़ोन के लिए बहुत बड़ी है। छोटी तस्वीर आज़माएँ।',
      'id': 'Foto ini terlalu besar untuk ponsel ini. Coba yang lebih kecil.',
      'it': 'Questa foto è troppo grande per questo telefono. Provane una più piccola.',
      'ja': 'この写真はこの端末には大きすぎます。小さい写真をお試しください。',
      'ko': '이 사진은 이 기기에 너무 큽니다. 더 작은 사진을 사용해 보세요.',
      'pt': 'Esta foto é grande demais para este aparelho. Tente uma menor.',
      'ru': 'Это фото слишком велико для этого телефона. Попробуйте меньшее.',
      'tr': 'Bu fotoğraf bu telefon için çok büyük. Daha küçüğünü deneyin.',
      'ur': 'یہ تصویر اس فون کے لیے بہت بڑی ہے۔ چھوٹی تصویر آزمائیں۔',
      'zh': '这张图片对这台设备来说太大。请换一张小一些的。',
    },
    'errDelegate': {
      'en': 'This phone could not run the model. The result may still work on a smaller photo.',
      'ar': 'تعذّر على هذا الهاتف تشغيل النموذج. قد تنجح صورة أصغر.',
      'de': 'Dieses Telefon konnte das Modell nicht ausführen. Ein kleineres Foto klappt vielleicht.',
      'es': 'Este teléfono no pudo ejecutar el modelo. Puede funcionar con una foto más pequeña.',
      'fa': 'این گوشی نتوانست مدل را اجرا کند. شاید عکس کوچک‌تر جواب دهد.',
      'fr': 'Ce téléphone n\'a pas pu exécuter le modèle. Une photo plus petite peut marcher.',
      'hi': 'यह फ़ोन मॉडल नहीं चला सका। छोटी तस्वीर से हो सकता है।',
      'id': 'Ponsel ini tidak dapat menjalankan model. Foto lebih kecil mungkin berhasil.',
      'it': 'Questo telefono non ha potuto eseguire il modello. Una foto più piccola può funzionare.',
      'ja': 'この端末ではモデルを実行できませんでした。小さい写真なら動く場合があります。',
      'ko': '이 기기에서 모델을 실행할 수 없습니다. 더 작은 사진에서는 될 수 있습니다.',
      'pt': 'Este aparelho não conseguiu rodar o modelo. Uma foto menor pode funcionar.',
      'ru': 'Этот телефон не смог запустить модель. Возможно, сработает на меньшем фото.',
      'tr': 'Bu telefon modeli çalıştıramadı. Daha küçük bir fotoğrafta işe yarayabilir.',
      'ur': 'یہ فون ماڈل نہیں چلا سکا۔ چھوٹی تصویر پر ہو سکتا ہے کام کرے۔',
      'zh': '这台设备无法运行该模型。换一张小一些的图片也许可以。',
    },
    'errPermission': {
      'en': 'The app needs permission to open this file.',
      'ar': 'يحتاج التطبيق إلى إذن لفتح هذا الملف.',
      'de': 'Die App braucht eine Berechtigung, um diese Datei zu öffnen.',
      'es': 'La app necesita permiso para abrir este archivo.',
      'fa': 'برنامه برای باز کردن این فایل به مجوز نیاز دارد.',
      'fr': 'L\'application a besoin d\'une autorisation pour ouvrir ce fichier.',
      'hi': 'इस फ़ाइल को खोलने के लिए ऐप को अनुमति चाहिए।',
      'id': 'Aplikasi perlu izin untuk membuka file ini.',
      'it': 'L\'app ha bisogno del permesso per aprire questo file.',
      'ja': 'このファイルを開くにはアプリの許可が必要です。',
      'ko': '이 파일을 열려면 앱 권한이 필요합니다.',
      'pt': 'O app precisa de permissão para abrir este arquivo.',
      'ru': 'Приложению нужно разрешение, чтобы открыть этот файл.',
      'tr': 'Uygulamanın bu dosyayı açmak için izne ihtiyacı var.',
      'ur': 'ایپ کو یہ فائل کھولنے کے لیے اجازت درکار ہے۔',
      'zh': '应用需要权限才能打开此文件。',
    },
    'errNoSpace': {
      'en': 'There is no free space to save the result.',
      'ar': 'لا توجد مساحة فارغة لحفظ النتيجة.',
      'de': 'Es ist kein freier Speicher zum Speichern des Ergebnisses.',
      'es': 'No hay espacio libre para guardar el resultado.',
      'fa': 'فضای خالی برای ذخیره نتیجه نیست.',
      'fr': 'Il n\'y a pas d\'espace libre pour enregistrer le résultat.',
      'hi': 'नतीजा सहेजने के लिए ख़ाली जगह नहीं है।',
      'id': 'Tidak ada ruang kosong untuk menyimpan hasil.',
      'it': 'Non c\'è spazio libero per salvare il risultato.',
      'ja': '結果を保存する空き容量がありません。',
      'ko': '결과를 저장할 여유 공간이 없습니다.',
      'pt': 'Não há espaço livre para salvar o resultado.',
      'ru': 'Нет свободного места для сохранения результата.',
      'tr': 'Sonucu kaydetmek için boş alan yok.',
      'ur': 'نتیجہ محفوظ کرنے کے لیے خالی جگہ نہیں ہے۔',
      'zh': '没有可用空间来保存结果。',
    },
    'errFileGone': {
      'en': 'That photo is no longer available. Pick it again.',
      'ar': 'هذه الصورة لم تعد متاحة. اخترها مجدداً.',
      'de': 'Dieses Foto ist nicht mehr verfügbar. Wähle es erneut.',
      'es': 'Esa foto ya no está disponible. Elígela otra vez.',
      'fa': 'آن عکس دیگر در دسترس نیست. دوباره انتخابش کنید.',
      'fr': 'Cette photo n\'est plus disponible. Choisissez-la à nouveau.',
      'hi': 'वह तस्वीर अब उपलब्ध नहीं है। दोबारा चुनें।',
      'id': 'Foto itu tidak lagi tersedia. Pilih lagi.',
      'it': 'Quella foto non è più disponibile. Sceglila di nuovo.',
      'ja': 'その写真はもう利用できません。選び直してください。',
      'ko': '그 사진을 더 이상 사용할 수 없습니다. 다시 선택하세요.',
      'pt': 'Essa foto não está mais disponível. Escolha de novo.',
      'ru': 'Это фото больше недоступно. Выберите его снова.',
      'tr': 'O fotoğraf artık kullanılamıyor. Yeniden seçin.',
      'ur': 'وہ تصویر اب دستیاب نہیں۔ دوبارہ منتخب کریں۔',
      'zh': '那张图片已不可用，请重新选择。',
    },
    'errFallback': {
      'en': 'That did not work.',
      'ar': 'لم ينجح ذلك.',
      'de': 'Das hat nicht funktioniert.',
      'es': 'Eso no funcionó.',
      'fa': 'این کارساز نشد.',
      'fr': 'Cela n\'a pas fonctionné.',
      'hi': 'यह काम नहीं आया।',
      'id': 'Itu tidak berhasil.',
      'it': 'Non ha funzionato.',
      'ja': 'うまくいきませんでした。',
      'ko': '잘 되지 않았습니다.',
      'pt': 'Não funcionou.',
      'ru': 'Это не сработало.',
      'tr': 'Bu işe yaramadı.',
      'ur': 'یہ کام نہیں آیا۔',
      'zh': '没有成功。',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'errModelMissingPack': {
      'pack': {'type': 'String'},
    },
  };

  const descriptions = <String, String>{
    'errModelMissingPack':
        'Names the model pack the user needs to download to use this tool.',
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

    final block = StringBuffer('  "$metaKey": {');
    final desc = descriptions[entry.key];
    if (desc != null) block.write('\n    "description": ${jsonEncode(desc)},');
    block.write('\n    "placeholders": ${jsonEncode(entry.value)}\n');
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
