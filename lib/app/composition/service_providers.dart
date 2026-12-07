import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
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
