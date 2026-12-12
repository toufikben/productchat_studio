import 'dart:convert';
import 'dart:io';

/// Adds the two batch transport labels that had no key yet.
///
/// "Cancel" and "Clear" already exist as `cancel` and `clear`, so only pause and
/// resume are new. Both are verbs whose translation differs by context in some
/// languages - Turkish "Duraklat"/"Sürdür" for a process, not the media
/// play/pause pair - so they get their own keys rather than reusing anything.
void main() {
  const keys = <String, Map<String, String>>{
    'batchPause': {
      'en': 'Pause',
      'ar': 'إيقاف مؤقت',
      'de': 'Pausieren',
      'es': 'Pausar',
      'fa': 'توقف موقت',
      'fr': 'Mettre en pause',
      'hi': 'रोकें',
      'id': 'Jeda',
      'it': 'Sospendi',
      'ja': '一時停止',
      'ko': '일시 중지',
      'pt': 'Pausar',
      'ru': 'Приостановить',
      'tr': 'Duraklat',
      'ur': 'روکیں',
      'zh': '暂停',
    },
    'batchResume': {
      'en': 'Resume',
      'ar': 'متابعة',
      'de': 'Fortsetzen',
      'es': 'Reanudar',
      'fa': 'ادامه',
      'fr': 'Reprendre',
      'hi': 'जारी रखें',
      'id': 'Lanjutkan',
      'it': 'Riprendi',
      'ja': '再開',
      'ko': '계속',
      'pt': 'Retomar',
      'ru': 'Продолжить',
      'tr': 'Sürdür',
      'ur': 'جاری رکھیں',
      'zh': '继续',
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
