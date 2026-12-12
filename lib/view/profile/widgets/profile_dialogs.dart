import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Support contact dialog with a copy-email action.
Future<void> showContactDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.contactUs),
        content: const SelectableText('support@nutrifix.app'),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: 'support@nutrifix.app'),
              );
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.copyEmail),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
}

/// Language picker sheet for the profile settings.
Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(localeProvider).languageCode;
  await showModalBottomSheet<void>(
    // Keep the sheet readable on tablets instead of stretching it full width.
    constraints: const BoxConstraints(maxWidth: 640),
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.english),
              trailing: current == 'en' ? const Icon(Icons.check) : null,
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await ref
                    .read(localeProvider.notifier)
                    .setLocale(const Locale('en'));
              },
            ),
            ListTile(
              title: Text(l10n.arabic),
              trailing: current == 'ar' ? const Icon(Icons.check) : null,
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await ref
                    .read(localeProvider.notifier)
                    .setLocale(const Locale('ar'));
              },
            ),
          ],
        ),
      );
    },
  );
}
