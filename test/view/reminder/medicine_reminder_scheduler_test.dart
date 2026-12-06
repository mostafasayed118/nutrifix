import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

Medicine _medicine({
  required String name,
  required int interval,
  required List<int> ids,
  String type = 'None',
  String start = '0830',
}) {
  return Medicine(
    notificationIDs: ids.map((id) => id.toString()).toList(),
    medicineName: name,
    dosage: 0,
    medicineType: type,
    interval: interval,
    startTime: start,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l10n;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  tearDown(MedicineReminderScheduler.resetForTest);

  test('uses exact mode and the exact alarm count/times per interval',
      () async {
    for (final entry in <(int, int)>[
      (6, 4),
      (8, 3),
      (12, 2),
      (24, 1),
    ]) {
      final interval = entry.$1;
      final expected = entry.$2;
      final calls =
          <({int id, int hour, int minute, AndroidScheduleMode mode})>[];
      MedicineReminderScheduler.scheduleAlarm = ({
        required int id,
        required String title,
        required String body,
        required tz.TZDateTime scheduledDate,
        required AndroidNotificationDetails details,
        required AndroidScheduleMode mode,
      }) async {
        calls.add((
          id: id,
          hour: scheduledDate.hour,
          minute: scheduledDate.minute,
          mode: mode,
        ));
      };
      final medicine = _medicine(
        name: 'Med $interval',
        interval: interval,
        ids: List<int>.generate(expected, (index) => 100 + index),
      );

      await MedicineReminderScheduler.scheduleMedicine(medicine, l10n);

      expect(calls, hasLength(expected), reason: 'interval $interval');
      expect(
        calls.every(
          (call) => call.mode == AndroidScheduleMode.exactAllowWhileIdle,
        ),
        isTrue,
        reason: 'interval $interval must use the exact mode',
      );
      expect(calls.every((call) => call.minute == 30), isTrue);

      final expectedHours = <int>[
        for (var i = 0; i < expected; i++) (8 + interval * i) % 24,
      ];
      expect(
        calls.map((call) => call.hour).toList(),
        expectedHours,
        reason: 'interval $interval times',
      );
    }
  });

  test('permission is requested only after the first check and rechecked',
      () async {
    var checks = 0;
    var requests = 0;
    MedicineReminderScheduler.canScheduleExact = () async {
      checks++;
      return false;
    };
    MedicineReminderScheduler.requestExactAlarms = () async {
      requests++;
      return false;
    };

    expect(await MedicineReminderScheduler.ensureExactPermission(), isFalse);
    expect(checks, 2);
    expect(requests, 1);
  });

  test('permission granted after the request passes the recheck', () async {
    var checks = 0;
    MedicineReminderScheduler.canScheduleExact = () async {
      checks++;
      return checks > 1;
    };
    MedicineReminderScheduler.requestExactAlarms = () async => true;

    expect(await MedicineReminderScheduler.ensureExactPermission(), isTrue);
    expect(checks, 2);
  });

  test('reschedule is idempotent: the same ids keep the same alarms', () async {
    MedicineReminderScheduler.canScheduleExact = () async => true;
    final alarms = <int, (int hour, AndroidScheduleMode mode)>{};
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      alarms[id] = (scheduledDate.hour, mode);
    };
    final medicine = _medicine(name: 'Aspirin', interval: 8, ids: [1, 2, 3]);

    final firstSkipped = await MedicineReminderScheduler.rescheduleSaved(
      [medicine],
      l10n,
    );
    final first = Map<int, (int, AndroidScheduleMode)>.of(alarms);
    final secondSkipped = await MedicineReminderScheduler.rescheduleSaved(
      [medicine],
      l10n,
    );

    expect(firstSkipped, isEmpty);
    expect(secondSkipped, isEmpty);
    expect(alarms, first);
    expect(alarms.keys.toSet(), <int>{1, 2, 3});
    expect(
      alarms.values.every(
        (value) => value.$2 == AndroidScheduleMode.exactAllowWhileIdle,
      ),
      isTrue,
    );
  });

  test('denied permission reschedules nothing and reports every name',
      () async {
    MedicineReminderScheduler.canScheduleExact = () async => false;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      fail('no alarm may be scheduled without exact-alarm permission');
    };
    final medicines = <Medicine>[
      _medicine(name: 'Aspirin', interval: 8, ids: [1, 2, 3]),
      _medicine(name: 'Ibuprofen', interval: 12, ids: [4, 5]),
    ];

    final skipped = await MedicineReminderScheduler.rescheduleSaved(
      medicines,
      l10n,
    );

    expect(skipped, <String>['Aspirin', 'Ibuprofen']);
  });

  test('a mid-loop scheduling failure cancels the alarms already set',
      () async {
    final cancelled = <int>[];
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      if (id == 2) {
        throw StateError('schedule failed');
      }
    };
    MedicineReminderScheduler.cancelAlarm = (int id) async {
      cancelled.add(id);
    };
    final medicine = _medicine(name: 'Aspirin', interval: 8, ids: [1, 2, 3]);

    await expectLater(
      MedicineReminderScheduler.scheduleMedicine(medicine, l10n),
      throwsStateError,
    );
    expect(cancelled, <int>[1]);
  });

  test('cancelMedicine cancels floor(24/interval) ids and survives failures',
      () async {
    for (final entry in <(int, int)>[
      (6, 4),
      (8, 3),
      (12, 2),
      (24, 1),
    ]) {
      final interval = entry.$1;
      final expected = entry.$2;
      final cancelled = <int>[];
      MedicineReminderScheduler.cancelAlarm = (int id) async {
        cancelled.add(id);
        if (id == 101) {
          throw StateError('platform failure');
        }
      };
      final medicine = _medicine(
        name: 'Med $interval',
        interval: interval,
        ids: List<int>.generate(expected + 2, (index) => 100 + index),
      );

      await MedicineReminderScheduler.cancelMedicine(medicine);

      expect(
        cancelled,
        List<int>.generate(expected, (index) => 100 + index),
        reason: 'interval $interval must cancel only its scheduled ids',
      );
    }
  });
}
