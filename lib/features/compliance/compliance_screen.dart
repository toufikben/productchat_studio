import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class ComplianceScreen extends StatelessWidget {
  const ComplianceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t?.complianceReviewTitle ?? 'Review Checklist'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(36),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color:
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t?.complianceGuidelinesOnly ??
                        'Guidelines only — not legal certification',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t?.complianceReviewBeforeUse ?? 'Review before commercial use',
              style:
                  const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: false,
            onChanged: null,
            title: Text(t?.complianceItemOwnership ??
                'Confirm you own or may edit the source image.'),
          ),
          CheckboxListTile(
            value: false,
            onChanged: null,
            title: Text(t?.complianceItemEdges ??
                'Review edges, text, logos, and generated shadows.'),
          ),
          CheckboxListTile(
            value: false,
            onChanged: null,
            title: Text(t?.complianceItemLicence ??
                'Confirm the selected model and output are permitted for '
                    'your use.'),
          ),
          const SizedBox(height: 12),
          Text(t?.complianceDisclaimer ??
              'This checklist is guidance, not legal advice. The app does not '
                  'certify rights, licenses, or regulatory compliance.'),
        ],
      ),
    );
  }
}
