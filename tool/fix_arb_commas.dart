import 'dart:convert';
import 'dart:io';

/// Repairs the ARBs after tool/add_editor_arb.dart.
///
/// That script's "does the previous line already end with a comma" check was
/// wrong: it looked for lines that do NOT end in a quote, which every ARB value
/// line does, so it never found the real last key and inserted the new block
/// without a separating comma. `"homeWorking": "..."` ended up directly against
/// `"actionText": "..."` and the whole file stopped parsing.
///
/// This walks the files line by line and guarantees exactly one comma after
/// every key line that is followed by another key line. It is idempotent, so it
/// is safe to run on a file that is already correct.
void main() {
  var fixed = 0;

  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    final lines = file.readAsStringSync().split('\n');

    // Only the flat key/value pairs at the top level matter here; every ARB in
    // this project is flat, so a key line is one that starts with a quote after
    // indentation and is followed by a value.
    bool isKey(String l) {
      final t = l.trim();
      return t.startsWith('"') && t.contains('":');
    }

    // A metadata block opener (`"@chatFreeSub": {`) is not a value key, so it
    // must never receive a comma - `{,` is a syntax error. It still has to be
    // *preceded* by a comma though, because it follows the value it describes.
    bool isBlockStart(String l) {
      final t = l.trim();
      return t.startsWith('"@') && t.contains('":') && t.endsWith('{');
    }

    // True when the line before `i` needs a separating comma.
    bool needsCommaBefore(int i) {
      if (i >= lines.length) return false;
      return isKey(lines[i]) || isBlockStart(lines[i]);
    }

    var touched = false;
    for (var i = 0; i < lines.length - 1; i++) {
      if (!isKey(lines[i])) continue;
      // Find the next non-empty line; if it opens another entry - a value key
      // or a metadata block - this line must end with a comma.
      var j = i + 1;
      while (j < lines.length && lines[j].trim().isEmpty) {
        j++;
      }
      if (j >= lines.length) continue;
      if (!needsCommaBefore(j)) continue;
      final trimmed = lines[i].trimRight();
      if (!trimmed.endsWith(',')) {
        lines[i] = '$trimmed,';
        touched = true;
      }
    }

    // Repair the damage an earlier version did: a comma glued straight onto a
    // metadata opener reads `{,`, which no JSON parser accepts.
    for (var i = 0; i < lines.length; i++) {
      final trimmed = lines[i].trimRight();
      if (trimmed.endsWith('{,')) {
        lines[i] = '${trimmed.substring(0, trimmed.length - 2)}{';
        touched = true;
      }
    }

    if (touched) {
      file.writeAsStringSync(lines.join('\n'));
      fixed++;
    }
  }

  // The pass above guarantees a comma between two key lines, which also gives
  // the last key a comma it must not have: JSON has no trailing commas, so
  // `"editorExported": "...",` immediately before `}` is a syntax error. Strip
  // exactly that one.
  var stripped = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    final lines = file.readAsStringSync().split('\n');
    final close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) continue;

    var last = close - 1;
    while (last >= 0 && lines[last].trim().isEmpty) {
      last--;
    }
    if (last < 0) continue;
    final trimmed = lines[last].trimRight();
    if (trimmed.endsWith(',')) {
      lines[last] = trimmed.substring(0, trimmed.length - 1);
      file.writeAsStringSync(lines.join('\n'));
      stripped++;
    }
  }
  stdout.writeln('repaired: $fixed file(s)');
  stdout.writeln('stripped trailing comma from: $stripped file(s)');

  // Re-verify by parsing.
  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      final json =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      stdout.writeln('${file.uri.pathSegments.last}: ${json.length} entries');
    } catch (e) {
      stdout.writeln('${file.uri.pathSegments.last}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs parse' : '$bad still broken');
  exit(bad == 0 ? 0 : 1);
}
