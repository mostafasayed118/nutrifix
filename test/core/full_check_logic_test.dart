import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/auth_controller.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/features/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

class _FakeAuthRepository extends AuthenticationRepository {
  Object? signInError;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final Object? error = signInError;
    if (error != null) {
      throw error;
    }
  }

  @override
  bool get emailNeedsVerification => false;
}

class _RecordingStorage extends Fake implements Storage {
  final Map<String, dynamic> writes = <String, dynamic>{};

  @override
  Future<bool> setRaw(String key, Object? value) async {
    writes[key] = value;
    return true;
  }
}

Map<String, dynamic> _medicineJson({int interval = 8, String start = '0800'}) =>
    <String, dynamic>{
      'ids': null,
      'name': 'Aspirin',
      'dosage': 5,
      'type': 'Pill',
      'interval': interval,
      'start': start,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l10n;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await initIsolatedAppStorage('full_check_logic');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  tearDown(() {
    MedicineReminderScheduler.resetForTest();
    SleepAlarmScheduler.resetForTest();
  });

  group('Medicine.fromJson validation', () {
    test('accepts a valid interval and start time', () {
      final medicine = Medicine.fromJson(_medicineJson());
      expect(medicine.interval, 8);
      expect(medicine.startTime, '0800');
    });

    test('rejects a zero or out-of-range interval', () {
      expect(
        () => Medicine.fromJson(_medicineJson(interval: 0)),
        throwsFormatException,
      );
      expect(
        () => Medicine.fromJson(_medicineJson(interval: 25)),
        throwsFormatException,
      );
      expect(
        () => Medicine.fromJson(_medicineJson(interval: -4)),
        throwsFormatException,
      );
    });

    test('rejects a malformed start time', () {
      expect(
        () => Medicine.fromJson(_medicineJson(start: '2400')),
        throwsFormatException,
      );
      expect(
        () => Medicine.fromJson(_medicineJson(start: '0861')),
        throwsFormatException,
      );
      expect(
        () => Medicine.fromJson(_medicineJson(start: '800')),
        throwsFormatException,
      );
    });
  });

  group('ManualHealthStore corrupt storage', () {
    test('a corrupt container reads as empty instead of throwing', () async {
      await AppStorage().write(ManualHealthStore.key, 'garbage');
      final store = ManualHealthStore();

      expect(store.entryFor(DateTime(2026, 1, 1)), isNull);
      expect(store.stepsFor(DateTime(2026, 1, 1)), isNull);
    });

    test('a corrupt entry is replaced on save instead of throwing', () async {
      await AppStorage().write(
        ManualHealthStore.key,
        <String, dynamic>{'2026-01-01': 'garbage'},
      );
      final store = ManualHealthStore();

      await store.saveSteps(7, DateTime(2026, 1, 1));

      expect(store.stepsFor(DateTime(2026, 1, 1)), 7);
    });
  });

  test('a local wrong-password sign-in maps to invalidCredentials', () async {
    final auth = _FakeAuthRepository()
      ..signInError = LocalAuthException('Wrong email or password');
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(auth),
        storageProvider.overrideWithValue(_RecordingStorage()),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(authControllerProvider.notifier).signIn(
          email: 'a@b.com',
          password: 'wrong',
        );

    expect(result, isA<SignInFailure>());
    expect(
      (result as SignInFailure).reason,
      SignInFailureReason.invalidCredentials,
    );
  });

  test('a per-medicine scheduling failure is reported as skipped', () async {
    MedicineReminderScheduler.canScheduleExact = () async => true;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      throw StateError('platform down');
    };
    final medicine = Medicine(
      notificationIDs: <dynamic>['1'],
      medicineName: 'Aspirin',
      dosage: 1,
      medicineType: 'Pill',
      interval: 24,
      startTime: '0800',
    );

    final skipped = await MedicineReminderScheduler.rescheduleSaved(
      [medicine],
      l10n,
    );

    expect(skipped, <String>['Aspirin']);
  });

  testWidgets('saveRequest does not report success after an account switch',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpApp(
      const MaterialApp(home: Scaffold(body: SizedBox())),
      container: container,
    );
    await tester.pump();
    final controller = container.read(nutritionProvider.notifier);
    controller.setNutritionData(
      NutritionModelNew(title: 'Oatmeal', description: 'A warm bowl.'),
    );

    NutritionControllerNew.writeOverride = (key, value) async {
      controller.clearAccountState();
      AppStorage().writeInMemory(key, value);
    };
    addTearDown(() => NutritionControllerNew.writeOverride = null);

    final saved = await controller.saveRequest();
    await tester.pump();

    expect(saved, isFalse);
    expect(container.read(nutritionProvider).savedRequests, isEmpty);
  });

  test('sleep cancel completes even when the platform is absent', () async {
    final alarm = SleepAlarm(
      id: 1,
      bedHour: 21,
      bedMinute: 0,
      wakeHour: 6,
      wakeMinute: 0,
    );

    await expectLater(SleepAlarmScheduler.cancel(alarm), completes);
  });
}
