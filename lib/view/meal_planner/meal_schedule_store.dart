import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';

/// Singleton holder for the one [MealScheduleRepository] instance.
///
/// The provider and every caller share [instance]; the class exposes no
/// behaviour of its own.
class MealScheduleStore {
  const MealScheduleStore._();

  /// The one repository shared by the provider and all callers.
  static final MealScheduleRepository instance = MealScheduleRepository();
}
