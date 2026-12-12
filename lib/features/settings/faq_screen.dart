import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.faqTitle ?? 'FAQ')),
      body: ListView(
        // Not const: the Free-tier answer interpolates the quota constant, so
        // the list would not compile as a constant expression. Reading the
        // constant is the point - a typed "3" is how this screen ended up
        // describing a policy the app no longer had.
        children: [
          ExpansionTile(
            title: Text(t?.faqWhereTitle ?? 'Where are images processed?'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t?.faqWhereBody ??
                    'Local editing operations run on the device. Images are '
                        'not uploaded by the local pipeline.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text(t?.faqFreeTitle ?? 'What does Free include?'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                // The number comes from the constant, never from the
                // translation: a translated literal would go stale the moment
                // the allowance changes.
                child: Text(t?.faqFreeBody(AppConstants.freeMonthlyQuota) ??
                    'Free includes any tool except the two Pro-only ones, for '
                        '${AppConstants.freeMonthlyQuota} images per UTC month, '
                        'with a Free watermark.'),
              ),
            ],
          ),
          ExpansionTile(
            title:
                Text(t?.faqRestoreTitle ?? 'What does Restore purchases do?'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t?.faqRestoreBody ??
                    'Restore asks Google Play to resend eligible subscription '
                        'or Lifetime purchase events. Consumable Credits are '
                        'not restored.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
