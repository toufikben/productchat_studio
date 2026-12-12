import 'dart:convert';
import 'dart:io';

/// Verifies the ARBs after tool/add_editor_arb.dart ran.
///
/// The console renders Arabic as `?`, so "it looked right" proves nothing.
/// This reads every file back, parses it as JSON (which catches a missing
/// comma or a stray brace the append logic could have produced), checks the
/// key count matches across all locales, and prints the codepoints of the
/// Arabic toolbar labels so they can be compared against the intended words.
void main() {
  const expected = [
    'actionText',
    'actionLayers',
    'actionStraighten',
    'actionFixAngle',
    'actionQuality',
    'actionAutoFrame',
    'actionReadLabel',
    'editorTitle',
    'editorReset',
    'editorDone',
    'editorNoImage',
    'editorNoText',
    'editorExportFailed',
    'editorExported',
  ];

  final locales = Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  var bad = 0;
  final counts = <String, int>{};

  for (final file in locales) {
    final locale = file.uri.pathSegments.last
        .replaceAll('app_', '')
        .replaceAll('.arb', '');
    final raw = file.readAsStringSync();
    Map<String, dynamic> json;
    try {
      json = jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      stdout.writeln('$locale: INVALID JSON - $e');
      bad++;
      continue;
    }
    counts[locale] = json.keys.where((k) => !k.startsWith('@')).length;

    final missing = expected.where((k) => !json.containsKey(k)).toList();
    if (missing.isNotEmpty) {
      stdout.writeln('$locale: missing $missing');
      bad++;
    }
    for (final k in expected) {
      final v = json[k];
      if (v is! String || v.trim().isEmpty) {
        stdout.writeln('$locale: "$k" is not a non-empty string');
        bad++;
      }
    }
  }

  stdout.writeln('key counts: $counts');
  final distinct = counts.values.toSet();
  stdout.writeln(distinct.length == 1
      ? 'all locales agree on ${counts.values.first} keys'
      : 'KEY COUNT MISMATCH: $distinct');
  if (distinct.length != 1) bad++;

  // Codepoint dump for the Arabic toolbar labels. Written as hex because the
  // console cannot render the script.
  final ar = jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync())
      as Map<String, dynamic>;
  for (final k in ['actionStraighten', 'actionQuality', 'editorTitle']) {
    final v = ar[k] as String;
    final hex = v.runes
        .map((r) => r.toRadixString(16).toUpperCase().padLeft(4, '0'))
        .join(' ');
    stdout.writeln('ar.$k = $hex');
  }

  stdout.writeln(bad == 0 ? 'OK - no problems' : 'FAILED: $bad problem(s)');
  exit(bad == 0 ? 0 : 1);
}
