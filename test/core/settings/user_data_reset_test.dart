import 'dart:io';

import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/settings/ai_consent.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:fitness_workout_app_1/core/settings/user_data_reset.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/home/daily_target_store.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_store.dart';
import 'package:fitness_workout_app_1/view/photo_progress/progress_photo_store.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;
  late Directory progress;

  setUpAll(() async {
    await initIsolatedGetStorage('user_data_reset');
    documents = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'nutrifix_user_data_reset_docs',
    );
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
    documents.createSync(recursive: true);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => documents.path,
    );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    await GetStorage().erase();
    UserDataReset.cancelNotifications = () async {};
    SharedPreferences.setMockInitialValues(<String, Object>{
      MedicineController.storageKey: <String>['{}'],
    });
    progress = Directory(
      '${documents.path}${Platform.pathSeparator}progress',
    );
    progress.createSync(recursive: true);
    File(
      '${progress.path}${Platform.pathSeparator}photo_1.jpg',
    ).writeAsBytesSync(<int>[1, 2, 3]);
  });

  tearDown(() {
    UserDataReset.cancelNotifications = LocalNotificationService.cancelAll;
    UserDataReset.resetConsentCache = AiConsent.resetCache;
    AiConsent.resetCache();
  });

  test('clear removes account health data and keeps device preferences',
      () async {
    final box = GetStorage();
    await box.write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Nour',
      'weight': '72',
    });
    await box.write(WorkoutScheduleStore.storageKey, <Object>[]);
    await box.write(MealScheduleStore.storageKey, <Object>[]);
    await box.write(SleepAlarmStore.storageKey, <Object>[]);
    await box.write(ProgressPhotoStore.storageKey, <Object>[]);
    await box.write(DailyTargetStore.storageKey, <String, int>{});
    await box.write(AiConsent.storageKey, true);
    await box.write('water_2026-10-24', 3);
    await box.write('darkMode', true);
    await box.write('appLocale', 'ar');

    await UserDataReset.clear();

    expect(box.read(LocalProfile.storageKey), isNull);
    expect(box.read(WorkoutScheduleStore.storageKey), isNull);
    expect(box.read(MealScheduleStore.storageKey), isNull);
    expect(box.read(SleepAlarmStore.storageKey), isNull);
    expect(box.read(ProgressPhotoStore.storageKey), isNull);
    expect(box.read(DailyTargetStore.storageKey), isNull);
    expect(box.read(AiConsent.storageKey), isNull);
    expect(box.read('water_2026-10-24'), isNull);
    expect(box.read('darkMode'), isTrue);
    expect(box.read('appLocale'), 'ar');

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getStringList(MedicineController.storageKey),
      isNull,
    );
    expect(progress.existsSync(), isFalse);
  });

  test('clear is safe when there is no stored data', () async {
    await UserDataReset.clear();
    expect(progress.existsSync(), isFalse);
  });

  test('clear drops the cached AI consent flag', () async {
    final box = GetStorage();
    await box.write(AiConsent.storageKey, true);
    expect(AiConsent.accepted, isTrue);

    await UserDataReset.clear();

    expect(AiConsent.accepted, isFalse);
  });

  test('clear cancels scheduled notifications and drops the consent cache',
      () async {
    var cancelCalls = 0;
    var consentResets = 0;
    UserDataReset.cancelNotifications = () async {
      cancelCalls++;
    };
    UserDataReset.resetConsentCache = () {
      consentResets++;
      AiConsent.resetCache();
    };
    final box = GetStorage();
    await box.write(AiConsent.storageKey, true);
    expect(AiConsent.accepted, isTrue);

    await UserDataReset.clear();

    expect(cancelCalls, 1);
    expect(consentResets, 1);
    expect(AiConsent.accepted, isFalse);
  });

  test('clear still removes data when cancelling notifications fails',
      () async {
    UserDataReset.cancelNotifications = () async {
      throw PlatformException(code: 'unavailable');
    };
    final box = GetStorage();
    await box.write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Nour',
    });

    await expectLater(
      UserDataReset.clear(),
      throwsA(isA<UserDataResetException>()),
    );

    expect(box.read(LocalProfile.storageKey), isNull);
    expect(progress.existsSync(), isFalse);
  });
}
