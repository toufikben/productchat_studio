import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.onboardTitle ?? 'Getting started')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.auto_awesome, size: 72),
          const SizedBox(height: 20),
          Text(t?.onboardHeading ?? 'Create better product photos locally',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(
            t?.onboardBody ??
                'Choose an image, remove its background or improve its '
                    'light, and review every result before export. Local '
                    'operations do not upload your images.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.go('/home'),
            child: Text(t?.onboardStart ?? 'Start editing'),
          ),
        ],
      ),
    );
  }
}
