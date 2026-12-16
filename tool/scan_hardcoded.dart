import 'dart:io';

/// Lists hard-coded user-facing strings that never reach AppLocalizations.
///
/// Heuristic: a single-quoted or double-quoted literal that contains a space
/// and at least one letter, appears inside a Text( / label: / title: /
/// content: / hintText: / tooltip: argument, and is not a key, a path, a log
/// line or a route. It is a scan, not a proof - every hit still needs a look -
/// but it turns "the app is not fully localised" into a list.
void main() {
  final root = Directory('lib');
  final hits = <String, List<String>>{};

  final patterns = <RegExp>[
    RegExp(r'''Text\(\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''label:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''title:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''content:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''hintText:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''tooltip:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''subtitle:\s*['"]([^'"]{4,})['"]'''),
    RegExp(r'''message:\s*['"]([^'"]{4,})['"]'''),
  ];

  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    // Generated l10n is the translation itself.
    if (entity.path.contains('app_localizations')) continue;

    final lines = entity.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('//') || trimmed.startsWith('///')) continue;
      if (trimmed.startsWith('assert(')) continue;

      for (final re in patterns) {
        final m = re.firstMatch(line);
        if (m == null) continue;
        final text = m.group(1)!;
        // Needs a space and a letter to be prose rather than an identifier.
        if (!text.contains(' ') || !RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(text)) {
          continue;
        }
        // Skip obvious non-prose.
        if (text.startsWith('/') ||
            text.startsWith('http') ||
            text.contains('.dart') ||
            text.contains('.png') ||
            text.contains('.jpg')) {
          continue;
        }
        final key = entity.path.replaceAll(r'\', '/');
        hits.putIfAbsent(key, () => []).add('${i + 1}: $text');
      }
    }
  }

  final sorted = hits.keys.toList()..sort();
  var total = 0;
  for (final path in sorted) {
    stdout.writeln('$path  (${hits[path]!.length})');
    for (final h in hits[path]!) {
      stdout.writeln('    $h');
      total++;
    }
  }
  stdout.writeln('\ntotal hard-coded strings: $total across ${sorted.length} files');
}
