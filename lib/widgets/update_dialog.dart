import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/update_repository.dart';
import '../theme/app_theme.dart';

enum _UpdateDialogAction { later, update }

Future<void> showAppUpdateDialog(
  BuildContext context,
  AppUpdateInfo info, {
  required VoidCallback onLater,
}) async {
  final colors = context.colors;
  final action = await showDialog<_UpdateDialogAction>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: colors.border),
        ),
        title: Text(
          'Update Available',
          style: TextStyle(
            color: colors.text,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Version ${info.latestVersion} is available. '
          'Open the Downloads page to get the latest version.',
          style: TextStyle(
            color: colors.textSoft,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_UpdateDialogAction.later),
            style: TextButton.styleFrom(
              foregroundColor: colors.textMuted,
            ),
            child: const Text('LATER'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_UpdateDialogAction.update),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('UPDATE'),
          ),
        ],
      );
    },
  );

  if (action == _UpdateDialogAction.later) {
    onLater();
    return;
  }
  if (action != _UpdateDialogAction.update) return;

  final launched = await launchUrl(
    info.downloadsPageUrl,
    mode: LaunchMode.externalApplication,
  );
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Unable to open ${info.downloadsPageUrl}.'),
        backgroundColor: context.colors.surfaceAlt,
      ),
    );
  }
}
