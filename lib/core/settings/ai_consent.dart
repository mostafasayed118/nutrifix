import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class AiConsent {
  static const storageKey = 'aiConsentAccepted';

  static bool? _cached;

  static void resetCache() {
    _cached = null;
  }

  static bool get accepted {
    final cached = _cached;
    if (cached != null) {
      return cached;
    }
    try {
      _cached = AppStorage().read<bool>(storageKey) ?? false;
    } catch (error) {
      AppLogger.error('AiConsent.accepted', error);
      _cached = false;
    }
    return _cached!;
  }

  static Future<bool> ensureAccepted(BuildContext context) async {
    if (accepted) {
      return true;
    }
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l10n.aiDataSharing),
          content: Text(l10n.aiConsentBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.agree),
            ),
          ],
        );
      },
    );
    if (agreed != true) {
      return false;
    }
    _cached = true;
    try {
      await AppStorage().write(storageKey, true);
    } catch (error) {
      AppLogger.error('AiConsent.ensureAccepted', error);
    }
    return true;
  }
}
