import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

/// Aggregated view of the workout schedule used by the dashboard charts.
///
/// The charts plot how many workouts were *completed* per bucket. The
/// `done` flag on a schedule entry is only set when a workout is finished
/// from the schedule screen, so a window where nothing was ever marked done
/// means completion tracking is not in use yet. In that case the trend falls
/// back to the number of *scheduled* entries per bucket, which is what
/// [usesCompletion] reports.
class WorkoutTrend {
  const WorkoutTrend({
    required this.labels,
    required this.values,
    required this.bucketStarts,
    required this.usesCompletion,
  });

  /// Human readable label of every bucket (weekday name, week start date...).
  final List<String> labels;

  /// Amount of workouts per bucket.
  final List<int> values;

  /// First day covered by every bucket.
  final List<DateTime> bucketStarts;

  /// True when at least one workout inside the window was marked done.
  final bool usesCompletion;

  int get maxValue {
    var highest = 0;
    for (final value in values) {
      if (value > highest) {
        highest = value;
      }
    }
    return highest;
  }

  int get total {
    var sum = 0;
    for (final value in values) {
      sum += value;
    }
    return sum;
  }
}

int _dayIndex(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Builds a trend of [bucketCount] buckets, each one spanning [daysPerBucket]
/// days. The window always ends with today, so the most recent bucket is the
/// one that contains the current day.
WorkoutTrend buildWorkoutTrend({
  required int bucketCount,
  required int daysPerBucket,
  required String Function(DateTime bucketStart) labelBuilder,
  DateTime? now,
  WorkoutScheduleRepository? schedule,
}) {
  final repository = schedule ?? WorkoutScheduleStore.instance;
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final totalDays = bucketCount * daysPerBucket;
  // Civil days, not 24-hour steps: a daylight-saving day is 23 or 25 hours,
  // so `subtract(Duration(days:))` would slide the window by an hour and drift
  // the bucket starts off midnight (01:00) across the 25-hour day.
  final firstDay = DateTime(today.year, today.month, today.day - totalDays + 1);
  final firstIndex = _dayIndex(firstDay);

  final scheduled = List<int>.filled(bucketCount, 0);
  final completed = List<int>.filled(bucketCount, 0);
  var hasCompletion = false;

  for (final entry in repository.entries) {
    final offset = _dayIndex(entry.date) - firstIndex;
    if (offset < 0 || offset >= totalDays) {
      continue;
    }
    final bucket = offset ~/ daysPerBucket;
    scheduled[bucket]++;
    if (entry.done) {
      completed[bucket]++;
      hasCompletion = true;
    }
  }

  final bucketStarts = List<DateTime>.generate(
    bucketCount,
    (index) => DateTime(
      firstDay.year,
      firstDay.month,
      firstDay.day + index * daysPerBucket,
    ),
  );

  return WorkoutTrend(
    labels: bucketStarts.map(labelBuilder).toList(),
    values: hasCompletion ? completed : scheduled,
    bucketStarts: bucketStarts,
    usesCompletion: hasCompletion,
  );
}
