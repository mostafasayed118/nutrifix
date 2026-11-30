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
  });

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

  WorkoutScheduleEntry copyWith({
    int? id,
    DateTime? date,
    int? hour,
    int? minute,
    String? title,
    bool? done,
    int? caloriesKcal,
    int? durationMinutes,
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
    );
  }
}
