import 'dart:convert';
import 'dart:io';

/// Rewrite the existing `compliancePassed` values so they name the marketplace.
///
/// The key already existed as a bare "Passed" (from the compliance screen, which
/// shows a pass/fail word with no platform in sight). The chat card names the
/// marketplace, so the sentence has to carry `{platform}`; leaving the old value
/// with new placeholder metadata would have produced a method that takes an
/// argument and prints a sentence that ignores it.
void main() {
  const values = <String, String>{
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
  };

  var changed = 0;

  for (final entry in values.entries) {
    final file = File('lib/l10n/app_${entry.key}.arb');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      continue;
    }
    final lines = file.readAsStringSync().split('\n');
    var hit = false;
    for (var i = 0; i < lines.length; i++) {
      final t = lines[i].trim();
      if (!t.startsWith('"compliancePassed":')) continue;
      final trailing = t.endsWith(',') ? ',' : '';
      lines[i] = '  "compliancePassed": ${jsonEncode(entry.value)}$trailing';
      hit = true;
      changed++;
      break;
    }
    if (!hit) stderr.writeln('no compliancePassed in ${file.path}');
    file.writeAsStringSync(lines.join('\n'));
  }

  stdout.writeln('values rewritten: $changed');

  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final v = json['compliancePassed'];
      if (v is! String || !v.contains('{platform}')) {
        stdout.writeln('${file.path}: compliancePassed missing placeholder');
        bad++;
      }
    } catch (e) {
      stdout.writeln('${file.path}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs carry {platform}' : '$bad broken');
  exit(bad == 0 ? 0 : 1);
}
