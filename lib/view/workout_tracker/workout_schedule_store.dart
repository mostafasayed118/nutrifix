import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

/// Singleton holder for the one [WorkoutScheduleRepository] instance.
///
/// The provider and every caller share [instance]; the class exposes no
/// behaviour of its own.
class WorkoutScheduleStore {
  const WorkoutScheduleStore._();

  /// The one repository shared by the provider and all callers.
  static final WorkoutScheduleRepository instance = WorkoutScheduleRepository();
}
