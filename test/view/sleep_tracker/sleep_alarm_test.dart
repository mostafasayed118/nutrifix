import 'package:fitness_workout_app_1/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('sleep_alarm_store');
  });

  setUp(() async {
    SleepAlarmStore.resetForTest();
    await GetStorage().erase();
  });
  tearDown(SleepAlarmStore.resetForTest);

  group('SleepAlarmStore', () {
    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await GetStorage().write(SleepAlarmStore.storageKey, <Object>[
        <String, Object>{'id': 'broken'},
        <String, Object>{
          'id': 2,
          'bedHour': 21,
          'bedMinute': 0,
          'wakeHour': 6,
          'wakeMinute': 0,
          'days': <int>[1],
          'enabled': true,
        },
      ]);

      await SleepAlarmStore.load();

      expect(SleepAlarmStore.alarms.map((alarm) => alarm.id), <int>[2]);
      expect(SleepAlarmStore.nextId, 3);
    });
  });

  group('SleepAlarm', () {
    test('toJson/fromJson round-trips every field', () {
      final alarm = SleepAlarm(
        id: 3,
        bedHour: 21,
        bedMinute: 30,
        wakeHour: 5,
        wakeMinute: 10,
        days: const [1, 3, 5],
        enabled: false,
      );

      final parsed = SleepAlarm.fromJson(alarm.toJson());

      expect(parsed.id, 3);
      expect(parsed.bedHour, 21);
      expect(parsed.bedMinute, 30);
      expect(parsed.wakeHour, 5);
      expect(parsed.wakeMinute, 10);
      expect(parsed.days, [1, 3, 5]);
      expect(parsed.enabled, isFalse);
    });

    test('days defaults to empty and an empty list means every day', () {
      final alarm = SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
      );

      expect(alarm.days, isEmpty);
      expect(alarm.daysLabel, 'Every day');
      expect(SleepAlarm.fromJson(alarm.toJson()).days, isEmpty);
      expect(
        SleepAlarm.fromJson({
          'id': 2,
          'bedHour': 1,
          'bedMinute': 2,
          'wakeHour': 3,
          'wakeMinute': 4,
        }).days,
        isEmpty,
      );
    });

    test('copyWith changes only the requested fields', () {
      final alarm = SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
        days: const [1, 2],
      );

      final disabled = alarm.copyWith(enabled: false);

      expect(disabled.enabled, isFalse);
      expect(disabled.id, 1);
      expect(disabled.bedHour, 22);
      expect(disabled.days, [1, 2]);
    });
  });

  group('SleepAlarmStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await SleepAlarmStore.load();
      expect(SleepAlarmStore.nextId, 1);

      await SleepAlarmStore.add(
        SleepAlarm(
          id: SleepAlarmStore.nextId,
          bedHour: 22,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
        ),
      );
      expect(SleepAlarmStore.nextId, 2);

      await SleepAlarmStore.add(
        SleepAlarm(
          id: 10,
          bedHour: 22,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
        ),
      );
      expect(SleepAlarmStore.nextId, 11);
    });

    test('add, update and remove keep the in-memory list in sync', () async {
      await SleepAlarmStore.load();
      final alarm = SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
      );

      await SleepAlarmStore.add(alarm);
      expect(SleepAlarmStore.alarms.single.id, 1);

      await SleepAlarmStore.update(alarm.copyWith(enabled: false));
      expect(SleepAlarmStore.alarms.single.enabled, isFalse);

      await SleepAlarmStore.remove(1);
      expect(SleepAlarmStore.alarms, isEmpty);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await SleepAlarmStore.load();
      await SleepAlarmStore.add(
        SleepAlarm(
          id: 1,
          bedHour: 22,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
        ),
      );

      SleepAlarmStore.writeOverride = (key, value) async {
        // Mirrors `GetStorage.write`: the container map is filled before the
        // flush can fail.
        GetStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored = GetStorage().read<List>(SleepAlarmStore.storageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['bedHour'], 22);
      }

      await expectLater(
        SleepAlarmStore.add(
          SleepAlarm(
            id: 2,
            bedHour: 21,
            bedMinute: 30,
            wakeHour: 5,
            wakeMinute: 10,
          ),
        ),
        throwsStateError,
      );
      expect(SleepAlarmStore.alarms.map((alarm) => alarm.id), <int>[1]);
      expect(SleepAlarmStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        SleepAlarmStore.update(
          SleepAlarm(
            id: 1,
            bedHour: 22,
            bedMinute: 0,
            wakeHour: 6,
            wakeMinute: 0,
            enabled: false,
          ),
        ),
        throwsStateError,
      );
      expect(SleepAlarmStore.alarms.single.enabled, isTrue);
      expect(SleepAlarmStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        SleepAlarmStore.remove(1),
        throwsStateError,
      );
      expect(SleepAlarmStore.alarms.map((alarm) => alarm.id), <int>[1]);
      expect(SleepAlarmStore.nextId, 2);
      expectSeededStorage();
    });
  });
}
