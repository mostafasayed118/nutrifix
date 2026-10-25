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

    expect(LocalProfile.read(), {
      'fullName': 'Nour',
      'phoneNumber': '01000000000',
      'email': 'nour@example.com',
      'country': 'EG',
    });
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

    await repository.saveExtraInfo(
      dateOfBirth: '1996-04-12',
      gender: null,
      weight: '73',
      height: '170',
    );

    profile = LocalProfile.read();
    expect(profile['gender'], 'Female');
    expect(profile['weight'], '73');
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
          };
        }
        return <String, dynamic>{
          'height': '170',
          'weight': '72',
          'uid': uid,
          'createdAt': 'server-timestamp',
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

  test(
    'hydrateLocalProfile merges remote values without erasing local ones',
    () async {
      LocalAuth.enabled = false;
      UserProfileRepository.readUid = () => 'uid-1';
      await LocalProfile.merge({'fullName': 'Old', 'height': '175'});
      UserProfileRepository.readDocument = (collection, uid) async {
        if (collection == 'users') {
          return <String, dynamic>{'fullName': 'Remote Nour'};
        }
        return <String, dynamic>{'height': '', 'weight': '72'};
      };

      expect(await repository.hydrateLocalProfile(), isTrue);

      expect(LocalProfile.read(), {
        'fullName': 'Remote Nour',
        'height': '175',
        'weight': '72',
      });
    },
  );

  test(
    'hydrateLocalProfile reports false when nothing is stored remotely',
    () async {
      LocalAuth.enabled = false;
      UserProfileRepository.readUid = () => 'uid-1';
      UserProfileRepository.readDocument = (collection, uid) async => null;

      expect(await repository.hydrateLocalProfile(), isFalse);
      expect(LocalProfile.read(), isEmpty);
    },
  );
}
