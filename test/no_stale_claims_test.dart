import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against buttons whose label promises something their handler does not
/// do, and against the app advertising algorithms it no longer ships.
///
/// Both defects were real. The chat screen's "Remove background (PatchMatch)"
/// button pushed the editor with the photo loaded and never removed anything -
/// the user had to find the background tool themselves - and "PatchMatch" had
/// been retired in favour of BiRefNet, so the label named an algorithm that is
/// not in the binary. The Free-tier subtitle on the same screen said
/// "PatchMatch only", which both repeated the dead name and understated what a
/// Free user can do: every tool except two is available, limited by a monthly
/// allowance rather than by tool.
///
/// These are source-level assertions because the defect is a mismatch between a
/// string and the code beside it; a widget test would happily press the button
/// and see the editor open, which is exactly the wrong behaviour.
void main() {
  String source(String path) {
    final file = File(path);
    expect(file.existsSync(), isTrue, reason: '$path is missing');
    return file.readAsStringSync();
  }

  test('no shipped source still names PatchMatch', () {
    // PatchMatch was replaced by BiRefNet. Any remaining mention in user-facing
    // text is a stale label naming a service that is not in the binary.
    //
    // Comments are skipped on purpose: several of them explain this very
    // defect, and deleting the explanation to satisfy a scanner would trade a
    // reader's understanding for a green tick. What must not survive is the
    // name being shown to a user, so the check looks at string literals only.
    final offenders = <String>[];
    final literal = RegExp(r'''(['"])[^'"]*PatchMatch[^'"]*\1''',
        caseSensitive: false);

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains('app_localizations')) continue;

      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final trimmed = lines[i].trimLeft();
        if (trimmed.startsWith('//')) continue;
        if (literal.hasMatch(lines[i])) {
          offenders.add('${entity.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty,
        reason: 'PatchMatch is not in the app any more; background removal is '
            'BiRefNet. These string literals still show the dead name: '
            '$offenders');
  });

  test('the chat remove-background button actually removes the background', () {
    final chat = source('lib/features/chat/chat_screen.dart');

    // The button must be wired to a handler that runs the operation, not one
    // that navigates. Navigation leaves the work undone while the label claims
    // it is done.
    expect(chat.contains('_runRemoveBg'), isTrue,
        reason: 'the remove-background button is not wired to a handler that '
            'runs the operation');

    final handler = RegExp(
      r'Future<void> _runRemoveBg\(\) async \{(.*?)\n  \}',
      dotAll: true,
    ).firstMatch(chat);
    expect(handler, isNotNull,
        reason: '_runRemoveBg is referenced but not defined');
    final body = handler!.group(1)!;

    expect(body.contains('OperationGate()'), isTrue,
        reason: 'the handler must go through OperationGate, or it skips the '
            'quota, the Free watermark and the credit charge');
    expect(body.contains('EditOp.removeBg'), isTrue,
        reason: 'the handler does not actually run background removal');
    expect(body.contains('context.push'), isFalse,
        reason: 'the handler navigates instead of doing the work, which is the '
            'defect this test exists for');
  });

  test('the Free-tier subtitle does not claim a single tool', () {
    final chat = source('lib/features/chat/chat_screen.dart');
    // Only the code matters here: the comment above the subtitle quotes the old
    // wording deliberately, to explain why it changed.
    final code = chat
        .split('\n')
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(code.contains('PatchMatch only'), isFalse);
    // The real rule: any tool, a monthly allowance. Assert the allowance is
    // quoted from the constant rather than typed as a number that can drift.
    expect(chat.contains('AppConstants.freeMonthlyQuota'), isTrue,
        reason: 'the subtitle should quote the quota constant, so a change to '
            'the allowance cannot leave the screen lying');
  });

  test('no shipped screen hard-codes the monthly quota', () {
    // "3 monthly images" was typed into the paywall, the settings screen and
    // the FAQ. When the allowance changes those three screens would keep
    // describing the old policy, and nothing would fail.
    final offenders = <String>[];
    final typed = RegExp(r'\b3\s+(free\s+)?(monthly\s+)?images\b',
        caseSensitive: false);

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains('app_localizations')) continue;

      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        if (typed.hasMatch(lines[i])) offenders.add('${entity.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty,
        reason: 'the monthly allowance is a constant; these places type the '
            'number instead: $offenders');
  });
}
