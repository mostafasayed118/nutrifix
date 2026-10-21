class WorkoutScheduleEntry {
  WorkoutScheduleEntry({
    required this.id,
    required this.date,
    required this.hour,
    required this.minute,
    required this.title,
    this.done = false,
  });

  final int id;
  final DateTime date;
  final int hour;
  final int minute;
  final String title;
  final bool done;

  WorkoutScheduleEntry copyWith({
    int? id,
    DateTime? date,
    int? hour,
    int? minute,
    String? title,
    bool? done,
  }) {
    return WorkoutScheduleEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      title: title ?? this.title,
      done: done ?? this.done,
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
    );
  }
}
