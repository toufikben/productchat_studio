import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// The refund policy, in the user's language.
///
/// The text is translated, but not by a lawyer, so every locale carries a
/// precedence notice: where a translation and the English text disagree, the
/// English text governs. That is honest - a reader is told plainly that the
/// translation is a convenience - and it is safer than presenting a machine
/// translation of a money term as though it were authoritative.
class RefundPolicyScreen extends StatelessWidget {
  const RefundPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.refundTitle ?? 'Refund Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t?.refundTitle ?? 'Refund Policy',
                style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 8),
            Text(t?.refundUpdated ?? 'Last updated: September 15, 2026',
                style: const TextStyle(
                    color: AppColors.textTertiary, fontSize: 12)),
            const SizedBox(height: 12),
            _precedenceNotice(
                t?.refundPrecedence ??
                    'This translation is provided for convenience. '
                        'If it differs from the English version, the English '
                        'version governs.'),
            const SizedBox(height: 24),
            _section(t?.refundS1Title ?? '1. Overview',
                t?.refundS1Body ?? ''),
            _section(t?.refundS2Title ?? '2. Subscriptions',
                t?.refundS2Body ?? ''),
            _section(t?.refundS3Title ?? '3. Credits', t?.refundS3Body ?? ''),
            _section(t?.refundS4Title ?? '4. Lifetime Purchase',
                t?.refundS4Body ?? ''),
            _section(t?.refundS5Title ?? '5. Chargeback Policy',
                t?.refundS5Body ?? ''),
            _section(t?.refundS6Title ?? '6. Free Trial',
                t?.refundS6Body ?? ''),
            _section(t?.refundS7Title ?? '7. Contact', t?.refundS7Body ?? ''),
          ],
        ),
      ),
    );
  }

  /// The precedence notice.
  ///
  /// Boxed rather than run into the body text: a reader should not have to
  /// reach the end of a policy to learn which version is binding.
  Widget _precedenceNotice(String text) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline,
                size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5)),
            ),
          ],
        ),
      );

  Widget _section(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(body,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.7)),
          ],
        ),
      );
}
