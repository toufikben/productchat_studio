import 'dart:convert';
import 'dart:io';

/// Prints the raw codepoints of a line, so a terminal that renders Arabic and
/// CJK as `?` cannot hide whether the bytes are actually right.
void main(List<String> args) {
  final path = args[0];
  final needle = args[1];
  final lines = File(path).readAsStringSync().split('\n');
  for (final line in lines) {
    if (!line.contains(needle)) continue;
    final sb = StringBuffer();
    for (final rune in line.runes) {
      if (rune > 127) {
        sb.write('U+${rune.toRadixString(16).toUpperCase().padLeft(4, '0')} ');
      }
    }
    stdout.writeln(line);
    stdout.writeln('non-ascii: ${sb.toString().trim()}');
  }
}
