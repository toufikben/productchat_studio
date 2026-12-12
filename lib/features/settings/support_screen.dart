import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.supportTitle ?? 'Support')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t?.supportBeforeTitle ?? 'Before contacting support',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(t?.supportBeforeBody ??
              'Note the app version, Android version, device model, the '
                  'operation you ran, and whether the issue still happens with '
                  'a smaller image.'),
          const SizedBox(height: 20),
          Text(t?.supportPrivacyTitle ?? 'Privacy note',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(t?.supportPrivacyBody ??
              'Do not send product images or purchase tokens in a support '
                  'request unless you have reviewed the privacy implications.'),
        ],
      ),
    );
  }
}
