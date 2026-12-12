import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';

/// Every operation must be reachable from a screen the user can actually open.
///
/// The app has had the opposite problem twice. The dashboard once surfaced seven
/// actions against twenty-one implemented operations, and the editor toolbar
/// offered twenty-four tools while five implemented operations had no button
/// anywhere in it. In both cases the work was done, tested, and invisible - and
/// a feature nobody can reach is indistinguishable from a feature that does not
/// exist, while still costing its download.
///
/// This test reads the UI sources and asserts each `EditOp` appears somewhere in
/// them, either as a direct call or as a route that a screen opens. It cannot
/// know whether the button is in a sensible place, but it does catch the case
/// where an operation is added to the enum, wired into `AiService`, and then
/// left with no way to invoke it.
void main() {
  /// The screen files that can start an operation.
  const uiSources = [
    'lib/features/home/home_screen.dart',
    'lib/features/editor/editor_screen.dart',
    'lib/features/editor/editor_controller.dart',
    'lib/features/editor/backdrop_screen.dart',
    'lib/features/editor/tap_to_select_screen.dart',
    'lib/features/editor/publish_screen.dart',
    'lib/features/editor/extend_screen.dart',
    'lib/features/chat/chat_controller.dart',
    'lib/features/batch/batch_screen.dart',
    'lib/features/recipes/recipes_screen.dart',
    'lib/services/smart_product_photo_engine.dart',
  ];

  /// Operations that are orchestration rather than a single-image edit: they are
  /// started by running a batch or a recipe, not by a button of their own.
  const viaOrchestration = {EditOp.batch, EditOp.recipe};

  /// Operations the conversational path can request by name, which counts as
  /// reachable even without a dedicated tile.
  const viaChat = {EditOp.conversational};

  test('the UI source list is not empty, so this test cannot pass vacuously',
      () {
    // A test that iterates over a list that no longer matches the tree would
    // silently assert nothing. Checking the files exist is what makes the rest
    // meaningful.
    for (final path in uiSources) {
      expect(File(path).existsSync(), isTrue,
          reason: '$path was moved or renamed, so this test is checking '
              'nothing for the operations it was meant to cover');
    }
  });

  test('every operation is named in a screen a user can reach', () {
    final combined =
        uiSources.map((p) => File(p).readAsStringSync()).join('\n');

    final unreachable = <String>[
      for (final op in EditOp.values)
        if (!viaOrchestration.contains(op) &&
            !viaChat.contains(op) &&
            !combined.contains('EditOp.${op.name}') &&
            !combined.contains("'${op.name}'"))
          op.name,
    ];

    expect(unreachable, isEmpty,
        reason: 'these operations are implemented but no screen offers them, '
            'so the user cannot reach them and the download that serves them '
            'is paid for nothing: ${unreachable.join(', ')}');
  });

  test('every operation the promise-keeping screens need is still an op', () {
    // The reverse drift: a screen calls `EditOp.something` that was renamed.
    // The compiler catches that, but this pins the three newest so a rename is
    // deliberate rather than incidental.
    expect(
        EditOp.values,
        containsAll([
          EditOp.replaceBg,
          EditOp.tapToSelect,
          EditOp.publish,
          EditOp.beautyLight,
          EditOp.portraitCutout,
        ]));
  });
}
