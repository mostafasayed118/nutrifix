// Phase 5 contract: workout/meal plans sync to Firestore
// users/{uid}/plans under the same local-wins rule as the profile
// (W7): a non-empty local set always wins and is pushed; the remote
// set is adopted only when there is no local plan at all. Sync runs
// only when signed in and online, never throws, and never touches
// local data when it fails. Remote access is faked here (no Firebase,
// no network).
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/plan_sync_service.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/river_meal/features/models/meal_plan_model.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';

import '../../../support/fake_river.dart';
import '../../../support/temp_storage.dart';

Map<String, dynamic> _plan(String title) =>
    <String, dynamic>{'title': title, 'description': 'D-$title'};

class _Harness {
  String? uid = 'u1';
  bool online = true;
  PlansData local = (mealPlans: const [], workoutPlans: const []);
  Map<String, dynamic>? remote;
  Object? readError;
  Object? writeError;
  void Function()? duringRead;
  int writeCalls = 0;
  int persistCalls = 0;
  int mirrorCalls = 0;
  PlansData? persisted;
  PlansData? mirrored;

  late final PlanSyncService service = PlanSyncService(
    readRemote: (uid) async {
      duringRead?.call();
      final failure = readError;
      if (failure != null) {
        throw failure;
      }
      return remote;
    },
    writeRemote: (uid, doc) async {
      writeCalls++;
      final failure = writeError;
      if (failure != null) {
        throw failure;
      }
      remote = doc;
    },
    readLocal: () async => local,
    persistLocal: (data) async {
      persistCalls++;
      persisted = data;
      local = data;
    },
    mirrorLocal: (data) async {
      mirrorCalls++;
      mirrored = data;
    },
    currentUid: () => uid,
    isOnline: () async => online,
  );
}

class _CountingPlanSyncService extends PlanSyncService {
  _CountingPlanSyncService(AppDatabase database)
      : super(
          readRemote: (_) async => null,
          writeRemote: (_, __) async {},
          readLocal: () async => (
            mealPlans: const <Map<String, dynamic>>[],
            workoutPlans: const <Map<String, dynamic>>[],
          ),
          persistLocal: (_) async {},
          mirrorLocal: (_) async {},
          currentUid: () => null,
        );

  int syncCalls = 0;

  @override
  Future<PlanSyncResult> syncPlans() async {
    syncCalls++;
    return const PlanSyncResult(
      outcome: PlanSyncOutcome.noSignedInUser,
      reason: 'counting fake',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Harness harness;

  setUp(() {
    harness = _Harness();
  });

  test('no signed-in user: nothing is read, written, or changed', () async {
    harness.uid = null;
    harness.local = (mealPlans: [_plan('Mine')], workoutPlans: const []);

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.noSignedInUser);
    expect(harness.writeCalls, 0);
    expect(harness.persistCalls, 0);
    expect(harness.local.mealPlans, hasLength(1));
  });

  test('offline: sync is skipped and local data is untouched', () async {
    harness.online = false;
    harness.remote = <String, dynamic>{
      'mealPlans': [_plan('Remote')],
      'workoutPlans': const [],
    };

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.offline);
    expect(harness.writeCalls, 0);
    expect(harness.persistCalls, 0);
    expect(harness.local.mealPlans, isEmpty);
  });

  test('empty local adopts the remote plans without writing back', () async {
    harness.remote = <String, dynamic>{
      'mealPlans': [_plan('RemoteMeal')],
      'workoutPlans': [_plan('RemoteWorkout')],
    };

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.adoptedRemote);
    expect(harness.writeCalls, 0);
    expect(harness.persisted?.mealPlans.single['title'], 'RemoteMeal');
    expect(harness.persisted?.workoutPlans.single['title'], 'RemoteWorkout');
  });

  test('existing local plans win and are pushed over the remote copy',
      () async {
    harness.local = (mealPlans: [_plan('Mine')], workoutPlans: const []);
    harness.remote = <String, dynamic>{
      'mealPlans': [_plan('Remote')],
      'workoutPlans': const [],
    };

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.localPushed);
    expect(harness.writeCalls, 1);
    expect(
      (harness.remote!['mealPlans'] as List).single['title'],
      'Mine',
    );
    // The local set is mirrored to Drift, never replaced by the remote.
    expect(harness.persistCalls, 0);
    expect(harness.mirrorCalls, 1);
    expect(harness.mirrored?.mealPlans.single['title'], 'Mine');
  });

  test('empty local and no remote: nothing happens', () async {
    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.noRemotePlans);
    expect(harness.writeCalls, 0);
    expect(harness.persistCalls, 0);
  });

  test('a remote failure keeps local data and never throws', () async {
    harness.local = (mealPlans: [_plan('Mine')], workoutPlans: const []);
    harness.readError = Exception('boom');

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.failed);
    expect(harness.persistCalls, 0);
    expect(harness.local.mealPlans.single['title'], 'Mine');
  });

  test('a write failure keeps local data and never throws', () async {
    harness.local = (mealPlans: [_plan('Mine')], workoutPlans: const []);
    harness.writeError = Exception('boom');

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.failed);
    expect(harness.persistCalls, 0);
    expect(harness.local.mealPlans.single['title'], 'Mine');
  });

  test('an account switch during the fetch discards the result', () async {
    harness.remote = <String, dynamic>{
      'mealPlans': [_plan('OtherAccount')],
      'workoutPlans': const [],
    };
    harness.duringRead = () => harness.uid = 'someone-else';

    final result = await harness.service.syncPlans();

    expect(result.outcome, PlanSyncOutcome.staleIgnored);
    expect(harness.persistCalls, 0);
    expect(harness.writeCalls, 0);
  });

  test('saving a meal plan triggers a background plan sync', () async {
    await initIsolatedAppStorage('plan_sync_hook');
    await AppStorage().erase();
    final counting = _CountingPlanSyncService(
      AppDatabase(NativeDatabase.memory()),
    );
    final container = ProviderContainer(
      overrides: [
        riverAiServiceProvider.overrideWithValue(riverReturning('x')),
        planSyncServiceProvider.overrideWithValue(counting),
      ],
    );
    addTearDown(container.dispose);

    final viewModel = container.read(mealPlanProvider.notifier);
    viewModel.setMealPlan(
      MealPlan(title: 'Cut', subtitle: 'Week 1', description: 'Day 1'),
    );

    expect(await viewModel.saveMealPlan(), isTrue);
    // The hook fires unawaited; give the microtask queue a turn.
    await Future<void>.delayed(Duration.zero);
    expect(counting.syncCalls, 1);
  });
}
