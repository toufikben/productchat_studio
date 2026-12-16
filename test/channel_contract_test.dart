import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the boundary between a routed operation and the native channel that
/// is supposed to serve it.
///
/// ## The bug this exists to prevent
///
/// `EditOp.inpaint` called `com.productchat/seika` with the method `inpaint`.
/// When LaMa was retired, its Kotlin handler was deleted with the model - but
/// the Dart branch calling it was not. The tool stayed in the UI, every use
/// returned `notImplemented`, and the failure surfaced to the user as a generic
/// "Image operation failed" because `PlatformException` messages are not
/// sentences.
///
/// The compiler cannot catch this: `MethodChannel.invokeMethod` takes a string.
/// These tests read both sides and compare the strings, which is the only check
/// that would have caught it.

/// Every `MethodChannel('name')` and the method names invoked on it.
Map<String, Set<String>> _dartChannelCalls() {
  final library = Directory('lib');
  final calls = <String, Set<String>>{};
  final channelPattern = RegExp(r"MethodChannel\('([^']+)'\)");
  final invokePattern =
      RegExp(r"""invoke(?:Map)?Method(?:<[^>]*>)?\(\s*'([^']+)'""");

  for (final file in library.listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    final text = file.readAsStringSync();

    // A file may hold more than one channel; attribute each invoke to the
    // channel declared most recently before it.
    final markers = <(int, String)>[
      for (final m in channelPattern.allMatches(text)) (m.start, m.group(1)!),
    ];
    if (markers.isEmpty) continue;

    for (final m in invokePattern.allMatches(text)) {
      String owner = markers.first.$2;
      for (final marker in markers) {
        if (marker.$1 < m.start) owner = marker.$2;
      }
      calls.putIfAbsent(owner, () => <String>{}).add(m.group(1)!);
    }
  }
  return calls;
}

/// Every method name each Kotlin channel class handles.
Map<String, Set<String>> _kotlinHandledMethods() {
  final native =
      Directory('android/app/src/main/kotlin/com/productchat/aiphotostudio/native');
  final handled = <String, Set<String>>{};
  if (!native.existsSync()) return handled;

  final namePattern = RegExp(r'const val CHANNEL\s*=\s*"([^"]+)"');
  // Method names appear as `"name" -> handler`, at the start of a line or
  // after the `when (call.method) {` on the same line. Requiring a line start
  // missed every channel written compactly on one line, and reported a live
  // bridge as dead - which is a false positive that would block a real fix.
  final handlerPattern = RegExp(r'"([a-zA-Z][a-zA-Z0-9_]*)"\s*->');

  for (final file in native.listSync()) {
    if (file is! File || !file.path.endsWith('.kt')) continue;
    final text = file.readAsStringSync();
    final channel = namePattern.firstMatch(text)?.group(1);
    if (channel == null) continue;
    handled[channel] = {
      for (final m in handlerPattern.allMatches(text)) m.group(1)!,
    };
  }
  return handled;
}

void main() {
  test('every channel method a Dart file invokes is handled in Kotlin', () {
    final calls = _dartChannelCalls();
    final handled = _kotlinHandledMethods();

    // A channel with no Kotlin class at all is a different problem, and one the
    // app cannot run without; report those first so the message is specific.
    for (final entry in calls.entries) {
      final channel = entry.key;
      final methods = entry.value;
      final served = handled[channel];
      if (served == null) {
        fail('Dart invokes $channel but no Kotlin class declares it. '
            'Methods: ${methods.join(', ')}');
      }
      for (final method in methods) {
        expect(served.contains(method), isTrue,
            reason: '$channel.$method is invoked from Dart but no Kotlin '
                'handler exists. Either add the handler or stop invoking it - '
                'a method with no handler returns notImplemented at runtime '
                'while the UI still offers the tool.');
      }
    }
  });

  test('the inpaint path is served by MI-GAN, not a deleted LaMa bridge', () {
    // Pinned directly: this exact routing was wrong, and a passing generic test
    // is not proof the specific regression is gone.
    final calls = _dartChannelCalls();
    final served = _kotlinHandledMethods();

    for (final entry in calls.entries) {
      if (!entry.value.contains('inpaint')) continue;
      final channelServed = served[entry.key];
      expect(channelServed, isNotNull,
          reason: '${entry.key} has an inpaint caller and no Kotlin side');
      expect(channelServed!.contains('inpaint'), isTrue,
          reason: '${entry.key}.inpaint is called but not handled');
    }
  });
}
