import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

class LocalAuth {
  LocalAuth._();

  static const bool enabled = true;

  static const String _demoEmail = String.fromEnvironment('DEMO_AUTH_EMAIL');
  static const String _demoPassword =
      String.fromEnvironment('DEMO_AUTH_PASSWORD');

  /// The built-in demo account only exists in debug builds that were given
  /// the DEMO_AUTH_EMAIL / DEMO_AUTH_PASSWORD build-time defines.
  static bool get hasDemoAccount =>
      kDebugMode && _demoEmail.isNotEmpty && _demoPassword.isNotEmpty;

  static String get _demoEmailKey => _demoEmail.trim().toLowerCase();

  static final GetStorage _box = GetStorage();

  static Map<String, dynamic> _users() {
    try {
      final raw = _box.read('localAuthUsers');
      if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
    } catch (_) {
      return <String, dynamic>{};
    }
    return <String, dynamic>{};
  }

  static String hashPassword(String salt, String email, String password) {
    return sha256
        .convert(utf8.encode('$salt:${email.trim().toLowerCase()}:$password'))
        .toString();
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  static Map<String, String> _hashEntry(
    String salt,
    String email,
    String password,
  ) {
    return {
      'salt': salt,
      'hash': hashPassword(salt, email, password),
    };
  }

  static void _saveUsers(Map<String, dynamic> users) {
    try {
      _box.write('localAuthUsers', users);
    } catch (_) {
      return;
    }
  }

  static String? get currentEmail {
    try {
      final value = _box.read('localAuthSession');
      return value is String ? value : null;
    } catch (_) {
      return null;
    }
  }

  static bool get hasSession => currentEmail != null;

  static void setSession(String email) {
    try {
      _box.write('localAuthSession', email.trim().toLowerCase());
    } catch (_) {
      return;
    }
  }

  static void clearSession() {
    try {
      _box.remove('localAuthSession');
    } catch (_) {
      return;
    }
  }

  static bool validate(String email, String password) {
    final key = email.trim().toLowerCase();
    if (hasDemoAccount && key == _demoEmailKey) {
      return password == _demoPassword;
    }
    final saved = _users()[key];
    if (saved is Map) {
      final salt = saved['salt'];
      final hash = saved['hash'];
      if (salt is! String || hash is! String) {
        return false;
      }
      return hashPassword(salt, key, password) == hash;
    }
    if (saved is String && saved == password) {
      final users = _users();
      users[key] = _hashEntry(_generateSalt(), key, password);
      _saveUsers(users);
      return true;
    }
    return false;
  }

  static void register(String email, String password) {
    final key = email.trim().toLowerCase();
    final users = _users();
    if (users.containsKey(key) || (hasDemoAccount && key == _demoEmailKey)) {
      throw LocalAuthException(
        'Could not create account with these details.',
      );
    }
    users[key] = _hashEntry(_generateSalt(), key, password);
    _saveUsers(users);
  }
}

class LocalAuthException implements Exception {
  LocalAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
