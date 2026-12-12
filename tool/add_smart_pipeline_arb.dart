import 'dart:convert';
import 'dart:io';

/// Strings for the Smart Product Photo pipeline.
///
/// Two things were wrong here beyond translation:
///
/// 1. `onStep` reported English progress names ("Removing background") and the
///    chat screen stored them in `_error`, so a working pipeline displayed red
///    error text the whole time. Progress and failure are different states and
///    now have different fields; these are the progress words.
/// 2. The engine's failures were English sentences ("Operation cancelled",
///    "Product fidelity check rejected the result"). They now travel as
///    `SMART_*` tokens that `classifyError` recognises, so the sentence is
///    built in the user's language.
void main() {
  const keys = <String, Map<String, String>>{
    'smartStepRemoveBg': {
      'en': 'Removing background',
      'ar': 'إزالة الخلفية',
      'de': 'Hintergrund wird entfernt',
      'es': 'Quitando el fondo',
      'fa': 'حذف پس‌زمینه',
      'fr': 'Suppression du fond',
      'hi': 'बैकग्राउंड हटाया जा रहा है',
      'id': 'Menghapus latar',
      'it': 'Rimozione dello sfondo',
      'ja': '背景を削除中',
      'ko': '배경 제거 중',
      'pt': 'Removendo o fundo',
      'ru': 'Удаление фона',
      'tr': 'Arka plan kaldırılıyor',
      'ur': 'پس منظر ہٹایا جا رہا ہے',
      'zh': '正在移除背景',
    },
    'smartStepReplaceBg': {
      'en': 'Replacing background',
      'ar': 'استبدال الخلفية',
      'de': 'Hintergrund wird ersetzt',
      'es': 'Reemplazando el fondo',
      'fa': 'جایگزینی پس‌زمینه',
      'fr': 'Remplacement du fond',
      'hi': 'बैकग्राउंड बदला जा रहा है',
      'id': 'Mengganti latar',
      'it': 'Sostituzione dello sfondo',
      'ja': '背景を置き換え中',
      'ko': '배경 교체 중',
      'pt': 'Substituindo o fundo',
      'ru': 'Замена фона',
      'tr': 'Arka plan değiştiriliyor',
      'ur': 'پس منظر تبدیل کیا جا رہا ہے',
      'zh': '正在替换背景',
    },
    'smartStepInpaint': {
      'en': 'Filling the masked area',
      'ar': 'ملء المنطقة المحددة',
      'de': 'Maskierter Bereich wird gefüllt',
      'es': 'Rellenando la zona marcada',
      'fa': 'پر کردن ناحیه ماسک‌شده',
      'fr': 'Comblement de la zone masquée',
      'hi': 'चिह्नित क्षेत्र भरा जा रहा है',
      'id': 'Mengisi area bertopeng',
      'it': 'Riempimento dell’area mascherata',
      'ja': 'マスク領域を補完中',
      'ko': '마스크 영역 채우는 중',
      'pt': 'Preenchendo a área mascarada',
      'ru': 'Заполнение области маски',
      'tr': 'Maskelenen alan dolduruluyor',
      'ur': 'منتخب حصے کو بھرا جا رہا ہے',
      'zh': '正在填充蒙版区域',
    },
    'smartStepRelight': {
      'en': 'Correcting lighting',
      'ar': 'تصحيح الإضاءة',
      'de': 'Beleuchtung wird korrigiert',
      'es': 'Corrigiendo la iluminación',
      'fa': 'اصلاح نورپردازی',
      'fr': 'Correction de l’éclairage',
      'hi': 'प्रकाश सुधारा जा रहा है',
      'id': 'Memperbaiki pencahayaan',
      'it': 'Correzione dell’illuminazione',
      'ja': 'ライティングを補正中',
      'ko': '조명 보정 중',
      'pt': 'Corrigindo a iluminação',
      'ru': 'Коррекция освещения',
      'tr': 'Aydınlatma düzeltiliyor',
      'ur': 'روشنی درست کی جا رہی ہے',
      'zh': '正在校正光照',
    },
    'smartStepShadow': {
      'en': 'Creating product shadow',
      'ar': 'إنشاء ظل للمنتج',
      'de': 'Produktschatten wird erzeugt',
      'es': 'Creando la sombra del producto',
      'fa': 'ایجاد سایه محصول',
      'fr': 'Création de l’ombre du produit',
      'hi': 'उत्पाद की छाया बनाई जा रही है',
      'id': 'Membuat bayangan produk',
      'it': 'Creazione dell’ombra del prodotto',
      'ja': '商品の影を作成中',
      'ko': '제품 그림자 생성 중',
      'pt': 'Criando a sombra do produto',
      'ru': 'Создание тени товара',
      'tr': 'Ürün gölgesi oluşturuluyor',
      'ur': 'پروڈکٹ کا سایہ بنایا جا رہا ہے',
      'zh': '正在生成商品阴影',
    },
    'smartStepCrop': {
      'en': 'Framing the product',
      'ar': 'تأطير المنتج',
      'de': 'Produkt wird gerahmt',
      'es': 'Encuadrando el producto',
      'fa': 'قاب‌بندی محصول',
      'fr': 'Cadrage du produit',
      'hi': 'उत्पाद की फ़्रेमिंग हो रही है',
      'id': 'Membingkai produk',
      'it': 'Inquadratura del prodotto',
      'ja': '商品をフレーミング中',
      'ko': '제품 구도 조정 중',
      'pt': 'Enquadrando o produto',
      'ru': 'Кадрирование товара',
      'tr': 'Ürün çerçeveleniyor',
      'ur': 'پروڈکٹ کی فریمنگ ہو رہی ہے',
      'zh': '正在调整商品构图',
    },
    'smartStepEnhance': {
      'en': 'Enhancing detail',
      'ar': 'تحسين التفاصيل',
      'de': 'Details werden verbessert',
      'es': 'Mejorando el detalle',
      'fa': 'بهبود جزئیات',
      'fr': 'Amélioration des détails',
      'hi': 'विवरण सुधारा जा रहा है',
      'id': 'Meningkatkan detail',
      'it': 'Miglioramento dei dettagli',
      'ja': 'ディテールを強調中',
      'ko': '세부 묘사 개선 중',
      'pt': 'Melhorando o detalhe',
      'ru': 'Улучшение деталей',
      'tr': 'Ayrıntılar iyileştiriliyor',
      'ur': 'تفصیلات بہتر کی جا رہی ہیں',
      'zh': '正在增强细节',
    },
    'smartStepFidelity': {
      'en': 'Checking the product still looks right',
      'ar': 'التحقق من بقاء المنتج كما هو',
      'de': 'Prüfung, ob das Produkt unverändert aussieht',
      'es': 'Comprobando que el producto siga igual',
      'fa': 'بررسی اینکه محصول همان‌طور مانده باشد',
      'fr': 'Vérification que le produit est inchangé',
      'hi': 'जाँच कि उत्पाद वैसा ही दिखता है',
      'id': 'Memeriksa produk masih tampak sama',
      'it': 'Verifica che il prodotto sia invariato',
      'ja': '商品が見た目どおりか確認中',
      'ko': '제품이 그대로인지 확인 중',
      'pt': 'Verificando se o produto continua igual',
      'ru': 'Проверка, что товар не изменился',
      'tr': 'Ürünün aynı göründüğü denetleniyor',
      'ur': 'جانچ کہ پروڈکٹ ویسا ہی ہے',
      'zh': '正在检查商品是否保持原样',
    },
    'smartStepCompliance': {
      'en': 'Checking marketplace requirements',
      'ar': 'التحقق من متطلبات المتاجر',
      'de': 'Marktplatz-Anforderungen werden geprüft',
      'es': 'Comprobando los requisitos del marketplace',
      'fa': 'بررسی الزامات بازار',
      'fr': 'Vérification des exigences marketplace',
      'hi': 'मार्केटप्लेस आवश्यकताएँ जाँची जा रही हैं',
      'id': 'Memeriksa persyaratan marketplace',
      'it': 'Verifica dei requisiti del marketplace',
      'ja': 'マーケットプレイス要件を確認中',
      'ko': '마켓플레이스 요구사항 확인 중',
      'pt': 'Verificando os requisitos do marketplace',
      'ru': 'Проверка требований маркетплейса',
      'tr': 'Pazar yeri gereksinimleri denetleniyor',
      'ur': 'مارکیٹ پلیس کی شرائط جانچی جا رہی ہیں',
      'zh': '正在检查电商平台要求',
    },
    'smartStepExport': {
      'en': 'Exporting the result',
      'ar': 'تصدير النتيجة',
      'de': 'Ergebnis wird exportiert',
      'es': 'Exportando el resultado',
      'fa': 'خروجی گرفتن از نتیجه',
      'fr': 'Export du résultat',
      'hi': 'परिणाम निर्यात हो रहा है',
      'id': 'Mengekspor hasil',
      'it': 'Esportazione del risultato',
      'ja': '結果を書き出し中',
      'ko': '결과 내보내는 중',
      'pt': 'Exportando o resultado',
      'ru': 'Экспорт результата',
      'tr': 'Sonuç dışa aktarılıyor',
      'ur': 'نتیجہ ایکسپورٹ ہو رہا ہے',
      'zh': '正在导出结果',
    },
    'smartErrCancelled': {
      'en': 'The run was cancelled.',
      'ar': 'أُلغيت العملية.',
      'de': 'Der Lauf wurde abgebrochen.',
      'es': 'Se canceló el proceso.',
      'fa': 'اجرا لغو شد.',
      'fr': 'Le traitement a été annulé.',
      'hi': 'प्रक्रिया रद्द कर दी गई।',
      'id': 'Proses dibatalkan.',
      'it': 'Elaborazione annullata.',
      'ja': '処理を中止しました。',
      'ko': '작업이 취소되었습니다.',
      'pt': 'O processamento foi cancelado.',
      'ru': 'Обработка отменена.',
      'tr': 'İşlem iptal edildi.',
      'ur': 'کارروائی منسوخ کر دی گئی۔',
      'zh': '处理已取消。',
    },
    'smartErrNoInput': {
      'en': 'That image could not be opened. Pick it again.',
      'ar': 'تعذّر فتح الصورة. اخترها مرة أخرى.',
      'de': 'Das Bild konnte nicht geöffnet werden. Wähle es erneut.',
      'es': 'No se pudo abrir la imagen. Vuelve a elegirla.',
      'fa': 'تصویر باز نشد. دوباره انتخابش کنید.',
      'fr': 'Impossible d’ouvrir l’image. Choisissez-la à nouveau.',
      'hi': 'छवि खोली नहीं जा सकी। इसे फिर से चुनें।',
      'id': 'Gambar tidak dapat dibuka. Pilih lagi.',
      'it': 'Impossibile aprire l’immagine. Sceglila di nuovo.',
      'ja': '画像を開けませんでした。もう一度選択してください。',
      'ko': '이미지를 열 수 없습니다. 다시 선택하세요.',
      'pt': 'Não foi possível abrir a imagem. Escolha novamente.',
      'ru': 'Не удалось открыть изображение. Выберите его снова.',
      'tr': 'Görsel açılamadı. Yeniden seçin.',
      'ur': 'تصویر کھل نہیں سکی۔ دوبارہ منتخب کریں۔',
      'zh': '无法打开该图片，请重新选择。',
    },
    'smartErrAnalysis': {
      'en': 'The image could not be analysed.',
      'ar': 'تعذّر تحليل الصورة.',
      'de': 'Das Bild konnte nicht analysiert werden.',
      'es': 'No se pudo analizar la imagen.',
      'fa': 'تصویر تحلیل نشد.',
      'fr': 'L’image n’a pas pu être analysée.',
      'hi': 'छवि का विश्लेषण नहीं हो सका।',
      'id': 'Gambar tidak dapat dianalisis.',
      'it': 'Impossibile analizzare l’immagine.',
      'ja': '画像を分析できませんでした。',
      'ko': '이미지를 분석할 수 없습니다.',
      'pt': 'Não foi possível analisar a imagem.',
      'ru': 'Не удалось проанализировать изображение.',
      'tr': 'Görsel analiz edilemedi.',
      'ur': 'تصویر کا تجزیہ نہیں ہو سکا۔',
      'zh': '无法分析该图片。',
    },
    'smartErrFidelity': {
      'en': 'The result changed the product too much, so it was not saved. Try '
          'a smaller edit.',
      'ar': 'غيّرت النتيجة المنتج أكثر من اللازم فلم تُحفظ. جرّب تعديلاً أصغر.',
      'de': 'Das Ergebnis hat das Produkt zu stark verändert und wurde nicht '
          'gespeichert. Versuche eine kleinere Bearbeitung.',
      'es': 'El resultado cambió demasiado el producto, así que no se guardó. '
          'Prueba una edición más pequeña.',
      'fa': 'نتیجه محصول را بیش از حد تغییر داد و ذخیره نشد. ویرایش کوچک‌تری '
          'امتحان کنید.',
      'fr': 'Le résultat a trop modifié le produit, il n’a pas été enregistré. '
          'Essayez une retouche plus légère.',
      'hi': 'परिणाम ने उत्पाद को बहुत बदल दिया, इसलिए सहेजा नहीं गया। छोटा '
          'संपादन आज़माएँ।',
      'id':
          'Hasil terlalu mengubah produk, jadi tidak disimpan. Coba suntingan '
              'lebih kecil.',
      'it': 'Il risultato ha modificato troppo il prodotto, quindi non è stato '
          'salvato. Prova una modifica più lieve.',
      'ja': '結果が商品を変えすぎたため保存しませんでした。より小さな編集を'
          'お試しください。',
      'ko': '결과가 제품을 너무 많이 바꿔 저장하지 않았습니다. 더 작은 편집을 '
          '시도하세요.',
      'pt': 'O resultado alterou demais o produto, então não foi guardado. '
          'Tente uma edição menor.',
      'ru': 'Результат слишком сильно изменил товар, поэтому не сохранён. '
          'Попробуйте более мягкую правку.',
      'tr': 'Sonuç ürünü fazla değiştirdiği için kaydedilmedi. Daha küçük bir '
          'düzenleme deneyin.',
      'ur': 'نتیجے نے پروڈکٹ کو بہت بدل دیا، اس لیے محفوظ نہیں کیا گیا۔ چھوٹی '
          'ترمیم آزمائیں۔',
      'zh': '结果对商品的改动过大，因此没有保存。请尝试更小的编辑。',
    },
    'smartErrExport': {
      'en': 'The export did not produce a file.',
      'ar': 'لم يُنتج التصدير أي ملف.',
      'de': 'Der Export hat keine Datei erzeugt.',
      'es': 'La exportación no generó ningún archivo.',
      'fa': 'خروجی هیچ فایلی تولید نکرد.',
      'fr': 'L’export n’a produit aucun fichier.',
      'hi': 'निर्यात से कोई फ़ाइल नहीं बनी।',
      'id': 'Ekspor tidak menghasilkan berkas.',
      'it': 'L’esportazione non ha prodotto alcun file.',
      'ja': '書き出しでファイルが作成されませんでした。',
      'ko': '내보내기에서 파일이 생성되지 않았습니다.',
      'pt': 'A exportação não gerou nenhum arquivo.',
      'ru': 'Экспорт не создал файл.',
      'tr': 'Dışa aktarma bir dosya oluşturmadı.',
      'ur': 'ایکسپورٹ سے کوئی فائل نہیں بنی۔',
      'zh': '导出没有生成文件。',
    },
    'smartErrStep': {
      'en': 'A step in the pipeline failed: {step}',
      'ar': 'فشلت خطوة في المعالجة: {step}',
      'de': 'Ein Schritt der Verarbeitung ist fehlgeschlagen: {step}',
      'es': 'Falló un paso del proceso: {step}',
      'fa': 'یک مرحله از پردازش شکست خورد: {step}',
      'fr': 'Une étape du traitement a échoué : {step}',
      'hi': 'प्रक्रिया का एक चरण विफल रहा: {step}',
      'id': 'Satu langkah pemrosesan gagal: {step}',
      'it': 'Un passaggio dell’elaborazione non è riuscito: {step}',
      'ja': '処理の一部が失敗しました: {step}',
      'ko': '처리 단계가 실패했습니다: {step}',
      'pt': 'Uma etapa do processamento falhou: {step}',
      'ru': 'Один из этапов обработки не удался: {step}',
      'tr': 'İşlemin bir adımı başarısız oldu: {step}',
      'ur': 'کارروائی کا ایک مرحلہ ناکام ہوا: {step}',
      'zh': '处理中的某个步骤失败：{step}',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'smartErrStep': {
      'step': {'type': 'String'},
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
