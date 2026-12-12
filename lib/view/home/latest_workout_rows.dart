import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

/// One Home "latest workout" row: the schedule entry plus its decorative art.
class LatestWorkoutItem {
  const LatestWorkoutItem({required this.entry, required this.image});

  final WorkoutScheduleEntry entry;
  final String image;
}

/// Builds the Home "latest workout" rows from the real workout schedule.
///
/// The list is memoized on the schedule store revision so a plain Home
/// rebuild does not re-sort the whole schedule.
class LatestWorkoutRows {
  LatestWorkoutRows(this._schedule);

  final WorkoutScheduleRepository _schedule;

  int _revision = -1;
  List<LatestWorkoutItem> _cache = const <LatestWorkoutItem>[];

  /// Entries only carry calories and duration when a real value was stored,
  /// so missing metrics are rendered as a placeholder, never an invented
  /// number.
  List<LatestWorkoutItem> build() {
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
      return LatestWorkoutItem(
        entry: indexed.value,
        image: images[indexed.key % images.length],
      );
    }).toList();
    _revision = _schedule.revision;
    _cache = result;
    return result;
  }
}
