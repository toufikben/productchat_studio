import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/app_localizations.dart';

class PermissionService {
  static Future<void> requestInitialPermissions(BuildContext context) async {
    final status = await Permission.photos.status;
    if (status.isGranted || status.isLimited) return;
    if (!context.mounted) return;

    final t = AppLocalizations.of(context);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.permPhotoTitle),
        content: Text(t.permPhotoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t.permNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t.permContinue),
          ),
        ],
      ),
    );
    if (proceed != true) return;

    final result = await Permission.photos.request();
    if (!context.mounted || result.isGranted || result.isLimited) return;
    if (result.isPermanentlyDenied) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(t.permDisabledTitle),
          content: Text(t.permDisabledBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t.close),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await openAppSettings();
              },
              child: Text(t.permOpenSettings),
            ),
          ],
        ),
      );
    }
  }
}
