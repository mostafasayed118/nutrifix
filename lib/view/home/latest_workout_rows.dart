import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

/// Builds the Home "latest workout" rows from the real workout schedule.
///
/// The list is memoized on the schedule store revision so a plain Home
/// rebuild does not re-sort the whole schedule.
class LatestWorkoutRows {
  LatestWorkoutRows(this._schedule);

  final WorkoutScheduleRepository _schedule;

  int _revision = -1;
  List<Map<String, dynamic>> _cache = const <Map<String, dynamic>>[];

  /// Entries only carry calories and duration when a real value was stored,
  /// so missing metrics are rendered as a placeholder, never an invented
  /// number.
  List<Map<String, dynamic>> build() {
    if (_revision == _schedule.revision) {
      return _cache;
    }
    final entries = _schedule.entries.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    const images = [
      "assets/images/Workout_1.png",
      "assets/images/Workout_2.png",
      "assets/images/Workout_3.png",
    ];
    final result = entries.take(3).toList().asMap().entries.map((indexed) {
      final entry = indexed.value;
      return <String, dynamic>{
        "name": entry.title,
        "image": images[indexed.key % images.length],
        "kcal": entry.caloriesKcal?.toString() ?? "--",
        "time": entry.durationMinutes?.toString() ?? "--",
        "progress": entry.done ? 1.0 : 0.0,
        "entry": entry,
      };
    }).toList();
    _revision = _schedule.revision;
    _cache = result;
    return result;
  }
}
