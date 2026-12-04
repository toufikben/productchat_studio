import 'dart:convert';
import 'dart:io';

/// Verifies the ARB edit landed with intact bytes.
///
/// The console renders Arabic as `?` even when the file is correct, so this
/// prints codepoints instead of glyphs - the only check that can tell a right
/// answer from a corrupted one.
void main() {
  for (final code in ['ar', 'fa', 'ur', 'ja', 'ru', 'zh']) {
    final file = File('lib/l10n/app_$code.arb');
    final line = file
        .readAsStringSync()
        .split('\n')
        .firstWhere((l) => l.contains('"actionFaceBrighten"'));
    final raw = line.split(':').sublist(1).join(':').trim();
    final value = jsonDecode(
      raw.endsWith(',') ? raw.substring(0, raw.length - 1) : raw,
    ) as String;
    final points = value.runes
        .map((r) => r.toRadixString(16).toUpperCase().padLeft(4, '0'))
        .join(' ');
    stdout.writeln('$code: $points');
  }

  // Every ARB must parse and carry the key, or the generated localisations
  // silently lose one string.
  var ok = 0;
  for (final f in Directory('lib/l10n').listSync().whereType<File>()) {
    if (!f.path.endsWith('.arb')) continue;
    final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    if (!map.containsKey('actionFaceBrighten')) {
      stderr.writeln('MISSING in ${f.path}');
    } else {
      ok++;
    }
  }
  stdout.writeln('files with the key: $ok');
}
