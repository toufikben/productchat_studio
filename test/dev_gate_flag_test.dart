import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/core/constants.dart';

/// The billing bypass must be off in any build that did not ask for it.
///
/// `AppConstants.devUnlimited` is read by `OperationGate` to skip the pro-only
/// check, the monthly quota and the credit charge. It is a compile-time
/// `bool.fromEnvironment`, so a release build that never passes
/// `--dart-define=DEV_UNLIMITED=true` compiles the branches out entirely - but
/// only as long as the *default* stays false.
///
/// This test fails the moment someone flips that default to make local testing
/// easier, which would ship an app where every operation is free and unmetered.
/// A unit test runs without the define, so it observes exactly the default that
/// a release build would get.
void main() {
  test('the billing bypass is off unless the build opts in', () {
    expect(
      AppConstants.devUnlimited,
      isFalse,
      reason: 'a default of true would make every operation free in release; '
          'pass --dart-define=DEV_UNLIMITED=true for a test build instead',
    );
  });
}
