import 'dart:convert';
import 'dart:io';

/// Keys for background replacement.
///
/// The preset names are colour names, so each language uses its own word for
/// the colour rather than a transliteration of the English key.
void main() {
  const keys = <String, Map<String, String>>{
    'actionReplaceBg': {
      'en': 'Replace background',
      'ar': 'تغيير الخلفية',
      'de': 'Hintergrund ersetzen',
      'es': 'Reemplazar fondo',
      'fa': 'تغییر پس‌زمینه',
      'fr': 'Remplacer l’arrière-plan',
      'hi': 'पृष्ठभूमि बदलें',
      'id': 'Ganti latar',
      'it': 'Sostituisci sfondo',
      'ja': '背景を変更',
      'ko': '배경 바꾸기',
      'pt': 'Substituir fundo',
      'ru': 'Заменить фон',
      'tr': 'Arka planı değiştir',
      'ur': 'پس منظر تبدیل کریں',
      'zh': '更换背景',
    },
    'backdropWhite': {
      'en': 'White',
      'ar': 'أبيض',
      'de': 'Weiß',
      'es': 'Blanco',
      'fa': 'سفید',
      'fr': 'Blanc',
      'hi': 'सफ़ेद',
      'id': 'Putih',
      'it': 'Bianco',
      'ja': '白',
      'ko': '흰색',
      'pt': 'Branco',
      'ru': 'Белый',
      'tr': 'Beyaz',
      'ur': 'سفید',
      'zh': '白色',
    },
    'backdropLightGrey': {
      'en': 'Light grey',
      'ar': 'رمادي فاتح',
      'de': 'Hellgrau',
      'es': 'Gris claro',
      'fa': 'خاکستری روشن',
      'fr': 'Gris clair',
      'hi': 'हल्का स्लेटी',
      'id': 'Abu muda',
      'it': 'Grigio chiaro',
      'ja': 'ライトグレー',
      'ko': '연회색',
      'pt': 'Cinza claro',
      'ru': 'Светло-серый',
      'tr': 'Açık gri',
      'ur': 'ہلکا سرمئی',
      'zh': '浅灰色',
    },
    'backdropWarmGrey': {
      'en': 'Warm grey',
      'ar': 'رمادي دافئ',
      'de': 'Warngrau',
      'es': 'Gris cálido',
      'fa': 'خاکستری گرم',
      'fr': 'Gris chaud',
      'hi': 'गर्म स्लेटी',
      'id': 'Abu hangat',
      'it': 'Grigio caldo',
      'ja': 'ウォームグレー',
      'ko': '따뜻한 회색',
      'pt': 'Cinza quente',
      'ru': 'Тёплый серый',
      'tr': 'Sıcak gri',
      'ur': 'گرم سرمئی',
      'zh': '暖灰色',
    },
    'backdropCream': {
      'en': 'Cream',
      'ar': 'كريمي',
      'de': 'Creme',
      'es': 'Crema',
      'fa': 'کرم',
      'fr': 'Crème',
      'hi': 'क्रीम',
      'id': 'Krem',
      'it': 'Crema',
      'ja': 'クリーム',
      'ko': '크림',
      'pt': 'Creme',
      'ru': 'Кремовый',
      'tr': 'Krem',
      'ur': 'کریمی',
      'zh': '米色',
    },
    'backdropCharcoal': {
      'en': 'Charcoal',
      'ar': 'فحمي',
      'de': 'Anthrazit',
      'es': 'Carbón',
      'fa': 'زغالی',
      'fr': 'Anthracite',
      'hi': 'कोयला',
      'id': 'Arang',
      'it': 'Antracite',
      'ja': 'チャコール',
      'ko': '차콜',
      'pt': 'Carvão',
      'ru': 'Угольный',
      'tr': 'Antrasit',
      'ur': 'کوئلہ',
      'zh': '炭灰色',
    },
    'backdropContactShadow': {
      'en': 'Contact shadow',
      'ar': 'ظل التلامس',
      'de': 'Kontaktschatten',
      'es': 'Sombra de contacto',
      'fa': 'سایه تماس',
      'fr': 'Ombre de contact',
      'hi': 'संपर्क छाया',
      'id': 'Bayangan kontak',
      'it': 'Ombra di contatto',
      'ja': '接地影',
      'ko': '접지 그림자',
      'pt': 'Sombra de contato',
      'ru': 'Контактная тень',
      'tr': 'Temas gölgesi',
      'ur': 'رابطہ سایہ',
      'zh': '接触阴影',
    },
    'backdropContactShadowHint': {
      'en': 'Makes the product look like it stands on a surface',
      'ar': 'يجعل المنتج يبدو واقفاً على سطح',
      'de': 'Lässt das Produkt auf einer Fläche stehen',
      'es': 'Hace que el producto parezca apoyado en una superficie',
      'fa': 'محصول را طوری نشان می‌دهد که روی سطح ایستاده است',
      'fr': 'Donne l’impression que le produit repose sur une surface',
      'hi': 'उत्पाद को सतह पर खड़ा दिखाता है',
      'id': 'Membuat produk tampak berdiri di atas permukaan',
      'it': 'Fa sembrare che il prodotto sia appoggiato su una superficie',
      'ja': '商品が面の上に置かれているように見せます',
      'ko': '제품이 바닥에 놓인 것처럼 보이게 합니다',
      'pt': 'Faz o produto parecer apoiado numa superfície',
      'ru': 'Создаёт впечатление, что товар стоит на поверхности',
      'tr': 'Ürünü bir yüzeyin üzerinde duruyormuş gibi gösterir',
      'ur': 'پروڈکٹ کو سطح پر کھڑا دکھاتا ہے',
      'zh': '让商品看起来立在平面上',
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
