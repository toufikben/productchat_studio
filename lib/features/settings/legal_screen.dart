import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';

const _privacyPolicyUrl =
    'https://raw.githubusercontent.com/toufikben/productchat_studio/main/docs/privacy-policy.html';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.legalTitle ?? 'Privacy and Terms')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t?.legalPrivacyPolicy ?? 'Privacy Policy',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(t?.legalPrivacyBody ??
              'ProductChat Studio processes the product images you select on '
                  'the device itself when you use local AI features. The local '
                  'editing pipeline does not upload images. Model downloads use '
                  'the configured model repository.'),
          const SizedBox(height: 8),
          Text(
              t?.legalPublicPolicy(_privacyPolicyUrl) ??
                  'Public policy: $_privacyPolicyUrl',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          _PrivacyPolicyLink(
              label: t?.legalOpenPolicy ?? 'Open public privacy policy'),
          const SizedBox(height: 24),
          Text(t?.legalTerms ?? 'Terms of Use',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(t?.legalTermsBody ??
              'You are responsible for the images you edit and export. AI '
                  'results are provided as editing assistance and should be '
                  'reviewed before commercial use. Billing and store terms '
                  'apply when purchases are enabled.'),
          const SizedBox(height: 24),
          Text(t?.legalRetentionTitle ?? 'Data retention',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(t?.legalRetentionBody ??
              'Selected images and local AI outputs stay on the device unless '
                  'you explicitly share or export them. Durable settings and a '
                  'bounded local History are stored on-device with versioned '
                  'metadata. Deleting a History item deletes its recorded '
                  'output when the file is still available; clearing History '
                  'removes recorded outputs. The operating system may also '
                  'remove cache files.'),
        ],
      ),
    );
  }
}

class _PrivacyPolicyLink extends StatelessWidget {
  final String label;
  const _PrivacyPolicyLink({required this.label});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: () => launchUrl(Uri.parse(_privacyPolicyUrl),
            mode: LaunchMode.externalApplication),
        icon: const Icon(Icons.open_in_new),
        label: Text(label),
      );
}
