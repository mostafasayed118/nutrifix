int? _macroValue(Object? raw) => raw is num ? raw.toInt() : null;

class MealScheduleEntry {
  MealScheduleEntry({
    required this.id,
    required this.date,
    required this.mealType,
    required this.foodName,
    this.calories = 0,
    this.done = false,
    this.imagePath,
    this.proteinGrams,
    this.carbsGrams,
    this.fatsGrams,
    this.description,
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

  /// Catalog image captured when the meal was added, when the catalog food
  /// had one. Null for manually entered foods and older entries.
  final String? imagePath;

  /// Macros in grams, when the source food provided them. Null = unknown.
  final int? proteinGrams;
  final int? carbsGrams;
  final int? fatsGrams;

  final String? description;

  MealScheduleEntry copyWith({
    int? id,
    DateTime? date,
    String? mealType,
    String? foodName,
    int? calories,
    bool? done,
    String? imagePath,
    int? proteinGrams,
    int? carbsGrams,
    int? fatsGrams,
    String? description,
  }) {
    return MealScheduleEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      foodName: foodName ?? this.foodName,
      calories: calories ?? this.calories,
      done: done ?? this.done,
      imagePath: imagePath ?? this.imagePath,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatsGrams: fatsGrams ?? this.fatsGrams,
      description: description ?? this.description,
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
      // Omitted when absent so entries written before these fields existed
      // keep their original JSON shape.
      if (imagePath != null) 'imagePath': imagePath,
      if (proteinGrams != null) 'proteinGrams': proteinGrams,
      if (carbsGrams != null) 'carbsGrams': carbsGrams,
      if (fatsGrams != null) 'fatsGrams': fatsGrams,
      if (description != null) 'description': description,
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
      imagePath: json['imagePath']?.toString(),
      // Lenient: a non-numeric macro (corrupt/tampered storage) loads as
      // unknown instead of failing the whole entry.
      proteinGrams: _macroValue(json['proteinGrams']),
      carbsGrams: _macroValue(json['carbsGrams']),
      fatsGrams: _macroValue(json['fatsGrams']),
      description: json['description']?.toString(),
    );
  }
}
