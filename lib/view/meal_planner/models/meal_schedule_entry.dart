class MealScheduleEntry {
  MealScheduleEntry({
    required this.id,
    required this.date,
    required this.mealType,
    required this.foodName,
    this.calories = 0,
    this.done = false,
  });

  static const List<String> mealTypes = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  final int id;
  final DateTime date;
  final String mealType;
  final String foodName;
  final int calories;
  final bool done;

  MealScheduleEntry copyWith({
    int? id,
    DateTime? date,
    String? mealType,
    String? foodName,
    int? calories,
    bool? done,
  }) {
    return MealScheduleEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      foodName: foodName ?? this.foodName,
      calories: calories ?? this.calories,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mealType': mealType,
      'foodName': foodName,
      'calories': calories,
      'done': done,
    };
  }

  factory MealScheduleEntry.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    return MealScheduleEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: rawDate is String
          ? DateTime.tryParse(rawDate) ?? DateTime.fromMillisecondsSinceEpoch(0)
          : DateTime.fromMillisecondsSinceEpoch(0),
      mealType: json['mealType']?.toString() ?? '',
      foodName: json['foodName']?.toString() ?? '',
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      done: json['done'] as bool? ?? false,
    );
  }
}
