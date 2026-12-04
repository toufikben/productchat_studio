import 'dart:convert';
import 'dart:io';

/// Adds the batch dialog's "Add shadow" label.
///
/// `actionShadow` exists but reads "Shadow" - it is a toolbar label, not a verb
/// phrase. The dialog needs the imperative form ("Add shadow" / "أضف ظلاً"), so
/// reusing the toolbar key would have produced a sentence fragment.
void main() {
  const values = <String, String>{
    'en': 'Add shadow',
    'ar': 'أضف ظلاً',
    'de': 'Schatten hinzufügen',
    'es': 'Añadir sombra',
    'fa': 'افزودن سایه',
    'fr': 'Ajouter une ombre',
    'hi': 'छाया जोड़ें',
    'id': 'Tambah bayangan',
    'it': 'Aggiungi ombra',
    'ja': '影を追加',
    'ko': '그림자 추가',
    'pt': 'Adicionar sombra',
    'ru': 'Добавить тень',
    'tr': 'Gölge ekle',
    'ur': 'سایہ شامل کریں',
    'zh': '添加阴影',
  };
  const key = 'batchAddShadow';

  var added = 0;
  for (final entry in values.entries) {
    final file = File('lib/l10n/app_${entry.key}.arb');
    if (!file.existsSync()) continue;
    final lines = file.readAsStringSync().split('\n');
    if (lines.any((l) => l.trim().startsWith('"$key":'))) continue;

    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) continue;

    var last = close - 1;
    while (last >= 0 && lines[last].trim().isEmpty) {
      last--;
    }
    if (last >= 0) {
      final trimmed = lines[last].trimRight();
      if (!trimmed.endsWith(',')) lines[last] = '$trimmed,';
    }
    close = lines.lastIndexWhere((l) => l.trim() == '}');
    lines.insert(close, '  "$key": ${jsonEncode(entry.value)},');

    close = lines.lastIndexWhere((l) => l.trim() == '}');
    last = close - 1;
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
    added++;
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
