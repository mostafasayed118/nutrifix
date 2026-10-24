import 'dart:io';

import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedGetStorage('local_profile');
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
  });

  setUp(() async {
    await GetStorage().erase();
  });

  tearDown(() async {
    await GetStorage().erase();
  });

  test('read returns an empty map when nothing is stored', () {
    expect(LocalProfile.read(), isEmpty);
  });

  test('merge writes the provided values', () async {
    await LocalProfile.merge({'fullName': 'Nour', 'height': '170'});

    expect(LocalProfile.read(), {'fullName': 'Nour', 'height': '170'});
  });

  test('merge keeps fields written by an earlier screen', () async {
    await LocalProfile.merge({'fullName': 'Nour'});
    await LocalProfile.merge({'dateOfBirth': '1996-04-12', 'weight': '72'});

    expect(LocalProfile.read(), {
      'fullName': 'Nour',
      'dateOfBirth': '1996-04-12',
      'weight': '72',
    });
  });

  test('merge ignores empty values so editing cannot erase data', () async {
    await LocalProfile.merge({'fullName': 'Nour', 'height': '170'});
    await LocalProfile.merge({'height': '', 'weight': null});

    expect(LocalProfile.read(), {'fullName': 'Nour', 'height': '170'});
  });

  test('read ignores a non-map stored value', () async {
    await GetStorage().write(LocalProfile.storageKey, 'corrupt');

    expect(LocalProfile.read(), isEmpty);
  });

  test('clear removes the stored profile', () async {
    await LocalProfile.merge({'fullName': 'Nour', 'height': '170'});
    await LocalProfile.clear();

    expect(LocalProfile.read(), isEmpty);
  });
}
