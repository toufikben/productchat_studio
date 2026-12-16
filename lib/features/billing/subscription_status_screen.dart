import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';
import '../../services/pro_service.dart';
import '../../services/billing_service.dart';
import '../../services/trial_service.dart';
import '../../services/free_quota_service.dart';
import '../../services/payment_history_service.dart';
import '../../widgets/app_widgets.dart';

class SubscriptionStatusScreen extends ConsumerWidget {
  const SubscriptionStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final billing = ref.watch(billingProvider);
    final pro = billing.proService;
    final trial = ref.watch(trialProvider);
    final quota = ref.watch(freeQuotaProvider);
    final history = PaymentHistoryService().getAll();

    return Scaffold(
      appBar: AppBar(title: Text(t?.subTitle ?? 'Subscription')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Status Banner ───
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: pro.isPro
                    ? [AppColors.success, const Color(0xFF00A075)]
                    : [AppColors.primary, AppColors.primaryGlow],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  pro.isLifetime
                      ? Icons.workspace_premium
                      : pro.isPro
                          ? Icons.star
                          : trial.isActive
                              ? Icons.timer
                              : Icons.person_outline,
                  size: 56,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  pro.isLifetime
                      ? (t?.subLifetimePro ?? 'Lifetime Pro')
                      : pro.productId == 'trial' ||
                              (!pro.isPro && trial.isActive)
                          ? (t?.subFreeTrial ?? 'Free Trial')
                          : pro.isPro
                              ? (t?.subProActive ?? 'Pro Active')
                              : (t?.subFreeTier ?? 'Free Tier'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pro.isLifetime
                      ? (t?.subForeverYours ?? 'Forever yours')
                      : pro.productId == 'trial'
                          ? (t?.subDaysRemaining(trial.daysRemaining) ??
                              '${trial.daysRemaining} days remaining')
                          : pro.isPro
                              ? (t?.subRenewsIn(pro.daysRemaining) ??
                                  'Renews in ${pro.daysRemaining} days')
                              : trial.isActive
                                  ? (t?.subDaysRemaining(trial.daysRemaining) ??
                                      '${trial.daysRemaining} days remaining')
                                  : (t?.subFreeImagesLeft(quota.remaining,
                                          AppConstants.freeMonthlyQuota) ??
                                      '${quota.remaining}/${AppConstants.freeMonthlyQuota} free images this month'),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ─── Quota Info ───
          if (!pro.isPro) ...[
            _card(t?.subFreeQuota ?? 'Free Quota', [
              _row(t?.subUsed ?? 'Used',
                  '${quota.used}/${AppConstants.freeMonthlyQuota}'),
              _row(t?.subRemaining ?? 'Remaining', '${quota.remaining}'),
              _row(t?.subNextReset ?? 'Next reset',
                  '${quota.nextReset.day}/${quota.nextReset.month}/${quota.nextReset.year}'),
            ]),
            const SizedBox(height: 12),
          ],

          // ─── Credits ───
          _card(t?.subCreditsBalance ?? 'Credits Balance', [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bolt, color: AppColors.warning),
              title: Text(
                t?.subCreditsCount(billing.credits) ??
                    '${billing.credits} credits',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              trailing: TextButton(
                onPressed: () => context.push('/paywall'),
                child: Text(t?.subBuyMore ?? 'Buy More'),
              ),
            ),
          ]),

          const SizedBox(height: 12),

          // ─── Actions ───
          if (!pro.isPro)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push('/paywall'),
                icon: const Icon(Icons.arrow_upward),
                label: Text(t?.subUpgradeToPro ?? 'Upgrade to Pro'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),

          // ─── Payment History ───
          Text(t?.subPaymentHistory ?? 'Payment History',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(t?.subNoPayments ?? 'No payments yet',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                ],
              ),
            )
          else
            ...history.take(10).map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        r.status == 'refunded'
                            ? Icons.replay
                            : Icons.check_circle,
                        color: r.status == 'refunded'
                            ? AppColors.warning
                            : AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.productName,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600)),
                            Text('${r.date.day}/${r.date.month}/${r.date.year}',
                                style: const TextStyle(
                                    color: AppColors.textTertiary,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      Text('\$${r.amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ],
                  ),
                )),

          const SizedBox(height: 24),

          // ─── Actions ───
          _card(t?.subManage ?? 'Manage', [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restore, color: AppColors.primary),
              title: Text(t?.subRestorePurchases ?? 'Restore Purchases'),
              onTap: () async {
                await billingService.restorePurchases();
                if (!context.mounted) return;
                if (billingService.error != null) {
                  showErrorSnack(context, billingService.error!);
                } else {
                  showSuccessSnack(
                      context, t?.subPurchasesRestored ?? 'Purchases restored');
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.help_outline, color: AppColors.primary),
              title: Text(t?.subRefundPolicy ?? 'Refund Policy'),
              onTap: () => context.push('/refund-policy'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.cancel_outlined, color: AppColors.danger),
              title: Text(t?.subCancelSubscription ?? 'Cancel Subscription'),
              onTap: () => _showCancelDialog(context),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13))),
            Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );

  void _showCancelDialog(BuildContext context) {
    final t = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t?.subCancelTitle ?? 'Cancel Subscription?'),
        content: Text(
          t?.subCancelBody ??
              'To cancel, go through your app store settings:\n\n'
                  '• Google Play: Subscriptions\n'
                  '• App Store: Subscriptions',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(t?.betaGotIt ?? 'Got it'),
          ),
        ],
      ),
    );
  }
}
