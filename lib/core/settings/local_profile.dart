import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:get_storage/get_storage.dart';

/// The signed-in user's profile in local-auth mode.
///
/// Kept in one place so the register, onboarding and edit screens share the
/// same storage key and merge instead of overwriting each other's fields.
class LocalProfile {
  LocalProfile._();

  static const String storageKey = 'localProfile';

  static Map<String, dynamic> read() {
    try {
      final stored = GetStorage().read(storageKey);
      if (stored is Map) {
        return Map<String, dynamic>.from(stored);
      }
    } catch (error) {
      AppLogger.error('LocalProfile.read', error);
    }
    return <String, dynamic>{};
  }

  static Future<void> save(Map<String, dynamic> values) async {
    try {
      await GetStorage().write(storageKey, values);
    } catch (error) {
      AppLogger.error('LocalProfile.save', error);
      rethrow;
    }
  }

  static Future<void> clear() async {
    try {
      await GetStorage().remove(storageKey);
    } catch (error) {
      AppLogger.error('LocalProfile.clear', error);
      rethrow;
    }
  }

  /// Writes only the non-empty values, so an edit form left blank does not
  /// erase data the user entered earlier.
  static Future<void> merge(Map<String, dynamic> values) {
    return save(_withNonEmpty(read(), values));
  }

  /// Persists a user-initiated save and stamps the device save time.
  ///
  /// `updatedAt` is the local reporting timestamp: a concrete ISO-8601 string,
  /// never the Firestore server-timestamp sentinel. It is written to both
  /// Firestore documents and both rules allowlists, and is never used to
  /// decide which profile copy wins.
  static Future<void> mergeSaved(
    Map<String, dynamic> values, {
    DateTime? now,
  }) {
    final next = _withNonEmpty(read(), values);
    next['updatedAt'] = (now ?? DateTime.now()).toIso8601String();
    return save(next);
  }

  static Map<String, dynamic> _withNonEmpty(
    Map<String, dynamic> base,
    Map<String, dynamic> values,
  ) {
    final next = Map<String, dynamic>.from(base);
    values.forEach((key, value) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        next[key] = text;
      }
    });
    return next;
  }
}
