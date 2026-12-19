import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../core/constants.dart';

import 'free_quota_service.dart';
import 'pro_service.dart';
import 'storage_service.dart';
import 'payment_history_service.dart';
import 'refund_service.dart';

/// Google Play product catalog.
class CreditProducts {
  static const starter = 'credits_100';
  static const standard = 'credits_500';
  static const largePack = 'credits_1200';
  static const monthly = 'pro_monthly';
  static const yearly = 'pro_yearly';
  static const lifetime = 'lifetime';

  static const amounts = <String, int>{
    starter: 100,
    standard: 500,
    largePack: 1200,
  };

  static const consumableIds = <String>{starter, standard, largePack};
  static const subscriptionIds = <String>{monthly, yearly};
  static const nonConsumableIds = <String>{lifetime};
  static const ids = <String>{
    ...consumableIds,
    ...subscriptionIds,
    ...nonConsumableIds,
  };

  static bool isSubscription(String productId) =>
      subscriptionIds.contains(productId);
  static bool isNonConsumable(String productId) =>
      nonConsumableIds.contains(productId);
  static bool isEntitlement(String productId) =>
      isSubscription(productId) || isNonConsumable(productId);
  static int? creditsFor(String productId) => amounts[productId];

  static bool shouldGrantCredits({
    required PurchaseStatus status,
    required String productId,
    required String? purchaseId,
  }) =>
      status == PurchaseStatus.purchased &&
      consumableIds.contains(productId) &&
      purchaseId != null &&
      purchaseId.trim().isNotEmpty &&
      creditsFor(productId) != null;
}

class CreditsLedger {
  CreditsLedger(this.storage);

  final StorageService storage;
  static const _balanceKey = 'credits.balance';
  static const _processedKey = 'credits.processedPurchases';

  int get balance => (storage.get(_balanceKey) as int?) ?? 0;

  Set<String> get processedPurchaseIds =>
      ((storage.get(_processedKey) as List?)?.whereType<String>().toSet()) ??
      <String>{};

  Future<void> addOnce(
      {required String purchaseId, required int amount}) async {
    if (amount <= 0 ||
        purchaseId.trim().isEmpty ||
        processedPurchaseIds.contains(purchaseId)) {
      return;
    }
    final processed = processedPurchaseIds..add(purchaseId);
    await storage.set(_balanceKey, balance + amount);
    await storage.set(_processedKey, processed.toList(growable: false));
  }

  Future<bool> spend(int amount) async {
    if (amount <= 0 || balance < amount) return false;
    await storage.set(_balanceKey, balance - amount);
    return true;
  }

  /// Removes granted credits after a refund, clamped at zero.
  Future<void> clawback(int amount) async {
    if (amount <= 0) return;
    final deducted = balance >= amount ? amount : balance;
    await storage.set(_balanceKey, balance - deducted);
  }

  /// Adds credits outside of a Play purchase (promos, referrals, refunds).
  /// All non-purchase credit grants must go through here so every wallet in
  /// the UI shows the same balance.
  Future<void> grant(int amount) async {
    if (amount <= 0) return;
    await storage.set(_balanceKey, balance + amount);
  }
}

class BillingService extends ChangeNotifier {
  BillingService({InAppPurchase? store, StorageService? storage})
      : _store = store,
        ledger = CreditsLedger(storage ?? storageService),
        freeQuota = FreeQuotaService(storage: storage ?? storageService),
        proService = ProService(storage: storage ?? storageService);

  final InAppPurchase? _store;
  InAppPurchase get _storeOrDefault => _store ?? InAppPurchase.instance;
  final CreditsLedger ledger;
  final FreeQuotaService freeQuota;
  final ProService proService;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  List<ProductDetails> products = const [];
  bool available = false;
  bool loading = false;
  String? error;
  PurchaseStatus? lastPurchaseStatus;
  String? lastPurchaseProductId;
  String? lastEntitlementProductId;
  Future<void>? _initFuture;

  static const _billingTimeout = Duration(seconds: 15);

  int get credits => ledger.balance;
  bool canSpend(int amount) => amount <= 0 || credits >= amount;

  Future<bool> spend(int amount) async {
    if (amount <= 0) return true;
    final spent = await ledger.spend(amount);
    if (spent) notifyListeners();
    return spent;
  }

  Future<void> grantCredits(int amount) async {
    if (amount <= 0) return;
    await ledger.grant(amount);
    notifyListeners();
  }

  Future<void> init() => _initFuture ??= _initialize();

  Future<void> retry() async {
    if (loading) return;
    // Cancel the previous stream listener before re-initializing, otherwise
    // every retry attaches a second listener and purchases grant credits
    // twice.
    await _subscription?.cancel();
    _subscription = null;
    _initFuture = null;
    await init();
  }

  Future<void> _initialize() async {
    try {
      final store = _storeOrDefault;
      _subscription = store.purchaseStream.listen(
        _handlePurchasesSafely,
        onError: (Object value) {
          error = value.toString();
          loading = false;
          notifyListeners();
        },
      );
      available = await store.isAvailable().timeout(_billingTimeout);
      if (!available) {
        error = 'Google Play Billing is unavailable on this device.';
        return;
      }
      final response = await store
          .queryProductDetails(CreditProducts.ids)
          .timeout(_billingTimeout);
      products = response.productDetails;
      if (response.error != null) error = response.error!.message;
      if (response.notFoundIDs.isNotEmpty) {
        error = 'Products not configured: ${response.notFoundIDs.join(', ')}';
      }
      await _restoreFromStore(store);
    } catch (value) {
      available = false;
      error = _friendlyBillingError(value);
    } finally {
      notifyListeners();
    }
  }

  Future<void> _handlePurchasesSafely(List<PurchaseDetails> purchases) async {
    try {
      await _handlePurchases(purchases);
    } catch (value) {
      error = _friendlyBillingError(value);
      loading = false;
      notifyListeners();
    }
  }

  Future<void> buy(ProductDetails product) async {
    await init();
    if (!available || loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final purchaseParam = PurchaseParam(productDetails: product);
      final sent = CreditProducts.isEntitlement(product.id)
          ? await _storeOrDefault.buyNonConsumable(purchaseParam: purchaseParam)
          : await _storeOrDefault.buyConsumable(
              purchaseParam: purchaseParam,
              autoConsume: true,
            );
      if (!sent) error = 'Google Play did not start the purchase.';
    } catch (value) {
      error = _friendlyBillingError(value);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    await init();
    if (!available || loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _restoreFromStore(_storeOrDefault);
    } catch (value) {
      error = _friendlyBillingError(value);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _restoreFromStore(InAppPurchase store) =>
      store.restorePurchases().timeout(_billingTimeout);

  String _friendlyBillingError(Object value) {
    if (value is TimeoutException) {
      return 'Google Play did not respond. Check your connection and try again.';
    }
    final text = value.toString();
    final normalized = text.toLowerCase();
    if (normalized.contains('item_not_found') ||
        normalized.contains('could not be found')) {
      return 'This product is not available in Google Play for this app version.';
    }
    if (normalized.contains('item_unavailable')) {
      return 'This product is currently unavailable.';
    }
    return text.replaceFirst('Exception: ', '');
  }

  /// Computes the local expiry of a restored subscription from the Play
  /// transaction timestamp (epoch milliseconds, start of the current cycle).
  static DateTime? _restoredExpiry(String? transactionDate, Duration cycle) {
    final millis = int.tryParse(transactionDate ?? '');
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis).add(cycle);
  }

  /// Refunds never surface on purchaseStream; they only appear as purchases
  /// missing from a fresh query. Real-time refund webhooks (server-side) are
  /// the reliable path; locally we deactivate on `expired` and log cancels.
  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    // Fix H3: حدّد loading قبل الـ loop بناءً على وجود أي pending في الدفعة
    // الكاملة. الإصدار السابق كان يُعيّن loading لكل عنصر داخل الـ loop،
    // فينتهي بقيمة آخر عنصر بغض النظر عن الحالة الفعلية الكلية.
    final hasPending = purchases.any((p) => p.status == PurchaseStatus.pending);
    loading = hasPending;

    for (final purchase in purchases) {
      lastPurchaseStatus = purchase.status;
      lastPurchaseProductId = purchase.productID;

      if (purchase.status == PurchaseStatus.canceled) {
        if (CreditProducts.isEntitlement(purchase.productID)) {
          await proService.deactivate();
        }
        await RefundService().logRefund(
          productId: purchase.productID,
          reason: 'cancelled',
          creditsRefunded: 0,
        );
      } else if (purchase.status == PurchaseStatus.error) {
        error = purchase.error?.message ?? 'Purchase failed.';
      } else if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (CreditProducts.isEntitlement(purchase.productID)) {
          lastEntitlementProductId = purchase.productID;
          final verificationData =
              purchase.verificationData.serverVerificationData.trim();
          if (purchase.productID == CreditProducts.lifetime &&
              verificationData.isNotEmpty) {
            await proService.activateLifetime(
                verificationData: verificationData);
            error = proService.isLifetime
                ? null
                : 'Lifetime purchase could not be stored safely.';
          } else if (CreditProducts.isSubscription(purchase.productID) &&
              verificationData.isNotEmpty) {
            final duration = purchase.productID == CreditProducts.monthly
                ? const Duration(days: 30)
                : const Duration(days: 365);
            if (purchase.status == PurchaseStatus.purchased) {
              if (purchase.productID == CreditProducts.monthly) {
                await proService.activateMonthly(
                    verificationData: verificationData);
              } else {
                await proService.activateYearly(
                    verificationData: verificationData);
              }
            } else {
              // Restored subscriptions must NOT re-add a full period on every
              // launch. Anchor the expiry to the actual Play transaction time
              // (the start of the current billing cycle) so a restored or
              // cancelled-then-expired subscription cannot extend Pro
              // indefinitely.
              final restoredExpiry =
                  _restoredExpiry(purchase.transactionDate, duration);
              if (restoredExpiry == null) {
                error = 'Restored purchase is missing its transaction date.';
              } else {
                await proService.restoreFromPurchase(
                  productId: purchase.productID,
                  verificationData: verificationData,
                  expiry: restoredExpiry,
                );
              }
            }
            error = proService.isPro
                ? null
                : (error ?? 'Subscription could not be stored safely.');
          } else {
            error = 'Purchase verification data was unavailable.';
          }
        } else if (!CreditProducts.shouldGrantCredits(
          status: purchase.status,
          productId: purchase.productID,
          purchaseId: purchase.purchaseID,
        )) {
          error = purchase.status == PurchaseStatus.restored
              ? 'Consumed credit purchases cannot be restored locally.'
              : 'Purchase could not be verified.';
        } else {
          final amount = CreditProducts.creditsFor(purchase.productID);
          final purchaseId = purchase.purchaseID;
          if (purchaseId == null || amount == null) {
            error = 'Purchase could not be verified.';
          } else {
            await ledger.addOnce(purchaseId: purchaseId, amount: amount);
            error = null;
          }
        }
      }

      if (purchase.status == PurchaseStatus.purchased && error == null) {
        await PaymentHistoryService().add(PaymentRecord(
          id: purchase.purchaseID ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          productId: purchase.productID,
          productName: _productName(purchase.productID),
          amount: _productAmount(purchase.productID),
          currency: 'USD',
          status: 'completed',
          date: DateTime.now(),
        ));
      }

      if (purchase.pendingCompletePurchase &&
          purchase.status != PurchaseStatus.pending) {
        try {
          await _storeOrDefault.completePurchase(purchase);
        } catch (value) {
          error = 'Google Play could not finalize this purchase: $value';
        }
      }
    }

    // Fix H3: بعد الـ loop نُعيد تقييم loading بناءً على الحالة الفعلية.
    loading = false;
    notifyListeners();
  }

  String _productName(String id) => AppConstants.displayNames[id] ?? id;

  double _productAmount(String id) {
    const known = <String, double>{
      AppConstants.iapProMonthly: 4.99,
      AppConstants.iapProYearly: 9.99,
      AppConstants.iapCredits100: 4.99,
      AppConstants.iapCredits500: 19.99,
      AppConstants.iapCredits1200: 39.99,
      AppConstants.iapLifetime: 19.99,
    };
    return known[id] ?? 0.0;
  }

  /// Detaches the purchase stream but does **not** mark the notifier disposed.
  ///
  /// Riverpod's `ChangeNotifierProvider` disposes the notifier it handed out
  /// when its `ProviderScope` is torn down, and `billingProvider` hands out the
  /// process-wide [billingService] singleton. Calling `super.dispose()` there
  /// marked the singleton dead, so the *next* scope to read it threw
  /// `A BillingService was used after being disposed`: a second
  /// `ProviderContainer` (test/free_quota_provider_test.dart), a rebuilt tree,
  /// or a hot restart - after which the credits pill, the paywall and
  /// `BillingService.freeQuota` were all unusable for the rest of the process.
  ///
  /// Keeping the notifier live is safe: the element removes its own listener
  /// before calling this, the only other resource is the purchase stream, and
  /// [init] re-subscribes when it runs again.
  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}

final billingService = BillingService();

/// The single shared BillingService as a listenable provider, so every widget
/// that shows credits/Pro reflects the same ledger immediately.
final billingProvider =
    ChangeNotifierProvider<BillingService>((_) => billingService);
