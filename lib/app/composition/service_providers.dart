import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/core/content/food_client.dart';
import 'package:nutrifix/core/content/food_config.dart';
import 'package:nutrifix/core/content/food_repository.dart';
import 'package:nutrifix/core/content/wger_client.dart';
import 'package:nutrifix/core/content/wger_repository.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/plan_sync_service.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/drift_local_store.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/river_calories/features/services/nutrition_ai_service.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';

/// Application-level services.
///
/// Screens read them through `ref`; bootstrap code reads them from the root
/// container. Tests override the ones they need to fake.
///
/// The storage seam returns the Drift-backed [DriftStorage] singleton
/// (Part A read-switch): migrated stores run on Drift, everything else
/// delegates to the [AppStorage] legacy store unchanged.
final Provider<Storage> storageProvider = Provider<Storage>(
  (ref) => DriftStorage.forApp(),
  name: 'storage',
);

/// The local SQLite database (Phase 2, Drift). Opened lazily on first
/// query; tests override it with an in-memory database.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (ref) => AppDatabase.forApp(),
  name: 'appDatabase',
);

/// The Drift-backed [LocalStore]: the Phase 2 store contract carrying
/// the P30/P31/P34 semantics proven on AppStorage in Phase 1.
final Provider<LocalStore> localStoreProvider = Provider<LocalStore>(
  (ref) => DriftLocalStore(ref.watch(appDatabaseProvider)),
  name: 'localStore',
);

/// The offline-first WGER exercise repository (Phase 3). Tests override
/// it with a repository backed by a fake fetch and an in-memory Drift
/// database, so no test touches the network.
final Provider<WgerRepository> wgerRepositoryProvider =
    Provider<WgerRepository>(
  (ref) => WgerRepository(
    database: ref.watch(appDatabaseProvider),
    fetchJson: dioFetchJson,
  ),
  name: 'wgerRepository',
);

/// The offline-first food repository (Phase 4): Open Food Facts direct,
/// USDA only through the owner's proxy Worker (`kUsdaProxyBaseUrl`, empty
/// until the owner deploys it). Tests override it with a repository backed
/// by a fake fetch and an in-memory Drift database.
final Provider<FoodRepository> foodRepositoryProvider =
    Provider<FoodRepository>(
  (ref) => FoodRepository(
    database: ref.watch(appDatabaseProvider),
    offClient: OffClient(fetchJson: dioFetchFoodJson),
    usdaClient: const UsdaProxyClient(
      fetchJson: dioFetchFoodJson,
      baseUrl: kUsdaProxyBaseUrl,
    ),
  ),
  name: 'foodRepository',
);

final Provider<AuthenticationRepository> authenticationRepositoryProvider =
    Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepository(),
  name: 'authenticationRepository',
);

final Provider<UserProfileRepository> userProfileRepositoryProvider =
    Provider<UserProfileRepository>(
  (ref) => UserProfileRepository(),
  name: 'userProfileRepository',
);

final Provider<ProfileSyncService> profileSyncServiceProvider =
    Provider<ProfileSyncService>(
  (ref) => ProfileSyncService(
    repository: ref.watch(userProfileRepositoryProvider),
  ),
  name: 'profileSyncService',
);

/// Mirrors one plan set into the Drift `userEntries` table under its
/// AppStorage key (zero-padded entry keys keep the list order), so the
/// Phase 2 migration snapshot never goes stale once plans sync.
Future<void> _mirrorPlans(
  LocalStore store,
  String storageKey,
  List<Map<String, dynamic>> plans,
) async {
  await store.clearStore(storageKey);
  for (var i = 0; i < plans.length; i++) {
    await store.addEntry(
      storageKey,
      (i + 1).toString().padLeft(8, '0'),
      jsonEncode(plans[i]),
    );
  }
}

/// The plan sync service (Phase 5): local AppStorage plan stores are
/// read at apply time, adoption replaces them through the same
/// generation-guarded store instances the view models use, and every
/// successful sync mirrors the sets into Drift. Remote access defaults
/// to Firestore `users/{uid}/plans/current`.
final Provider<PlanSyncService> planSyncServiceProvider =
    Provider<PlanSyncService>(
  (ref) {
    final mealStore = ref.watch(mealSavedPlanStoreProvider);
    final workoutStore = ref.watch(workoutSavedPlanStoreProvider);
    final localStore = ref.watch(localStoreProvider);

    Future<void> mirror(PlansData data) async {
      await _mirrorPlans(
        localStore,
        MealPlanViewModel.storageKey,
        data.mealPlans,
      );
      await _mirrorPlans(
        localStore,
        WorkoutPlanViewModel.storageKey,
        data.workoutPlans,
      );
    }

    return PlanSyncService(
      repository: ref.watch(userProfileRepositoryProvider),
      readLocal: () async => (
        mealPlans: mealStore.read(),
        workoutPlans: workoutStore.read(),
      ),
      persistLocal: (data) async {
        await mealStore.replaceAll(data.mealPlans);
        await workoutStore.replaceAll(data.workoutPlans);
        await mirror(data);
      },
      mirrorLocal: mirror,
    );
  },
  name: 'planSyncService',
);

final Provider<RiverAiService> riverAiServiceProvider =
    Provider<RiverAiService>(
  (ref) => RiverAiService(),
  name: 'riverAiService',
);

final Provider<NutritionAiService> nutritionAiServiceProvider =
    Provider<NutritionAiService>(
  (ref) => NutritionAiService(ref.watch(riverAiServiceProvider)),
  name: 'nutritionAiService',
);
