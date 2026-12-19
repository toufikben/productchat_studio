import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/core/constants.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/free_quota_service.dart';
import 'package:productchat_studio/services/storage_service.dart';

/// The monthly allowance must survive its reader.
///
/// A `StateNotifierProvider` disposes the notifier it hands out. The provider
/// used to return `billingService.freeQuota` - the app-wide instance owned by
/// `BillingService` - so the first `ProviderScope` to be torn down disposed it
/// and every later read threw
/// `Bad state: Tried to use FreeQuotaService after dispose`. On a device that
/// is a hot restart or a second scope; in `test/home_layout_test.dart` it made
/// four unrelated layout assertions fail because the dashboard could not build.
void main() {
  BillingService freshBilling() =>
      BillingService(storage: StorageService());

  test('a scope can be torn down without disposing the app-wide quota', () {
    final billing = freshBilling();

    final first = ProviderContainer(
      overrides: [billingProvider.overrideWith((ref) => billing)],
    );
    expect(first.read(freeQuotaProvider).remaining, greaterThan(0));
    first.dispose();

    // A second scope reads the same BillingService, exactly as a rebuilt tree
    // or a hot restart does.
    final second = ProviderContainer(
      overrides: [billingProvider.overrideWith((ref) => billing)],
    );
    addTearDown(second.dispose);

    expect(() => billing.freeQuota.remaining, returnsNormally,
        reason: 'the container disposed the notifier it did not own');
    expect(second.read(freeQuotaProvider).remaining, greaterThan(0));
  });

  test('a consume through BillingService still updates the watcher', () async {
    final billing = freshBilling();
    final container = ProviderContainer(
      overrides: [billingProvider.overrideWith((ref) => billing)],
    );
    addTearDown(container.dispose);

    final before = container.read(freeQuotaProvider).remaining;
    // The chat controller charges through `billing.freeQuota`, not through the
    // provider, so the view has to mirror the service rather than shadow it.
    await billing.freeQuota.consume();
    container.invalidate(freeQuotaProvider);

    expect(container.read(freeQuotaProvider).remaining, before - 1);
  });

  test('a refund through BillingService is mirrored too', () async {
    final billing = freshBilling();
    final container = ProviderContainer(
      overrides: [billingProvider.overrideWith((ref) => billing)],
    );
    addTearDown(container.dispose);

    await billing.freeQuota.consume();
    container.invalidate(freeQuotaProvider);
    final charged = container.read(freeQuotaProvider).remaining;
    await billing.freeQuota.refundOne();
    container.invalidate(freeQuotaProvider);

    expect(container.read(freeQuotaProvider).remaining, charged + 1,
        reason: 'a failed edit gives its slot back, and the pill must say so');
  });

  test('the live mirror updates without a rewatch', () async {
    // The pill watches continuously, so the view has to push the new value
    // through its own `state` when the service moves - a stale mirror would
    // leave "26/30" on screen after the user had spent one.
    final billing = freshBilling();
    final container = ProviderContainer(
      overrides: [billingProvider.overrideWith((ref) => billing)],
    );
    addTearDown(container.dispose);

    final seen = <int>[];
    container.listen(freeQuotaProvider, (_, next) => seen.add(next.remaining),
        fireImmediately: true);

    await billing.freeQuota.consume();

    expect(seen.first, AppConstants.freeMonthlyQuota);
    expect(seen.last, AppConstants.freeMonthlyQuota - 1,
        reason: 'the view must mirror the service, not snapshot it');
  });
}
