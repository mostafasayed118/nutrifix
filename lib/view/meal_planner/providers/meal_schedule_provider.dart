import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';

/// The single meal schedule repository, shared with the static façade.
///
/// The provider returns [MealScheduleStore.instance] instead of building
/// its own repository so feature widgets and façade callers never see
/// divergent state.
final Provider<MealScheduleRepository> mealScheduleProvider =
    Provider<MealScheduleRepository>(
  (ref) => MealScheduleStore.instance,
  name: 'mealSchedule',
);
