import 'dart:convert';
import 'dart:io';

/// Adds the four pack names.
///
/// `ModelPack.title` lives on the enum because the *error* path needs it too -
/// telling a user "download Light & Shape" is how a missing model is explained.
/// But an enum has no BuildContext, so the field can only ever hold English.
/// The enum keeps the field for the error path's English fallback and the
/// screen uses these keys, which is the same split the pack subtitles use.
void main() {
  const keys = <String, Map<String, String>>{
    'modelsPackNameCutClean': {
      'en': 'Cut & Clean',
      'ar': 'القص والتنظيف',
      'de': 'Freistellen & Reinigen',
      'es': 'Recortar y limpiar',
      'fa': 'برش و پاک‌سازی',
      'fr': 'Détourer et nettoyer',
      'hi': 'काटें और साफ़ करें',
      'id': 'Potong & Bersihkan',
      'it': 'Ritaglia e pulisci',
      'ja': '切り抜きと消去',
      'ko': '자르기 및 정리',
      'pt': 'Recortar e limpar',
      'ru': 'Вырезать и очистить',
      'tr': 'Kes ve Temizle',
      'ur': 'کاٹیں اور صاف کریں',
      'zh': '抠图与清理',
    },
    'modelsPackNameLightDepth': {
      'en': 'Light & Shape',
      'ar': 'الإضاءة والشكل',
      'de': 'Licht & Form',
      'es': 'Luz y forma',
      'fa': 'نور و شکل',
      'fr': 'Lumière et forme',
      'hi': 'प्रकाश और आकार',
      'id': 'Cahaya & Bentuk',
      'it': 'Luce e forma',
      'ja': '光と立体感',
      'ko': '조명과 형태',
      'pt': 'Luz e forma',
      'ru': 'Свет и форма',
      'tr': 'Işık ve Form',
      'ur': 'روشنی اور شکل',
      'zh': '光影与立体',
    },
    'modelsPackNameDetail': {
      'en': 'Detail & Sharpness',
      'ar': 'التفاصيل والحدّة',
      'de': 'Detail & Schärfe',
      'es': 'Detalle y nitidez',
      'fa': 'جزئیات و وضوح',
      'fr': 'Détail et netteté',
      'hi': 'विवरण और तीक्ष्णता',
      'id': 'Detail & Ketajaman',
      'it': 'Dettaglio e nitidezza',
      'ja': 'ディテールと鮮明さ',
      'ko': '디테일과 선명도',
      'pt': 'Detalhe e nitidez',
      'ru': 'Детали и резкость',
      'tr': 'Detay ve Keskinlik',
      'ur': 'تفصیل اور وضاحت',
      'zh': '细节与清晰度',
    },
    'modelsPackNameText': {
      'en': 'Text & Detection',
      'ar': 'النص والكشف',
      'de': 'Text & Erkennung',
      'es': 'Texto y detección',
      'fa': 'متن و تشخیص',
      'fr': 'Texte et détection',
      'hi': 'टेक्स्ट और पहचान',
      'id': 'Teks & Deteksi',
      'it': 'Testo e rilevamento',
      'ja': 'テキストと検出',
      'ko': '텍스트와 감지',
      'pt': 'Texto e detecção',
      'ru': 'Текст и распознавание',
      'tr': 'Metin ve Algılama',
      'ur': 'متن اور شناخت',
      'zh': '文字与识别',
    },
  };

  var added = 0;
  for (final locale in const [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ]) {
    final file = File('lib/l10n/app_$locale.arb');
    if (!file.existsSync()) continue;
    final lines = file.readAsStringSync().split('\n');
    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) continue;

    for (final entry in keys.entries) {
      if (lines.any((l) => l.trim().startsWith('"${entry.key}":'))) continue;
      final value = entry.value[locale];
      if (value == null) continue;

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
  stdout.writeln('added: $added');

  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      jsonDecode(file.readAsStringSync());
    } catch (e) {
      stdout.writeln('${file.uri.pathSegments.last}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs parse' : '$bad broken');
  exit(bad == 0 ? 0 : 1);
}
