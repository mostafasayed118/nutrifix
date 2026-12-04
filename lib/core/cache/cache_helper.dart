import 'package:shared_preferences/shared_preferences.dart';

/// Thin facade over [SharedPreferences].
///
/// Reads are synchronous. A read that happens before [init] finishes returns
/// `null` (the same answer an empty store gives), while writes wait for the
/// store and are therefore safe from any screen.
class CacheHelper {
  SharedPreferences? _prefs;

  bool get isReady => _prefs != null;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> _ready() async =>
      _prefs ??= await SharedPreferences.getInstance();

  String? getDataString({required String key}) {
    final value = _prefs?.get(key);
    return value is String ? value : null;
  }

  dynamic getData({required String key}) => _prefs?.get(key);

  Future<bool> saveData({required String key, required dynamic value}) async {
    final prefs = await _ready();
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
    throw ArgumentError.value(value, 'value', 'Unsupported cache value type');
  }

  Future<bool> removeData({required String key}) async {
    final prefs = await _ready();
    return prefs.remove(key);
  }

  Future<bool> containsKey({required String key}) async {
    final prefs = await _ready();
    return prefs.containsKey(key);
  }

  Future<bool> clearData() async {
    final prefs = await _ready();
    return prefs.clear();
  }

  Future<bool> put({required String key, required dynamic value}) async {
    final prefs = await _ready();
    if (value is String) {
      return prefs.setString(key, value);
    }
    if (value is bool) {
      return prefs.setBool(key, value);
    }
    if (value is int) {
      return prefs.setInt(key, value);
    }
    if (value is double) {
      return prefs.setDouble(key, value);
    }
    throw ArgumentError.value(value, 'value', 'Unsupported cache value type');
  }
}
