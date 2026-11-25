import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/data/repositories/user_profile_repository.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UserProfileRepository repository;

  setUpAll(() async {
    await initIsolatedGetStorage('user_profile_repository');
  });

  setUp(() async {
    await GetStorage().erase();
    LocalAuth.enabled = true;
    repository = UserProfileRepository();
  });

  tearDown(() async {
    LocalAuth.enabled = false;
    UserProfileRepository.resetDocumentReader();
    await GetStorage().erase();
  });

  test('saveAccount trims and merges the account fields', () async {
    await repository.saveAccount(
      fullName: '  Nour  ',
      phoneNumber: ' 01000000000 ',
      email: ' nour@example.com ',
      country: ' EG ',
    );

    final profile = LocalProfile.read();
    expect(profile['fullName'], 'Nour');
    expect(profile['phoneNumber'], '01000000000');
    expect(profile['email'], 'nour@example.com');
    expect(profile['country'], 'EG');
    expect(
        DateTime.tryParse(profile['updatedAt']?.toString() ?? ''), isNotNull);
  });

  test('saveExtraInfo persists gender and keeps earlier fields', () async {
    await repository.saveAccount(
      fullName: 'Nour',
      phoneNumber: '01000000000',
      email: 'nour@example.com',
      country: 'EG',
    );
    await repository.saveExtraInfo(
      dateOfBirth: '1996-04-12',
      gender: 'Female',
      weight: '72',
      height: '170',
    );

    var profile = LocalProfile.read();
    expect(profile['gender'], 'Female');
    expect(profile['height'], '170');
    expect(profile['fullName'], 'Nour');
    expect(
        DateTime.tryParse(profile['updatedAt']?.toString() ?? ''), isNotNull);

    await repository.saveExtraInfo(
      dateOfBirth: '1996-04-12',
      gender: null,
      weight: '73',
      height: '170',
    );

    profile = LocalProfile.read();
    expect(profile['gender'], 'Female');
    expect(profile['weight'], '73');
    expect(profile.containsKey('updatedAt'), isTrue);
    expect(
        DateTime.tryParse(profile['updatedAt']?.toString() ?? ''), isNotNull);
  });

  test('fetchProfile returns the local profile in local-auth mode', () async {
    await LocalProfile.merge({'fullName': 'Nour'});

    expect(await repository.fetchProfile(), {'fullName': 'Nour'});

    await GetStorage().erase();

    expect(await repository.fetchProfile(), isNull);
  });

  test(
    'fetchProfile merges account and extra documents, stripping metadata',
    () async {
      LocalAuth.enabled = false;
      UserProfileRepository.readUid = () => 'uid-1';
      UserProfileRepository.readDocument = (collection, uid) async {
        expect(uid, 'uid-1');
        if (collection == 'users') {
          return <String, dynamic>{
            'fullName': 'Nour',
            'email': 'nour@example.com',
            'country': 'EG',
            'uid': uid,
            'createdAt': 'server-timestamp',
            'updatedAt': 'server-timestamp',
          };
        }
        return <String, dynamic>{
          'height': '170',
          'weight': '72',
          'uid': uid,
          'createdAt': 'server-timestamp',
          'updatedAt': 'server-timestamp',
        };
      };

      final profile = await repository.fetchProfile();

      expect(profile, {
        'fullName': 'Nour',
        'email': 'nour@example.com',
        'country': 'EG',
        'height': '170',
        'weight': '72',
      });
    },
  );

  test(
    'fetchProfile returns null when both documents are absent or empty',
    () async {
      LocalAuth.enabled = false;
      UserProfileRepository.readUid = () => 'uid-1';
      UserProfileRepository.readDocument = (collection, uid) async => null;

      expect(await repository.fetchProfile(), isNull);

      UserProfileRepository.readDocument =
          (collection, uid) async => <String, dynamic>{};

      expect(await repository.fetchProfile(), isNull);
    },
  );

  test('fetchProfileForUid returns the server updatedAt separately', () async {
    LocalAuth.enabled = false;
    UserProfileRepository.readDocument = (collection, uid) async {
      if (collection == 'users') {
        return <String, dynamic>{
          'fullName': 'Nour',
          'uid': uid,
          'createdAt': Timestamp.fromDate(DateTime.utc(2025)),
          'updatedAt': Timestamp.fromDate(DateTime.utc(2030, 1, 2, 3, 4, 5)),
        };
      }
      return <String, dynamic>{'weight': '72'};
    };

    final remote = await repository.fetchProfileForUid('uid-1');

    expect(remote, isNotNull);
    expect(remote!.values, {'fullName': 'Nour', 'weight': '72'});
    expect(remote.values.containsKey('updatedAt'), isFalse);
    expect(remote.updatedAt, '2030-01-02T03:04:05.000Z');
  });

  test('fetchProfileForUid returns null when both documents are absent',
      () async {
    LocalAuth.enabled = false;
    UserProfileRepository.readDocument = (collection, uid) async => null;

    expect(await repository.fetchProfileForUid('uid-1'), isNull);
  });

  test('a rejected Firestore write keeps the local profile as saved', () async {
    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    UserProfileRepository.writeDocument =
        (collection, uid, data) async => throw StateError('rejected');

    await repository.saveAccount(
      fullName: 'Nour',
      phoneNumber: '01000000000',
      email: 'nour@example.com',
      country: 'EG',
    );
    await repository.saveExtraInfo(
      dateOfBirth: '1996-04-12',
      gender: 'Female',
      weight: '72',
      height: '170',
    );

    final local = LocalProfile.read();
    expect(local['fullName'], 'Nour');
    expect(local['weight'], '72');
    expect(local['gender'], 'Female');
    expect(DateTime.tryParse(local['updatedAt']?.toString() ?? ''), isNotNull);
  });

  test('pushLocalProfile re-pushes the current local profile', () async {
    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    await LocalProfile.mergeSaved(
      <String, dynamic>{
        'fullName': 'Old Name',
        'phoneNumber': '01000000000',
        'email': 'old@example.com',
        'country': 'EG',
        'dateOfBirth': '1996-04-12',
        'weight': '70',
        'height': '170',
      },
      now: DateTime.utc(2020),
    );
    // The retry reads the current local profile, not the copy from the first
    // failed save.
    await LocalProfile.mergeSaved(
      <String, dynamic>{'fullName': 'Current Name', 'weight': '75'},
      now: DateTime.utc(2026, 11, 26),
    );
    final writes = <String, Map<String, dynamic>>{};
    UserProfileRepository.writeDocument = (collection, uid, data) async {
      writes[collection] = data;
    };

    await repository.pushLocalProfile('uid-1');

    expect(writes.keys, containsAll(<String>['users', 'usersExtraInfo']));
    expect(writes['users']!['fullName'], 'Current Name');
    expect(writes['usersExtraInfo']!['weight'], '75');
    expect(writes['users']!['updatedAt'], isA<FieldValue>());
    expect(writes['usersExtraInfo']!['updatedAt'], isA<FieldValue>());
  });

  test(
    'the Firestore writes carry updatedAt as a server timestamp and the '
    'local copy carries a concrete ISO-8601 string',
    () async {
      LocalAuth.enabled = false;
      UserProfileRepository.readUid = () => 'uid-1';
      final writes = <String, Map<String, dynamic>>{};
      UserProfileRepository.writeDocument = (collection, uid, data) async {
        expect(uid, 'uid-1');
        writes[collection] = data;
      };

      await repository.saveAccount(
        fullName: 'Nour',
        phoneNumber: '01000000000',
        email: 'nour@example.com',
        country: 'EG',
      );
      await repository.saveExtraInfo(
        dateOfBirth: '1996-04-12',
        gender: 'Female',
        weight: '72',
        height: '170',
      );

      expect(writes.keys, containsAll(<String>['users', 'usersExtraInfo']));
      for (final write in writes.values) {
        expect(write['updatedAt'], isA<FieldValue>());
        expect(write['createdAt'], isA<FieldValue>());
      }
      expect(writes['users']!['fullName'], 'Nour');
      expect(writes['usersExtraInfo']!['weight'], '72');
      expect(writes['usersExtraInfo']!['gender'], 'Female');

      final localStamp = LocalProfile.read()['updatedAt']?.toString();
      expect(localStamp, isA<String>());
      expect(DateTime.tryParse(localStamp!), isNotNull);
    },
  );
}
