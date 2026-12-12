import 'dart:convert';
import 'dart:io';

/// Adds `actionFaceBrighten` to every ARB, right after `actionWhiteBalance`.
///
/// A script rather than PowerShell: `Get-Content` + `WriteAllLines` corrupts
/// UTF-8, and the console renders Arabic as `?` even when the bytes are right,
/// so the only safe check is a codepoint read afterwards.
void main() {
  const translations = <String, String>{
    'en': 'Brighten face',
    'ar': 'تفتيح الوجه',
    'de': 'Gesicht aufhellen',
    'es': 'Iluminar rostro',
    'fa': 'روشن‌کردن چهره',
    'fr': 'Éclaircir le visage',
    'hi': 'चेहरा चमकाएँ',
    'id': 'Cerahkan wajah',
    'it': 'Schiarisci il viso',
    'ja': '顔を明るく',
    'ko': '얼굴 밝게',
    'pt': 'Iluminar rosto',
    'ru': 'Осветлить лицо',
    'tr': 'Yüzü aydınlat',
    'ur': 'چہرہ روشن کریں',
    'zh': '提亮面部',
  };

  var changed = 0;
  var skipped = 0;

  for (final entry in translations.entries) {
    final file = File('lib/l10n/app_${entry.key}.arb');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      continue;
    }

    final lines = file.readAsStringSync().split('\n');
    if (lines.any((l) => l.contains('"actionFaceBrighten"'))) {
      skipped++;
      continue;
    }

    // Anchor on the existing key so the new one lands beside the other action
    // labels rather than at the end of the file, where it would drift away from
    // them on the next hand edit.
    final index = lines.indexWhere((l) => l.contains('"actionWhiteBalance"'));
    if (index < 0) {
      stderr.writeln('anchor not found in ${file.path}');
      continue;
    }

    final anchor = lines[index];
    final indent = anchor.substring(0, anchor.indexOf('"'));
    // Keep the anchor's trailing comma: the new line must not end the object.
    lines.insert(index + 1, '$indent"actionFaceBrighten": '
        '${jsonEncode(entry.value)},');
    file.writeAsStringSync(lines.join('\n'));
    changed++;
  }

  stdout.writeln('changed: $changed, already present: $skipped');
}
