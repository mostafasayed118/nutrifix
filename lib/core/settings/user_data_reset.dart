import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/settings/account_data_scope.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:path_provider/path_provider.dart';

/// Removes the signed-in user's health data from the device.
///
/// Theme, locale and onboarding preferences are intentionally kept: they are
/// device preferences, not account data. Which keys belong to an account is
/// declared by each feature through [AccountDataRegistry].
class UserDataReset {
  UserDataReset._();

  /// `AppStorage` key recording that a wipe started and may not have finished.
  ///
  /// Device-level on purpose: it must survive the wipe it describes, so it is
  /// never declared inside an account scope and never removed by the scope
  /// loop below.
  static const String pendingWipeKey = 'pendingAccountWipe';

  /// Test seam: cancels every notification the previous user scheduled.
  @visibleForTesting
  static Future<void> Function() cancelNotifications =
      LocalNotificationService.cancelAll;

  /// Test seam: the process-wide consent flag is not observable from storage.
  @visibleForTesting
  static void Function() resetConsentCache = AiConsent.resetCache;

  /// Test seam: true when an account is signed in, in which case a pending
  /// wipe must not run — it would delete that account's new data.
  @visibleForTesting
  static bool Function() hasActiveSession = _defaultHasActiveSession;

  static bool _defaultHasActiveSession() {
    if (LocalAuth.enabled) {
      return LocalAuth.hasSession;
    }
    return FirebaseAuth.instance.currentUser != null;
  }

  @visibleForTesting
  static void resetActiveSessionProbe() {
    hasActiveSession = _defaultHasActiveSession;
  }

  static Future<void> clear() async {
    final scopes = AccountDataRegistry.scopes;
    if (scopes.isEmpty) {
      // Fail closed: reporting a successful logout that cleared nothing would
      // leave the previous account's data readable on the device.
      throw StateError('Account data scopes are not registered.');
    }

    final failures = <String>[];
    // DriftStorage: migrated keys clear Drift (and the stale legacy
    // copy), everything else delegates to AppStorage unchanged.
    final box = DriftStorage.forApp();

    // Record the intent before the first destructive step: a wipe that dies
    // half-way must be retried on the next launch. Failing to record it only
    // costs that retry, so it must not block the wipe itself.
    try {
      await box.write(pendingWipeKey, true);
    } catch (error) {
      AppLogger.error('UserDataReset.recordPendingWipe', error);
    }

    try {
      await cancelNotifications();
    } catch (error) {
      AppLogger.error('UserDataReset.cancelNotifications', error);
      failures.add('notifications');
    }

    try {
      resetConsentCache();
    } catch (error) {
      AppLogger.error('UserDataReset.resetConsentCache', error);
      failures.add('ai consent');
    }

    // Medicines live under a raw key outside the namespaced store, so their
    // key is not part of a scope. Remove it before any scope clears memory,
    // for the same reason the loop below removes keys before `clearMemory`.
    try {
      // `remove` reports false for a missing key; only an existing key that
      // refuses to go is a real failure.
      if (await box.containsRaw(MedicineController.storageKey) &&
          !await box.removeRaw(MedicineController.storageKey)) {
        failures.add(MedicineController.storageKey);
      }
    } catch (error) {
      AppLogger.error('UserDataReset.remove medicines', error);
      failures.add(MedicineController.storageKey);
    }

    for (final scope in scopes) {
      // The keys go first: resetting memory while the old rows are still
      // readable lets a live observer reload the previous account's data.
      for (final key in scope.storageKeys) {
        try {
          await box.remove(key);
        } catch (error) {
          AppLogger.error('UserDataReset.remove $key', error);
          failures.add(key);
        }
      }
      final clearMemory = scope.clearMemory;
      if (clearMemory != null) {
        try {
          await clearMemory();
        } catch (error) {
          AppLogger.error('UserDataReset.clearMemory ${scope.name}', error);
          failures.add(scope.name);
        }
      }
    }

    // Water is stored per calendar day, so its keys cannot be declared.
    for (final key in box.getKeys().whereType<String>().toList()) {
      if (key.startsWith('water_')) {
        try {
          await box.remove(key);
        } catch (error) {
          AppLogger.error('UserDataReset.remove $key', error);
          failures.add(key);
        }
      }
    }

    // The removed `get_storage` package's file still holds whatever an older
    // build cached for the account that is signing out; a wipe must not leave
    // that readable on disk.
    if (!await AppStorage.removeLegacyStoreFiles()) {
      failures.add('legacy storage');
    }

    if (!await _deleteProgressPhotos()) {
      failures.add('progress photos');
    }

    if (failures.isNotEmpty) {
      throw UserDataResetException(failures);
    }

    // The wipe completed, so the marker must not trigger it again next launch.
    try {
      await box.remove(pendingWipeKey);
    } catch (error) {
      AppLogger.error('UserDataReset.removePendingWipe', error);
    }
  }

  /// Retries a wipe that failed on a previous logout. Best-effort: a failure
  /// leaves the marker set, so the next launch tries again.
  ///
  /// Never runs while an account is signed in: the marker survives the logout
  /// it belongs to, so retrying it then would delete the new data of whoever
  /// signed in afterwards.
  static Future<void> resumePendingWipe() async {
    final box = DriftStorage.forApp();
    final bool pending;
    try {
      pending = box.read(pendingWipeKey) == true;
    } catch (error) {
      AppLogger.error('UserDataReset.readPendingWipe', error);
      return;
    }
    if (!pending) {
      return;
    }

    final bool signedIn;
    try {
      signedIn = hasActiveSession();
    } catch (error) {
      // Without a trustworthy session state the retry must not run: it could
      // delete the data of the account that is signed in right now. The
      // marker stays, so a later launch retries.
      AppLogger.error('UserDataReset.hasActiveSession', error);
      return;
    }
    if (signedIn) {
      return;
    }

    try {
      await clear();
    } catch (error) {
      // `clear` already logged the individual failures; the marker stays set.
      AppLogger.error('UserDataReset.resumePendingWipe', error);
    }
  }

  static Future<bool> _deleteProgressPhotos() async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final directory = Directory(
        '${documents.path}${Platform.pathSeparator}progress',
      );
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
      return true;
    } catch (error) {
      AppLogger.error('UserDataReset.deleteProgressPhotos', error);
      return false;
    }
  }
}

class UserDataResetException implements Exception {
  UserDataResetException(this.failures);

  final List<String> failures;

  @override
  String toString() => 'Could not clear user data: ${failures.join(', ')}';
}
