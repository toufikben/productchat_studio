import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.settingsAbout ?? 'About')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                AppIcons.gradient(Icons.auto_awesome, size: 100, iconSize: 50),
                const SizedBox(height: 16),
                Text('ProductChat Studio',
                    style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 6),
                Text(
                    t?.aboutVersion(
                          AppConstants.appVersion,
                          '${AppConstants.buildNumber}',
                        ) ??
                        'v${AppConstants.appVersion} '
                            '(${AppConstants.buildNumber})',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 6),
                // Reuses the splash tagline: v1 ships no chat model, and the
                // older line here promised one.
                Text(t?.splashTagline ?? 'On-device AI for product photos',
                    style: const TextStyle(
                        color: AppColors.textTertiary, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Every target here is a page we publish. The previous version pointed
          // Website/Privacy/Terms at `productchat.app`, which does not resolve,
          // and Open Source / Model Licenses at the source repository, which is
          // about to be private - those two would have 404'd for every user.
          _tile(context, Icons.privacy_tip, t?.aboutPrivacy ?? 'Privacy Policy',
              t?.aboutView ?? 'View', AppConstants.privacyPolicyUrl),
          _tile(context, Icons.gavel, t?.aboutTerms ?? 'Terms of Service',
              t?.aboutView ?? 'View', AppConstants.termsOfServiceUrl),
          _tile(context, Icons.article, t?.aboutModelLicenses ?? 'Model Licenses',
              'MIT, Apache 2.0, BSD-3', AppConstants.modelLicensesUrl),
          _tile(context, Icons.email, t?.aboutContact ?? 'Contact',
              AppConstants.supportEmail,
              'mailto:${AppConstants.supportEmail}'),
          const SizedBox(height: 24),
          Center(
            child: Text(
                t?.aboutMadeWith ?? 'Made with care by the ProductChat Team',
                style: const TextStyle(
                    color: AppColors.textTertiary, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title,
          String subtitle, String url) =>
      Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: AppIcons.outline(icon, size: 40),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.open_in_new, size: 18),
          onTap: () =>
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        ),
      );
}
