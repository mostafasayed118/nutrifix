import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key/value storage shared by settings, profiles, auth and saved plans.
///
/// Every value is JSON-encoded into a single string, so a caller stores a
/// `Map` or a `List` the same way it stores an `int`. Keys are namespaced, so
/// [erase] clears only the app's own values and leaves the raw entries owned by
/// other stores (medicine reminders, the onboarding flag) untouched.
///
/// The raw half of [Storage] ([getRaw], [setRaw], [containsRaw], [removeRaw])
/// is the one path those legacy entries go through; it keeps their unprefixed
/// keys and native value types exactly as they were stored.
class AppStorage implements Storage {
  AppStorage._();

  static final AppStorage _instance = AppStorage._();

  factory AppStorage() => _instance;

  /// Separates app values from every other `SharedPreferences` key.
  static const String keyPrefix = 'nutrifix.';

  /// Marks a string that holds a JSON-encoded value.
  static const String _jsonPrefix = 'json:';

  /// Values written this session.
  ///
  /// [read] consults it first, so a write is visible before the disk write
  /// finishes and [writeInMemory] can stage a value without persisting it.
  final Map<String, Object?> _memory = <String, Object?>{};

  SharedPreferences? _prefs;
  bool _ready = false;

  @override
  bool get isReady => _ready;

  /// Resolves the preferences instance.
  ///
  /// Returns `false` instead of throwing: a setting read during startup falls
  /// back to its in-memory default when the store cannot be opened.
  static Future<bool> init() async {
    final storage = _instance;
    try {
      storage._prefs = await SharedPreferences.getInstance();
      storage._ready = true;
      return true;
    } catch (error) {
      storage._ready = false;
      AppLogger.error('AppStorage.init', error);
      return false;
    }
  }

  /// Awaitable form kept for callers that guarded on readiness.
  Future<bool> get initStorage => init();

  @override
  Future<bool> ensureReady() => initStorage;

  /// Drops the cached instance and values so a test file starts empty.
  @visibleForTesting
  static void resetForTests() {
    _instance._memory.clear();
    _instance._prefs = null;
    _instance._ready = false;
  }

  /// Deletes the file the removed `get_storage` package left behind.
  ///
  /// Nothing reads that file anymore, so on an upgraded install it would keep
  /// the previous account's cached plans, profile and consent on disk forever:
  /// the logout wipe can only clear values this store owns. Called at startup
  /// and again during a wipe; returns `false` when a file that exists could not
  /// be removed.
  static Future<bool> removeLegacyStoreFiles() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      // `get_storage` writes the container as `<name>.gs` and backs it up as
      // `<name>.bak` (the suffix replaces `.gs`, it is not appended to it).
      for (final name in const <String>['GetStorage.gs', 'GetStorage.bak']) {
        final file = File('${dir.path}${Platform.pathSeparator}$name');
        if (await file.exists()) {
          await file.delete();
        }
      }
      return true;
    } catch (error) {
      AppLogger.error('AppStorage.removeLegacyStoreFiles', error);
      return false;
    }
  }

  @override
  T? read<T>(String key) {
    final Object? value =
        _memory.containsKey(key) ? _memory[key] : _decode(_stored(key));
    return value as T?;
  }

  /// Writes [key] and completes once the value reached the preferences store.
  ///
  /// The in-memory value changes immediately, so a read right after the call
  /// sees it even while the disk write is still pending.
  @override
  Future<void> write(String key, Object? value) {
    _memory[key] = value;
    return _persist(key, value);
  }

  /// Stages [value] under [key] without persisting it.
  ///
  /// The saved-plan stores use it to restore the previous list when a write
  /// failed, so a failed save never looks successful to the next read.
  @override
  void writeInMemory(String key, Object? value) {
    _memory[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _memory.remove(key);
    final prefs = await _prefsNow();
    final storedKey = '$keyPrefix$key';
    final removed = await prefs.remove(storedKey);
    if (!removed && prefs.containsKey(storedKey)) {
      throw StateError('Could not remove $key from local storage.');
    }
  }

  /// Clears every value this store owns.
  @override
  Future<void> erase() async {
    _memory.clear();
    final prefs = await _prefsNow();
    final keys = prefs.getKeys().where(_isAppKey).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// The app keys currently known to the store, without the namespace prefix.
  @override
  Iterable<String> getKeys() sync* {
    final seen = <String>{};
    for (final key in _memory.keys) {
      if (seen.add(key)) {
        yield key;
      }
    }
    final prefs = _prefs;
    if (prefs == null) {
      return;
    }
    for (final key in prefs.getKeys()) {
      if (!_isAppKey(key)) {
        continue;
      }
      final bare = key.substring(keyPrefix.length);
      if (seen.add(bare)) {
        yield bare;
      }
    }
  }

  @override
  Object? getRaw(String key) {
    try {
      return _prefs?.get(key);
    } catch (error) {
      AppLogger.error('AppStorage.getRaw $key', error);
      return null;
    }
  }

  @override
  Future<bool> setRaw(String key, Object? value) async {
    final prefs = await _prefsNow();
    if (value is bool) {
      return prefs.setBool(key, value);
    }
    if (value is String) {
      return prefs.setString(key, value);
    }
    if (value is int) {
      return prefs.setInt(key, value);
    }
    if (value is double) {
      return prefs.setDouble(key, value);
    }
    if (value is List<String>) {
      return prefs.setStringList(key, value);
    }
    throw ArgumentError.value(value, 'value', 'Unsupported storage value type');
  }

  @override
  Future<bool> containsRaw(String key) async {
    final prefs = await _prefsNow();
    return prefs.containsKey(key);
  }

  @override
  Future<bool> removeRaw(String key) async {
    final prefs = await _prefsNow();
    return prefs.remove(key);
  }

  Future<SharedPreferences> _prefsNow() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    _ready = true;
    return prefs;
  }

  Object? _stored(String key) {
    try {
      return _prefs?.get('$keyPrefix$key');
    } catch (error) {
      AppLogger.error('AppStorage.read $key', error);
      return null;
    }
  }

  Future<void> _persist(String key, Object? value) async {
    final encoded = '$_jsonPrefix${jsonEncode(value)}';
    final prefs = await _prefsNow();
    final saved = await prefs.setString('$keyPrefix$key', encoded);
    if (!saved) {
      throw StateError('Could not write $key to local storage.');
    }
  }

  static bool _isAppKey(String key) => key.startsWith(keyPrefix);

  static Object? _decode(Object? stored) {
    if (stored is! String || !stored.startsWith(_jsonPrefix)) {
      return stored;
    }
    try {
      return jsonDecode(stored.substring(_jsonPrefix.length));
    } catch (error) {
      AppLogger.error('AppStorage._decode', error);
      return stored;
    }
  }
}
