import 'dart:convert';
import 'dart:io';

/// The two text operations the OCR engine supports but no key named.
///
/// The engine has three text ops (readLabel, removeText, searchableExport) and
/// the catalogue says so, but only "Read label" had a key. The other two ops
/// were reachable from nothing, which is why the app looked like it had less
/// text capability than it actually has.
void main() {
  const keys = <String, Map<String, String>>{
    'actionRemoveText': {
      'en': 'Erase text',
      'ar': 'امسح النص',
      'de': 'Text löschen',
      'es': 'Borrar texto',
      'fa': 'پاک کردن متن',
      'fr': 'Effacer le texte',
      'hi': 'पाठ मिटाएँ',
      'id': 'Hapus teks',
      'it': 'Cancella testo',
      'ja': 'テキストを消す',
      'ko': '텍스트 지우기',
      'pt': 'Apagar texto',
      'ru': 'Стереть текст',
      'tr': 'Metni sil',
      'ur': 'متن مٹائیں',
      'zh': '擦除文字',
    },
    'actionSearchableExport': {
      'en': 'Searchable image',
      'ar': 'صورة قابلة للبحث',
      'de': 'Durchsuchbares Bild',
      'es': 'Imagen con búsqueda',
      'fa': 'تصویر قابل جست‌وجو',
      'fr': 'Image consultable',
      'hi': 'खोजने योग्य छवि',
      'id': 'Gambar dapat dicari',
      'it': 'Immagine ricercabile',
      'ja': '検索できる画像',
      'ko': '검색 가능한 이미지',
      'pt': 'Imagem pesquisável',
      'ru': 'Изображение с текстом',
      'tr': 'Aranabilir görsel',
      'ur': 'تلاش کرنے کے قابل تصویر',
      'zh': '可搜索图片',
    },
    // Section headings for the expanded dashboard.
    'homeSectionClean': {
      'en': 'Cut and clean',
      'ar': 'القص والتنظيف',
      'de': 'Freistellen und reinigen',
      'es': 'Recortar y limpiar',
      'fa': 'برش و پاک‌سازی',
      'fr': 'Détourer et nettoyer',
      'hi': 'काटें और साफ़ करें',
      'id': 'Potong dan bersihkan',
      'it': 'Ritaglia e pulisci',
      'ja': '切り抜きとクリーニング',
      'ko': '자르기 및 정리',
      'pt': 'Recortar e limpar',
      'ru': 'Вырезать и очистить',
      'tr': 'Kes ve temizle',
      'ur': 'کاٹیں اور صاف کریں',
      'zh': '抠图与清理',
    },
    'homeSectionLight': {
      'en': 'Light and shape',
      'ar': 'الإضاءة والشكل',
      'de': 'Licht und Form',
      'es': 'Luz y forma',
      'fa': 'نور و شکل',
      'fr': 'Lumière et forme',
      'hi': 'प्रकाश और आकार',
      'id': 'Cahaya dan bentuk',
      'it': 'Luce e forma',
      'ja': '光と形',
      'ko': '빛과 형태',
      'pt': 'Luz e forma',
      'ru': 'Свет и форма',
      'tr': 'Işık ve biçim',
      'ur': 'روشنی اور شکل',
      'zh': '光线与外形',
    },
    'homeSectionDetail': {
      'en': 'Detail and sharpness',
      'ar': 'التفاصيل والحدّة',
      'de': 'Details und Schärfe',
      'es': 'Detalle y nitidez',
      'fa': 'جزئیات و وضوح',
      'fr': 'Détail et netteté',
      'hi': 'विवरण और स्पष्टता',
      'id': 'Detail dan ketajaman',
      'it': 'Dettaglio e nitidezza',
      'ja': 'ディテールとシャープさ',
      'ko': '세부와 선명도',
      'pt': 'Detalhe e nitidez',
      'ru': 'Детали и резкость',
      'tr': 'Ayrıntı ve keskinlik',
      'ur': 'تفصیل اور نفاست',
      'zh': '细节与清晰度',
    },
    'homeSectionText': {
      'en': 'Text and checks',
      'ar': 'النصوص والفحوص',
      'de': 'Text und Prüfungen',
      'es': 'Texto y comprobaciones',
      'fa': 'متن و بررسی‌ها',
      'fr': 'Texte et vérifications',
      'hi': 'पाठ और जाँच',
      'id': 'Teks dan pemeriksaan',
      'it': 'Testo e controlli',
      'ja': 'テキストと検査',
      'ko': '텍스트와 점검',
      'pt': 'Texto e verificações',
      'ru': 'Текст и проверки',
      'tr': 'Metin ve denetim',
      'ur': 'متن اور جانچ',
      'zh': '文字与检查',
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
