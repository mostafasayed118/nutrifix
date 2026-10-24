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
}
