import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';

import 'package:nutrifix/core/utils/app_logger.dart';

class LocalAuth {
  LocalAuth._();

  /// Local password auth is the offline fallback; the app signs in through
  /// Firebase Authentication by default. Flip to `true` to run without a
  /// Firebase project.
  static bool enabled = false;

  static const String _demoEmail = String.fromEnvironment('DEMO_AUTH_EMAIL');
  static const String _demoPassword =
      String.fromEnvironment('DEMO_AUTH_PASSWORD');

  /// The built-in demo account only exists in debug builds that were given
  /// the DEMO_AUTH_EMAIL / DEMO_AUTH_PASSWORD build-time defines.
  static bool get hasDemoAccount =>
      kDebugMode && _demoEmail.isNotEmpty && _demoPassword.isNotEmpty;

  static String get _demoEmailKey => _demoEmail.trim().toLowerCase();

  static final Storage _box = DriftStorage.forApp();

  static Map<String, dynamic> _users() {
    try {
      final raw = _box.read('localAuthUsers');
      if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
      if (raw != null) {
        throw LocalAuthException('Could not read the saved accounts.');
      }
      return <String, dynamic>{};
    } on LocalAuthException {
      rethrow;
    } catch (error) {
      AppLogger.error('LocalAuth._users', error);
      throw LocalAuthException('Could not read the saved accounts.');
    }
  }

  static String hashPassword(String salt, String email, String password) {
    return _pbkdf2(
      password,
      '$salt:${email.trim().toLowerCase()}',
      kdfIterations,
    );
  }

  /// Marker written next to every stored hash. Entries without it predate
  /// the PBKDF2 format and are rejected instead of being verified.
  static const String kdfId = 'pbkdf2-sha256';

  /// Work factor for the derivation: ~0.2 s in the JIT test VM and less in a
  /// release build, while making an offline attack ~100k times slower than the
  /// single SHA-256 round this replaced.
  static const int kdfIterations = 100000;

  /// PBKDF2-HMAC-SHA256 producing a 32-byte key (dkLen == hLen, so a single
  /// block is enough). Checked against the published PBKDF2-SHA256 vectors.
  static String _pbkdf2(String password, String salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = <int>[...utf8.encode(salt), 0, 0, 0, 1];
    var u = hmac.convert(block).bytes;
    final result = List<int>.from(u);
    for (var round = 1; round < iterations; round++) {
      u = hmac.convert(u).bytes;
      for (var i = 0; i < result.length; i++) {
        result[i] ^= u[i];
      }
    }
    return result.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Exposes the primitive to the test suite so it can be checked against the
  /// published PBKDF2 vectors.
  @visibleForTesting
  static String deriveKey(String password, String salt, int iterations) {
    return _pbkdf2(password, salt, iterations);
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  static Map<String, dynamic> _hashEntry(
    String salt,
    String email,
    String password,
  ) {
    return {
      'salt': salt,
      'hash': hashPassword(salt, email, password),
      'kdf': kdfId,
      'iterations': kdfIterations,
    };
  }

  static Future<bool> _saveUsers(Map<String, dynamic> users) async {
    try {
      await _box.write('localAuthUsers', users);
      return true;
    } catch (error) {
      AppLogger.error('LocalAuth._saveUsers', error);
      return false;
    }
  }

  static String? get currentEmail {
    if (!enabled) {
      try {
        return FirebaseAuth.instance.currentUser?.email;
      } catch (_) {
        // No Firebase app in this isolate (unit tests): treat as signed out.
        return null;
      }
    }
    try {
      final value = _box.read('localAuthSession');
      return value is String ? value : null;
    } catch (error) {
      AppLogger.error('LocalAuth.currentEmail', error);
      return null;
    }
  }

  static bool get hasSession => currentEmail != null;

  static Future<void> setSession(String email) async {
    final saved = await _write('localAuthSession', email.trim().toLowerCase());
    if (!saved) {
      throw LocalAuthException('Could not save the session on this device.');
    }
  }

  static Future<void> clearSession() async {
    try {
      await _box.remove('localAuthSession');
    } catch (error) {
      AppLogger.error('LocalAuth.clearSession', error);
      throw LocalAuthException('Could not clear the saved session.');
    }
  }

  static Future<bool> _write(String key, Object value) async {
    try {
      await _box.write(key, value);
      return true;
    } catch (error) {
      AppLogger.error('LocalAuth._write', error);
      return false;
    }
  }

  static bool validate(String email, String password) {
    final key = email.trim().toLowerCase();
    if (hasDemoAccount && key == _demoEmailKey) {
      return password == _demoPassword;
    }
    final users = _users();
    final saved = users[key];
    if (saved is! Map) {
      return false;
    }
    final salt = saved['salt'];
    final hash = saved['hash'];
    final iterations = saved['iterations'];
    // Only the current KDF format is accepted: pre-PBKDF2 entries (no kdf
    // marker) and entries derived with another work factor are rejected
    // rather than verified or silently upgraded.
    if (saved['kdf'] != kdfId ||
        salt is! String ||
        hash is! String ||
        iterations is! int ||
        iterations != kdfIterations) {
      return false;
    }
    return _constantTimeEquals(
      _pbkdf2(password, '$salt:$key', iterations),
      hash,
    );
  }

  /// Compares two strings without exiting at the first mismatch, so the
  /// comparison time does not reveal how much of the stored hash matched.
  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return difference == 0;
  }

  static Future<void> register(String email, String password) async {
    final key = email.trim().toLowerCase();
    final users = _users();
    if (users.containsKey(key) || (hasDemoAccount && key == _demoEmailKey)) {
      throw LocalAuthException(
        'Could not create account with these details.',
      );
    }
    users[key] = _hashEntry(_generateSalt(), key, password);
    if (!await _saveUsers(users)) {
      throw LocalAuthException('Could not save the account on this device.');
    }
  }

  /// Removes a locally created account and its session.
  ///
  /// Used to roll back a registration whose profile write failed. The session is
  /// always cleared, even when the stored account cannot be rewritten.
  static Future<void> deleteAccount(String email) async {
    final key = email.trim().toLowerCase();
    try {
      final users = _users();
      final removed = users.remove(key) != null;
      if (removed && !await _saveUsers(users)) {
        throw LocalAuthException(
          'Could not remove the account on this device.',
        );
      }
    } catch (error) {
      AppLogger.error('LocalAuth.deleteAccount', error);
      rethrow;
    } finally {
      if (currentEmail?.trim().toLowerCase() == key) {
        await clearSession();
      }
    }
  }
}

class LocalAuthException implements Exception {
  LocalAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
