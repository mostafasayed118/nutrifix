// P34 unified corrupted-container policy: discard the corrupted
// container, log it, and start empty. The next successful write then
// replaces the container with the clean shape. One test per store (the
// shared SnapshotEntryStore implementation covers its four facades).
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';
import 'package:nutrifix/notification/notification_history_store.dart';
import 'package:nutrifix/view/home/daily_target_store.dart';

import '../../support/temp_storage.dart';

SnapshotEntryStore<int> _ints() {
  return SnapshotEntryStore<int>(
    storageKey: 'corruptPolicyInts',
    storeName: 'CorruptPolicyTest',
    idOf: (entry) => entry,
    fromJson: (json) => json['id'] as int,
    toJson: (entry) => <String, dynamic>{'id': entry},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('corrupted_container_policy');
  });

  setUp(() async {
    DailyTargetStore.resetForTest();
    NotificationHistoryStore.resetForTest();
    await AppStorage().erase();
  });

  tearDown(() {
    DailyTargetStore.resetForTest();
    NotificationHistoryStore.resetForTest();
  });

  test('SnapshotEntryStore discards a corrupt container and starts empty',
      () async {
    AppStorage().writeInMemory('corruptPolicyInts', 'not-a-list');
    final store = _ints();

    await store.load();

    expect(store.entries, isEmpty);
    expect(store.nextId, 1);

    await store.add(4);

    expect(store.entries, <int>[4]);
    final persisted = AppStorage().read<List>('corruptPolicyInts');
    expect(
      persisted!.map((item) => (item as Map)['id']).toList(),
      <int>[4],
    );
  });

  test('SnapshotEntryStore keeps valid entries and drops corrupt items',
      () async {
    AppStorage().writeInMemory('corruptPolicyInts', <Object>[
      <String, dynamic>{'id': 2},
      'junk',
      <String, dynamic>{'name': 'missing id'},
      <String, dynamic>{'id': 5},
    ]);
    final store = _ints();

    await store.load();

    expect(store.entries, <int>[2, 5]);
    expect(store.nextId, 6);
  });

  test('ManualHealthStore discards a corrupt container and starts empty',
      () async {
    AppStorage().writeInMemory(ManualHealthStore.key, 'not-a-map');
    final store = ManualHealthStore();
    final date = DateTime(2026, 12, 10);

    expect(store.entryFor(date), isNull);

    await store.saveSteps(1200, date);

    expect(store.stepsFor(date), 1200);
    final persisted = AppStorage().read<Object?>(ManualHealthStore.key);
    expect(persisted, isA<Map>());
  });

  test('DailyTargetStore discards a corrupt container and starts empty',
      () async {
    AppStorage().writeInMemory(DailyTargetStore.storageKey, 'not-a-map');
    final date = DateTime(2026, 12, 10);

    await DailyTargetStore.load();

    expect(DailyTargetStore.targetFor(date), DailyTargetStore.defaultTarget);

    DailyTargetStore.setTarget(date, 5);
    // setTarget persists unawaited; give the write a turn to land.
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
      final persisted = AppStorage().read<Object?>(DailyTargetStore.storageKey);
      if (persisted is Map && persisted.isNotEmpty) {
        break;
      }
    }

    expect(DailyTargetStore.targetFor(date), 5);
    final persisted = AppStorage().read<Object?>(DailyTargetStore.storageKey);
    expect(persisted, isA<Map>());
  });

  test('NotificationHistoryStore discards a corrupt container', () async {
    AppStorage().writeInMemory(
      NotificationHistoryStore.storageKey,
      'not-a-list',
    );

    await NotificationHistoryStore.load();

    expect(NotificationHistoryStore.history.value, isEmpty);
  });
}
