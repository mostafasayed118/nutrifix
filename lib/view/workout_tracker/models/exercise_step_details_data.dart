import 'package:nutrifix/widget/step_detail_row.dart';

/// Typed data for the exercise step-details screen.
///
/// Replaces the untyped `Map` the detail view used to hand over: every
/// field has a safe empty default, so a partially known exercise renders
/// gracefully instead of showing the literal text `null`.
class WorkoutStepDetailsData {
  const WorkoutStepDetailsData({
    this.title = '',
    this.value = '',
    this.description = '',
    this.image = '',
    this.steps = const <ExerciseStep>[],
  });

  final String title;
  final String value;
  final String description;
  final String image;
  final List<ExerciseStep> steps;

  /// Parses a legacy exercise map into the typed model, keeping the old
  /// lenient step parsing: non-list `steps` become empty, and each step map
  /// keeps the numbering of its raw list position.
  factory WorkoutStepDetailsData.fromMap(Map<String, dynamic> map) {
    final rawSteps = map['steps'];
    final steps = <ExerciseStep>[];
    if (rawSteps is List) {
      for (var i = 0; i < rawSteps.length; i++) {
        final raw = rawSteps[i];
        if (raw is Map) {
          steps.add(
            ExerciseStep(
              number: (i + 1).toString().padLeft(2, '0'),
              title: raw['title']?.toString() ?? '',
              detail: raw['detail']?.toString() ?? '',
            ),
          );
        }
      }
    }
    return WorkoutStepDetailsData(
      title: map['title']?.toString() ?? '',
      value: map['value']?.toString() ?? '',
      description: map['description']?.toString().trim() ?? '',
      image: map['image']?.toString().trim() ?? '',
      steps: steps,
    );
  }
}
