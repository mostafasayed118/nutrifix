/// One exercise inside a scheduled workout, with the display detail the
/// detail screen renders (e.g. `20x` reps or `05:00` minutes).
class WorkoutExerciseEntry {
  const WorkoutExerciseEntry({required this.name, this.detail = ''});

  final String name;
  final String detail;

  Map<String, dynamic> toJson() => {'name': name, 'detail': detail};

  factory WorkoutExerciseEntry.fromJson(Map<String, dynamic> json) {
    return WorkoutExerciseEntry(
      name: json['name']?.toString() ?? '',
      detail: json['detail']?.toString() ?? '',
    );
  }
}

/// Parses a stored exercises value leniently: anything that is not a list of
/// maps becomes an empty list instead of failing the whole entry load.
List<WorkoutExerciseEntry> _parseExercises(Object? raw) {
  if (raw is! List) {
    return const <WorkoutExerciseEntry>[];
  }
  return <WorkoutExerciseEntry>[
    for (final item in raw)
      if (item is Map)
        WorkoutExerciseEntry.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<String> _parseStringList(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[for (final item in raw) item.toString()];
}

class WorkoutScheduleEntry {
  WorkoutScheduleEntry({
    required this.id,
    required this.date,
    required this.hour,
    required this.minute,
    required this.title,
    this.done = false,
    this.caloriesKcal,
    this.durationMinutes,
    List<WorkoutExerciseEntry>? exercises,
    List<String>? equipment,
    this.difficulty,
  })  : exercises =
            List<WorkoutExerciseEntry>.unmodifiable(exercises ?? const []),
        equipment = List<String>.unmodifiable(equipment ?? const []);

  final int id;
  final DateTime date;
  final int hour;
  final int minute;
  final String title;
  final bool done;

  /// Calories burned by the completed session, when a real value exists.
  final int? caloriesKcal;

  /// Length of the completed session in minutes, when it was measured.
  final int? durationMinutes;

  /// The workout's exercises when the creating flow recorded them. Empty for
  /// entries created by flows that only capture title/date/time; detail
  /// screens must render nothing instead of inventing exercises then.
  final List<WorkoutExerciseEntry> exercises;

  /// Equipment the workout needs, when recorded. Empty means unknown.
  final List<String> equipment;

  /// Difficulty label (e.g. `Beginner`) when recorded, else null.
  final String? difficulty;

  WorkoutScheduleEntry copyWith({
    int? id,
    DateTime? date,
    int? hour,
    int? minute,
    String? title,
    bool? done,
    int? caloriesKcal,
    int? durationMinutes,
    List<WorkoutExerciseEntry>? exercises,
    List<String>? equipment,
    String? difficulty,
  }) {
    return WorkoutScheduleEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      title: title ?? this.title,
      done: done ?? this.done,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      exercises: exercises ?? this.exercises,
      equipment: equipment ?? this.equipment,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'hour': hour,
      'minute': minute,
      'title': title,
      'done': done,
      // Omitted when absent so entries written before these fields existed
      // keep their original JSON shape.
      if (caloriesKcal != null) 'caloriesKcal': caloriesKcal,
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
      if (exercises.isNotEmpty)
        'exercises': exercises.map((e) => e.toJson()).toList(),
      if (equipment.isNotEmpty) 'equipment': equipment,
      if (difficulty != null) 'difficulty': difficulty,
    };
  }

  factory WorkoutScheduleEntry.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    return WorkoutScheduleEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: rawDate is String
          ? DateTime.tryParse(rawDate) ?? DateTime.fromMillisecondsSinceEpoch(0)
          : DateTime.fromMillisecondsSinceEpoch(0),
      hour: (json['hour'] as num?)?.toInt() ?? 0,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      done: json['done'] as bool? ?? false,
      // Entries stored before W6 have no metric fields; they load as null.
      caloriesKcal: (json['caloriesKcal'] as num?)?.toInt(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      exercises: _parseExercises(json['exercises']),
      equipment: _parseStringList(json['equipment']),
      difficulty: json['difficulty']?.toString(),
    );
  }
}
