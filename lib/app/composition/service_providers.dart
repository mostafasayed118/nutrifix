import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/core/content/wger_client.dart';
import 'package:nutrifix/core/content/wger_repository.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/drift_local_store.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/river_calories/features/services/nutrition_ai_service.dart';

/// Application-level services.
///
/// Screens read them through `ref`; bootstrap code reads them from the root
/// container. Tests override the ones they need to fake.
///
/// The storage seam returns the [AppStorage] singleton, so callers that still
/// construct `AppStorage()` directly see the same instance.
final Provider<Storage> storageProvider = Provider<Storage>(
  (ref) => AppStorage(),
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
