import 'dart:convert';
import 'dart:io';

/// The last three screens with hard-coded chrome: compare, filters, intensity.
///
/// Their other labels already exist (`actionExport`, `apply`,
/// `settingsLanguage`), so only the missing words are added here - minting
/// near-duplicates of existing keys is what makes translations drift.
void main() {
  const keys = <String, Map<String, String>>{
    'compareTitle': {
      'en': 'Compare',
      'ar': 'مقارنة',
      'de': 'Vergleichen',
      'es': 'Comparar',
      'fa': 'مقایسه',
      'fr': 'Comparer',
      'hi': 'तुलना करें',
      'id': 'Bandingkan',
      'it': 'Confronta',
      'ja': '比較',
      'ko': '비교',
      'pt': 'Comparar',
      'ru': 'Сравнить',
      'tr': 'Karşılaştır',
      'ur': 'موازنہ',
      'zh': '对比',
    },
    'filtersTitle': {
      'en': 'Filters',
      'ar': 'الفلاتر',
      'de': 'Filter',
      'es': 'Filtros',
      'fa': 'فیلترها',
      'fr': 'Filtres',
      'hi': 'फ़िल्टर',
      'id': 'Filter',
      'it': 'Filtri',
      'ja': 'フィルター',
      'ko': '필터',
      'pt': 'Filtros',
      'ru': 'Фильтры',
      'tr': 'Filtreler',
      'ur': 'فلٹرز',
      'zh': '滤镜',
    },
    'filtersIntensity': {
      'en': 'Intensity',
      'ar': 'الشدة',
      'de': 'Stärke',
      'es': 'Intensidad',
      'fa': 'شدت',
      'fr': 'Intensité',
      'hi': 'तीव्रता',
      'id': 'Intensitas',
      'it': 'Intensità',
      'ja': '強さ',
      'ko': '강도',
      'pt': 'Intensidade',
      'ru': 'Интенсивность',
      'tr': 'Yoğunluk',
      'ur': 'شدت',
      'zh': '强度',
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
