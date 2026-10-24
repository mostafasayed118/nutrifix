import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../auth/local_auth.dart';
import '../../settings/local_profile.dart';

/// Writes the signed-in user's profile to the `users` and `usersExtraInfo`
/// documents keyed by the Firebase UID.
///
/// The document ID is the UID (instead of an auto-ID) so the Firestore rules
/// can pin every document to its owner.
class UserProfileRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }
    return user.uid;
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
}
