import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';

/// Typed data for one workout summary/detail screen.
///
/// Replaces the untyped `Map` the workout rows and the detail view used to
/// pass around: missing fields used to render the literal text `null`, and
/// non-text dynamic values could throw when handed to a `Text` widget. Every
/// field here has a safe empty/null default, so a partially known workout
/// renders gracefully instead of showing `null` or throwing.
class WorkoutDetailData {
  const WorkoutDetailData({
    this.id,
    this.image = '',
    this.title = '',
    this.exercisesLabel = '',
    this.time = '',
    this.schedule = '',
    this.durationMinutes,
    this.calories,
    this.exercises = const <WorkoutExerciseEntry>[],
    this.equipment = const <String>[],
    this.difficulty = '',
  });

  final int? id;
  final String image;
  final String title;

  /// The exercises-count label (`exercises` map key), e.g. `11 Exercises`.
  final String exercisesLabel;
  final String time;
  final String schedule;
  final int? durationMinutes;
  final int? calories;
  final List<WorkoutExerciseEntry> exercises;
  final List<String> equipment;
  final String difficulty;

  /// Parses a legacy detail map (the shape the trackers used to hand
  /// between screens) into the typed model, keeping the old lenient
  /// behavior: unknown or wrong-typed values become empty/null instead of
  /// throwing.
  factory WorkoutDetailData.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final rawDuration = map['duration'];
    final rawCalories = map['calories'];
    final rawExercises = map['exerciseList'];
    final rawEquipment = map['equipment'];
    return WorkoutDetailData(
      id: rawId is num ? rawId.toInt() : null,
      image: map['image']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      exercisesLabel: map['exercises']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      schedule: map['schedule']?.toString() ?? '',
      durationMinutes: rawDuration is num ? rawDuration.toInt() : null,
      calories: rawCalories is num ? rawCalories.toInt() : null,
      exercises: rawExercises is List
          ? <WorkoutExerciseEntry>[
              for (final item in rawExercises)
                if (item is Map)
                  WorkoutExerciseEntry.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
            ]
          : const <WorkoutExerciseEntry>[],
      equipment: rawEquipment is List
          ? rawEquipment
              .map((item) => item.toString())
              .where((item) => item.trim().isNotEmpty)
              .toList()
          : const <String>[],
      difficulty: map['difficulty']?.toString().trim() ?? '',
    );
  }
}

/// Typed data for one upcoming-workout row (`image`, `title`, `time`).
class UpcomingWorkoutData {
  const UpcomingWorkoutData({
    this.image = '',
    this.title = '',
    this.time = '',
  });

  final String image;
  final String title;
  final String time;

  factory UpcomingWorkoutData.fromMap(Map<String, dynamic> map) {
    return UpcomingWorkoutData(
      image: map['image']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
    );
  }
}
