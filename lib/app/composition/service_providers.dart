import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/cache_helper.dart';
import '../../core/data/repositories/authentication_repository.dart';
import '../../core/data/repositories/profile_sync_service.dart';
import '../../core/data/repositories/user_profile_repository.dart';
import '../../core/services/river_ai_service.dart';

/// Application-level services.
///
/// Screens read them through `ref`; bootstrap code reads them from the root
/// container. Tests override the ones they need to fake.
final Provider<CacheHelper> cacheHelperProvider = Provider<CacheHelper>(
  (ref) => CacheHelper(),
  name: 'cacheHelper',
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
