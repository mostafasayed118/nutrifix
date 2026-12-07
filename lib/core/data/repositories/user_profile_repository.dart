import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// A remote profile ready to be adopted locally.
///
/// [updatedAt] is kept out of [values] on purpose: the resolved server
/// timestamp is report-only and must never be written into the local profile
/// (no server-timestamp read-back is authorized).
class RemoteProfile {
  const RemoteProfile({required this.values, this.updatedAt});

  final Map<String, dynamic> values;
  final String? updatedAt;
}

/// Writes the signed-in user's profile to the `users` and `usersExtraInfo`
/// documents keyed by the Firebase UID.
///
/// The document ID is the UID (instead of an auto-ID) so the Firestore rules
/// can pin every document to its owner.
class UserProfileRepository {
  static const List<String> _accountFields = <String>[
    'fullName',
    'phoneNumber',
    'email',
    'country',
  ];

  static const List<String> _extraFields = <String>[
    'dateOfBirth',
    'weight',
    'height',
  ];

  /// Test seam so unit tests can read profile documents without Firestore.
  @visibleForTesting
  static Future<Map<String, dynamic>?> Function(String collection, String uid)
      readDocument = _firestoreRead;

  /// Test seam for the signed-in UID, since Firebase Auth cannot be set up in
  /// a plain unit test.
  @visibleForTesting
  static String Function() readUid = _firebaseUid;

  /// Test seam so unit tests can capture profile writes without Firestore.
  @visibleForTesting
  static Future<void> Function(
    String collection,
    String uid,
    Map<String, dynamic> data,
  ) writeDocument = _firestoreWrite;

  static Future<Map<String, dynamic>?> _firestoreRead(
    String collection,
    String uid,
  ) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).doc(uid).get();
    return snapshot.data();
  }

  static Future<void> _firestoreWrite(
    String collection,
    String uid,
    Map<String, dynamic> data,
  ) {
    return FirebaseFirestore.instance
        .collection(collection)
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  static String _firebaseUid() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }
    return user.uid;
  }

  /// Restores the production document access and UID source after a test.
  @visibleForTesting
  static void resetDocumentReader() {
    readDocument = _firestoreRead;
    writeDocument = _firestoreWrite;
    readUid = _firebaseUid;
  }

  String get _uid => readUid();

  /// The signed-in UID, or `null` when signed out. Never throws.
  String? currentUidOrNull() {
    if (LocalAuth.enabled) {
      return null;
    }
    try {
      return _uid;
    } catch (error) {
      // Signed out is the documented normal case (the getter never throws);
      // anything else is a real failure worth seeing in the logs.
      if (error is! StateError) {
        AppLogger.error('UserProfileRepository.currentUidOrNull', error);
      }
      return null;
    }
  }

  Future<void> saveAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String country,
  }) async {
    final values = <String, dynamic>{
      'fullName': fullName.trim(),
      'phoneNumber': phoneNumber.trim(),
      'email': email.trim(),
      'country': country.trim(),
    };
    // Local first: the local save is the primary event.
    await LocalProfile.mergeSaved(values);
    if (LocalAuth.enabled) {
      return;
    }
    await _pushOrLog('users', values);
  }

  Future<void> saveExtraInfo({
    required String dateOfBirth,
    required String? gender,
    required String weight,
    required String height,
  }) async {
    final values = <String, dynamic>{
      'dateOfBirth': dateOfBirth.trim(),
      'weight': weight.trim(),
      'height': height.trim(),
    };
    if (gender != null && gender.trim().isNotEmpty) {
      values['gender'] = gender.trim();
    }
    // Local first: the local save is the primary event.
    await LocalProfile.mergeSaved(values);
    if (LocalAuth.enabled) {
      return;
    }
    await _pushOrLog('usersExtraInfo', values);
  }

  /// Retry policy: the local save is the primary event, so a failed push
  /// (offline or rules-rejected) never rolls the local profile back and never
  /// blocks the screen. The next Profile open and the next sign-in re-push the
  /// current local profile until Firestore accepts it.
  Future<void> pushLocalProfile(String uid) async {
    final profile = LocalProfile.read();

    final account = <String, dynamic>{
      for (final key in _accountFields)
        if ((profile[key]?.toString().trim() ?? '').isNotEmpty)
          key: profile[key].toString().trim(),
    };
    if (_accountFields.every(account.containsKey)) {
      await writeDocument('users', uid, {
        ...account,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final extra = <String, dynamic>{
      for (final key in _extraFields)
        if ((profile[key]?.toString().trim() ?? '').isNotEmpty)
          key: profile[key].toString().trim(),
    };
    final gender = profile['gender']?.toString().trim() ?? '';
    if (gender.isNotEmpty) {
      extra['gender'] = gender;
    }
    if (_extraFields.every(extra.containsKey)) {
      await writeDocument('usersExtraInfo', uid, {
        ...extra,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _pushOrLog(
    String collection,
    Map<String, dynamic> values,
  ) async {
    try {
      final uid = _uid;
      await writeDocument(collection, uid, {
        ...values,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      // The local copy is already saved; the next Profile open or sign-in
      // retries the push (see [pushLocalProfile]).
      AppLogger.error('UserProfileRepository push $collection', error);
    }
  }

  /// Reads the stored profile, so a new device or a fresh sign-in can restore
  /// what the account already has remotely. Returns `null` when nothing is
  /// stored. Firestore errors are left for the caller to handle.
  Future<Map<String, dynamic>?> fetchProfile() async {
    if (LocalAuth.enabled) {
      final local = Map<String, dynamic>.from(LocalProfile.read())
        ..remove('updatedAt');
      return local.isEmpty ? null : local;
    }
    final profile = await fetchProfileForUid(_uid);
    return profile?.values;
  }

  /// Reads both profile documents for [uid] and returns the merged values.
  ///
  /// Metadata (`uid`, `createdAt`) and the server `updatedAt` are removed from
  /// [RemoteProfile.values]; the resolved timestamp is returned separately for
  /// reporting and is never written back to the local profile.
  Future<RemoteProfile?> fetchProfileForUid(String uid) async {
    // Independent reads: fetch both documents concurrently instead of
    // paying two sequential round trips on the sign-in/Profile-open path.
    final (account, extra) = await (
      readDocument('users', uid),
      readDocument('usersExtraInfo', uid),
    ).wait;
    final merged = <String, dynamic>{
      if (account != null) ...account,
      if (extra != null) ...extra,
    };
    final rawUpdatedAt = merged.remove('updatedAt');
    merged
      ..remove('uid')
      ..remove('createdAt');
    if (merged.isEmpty) {
      return null;
    }
    return RemoteProfile(
      values: merged,
      updatedAt: _timestampText(rawUpdatedAt),
    );
  }

  static String? _timestampText(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate().toUtc().toIso8601String();
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
