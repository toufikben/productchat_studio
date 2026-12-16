import 'dart:convert';
import 'dart:io';

/// Adds the eight Smart Analysis suggestion titles and descriptions.
///
/// These are the strings in the card that appears on Chat the moment a photo is
/// picked. They live in `smart_analysis_service.dart`, which is a pure service
/// with no BuildContext, so it cannot localise them itself. The right split is
/// for the service to keep emitting its stable `id` and for the UI to look the
/// words up, which is what this script supplies the keys for.
///
/// Two of the descriptions carry a measurement: the photo's pixel size and the
/// percentage of the frame the product covers. Both use named placeholders so
/// the number stays where the sentence needs it in each language.
void main() {
  const keys = <String, Map<String, String>>{
    'suggestDarkTitle': {
      'en': 'Image is dark',
      'ar': 'الصورة داكنة',
      'de': 'Bild ist zu dunkel',
      'es': 'La imagen está oscura',
      'fa': 'تصویر تاریک است',
      'fr': "L'image est sombre",
      'hi': 'तस्वीर गहरी है',
      'id': 'Gambar terlalu gelap',
      'it': "L'immagine è scura",
      'ja': '画像が暗い',
      'ko': '이미지가 어둡습니다',
      'pt': 'A imagem está escura',
      'ru': 'Фото слишком тёмное',
      'tr': 'Görsel karanlık',
      'ur': 'تصویر تاریک ہے',
      'zh': '图片偏暗',
    },
    'suggestDarkBody': {
      'en': 'Brightness is low. Improve the lighting?',
      'ar': 'الإضاءة منخفضة. تحسين الإضاءة؟',
      'de': 'Die Helligkeit ist niedrig. Beleuchtung verbessern?',
      'es': 'El brillo es bajo. ¿Mejorar la iluminación?',
      'fa': 'روشنایی کم است. نورپردازی بهتر شود؟',
      'fr': "La luminosité est faible. Améliorer l'éclairage ?",
      'hi': 'चमक कम है। रोशनी सुधारें?',
      'id': 'Kecerahan rendah. Perbaiki pencahayaan?',
      'it': 'La luminosità è bassa. Migliorare l\'illuminazione?',
      'ja': '明るさが不足しています。明るくしますか？',
      'ko': '밝기가 낮습니다. 밝게 할까요?',
      'pt': 'O brilho está baixo. Melhorar a iluminação?',
      'ru': 'Яркость низкая. Улучшить освещение?',
      'tr': 'Parlaklık düşük. Işık iyileştirilsin mi?',
      'ur': 'روشنی کم ہے۔ روشنی بہتر کریں؟',
      'zh': '亮度偏低，要提亮吗？',
    },
    'suggestBrightTitle': {
      'en': 'Image is overexposed',
      'ar': 'الصورة مفرطة الإضاءة',
      'de': 'Bild ist überbelichtet',
      'es': 'La imagen está sobreexpuesta',
      'fa': 'تصویر بیش از حد روشن است',
      'fr': "L'image est surexposée",
      'hi': 'तस्वीर ज़्यादा चमकीली है',
      'id': 'Gambar terlalu terang',
      'it': "L'immagine è sovraesposta",
      'ja': '画像が明るすぎる',
      'ko': '이미지가 너무 밝습니다',
      'pt': 'A imagem está superexposta',
      'ru': 'Фото пересвечено',
      'tr': 'Görsel aşırı parlak',
      'ur': 'تصویر زیادہ روشن ہے',
      'zh': '图片过曝',
    },
    'suggestBrightBody': {
      'en': 'Too bright. Reduce the highlights?',
      'ar': 'الإضاءة زائدة. تقليل الإضاءة العالية؟',
      'de': 'Zu hell. Lichter reduzieren?',
      'es': 'Demasiado brillo. ¿Reducir las luces altas?',
      'fa': 'بیش از حد روشن. نورهای بالا کم شوند؟',
      'fr': 'Trop lumineux. Réduire les hautes lumières ?',
      'hi': 'ज़्यादा चमकीला। हाइलाइट कम करें?',
      'id': 'Terlalu terang. Kurangi sorotan?',
      'it': 'Troppo luminosa. Ridurre le alte luci?',
      'ja': '明るすぎます。ハイライトを抑えますか？',
      'ko': '너무 밝습니다. 하이라이트를 줄일까요?',
      'pt': 'Brilho excessivo. Reduzir as luzes altas?',
      'ru': 'Слишком ярко. Уменьшить светлые участки?',
      'tr': 'Çok parlak. Parlak alanlar azaltılsın mı?',
      'ur': 'بہت روشن۔ چمک کم کریں؟',
      'zh': '太亮了，要压低高光吗？',
    },
    'suggestLowResTitle': {
      'en': 'Low resolution',
      'ar': 'دقة منخفضة',
      'de': 'Geringe Auflösung',
      'es': 'Resolución baja',
      'fa': 'وضوح پایین',
      'fr': 'Basse résolution',
      'hi': 'कम रिज़ॉल्यूशन',
      'id': 'Resolusi rendah',
      'it': 'Risoluzione bassa',
      'ja': '解像度が低い',
      'ko': '해상도가 낮습니다',
      'pt': 'Resolução baixa',
      'ru': 'Низкое разрешение',
      'tr': 'Düşük çözünürlük',
      'ur': 'کم ریزولوشن',
      'zh': '分辨率偏低',
    },
    'suggestLowResBody': {
      'en': '{width}×{height}. Enlarge it?',
      'ar': '{width}×{height}. تكبير الصورة؟',
      'de': '{width}×{height}. Vergrößern?',
      'es': '{width}×{height}. ¿Ampliar la imagen?',
      'fa': '{width}×{height}. بزرگ‌تر شود؟',
      'fr': '{width}×{height}. Agrandir l\'image ?',
      'hi': '{width}×{height}। बड़ा करें?',
      'id': '{width}×{height}. Perbesar gambar?',
      'it': '{width}×{height}. Ingrandire l\'immagine?',
      'ja': '{width}×{height}。拡大しますか？',
      'ko': '{width}×{height}. 확대할까요?',
      'pt': '{width}×{height}. Ampliar a imagem?',
      'ru': '{width}×{height}. Увеличить фото?',
      'tr': '{width}×{height}. Görsel büyütülsün mü?',
      'ur': '{width}×{height}۔ تصویر بڑی کریں؟',
      'zh': '{width}×{height}，要放大吗？',
    },
    'suggestBusyBgTitle': {
      'en': 'Complex background',
      'ar': 'خلفية معقّدة',
      'de': 'Unruhiger Hintergrund',
      'es': 'Fondo complejo',
      'fa': 'پس‌زمینه شلوغ',
      'fr': 'Fond chargé',
      'hi': 'पेचीदा पृष्ठभूमि',
      'id': 'Latar terlalu ramai',
      'it': 'Sfondo complesso',
      'ja': '背景がごちゃごちゃ',
      'ko': '배경이 복잡합니다',
      'pt': 'Fundo complexo',
      'ru': 'Пёстрый фон',
      'tr': 'Karmaşık arka plan',
      'ur': 'پیچیدہ پس منظر',
      'zh': '背景杂乱',
    },
    'suggestBusyBgBody': {
      'en': 'Remove the background for a cleaner look?',
      'ar': 'إزالة الخلفية لمظهر أنظف؟',
      'de': 'Hintergrund entfernen für einen klareren Look?',
      'es': '¿Quitar el fondo para un aspecto más limpio?',
      'fa': 'برای نمای تمیزتر پس‌زمینه حذف شود؟',
      'fr': 'Supprimer le fond pour un rendu plus net ?',
      'hi': 'साफ़ लुक के लिए पृष्ठभूमि हटाएँ?',
      'id': 'Hapus latar agar lebih bersih?',
      'it': 'Rimuovere lo sfondo per un aspetto più pulito?',
      'ja': '背景を削除してすっきりさせますか？',
      'ko': '배경을 제거해 깔끔하게 만들까요?',
      'pt': 'Remover o fundo para um visual mais limpo?',
      'ru': 'Убрать фон, чтобы было чище?',
      'tr': 'Daha temiz görünüm için arka plan kaldırılsın mı?',
      'ur': 'صاف ستھری شکل کے لیے پس منظر ہٹائیں؟',
      'zh': '要移除背景让画面更干净吗？',
    },
    'suggestFlatBgTitle': {
      'en': 'Plain background',
      'ar': 'خلفية سادة',
      'de': 'Einfarbiger Hintergrund',
      'es': 'Fondo liso',
      'fa': 'پس‌زمینه ساده',
      'fr': 'Fond uni',
      'hi': 'सादा पृष्ठभूमि',
      'id': 'Latar polos',
      'it': 'Sfondo uniforme',
      'ja': '背景が均一',
      'ko': '단색 배경',
      'pt': 'Fundo liso',
      'ru': 'Однотонный фон',
      'tr': 'Düz arka plan',
      'ur': 'سادہ پس منظر',
      'zh': '背景单一',
    },
    'suggestFlatBgBody': {
      'en': 'Clean cut-out available for this photo',
      'ar': 'قصّ نظيف متاح لهذه الصورة',
      'de': 'Sauberes Freistellen für dieses Foto möglich',
      'es': 'Recorte limpio disponible para esta foto',
      'fa': 'برش تمیز برای این عکس ممکن است',
      'fr': 'Détourage net possible pour cette photo',
      'hi': 'इस तस्वीर के लिए साफ़ कट-आउट उपलब्ध',
      'id': 'Potongan bersih tersedia untuk foto ini',
      'it': 'Ritaglio pulito disponibile per questa foto',
      'ja': 'この写真はきれいに切り抜けます',
      'ko': '이 사진은 깔끔하게 오려낼 수 있습니다',
      'pt': 'Recorte limpo disponível para esta foto',
      'ru': 'Это фото можно чисто вырезать',
      'tr': 'Bu fotoğraf için temiz kesim yapılabilir',
      'ur': 'اس تصویر کے لیے صاف کٹ آؤٹ دستیاب ہے',
      'zh': '这张照片可以干净地抠图',
    },
    'suggestNoShadowTitle': {
      'en': 'No shadow',
      'ar': 'لا يوجد ظل',
      'de': 'Kein Schatten',
      'es': 'Sin sombra',
      'fa': 'بدون سایه',
      'fr': 'Aucune ombre',
      'hi': 'कोई छाया नहीं',
      'id': 'Tanpa bayangan',
      'it': 'Nessuna ombra',
      'ja': '影がない',
      'ko': '그림자 없음',
      'pt': 'Sem sombra',
      'ru': 'Нет тени',
      'tr': 'Gölge yok',
      'ur': 'کوئی سایہ نہیں',
      'zh': '没有阴影',
    },
    'suggestNoShadowBody': {
      'en': 'Add a realistic shadow for depth?',
      'ar': 'إضافة ظل واقعي لإبراز العمق؟',
      'de': 'Realistischen Schatten für Tiefe hinzufügen?',
      'es': '¿Añadir una sombra realista para dar profundidad?',
      'fa': 'برای عمق، سایه واقعی اضافه شود؟',
      'fr': 'Ajouter une ombre réaliste pour la profondeur ?',
      'hi': 'गहराई के लिए वास्तविक छाया जोड़ें?',
      'id': 'Tambahkan bayangan nyata untuk kedalaman?',
      'it': 'Aggiungere un\'ombra realistica per la profondità?',
      'ja': '立体感を出すため影を追加しますか？',
      'ko': '입체감을 위해 사실적인 그림자를 넣을까요?',
      'pt': 'Adicionar uma sombra realista para dar profundidade?',
      'ru': 'Добавить реалистичную тень для объёма?',
      'tr': 'Derinlik için gerçekçi gölge eklensin mi?',
      'ur': 'گہرائی کے لیے حقیقی سایہ شامل کریں؟',
      'zh': '要加一层真实阴影增加立体感吗？',
    },
    'suggestSmallTitle': {
      'en': 'Product looks small',
      'ar': 'المنتج يبدو صغيراً',
      'de': 'Produkt wirkt klein',
      'es': 'El producto se ve pequeño',
      'fa': 'محصول کوچک به نظر می‌رسد',
      'fr': 'Le produit paraît petit',
      'hi': 'उत्पाद छोटा दिखता है',
      'id': 'Produk terlihat kecil',
      'it': 'Il prodotto sembra piccolo',
      'ja': '商品が小さく見える',
      'ko': '제품이 작아 보입니다',
      'pt': 'O produto parece pequeno',
      'ru': 'Товар выглядит мелко',
      'tr': 'Ürün küçük görünüyor',
      'ur': 'مصنوعات چھوٹی لگتی ہے',
      'zh': '商品显得偏小',
    },
    'suggestSmallBody': {
      'en': 'Product fills {percent}% of the frame. Crop closer?',
      'ar': 'المنتج يشغل {percent}% من الإطار. تقريب القص؟',
      'de': 'Produkt füllt {percent}% des Bildes. Näher zuschneiden?',
      'es': 'El producto ocupa el {percent}% del encuadre. ¿Recortar más cerca?',
      'fa': 'محصول {percent}% کادر را پر می‌کند. نزدیک‌تر برش بزنیم؟',
      'fr': 'Le produit occupe {percent} % du cadre. Recadrer de plus près ?',
      'hi': 'उत्पाद फ़्रेम का {percent}% भरता है। और पास से क्रॉप करें?',
      'id': 'Produk mengisi {percent}% bingkai. Pangkas lebih dekat?',
      'it': 'Il prodotto occupa il {percent}% dell\'inquadratura. Ritagliare più vicino?',
      'ja': '商品が画面の{percent}%を占めています。もっと寄ってトリミングしますか？',
      'ko': '제품이 화면의 {percent}%를 차지합니다. 더 가깝게 자를까요?',
      'pt': 'O produto ocupa {percent}% do enquadramento. Recortar mais perto?',
      'ru': 'Товар занимает {percent}% кадра. Обрезать ближе?',
      'tr': 'Ürün karenin %{percent} kadarını dolduruyor. Daha yakın kırpılsın mı?',
      'ur': 'مصنوعات فریم کا {percent}% بھرتی ہے۔ قریب سے کراپ کریں؟',
      'zh': '商品只占画面的 {percent}%，要拉近裁切吗？',
    },
    'suggestAspectTitle': {
      'en': 'Not square',
      'ar': 'ليست مربعة',
      'de': 'Nicht quadratisch',
      'es': 'No es cuadrada',
      'fa': 'مربعی نیست',
      'fr': 'Pas carrée',
      'hi': 'वर्गाकार नहीं',
      'id': 'Tidak persegi',
      'it': 'Non quadrata',
      'ja': '正方形ではない',
      'ko': '정사각형이 아닙니다',
      'pt': 'Não é quadrada',
      'ru': 'Не квадрат',
      'tr': 'Kare değil',
      'ur': 'مربع نہیں',
      'zh': '不是正方形',
    },
    'suggestAspectBody': {
      'en': 'Marketplaces prefer a 1:1 square',
      'ar': 'المتاجر تفضّل مربعاً 1:1',
      'de': 'Marktplätze bevorzugen 1:1',
      'es': 'Los marketplaces prefieren 1:1',
      'fa': 'بازارها نسبت ۱:۱ را ترجیح می‌دهند',
      'fr': 'Les places de marché préfèrent le format 1:1',
      'hi': 'मार्केटप्लेस 1:1 पसंद करते हैं',
      'id': 'Marketplace lebih suka 1:1',
      'it': 'I marketplace preferiscono 1:1',
      'ja': 'マーケットプレイスは1:1が主流です',
      'ko': '마켓플레이스는 1:1을 선호합니다',
      'pt': 'Os marketplaces preferem 1:1',
      'ru': 'Маркетплейсы предпочитают 1:1',
      'tr': 'Pazaryerleri 1:1 tercih eder',
      'ur': 'مارکیٹ پلیسز 1:1 پسند کرتے ہیں',
      'zh': '电商平台更偏好 1:1 方图',
    },
  };

  // Which keys need placeholders, and of what type. `percent` is a string, not
  // an int: the sentence already carries a % sign in most locales, and Turkish
  // puts it before the number, so formatting the number as an int here would
  // fight the translation.
  const placeholders = <String, Map<String, dynamic>>{
    'suggestLowResBody': {
      'width': {'type': 'int'},
      'height': {'type': 'int'},
    },
    'suggestSmallBody': {
      'percent': {'type': 'String'},
    },
  };

  const descriptions = <String, String>{
    'suggestLowResBody':
        'Pixel size of the photo, followed by an offer to enlarge it.',
    'suggestSmallBody':
        'How much of the frame the product covers, as a whole percentage.',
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

  // Metadata goes in a second pass, as whole formatted blocks. Inserting them
  // as single strings rather than line by line is what keeps the earlier `{,`
  // corruption from coming back.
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
    if (desc != null) {
      block.write('\n    "description": ${jsonEncode(desc)},');
    }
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
