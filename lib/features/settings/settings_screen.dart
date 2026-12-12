import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/feature_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../services/billing_service.dart';
import '../../widgets/beta_badge.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../services/platform/locale_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.billing});

  final BillingService? billing;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  BillingService get _billing => widget.billing ?? billingService;

  bool _restoring = false;
  String? _message;

  Future<void> _restore() async {
    setState(() {
      _restoring = true;
      _message = null;
    });
    await _billing.restorePurchases();
    if (!mounted) return;
    setState(() {
      _restoring = false;
      _message = _billing.error ??
          (_billing.proService.isPro
              ? 'Entitlement restored from Google Play.'
              : 'No Pro or Lifetime purchase was restored.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final isPro = _billing.proService.isPro;
    final isLifetime = _billing.proService.isLifetime;
    final expiry = _billing.proService.expiry;
    final navClearance = 32.0 + NavBarClearance.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, navClearance),
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                    isPro ? Icons.verified : Icons.account_circle_outlined),
                title: Text(isLifetime
                    ? t.settingsTierLifetime
                    : isPro
                        ? t.settingsTierPro
                        : t.settingsTierFree),
                subtitle: Text(
                  isLifetime
                      ? t.settingsTierLifetimeSub
                      : isPro
                          ? '${t.settingsPro}: '
                              '${expiry?.toLocal() ?? t.settingsManagedByPlay}'
                          // The allowance comes from the constant, not from a
                          // number typed here: this string said "3" and would
                          // have kept saying 3 after the quota changed. It is
                          // also a real translation now - the sentence used to
                          // be an English literal, so Arabic and every other
                          // locale showed English under "Free tier".
                          : t.settingsFreeTierSub(
                              AppConstants.freeMonthlyQuota),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _restoring ? null : _restore,
              icon: _restoring
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.restore),
              label: Text(t.settingsRestorePurchases),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/paywall'),
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(t.settingsViewPlans),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text(t.settingsSubscriptionStatus),
              subtitle: Text(t.settingsManagePlan),
              onTap: () => context.push('/subscription-status'),
            ),
            if (FeatureFlags.isEnabled('promoCode'))
              ListTile(
                leading: const Icon(Icons.card_giftcard),
                title: Text(t.settingsPromoCode),
                subtitle: Text(t.settingsRedeemCode),
                onTap: () => context.push('/promo-code'),
              ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(t.settingsLanguage),
              subtitle:
                  Text(_languageName(localeController.locale.languageCode)),
              onTap: _chooseLanguage,
            ),
            const Divider(height: 28),
            if (FeatureFlags.isEnabled('brandIdentity'))
              ListTile(
                leading: const Icon(Icons.branding_watermark_outlined),
                title: Text(t.settingsBrand),
                subtitle: Text(
                    isPro ? t.settingsConfigureLocally : t.settingsProRequired),
                trailing: FeatureFlags.isBeta('brandIdentity')
                    ? BetaBadge(flagKey: 'brandIdentity')
                    : null,
                onTap: () => context.push('/brand'),
              ),
            ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: Text(t.settingsAnalytics),
              subtitle: Text(t.settingsLocalUsage),
              onTap: () => context.push('/analytics'),
            ),
            if (FeatureFlags.isEnabled('referral'))
              ListTile(
                leading: const Icon(Icons.card_giftcard_outlined),
                title: Text(t.settingsInviteFriends),
                subtitle: Text(t.settingsEarnCredits),
                onTap: () => context.push('/referral'),
              ),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: Text(t.settingsRoadmap),
              subtitle: Text(t.settingsSeeUpcoming),
              onTap: () => context.push('/roadmap'),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(t.historyTitle),
              subtitle:
                  Text(isPro ? t.settingsFullHistory : t.settingsLatestFive),
              onTap: () => context.push('/history'),
            ),
            if (FeatureFlags.isEnabled('batchProcessing'))
              ListTile(
                leading: const Icon(Icons.collections_outlined),
                title: Text(t.settingsBatchProcessing),
                subtitle:
                    Text(isPro ? t.settingsUpTo100 : t.settingsProRequired),
                trailing: FeatureFlags.isBeta('batchProcessing')
                    ? BetaBadge(flagKey: 'batchProcessing')
                    : null,
                onTap: () => context.push('/batch'),
              ),
            if (FeatureFlags.isEnabled('modelCenter'))
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: Text(t.settingsModelsAndCapabilities),
                trailing: FeatureFlags.isBeta('modelCenter')
                    ? BetaBadge(flagKey: 'modelCenter')
                    : null,
                onTap: () => context.push('/models'),
              ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(t.settingsFAQ),
              onTap: () => context.push('/faq'),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent_outlined),
              title: Text(t.settingsSupport),
              onTap: () => context.push('/support'),
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: Text(t.settingsPrivacyAndTerms),
              onTap: () => context.push('/terms'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(t.settingsPrivacy),
              subtitle: Text(t.modelsPrivacy),
              onTap: () => context.push('/privacy'),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(t.actionRecipes),
              onTap: () => context.push('/recipes'),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: Text(t.settingsReviewChecklist),
              onTap: () => context.push('/compliance'),
            ),
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(t.settingsGettingStarted),
              onTap: () => context.push('/onboarding'),
            ),
            const Divider(height: 28),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(t.settingsAbout),
              subtitle: Text(t.settingsAboutSub),
              onTap: () => context.push('/about'),
            ),
            ListTile(
              leading: const Icon(Icons.system_update),
              title: Text(t.settingsUpdate),
              subtitle: Text(t.settingsGetLatest),
              onTap: () => context.push('/update'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: Text(t.settingsFavorites),
              subtitle: Text(t.settingsYourSavedImages),
              onTap: () => context.push('/favorites'),
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(t.settingsFeedback),
              subtitle: Text(t.settingsHelpUsImprove),
              onTap: () => context.push('/feedback'),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: Text(t.settingsEditorPresets),
              subtitle: Text(t.settingsSaveCombinations),
              onTap: () => context.push('/presets'),
            ),
            if (FeatureFlags.isEnabled('marketplace'))
              ListTile(
                leading: const Icon(Icons.store),
                title: Text(t.settingsMarketplace),
                subtitle: Text(t.settingsMarketplaceSub),
                onTap: () => context.push('/marketplace'),
              ),
            if (kDebugMode)
              ListTile(
                leading: const Icon(Icons.developer_mode),
                title: Text(t.settingsDeveloper),
                onTap: () => context.push('/developer'),
              ),
            const Divider(height: 28),
            Text(t.settingsVoiceAndAudio,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            ListTile(
              leading: const Icon(Icons.record_voice_over),
              title: Text(t.settingsVoiceSettings),
              subtitle: Text(t.settingsLanguageSpeedPitch),
              onTap: () => context.push('/voice-settings'),
            ),
            ListTile(
              leading: const Icon(Icons.mic_none),
              title: Text(t.settingsVoicePresets),
              subtitle: Text(t.settingsSavedVoiceCommands),
              onTap: () => context.push('/voice-presets'),
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: Text(t.settingsVoiceSearch),
              subtitle: Text(t.settingsSearchByVoice),
              onTap: () => context.push('/voice-search'),
            ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_message!),
              ),
          ],
        ),
      ),
    );
  }

  String _languageName(String code) => switch (code) {
        'ar' => 'العربية',
        'de' => 'Deutsch',
        'es' => 'Español',
        'fr' => 'Français',
        'hi' => 'हिन्दी',
        'id' => 'Bahasa Indonesia',
        'it' => 'Italiano',
        'ja' => '日本語',
        'ko' => '한국어',
        'pt' => 'Português',
        'ru' => 'Русский',
        'tr' => 'Türkçe',
        'ur' => 'اردو',
        'fa' => 'فارسی',
        'zh' => '中文',
        _ => 'English',
      };

  Future<void> _chooseLanguage() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).settingsLanguage),
        children: [
          for (final code in const [
            'en',
            'ar',
            'fr',
            'es',
            'de',
            'it',
            'pt',
            'ru',
            'tr',
            'zh',
            'ja',
            'ko',
            'hi',
            'id',
            'fa',
            'ur',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, code),
              child: Text(_languageName(code)),
            ),
        ],
      ),
    );
    if (!mounted || selected == null) return;
    await localeController.setLocale(Locale(selected));
    if (mounted) setState(() {});
  }
}
