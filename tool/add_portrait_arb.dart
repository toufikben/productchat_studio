import 'dart:convert';
import 'dart:io';

/// The two portrait operations the multiclass segmenter now serves.
///
/// The catalogue has advertised `portraitCutout` since the packs were defined
/// and nothing implemented it, which is why it had no key: a label for a button
/// that does not exist. Now that the operation exists, both get named - on the
/// editor toolbar and on the dashboard.
void main() {
  const keys = <String, Map<String, String>>{
    'actionPortraitCutout': {
      'en': 'Person cut-out',
      'ar': 'قص الشخص',
      'de': 'Person freistellen',
      'es': 'Recortar persona',
      'fa': 'برش شخص',
      'fr': 'Détourer la personne',
      'hi': 'व्यक्ति काटें',
      'id': 'Potong orang',
      'it': 'Ritaglia persona',
      'ja': '人物を切り抜く',
      'ko': '인물 누끼',
      'pt': 'Recortar pessoa',
      'ru': 'Вырезать человека',
      'tr': 'Kişiyi kes',
      'ur': 'شخص کاٹیں',
      'zh': '抠出人物',
    },
    'actionBeautyLight': {
      'en': 'Face light',
      'ar': 'إضاءة الوجه',
      'de': 'Gesichtslicht',
      'es': 'Luz de rostro',
      'fa': 'نور چهره',
      'fr': 'Lumière du visage',
      'hi': 'चेहरे की रोशनी',
      'id': 'Cahaya wajah',
      'it': 'Luce viso',
      'ja': '顔の明かり',
      'ko': '얼굴 조명',
      'pt': 'Luz do rosto',
      'ru': 'Свет лица',
      'tr': 'Yüz ışığı',
      'ur': 'چہرے کی روشنی',
      'zh': '面部补光',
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
