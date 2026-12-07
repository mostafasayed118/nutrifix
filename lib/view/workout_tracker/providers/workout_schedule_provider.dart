import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

/// The single workout schedule repository, shared with the static façade.
///
/// The provider returns [WorkoutScheduleStore.instance] instead of building
/// its own repository so feature widgets and façade callers never see
/// divergent state.
final Provider<WorkoutScheduleRepository> workoutScheduleProvider =
    Provider<WorkoutScheduleRepository>(
  (ref) => WorkoutScheduleStore.instance,
  name: 'workoutSchedule',
);
