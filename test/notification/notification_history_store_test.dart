import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/notification/notification_history_store.dart';

import '../support/temp_storage.dart';

NotificationResponse _tap({int? id, String? payload}) => NotificationResponse(
      id: id,
      payload: payload,
      notificationResponseType: NotificationResponseType.selectedNotification,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initIsolatedAppStorage('notification_history_store'));

  setUp(() async {
    await AppStorage().erase();
    NotificationHistoryStore.resetForTest();
  });
  tearDown(NotificationHistoryStore.resetForTest);

  test('records tap title/body/kind from a JSON payload', () async {
    final payload = jsonEncode({
      'kind': 'medicine',
      'title': 'Medicine reminder: Aspirin',
      'body': 'Take your pill',
      'scheduledFor': '2026-10-21T08:30:00.000',
    });

    LocalNotificationService.onTap(_tap(id: 42, payload: payload));
    await NotificationHistoryStore.flushPersist();

    final entry = NotificationHistoryStore.history.value.single;
    expect(entry.notificationId, 42);
    expect(entry.kind, 'medicine');
    expect(entry.title, 'Medicine reminder: Aspirin');
    expect(entry.body, 'Take your pill');
    expect(entry.scheduledFor, '2026-10-21T08:30:00.000');
  });

  test('a legacy plain payload stays unknown instead of inventing a title', () {
    LocalNotificationService.onTap(_tap(id: 7, payload: 'scheduled payload'));

    final entry = NotificationHistoryStore.history.value.single;
    expect(entry.kind, 'unknown');
    expect(entry.title, isNull);
  });

  test('the same keyed tap delivered twice records once', () {
    final payload = jsonEncode({'kind': 'medicine', 'title': 'Aspirin'});

    LocalNotificationService.onTap(_tap(id: 9, payload: payload));
    LocalNotificationService.onTap(_tap(id: 9, payload: payload));

    expect(NotificationHistoryStore.history.value, hasLength(1));
  });

  test('fromJson keeps legacy defaults and normalizes a numeric-string id', () {
    final entry = NotificationHistoryEntry.fromJson({
      'receivedAt': '2026-01-02T03:04:05.000',
      'notificationId': '7',
      'title': 'Old tap',
    });

    expect(entry.notificationId, 7);
    expect(entry.kind, 'unknown');
    expect(entry.source, 'tap');
    expect(entry.body, isNull);
  });

  test('fromJson rejects malformed payloads', () {
    expect(
      () => NotificationHistoryEntry.fromJson({}),
      throwsFormatException,
    );
    expect(
      () => NotificationHistoryEntry.fromJson({'receivedAt': 'not-a-date'}),
      throwsFormatException,
    );
    expect(
      () => NotificationHistoryEntry.fromJson({
        'receivedAt': '2026-01-02T03:04:05.000',
        'kind': 3,
      }),
      throwsFormatException,
    );
    expect(
      () => NotificationHistoryEntry.fromJson({
        'receivedAt': '2026-01-02T03:04:05.000',
        'title': <String>['x'],
      }),
      throwsFormatException,
    );
    expect(
      () => NotificationHistoryEntry.fromJson({
        'receivedAt': '2026-01-02T03:04:05.000',
        'notificationId': 'x',
      }),
      throwsFormatException,
    );
  });

  test('load keeps valid entries and drops malformed ones', () async {
    await AppStorage().write(NotificationHistoryStore.storageKey, [
      {'receivedAt': '2026-01-01T00:00:00.000', 'title': 'kept'},
      {'receivedAt': 'not-a-date', 'title': 'dropped'},
      {'title': 'missing date'},
    ]);

    await NotificationHistoryStore.load();

    expect(
      NotificationHistoryStore.history.value.map((entry) => entry.title),
      ['kept'],
    );
  });

  test('entries persist across a restart and load newest first', () async {
    LocalNotificationService.onTap(
      _tap(id: 1, payload: jsonEncode({'kind': 'medicine', 'title': 'First'})),
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    LocalNotificationService.onTap(
      _tap(
          id: 2,
          payload: jsonEncode({'kind': 'sleep_wake', 'title': 'Second'})),
    );
    await NotificationHistoryStore.flushPersist();

    NotificationHistoryStore.resetForTest();
    expect(NotificationHistoryStore.history.value, isEmpty);

    await NotificationHistoryStore.load();

    final titles =
        NotificationHistoryStore.history.value.map((e) => e.title).toList();
    expect(titles, <String>['Second', 'First']);
  });

  test('caps at 20, newest kept', () {
    for (var i = 0; i < 25; i++) {
      LocalNotificationService.onTap(_tap(id: i));
    }

    final ids = NotificationHistoryStore.history.value
        .map((e) => e.notificationId)
        .toList();
    expect(ids, hasLength(20));
    expect(ids.first, 24);
    expect(ids.last, 5);
  });

  test('clearMemory empties memory and queued persists cannot resurrect it',
      () async {
    LocalNotificationService.onTap(
      _tap(id: 3, payload: jsonEncode({'kind': 'basic', 'title': 'Hi'})),
    );
    NotificationHistoryStore.clearMemory();
    await NotificationHistoryStore.flushPersist();

    NotificationHistoryStore.resetForTest();
    await NotificationHistoryStore.load();

    expect(NotificationHistoryStore.history.value, isEmpty);
  });
}
