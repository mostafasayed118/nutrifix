import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class AiConsent {
  static const storageKey = 'aiConsentAccepted';

  static bool? _cached;

  static bool get accepted {
    final cached = _cached;
    if (cached != null) {
      return cached;
    }
    try {
      _cached = GetStorage().read<bool>(storageKey) ?? false;
    } catch (_) {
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
      await GetStorage().write(storageKey, true);
    } catch (error) {
      AppLogger.error('AiConsent.ensureAccepted', error);
    }
    return true;
  }

  static Future<void> resetForTest() async {
    _cached = null;
    try {
      await GetStorage().remove(storageKey);
    } catch (error) {
      AppLogger.error('AiConsent.resetForTest', error);
    }
  }
}
