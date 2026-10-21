import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance; // sl =>> service locator

void initServiceLoactor() {
  sl.registerLazySingleton(() => CacheHelper());
}
