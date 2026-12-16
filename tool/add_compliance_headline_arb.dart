import 'dart:convert';
import 'dart:io';

/// The two headline sentences for the marketplace card.
///
/// The card names the marketplace, so the sentence takes its name as a
/// placeholder rather than being written for one of them.
void main() {
  const keys = <String, Map<String, String>>{
    'compliancePassed': {
      'en': 'Ready for {platform}',
      'ar': 'جاهزة لـ {platform}',
      'de': 'Bereit für {platform}',
      'es': 'Lista para {platform}',
      'fa': 'آماده برای {platform}',
      'fr': 'Prête pour {platform}',
      'hi': '{platform} के लिए तैयार',
      'id': 'Siap untuk {platform}',
      'it': 'Pronta per {platform}',
      'ja': '{platform} の準備ができました',
      'ko': '{platform}에 준비됨',
      'pt': 'Pronta para {platform}',
      'ru': 'Готово для {platform}',
      'tr': '{platform} için hazır',
      'ur': '{platform} کے لیے تیار',
      'zh': '已符合 {platform} 要求',
    },
    'complianceNeedsWork': {
      'en': 'Some things to fix for {platform}',
      'ar': 'أمور تحتاج إصلاحاً من أجل {platform}',
      'de': 'Einiges für {platform} zu korrigieren',
      'es': 'Hay cosas que corregir para {platform}',
      'fa': 'چند مورد برای {platform} باید اصلاح شود',
      'fr': 'Quelques points à corriger pour {platform}',
      'hi': '{platform} के लिए कुछ सुधारने योग्य है',
      'id': 'Ada yang perlu diperbaiki untuk {platform}',
      'it': 'Qualcosa da correggere per {platform}',
      'ja': '{platform} 向けに修正が必要です',
      'ko': '{platform}에 맞게 수정할 항목이 있습니다',
      'pt': 'Há coisas a corrigir para {platform}',
      'ru': 'Есть что исправить для {platform}',
      'tr': '{platform} için düzeltilecekler var',
      'ur': '{platform} کے لیے کچھ درست کرنا ہے',
      'zh': '有需要为 {platform} 修正的地方',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'compliancePassed': {
      'platform': {'type': 'String'},
    },
    'complianceNeedsWork': {
      'platform': {'type': 'String'},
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
