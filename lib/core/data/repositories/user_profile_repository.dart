import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../auth/local_auth.dart';
import '../../settings/local_profile.dart';

/// Writes the signed-in user's profile to the `users` and `usersExtraInfo`
/// documents keyed by the Firebase UID.
///
/// The document ID is the UID (instead of an auto-ID) so the Firestore rules
/// can pin every document to its owner.
class UserProfileRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  /// Test seam so unit tests can read profile documents without Firestore.
  @visibleForTesting
  static Future<Map<String, dynamic>?> Function(String collection, String uid)
      readDocument = _firestoreRead;

  /// Test seam for the signed-in UID, since Firebase Auth cannot be set up in
  /// a plain unit test.
  @visibleForTesting
  static String Function() readUid = _firebaseUid;

  static Future<Map<String, dynamic>?> _firestoreRead(
    String collection,
    String uid,
  ) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).doc(uid).get();
    return snapshot.data();
  }

  static String _firebaseUid() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }
    return user.uid;
  }

  /// Restores the production document reader and UID source after a test.
  @visibleForTesting
  static void resetDocumentReader() {
    readDocument = _firestoreRead;
    readUid = _firebaseUid;
  }

  String get _uid => readUid();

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
    if (LocalAuth.enabled) {
      await LocalProfile.merge(values);
      return;
    }
    final uid = _uid;
    await _firestore.collection('users').doc(uid).set(
      {
        ...values,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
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
    if (LocalAuth.enabled) {
      await LocalProfile.merge(values);
      return;
    }
    final uid = _uid;
    await _firestore.collection('usersExtraInfo').doc(uid).set(
      {
        ...values,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Reads the stored profile, so a new device or a fresh sign-in can restore
  /// what the account already has remotely. Returns `null` when nothing is
  /// stored. Firestore errors are left for the caller to handle.
  Future<Map<String, dynamic>?> fetchProfile() async {
    if (LocalAuth.enabled) {
      final local = LocalProfile.read();
      return local.isEmpty ? null : local;
    }
    final uid = _uid;
    final account = await readDocument('users', uid);
    final extra = await readDocument('usersExtraInfo', uid);
    final merged = <String, dynamic>{
      if (account != null) ...account,
      if (extra != null) ...extra,
    }
      ..remove('uid')
      ..remove('createdAt');
    return merged.isEmpty ? null : merged;
  }

  /// Copies whatever the remote profile has into the local cache. Returns
  /// `true` when non-empty values were found and merged.
  Future<bool> hydrateLocalProfile() async {
    final values = await fetchProfile();
    if (values == null || values.isEmpty) {
      return false;
    }
    await LocalProfile.merge(values);
    return true;
  }
}
