import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/account_data_registration.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/settings/account_data_scope.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/river_calories/features/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:nutrifix/view/home/daily_target_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

const NotificationResponse _tap = NotificationResponse(
  notificationResponseType: NotificationResponseType.selectedNotification,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;
  late Directory progress;
  late ProviderContainer container;

  setUpAll(() async {
    await initIsolatedAppStorage('user_data_reset');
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

  setUp(() async {
    await AppStorage().erase();
    AccountDataRegistry.resetForTest();
    container = ProviderContainer();
    addTearDown(container.dispose);
    registerAccountDataScopes(container: container);
    UserDataReset.cancelNotifications = () async {};
    // These cases run signed out; Firebase is not initialized here, so the
    // real probe could not answer.
    UserDataReset.hasActiveSession = () => false;
    LocalNotificationService.clearHistory();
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
    UserDataReset.resetActiveSessionProbe();
    AiConsent.resetCache();
  });

  test('clear removes account health data and keeps device preferences',
      () async {
    final box = AppStorage();
    await box.write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Nour',
      'weight': '72',
    });
    await box.write(WorkoutScheduleRepository.defaultStorageKey, <Object>[]);
    await box.write(MealScheduleRepository.defaultStorageKey, <Object>[]);
    await box.write(SleepAlarmRepository.defaultStorageKey, <Object>[]);
    await box.write(ProgressPhotoRepository.defaultStorageKey, <Object>[]);
    await box.write(DailyTargetStore.storageKey, <String, int>{});
    await box.write(AiConsent.storageKey, true);
    await box.write(ManualHealthStore.key, <String, dynamic>{
      '2026-10-24': <String, dynamic>{
        'steps': 4321,
        'heartRate': 72,
        'source': ManualHealthStore.sourceManual,
      },
    });
    await box.write('water_2026-10-24', 3);
    await box.write('darkMode', true);
    await box.write('appLocale', 'ar');

    await UserDataReset.clear();

    expect(box.read(LocalProfile.storageKey), isNull);
    expect(box.read(WorkoutScheduleRepository.defaultStorageKey), isNull);
    expect(box.read(MealScheduleRepository.defaultStorageKey), isNull);
    expect(box.read(SleepAlarmRepository.defaultStorageKey), isNull);
    expect(box.read(ProgressPhotoRepository.defaultStorageKey), isNull);
    expect(box.read(DailyTargetStore.storageKey), isNull);
    expect(box.read(AiConsent.storageKey), isNull);
    expect(box.read(ManualHealthStore.key), isNull);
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

  test('clear succeeds when no medicine was ever saved', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final box = AppStorage();
    await box.write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Nour',
    });
    await box.write(WorkoutScheduleRepository.defaultStorageKey, <Object>[]);

    await UserDataReset.clear();

    expect(box.read(LocalProfile.storageKey), isNull);
    expect(box.read(WorkoutScheduleRepository.defaultStorageKey), isNull);
    expect(progress.existsSync(), isFalse);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey(MedicineController.storageKey), isFalse);
  });

  test('clear is safe when there is no stored data', () async {
    await UserDataReset.clear();
    expect(progress.existsSync(), isFalse);
  });

  test('clear drops the cached AI consent flag', () async {
    final box = AppStorage();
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
    final box = AppStorage();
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
    final box = AppStorage();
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

  test('clear drops AI plan, meal plan and nutrition request data', () async {
    final box = AppStorage();
    await box.write(WorkoutPlanViewModel.storageKey, <Object>[
      <String, String>{'title': 'Full body'},
    ]);
    await box.write(MealPlanViewModel.storageKey, <Object>[
      <String, String>{'title': 'Lean'},
    ]);
    await box.write(NutritionControllerNew.requestsStorageKey, <Object>[
      NutritionModelNew(title: 'Oatmeal', description: 'A warm bowl.').toMap(),
    ]);
    final nutrition = container.read(nutritionProvider.notifier);
    nutrition.setSavedRequests(<NutritionModelNew>[
      NutritionModelNew(title: 'Oatmeal', description: 'A warm bowl.'),
    ]);
    expect(container.read(nutritionProvider).savedRequests, hasLength(1));

    await UserDataReset.clear();

    expect(box.read(WorkoutPlanViewModel.storageKey), isNull);
    expect(box.read(MealPlanViewModel.storageKey), isNull);
    expect(box.read(NutritionControllerNew.requestsStorageKey), isNull);
    expect(container.read(nutritionProvider).savedRequests, isEmpty);
  });

  test('clear drops the notification history of the previous account',
      () async {
    LocalNotificationService.onTap(_tap);
    LocalNotificationService.onTap(_tap);
    expect(LocalNotificationService.history.value, hasLength(2));

    await UserDataReset.clear();

    expect(LocalNotificationService.history.value, isEmpty);
  });

  group('pending wipe', () {
    test('a successful clear leaves no marker behind', () async {
      final box = AppStorage();
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });

      await UserDataReset.clear();

      expect(box.read(UserDataReset.pendingWipeKey), isNull);
    });

    test('a failed clear leaves the marker set', () async {
      UserDataReset.cancelNotifications = () async {
        throw PlatformException(code: 'unavailable');
      };
      final box = AppStorage();
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });

      await expectLater(
        UserDataReset.clear(),
        throwsA(isA<UserDataResetException>()),
      );

      expect(box.read(UserDataReset.pendingWipeKey), isTrue);
    });

    test('resumePendingWipe retries the failed wipe and drops the marker',
        () async {
      final box = AppStorage();
      UserDataReset.cancelNotifications = () async {
        throw PlatformException(code: 'unavailable');
      };
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });
      await expectLater(
        UserDataReset.clear(),
        throwsA(isA<UserDataResetException>()),
      );
      expect(box.read(UserDataReset.pendingWipeKey), isTrue);

      // The signed-out session may have written data after the failure.
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });
      UserDataReset.cancelNotifications = () async {};

      await UserDataReset.resumePendingWipe();

      expect(box.read(LocalProfile.storageKey), isNull);
      expect(box.read(UserDataReset.pendingWipeKey), isNull);
    });

    test('an active session blocks the pending wipe and keeps the marker',
        () async {
      final box = AppStorage();
      await box.write(UserDataReset.pendingWipeKey, true);
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });
      UserDataReset.hasActiveSession = () => true;

      await UserDataReset.resumePendingWipe();

      expect(box.read(LocalProfile.storageKey), isNotNull);
      expect(box.read(UserDataReset.pendingWipeKey), isTrue);
      expect(progress.existsSync(), isTrue);
    });

    test('an unknown session state blocks the pending wipe', () async {
      final box = AppStorage();
      await box.write(UserDataReset.pendingWipeKey, true);
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });
      UserDataReset.hasActiveSession = () => throw StateError('no firebase');

      await UserDataReset.resumePendingWipe();

      expect(box.read(UserDataReset.pendingWipeKey), isTrue);
      expect(box.read(LocalProfile.storageKey), isNotNull);
      expect(progress.existsSync(), isTrue);
    });

    test('the marker is readable while the wipe is running', () async {
      AccountDataRegistry.resetForTest();
      Object? seenDuringClear;
      AccountDataRegistry.registerAll(<AccountDataScope>[
        AccountDataScope(
          name: 'probe',
          storageKeys: const <String>{},
          clearMemory: () async {
            seenDuringClear = AppStorage().read(UserDataReset.pendingWipeKey);
          },
        ),
      ]);

      await UserDataReset.clear();

      expect(seenDuringClear, isTrue);
    });

    test('resumePendingWipe without a marker changes nothing', () async {
      final box = AppStorage();
      await box.write(LocalProfile.storageKey, <String, dynamic>{
        'fullName': 'Nour',
      });
      var cancelCalls = 0;
      UserDataReset.cancelNotifications = () async {
        cancelCalls++;
      };

      await UserDataReset.resumePendingWipe();

      expect(cancelCalls, 0);
      expect(box.read(LocalProfile.storageKey), isNotNull);
      expect(box.read(UserDataReset.pendingWipeKey), isNull);
    });
  });

  test('clear fails loudly when no account data scope is registered', () async {
    AccountDataRegistry.resetForTest();
    final box = AppStorage();
    await box.write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Nour',
    });

    await expectLater(UserDataReset.clear(), throwsA(isA<StateError>()));

    expect(box.read(LocalProfile.storageKey), isNotNull);
    expect(progress.existsSync(), isTrue);
  });

  test('two scopes claiming one storage key are rejected', () {
    expect(
      () => AccountDataRegistry.registerAll(const <AccountDataScope>[
        AccountDataScope(name: 'first', storageKeys: <String>{'sharedKey'}),
        AccountDataScope(name: 'second', storageKeys: <String>{'sharedKey'}),
      ]),
      throwsA(isA<StateError>()),
    );
    expect(AccountDataRegistry.storageKeys, isNot(contains('sharedKey')));
  });
}
