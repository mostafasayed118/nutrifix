import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';

/// Activates Firebase App Check before any backend call.
///
/// App Check attests that requests come from the real app. Enabling the
/// providers (Play Integrity / App Attest) and enforcement is a Firebase
/// console step; this code only wires the client so enforcement can be turned
/// on without shipping another build.
class AppCheckService {
  AppCheckService._();

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Returns true when App Check activated. Never throws: a failed activation
  /// must not block startup, it only leaves requests unattested.
  static Future<bool> activate() async {
    if (!supported) {
      return false;
    }
    try {
      await FirebaseAppCheck.instance
          .activate(
            androidProvider: kDebugMode
                ? AndroidProvider.debug
                : AndroidProvider.playIntegrity,
            appleProvider:
                kDebugMode ? AppleProvider.debug : AppleProvider.appAttest,
          )
          .timeout(const Duration(seconds: 5));
      final token = await FirebaseAppCheck.instance
          .getToken(true)
          .timeout(const Duration(seconds: 5));
      if (token == null || token.isEmpty) {
        AppLogger.error(
          'AppCheckService.activate',
          'Activation completed but no App Check token was issued.',
        );
        return false;
      }
      return true;
    } catch (error) {
      AppLogger.error('AppCheckService.activate', error);
      return false;
    }
  }
}
