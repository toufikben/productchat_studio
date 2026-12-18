import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/billing_service.dart';
import '../../services/trial_service.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    super.key,
    this.billing,
    this.initializeBilling = true,
  });

  final BillingService? billing;
  final bool initializeBilling;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  BillingService get _billing => widget.billing ?? billingService;
  TrialService get _trial => trialService;

  @override
  void initState() {
    super.initState();
    if (widget.initializeBilling) _billing.init();
    _billing.addListener(_refresh);
  }

  @override
  void dispose() {
    _billing.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    ref.listen<TrialState>(trialProvider, (_, __) => _refresh());
    return Scaffold(
      appBar: AppBar(title: Text(t.paywallTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _billing.retry,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: [
              if (_billing.loading && !_billing.available)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: LinearProgressIndicator(),
                ),
              // Credits are shown only when they can actually be spent. A Free
              // user never spends them (the monthly allowance is the currency,
              // and no credit pack is offered), so the "Available credits 0"
              // card was dead weight that contradicted the real 26/30 counter
              // directly below it. Measured on the phone, Dec 2026.
              if (_billing.proService.isPro)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bolt),
                    title: Text(t.paywallAvailableCredits),
                    trailing: Text(
                      '${_billing.credits}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (!_billing.proService.isPro) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.photo_outlined),
                    title: Text(t.paywallFreeMonthly),
                    subtitle: Text(t.paywallFreeAnyTool),
                    trailing: Text(
                      '${_billing.freeQuota.remaining}/${AppConstants.freeMonthlyQuota}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
              if (!_billing.proService.isPro &&
                  !ref.watch(trialProvider).hasUsedTrial)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.warning, Color(0xFFFF9500)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer, color: Colors.white, size: 32),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.paywallTrialTitle,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(t.paywallTrialSub,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () async {
                          await _trial.startTrial();
                          if (mounted) setState(() {});
                        },
                        child: Text(t.paywallStart),
                      ),
                    ],
                  ),
                ),
              TextButton.icon(
                onPressed: () => context.push('/promo-code'),
                icon: const Icon(Icons.card_giftcard, size: 18),
                label: Text(t.paywallHavePromo),
              ),
              const SizedBox(height: 20),
              _SectionTitle(t.paywallSectionLifetime),
              _productSection(CreditProducts.lifetime, t),
              const SizedBox(height: 12),
              _SectionTitle(t.paywallSectionSubscriptions),
              _productSection(CreditProducts.monthly, t),
              _productSection(CreditProducts.yearly, t),
              const SizedBox(height: 12),
              _SectionTitle(t.paywallSectionCredits),
              _productSection(CreditProducts.starter, t),
              _productSection(CreditProducts.standard, t),
              _productSection(CreditProducts.largePack, t),
              if (!_billing.available && _billing.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _billing.error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              if (_billing.loading) const LinearProgressIndicator(),
              if (_billing.available && _billing.products.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(t.paywallNotConfigured),
                ),
              if (!_billing.available && !_billing.loading)
                OutlinedButton.icon(
                  onPressed: _billing.retry,
                  icon: const Icon(Icons.refresh),
                  label: Text(t.paywallRetryPlay),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    _billing.available ? _billing.restorePurchases : null,
                icon: const Icon(Icons.restore),
                label: Text(t.settingsRestorePurchases),
              ),
              const SizedBox(height: 16),
              Text(t.paywallFinePrint),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productSection(String productId, AppLocalizations t) {
    final matches = _billing.products.where((p) => p.id == productId);
    if (matches.isEmpty) return const SizedBox.shrink();
    return _productTile(matches.first, t);
  }

  Widget _productTile(ProductDetails product, AppLocalizations t) => Card(
        child: ListTile(
          title: Text(_titleFor(product, t)),
          subtitle: Text(_subtitleFor(product, t)),
          trailing: FilledButton(
            onPressed: _billing.loading ? null : () => _billing.buy(product),
            child: Text(product.price),
          ),
        ),
      );

  String _titleFor(ProductDetails product, AppLocalizations t) {
    if (product.id == CreditProducts.lifetime) return t.paywallLifetimeTitle;
    if (CreditProducts.isSubscription(product.id)) {
      return t.paywallSubTitle(product.title);
    }
    return product.title;
  }

  String _subtitleFor(ProductDetails product, AppLocalizations t) {
    if (product.id == CreditProducts.lifetime) {
      return t.paywallLifetimeSub;
    }
    if (CreditProducts.isSubscription(product.id)) {
      return t.paywallSubSub;
    }
    return t.paywallCreditsCount(CreditProducts.amounts[product.id] ?? 0);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
}
