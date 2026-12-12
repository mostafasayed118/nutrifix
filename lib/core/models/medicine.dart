class Medicine {
  final List<dynamic>? notificationIDs;
  final String? medicineName;
  final int? dosage;
  final String? medicineType;
  final int? interval;
  final String? startTime;

  Medicine({
    this.notificationIDs,
    this.medicineName,
    this.dosage,
    this.medicineType,
    this.startTime,
    this.interval,
  });

  //geters (null-safe: a directly constructed Medicine may omit fields)
  String get getName => medicineName ?? '';
  int get getDosage => dosage ?? 0;
  String get getType => medicineType ?? 'None';
  int get getInterval => interval ?? 0;
  String get getStartTime => startTime ?? '';
  List<dynamic> get getIDs => notificationIDs ?? const <dynamic>[];

  Map<String, dynamic> toJson() {
    return {
      'ids': notificationIDs,
      'name': medicineName,
      'dosage': dosage,
      'type': medicineType,
      'interval': interval,
      'start': startTime,
    };
  }

  /// Parses a stored medicine.
  ///
  /// Throws a [FormatException] on wrong-typed values or when a field the
  /// widgets dereference (`name`, `type`, `interval`, `start`) is missing:
  /// the loading controller catches per entry, drops it, and re-persists the
  /// sanitized list. `dosage` and `ids` stay optional (the UI and the
  /// scheduler already treat them as such); numeric strings and doubles are
  /// coerced so older/hand-edited JSON still loads.
  factory Medicine.fromJson(Map<String, dynamic> parsedJson) {
    final ids = parsedJson['ids'];
    if (ids != null && ids is! List) {
      throw FormatException('Medicine.ids must be a list or null', parsedJson);
    }
    final name = parsedJson['name'];
    if (name is! String) {
      throw FormatException(
        'Medicine.name is required and must be a string',
        parsedJson,
      );
    }
    final type = parsedJson['type'];
    if (type is! String) {
      throw FormatException(
        'Medicine.type is required and must be a string',
        parsedJson,
      );
    }
    final start = parsedJson['start'];
    if (start is! String) {
      throw FormatException(
        'Medicine.start is required and must be a string',
        parsedJson,
      );
    }
    final interval =
        _requiredInt(parsedJson['interval'], 'interval', parsedJson);
    if (interval < 1 || interval > 24) {
      throw FormatException(
        'Medicine.interval must be between 1 and 24',
        parsedJson,
      );
    }
    // Production writes HHmm; older stored JSON may use HH:mm. Accept both
    // shapes (round-tripping either string unchanged) and validate ranges.
    final startMatch = RegExp(r'^(\d{2}):?(\d{2})$').firstMatch(start);
    if (startMatch == null) {
      throw FormatException(
        'Medicine.start must be a HHmm or HH:mm time',
        parsedJson,
      );
    }
    final startHour = int.parse(startMatch.group(1)!);
    final startMinute = int.parse(startMatch.group(2)!);
    if (startHour > 23 || startMinute > 59) {
      throw FormatException(
        'Medicine.start must be a valid time of day',
        parsedJson,
      );
    }
    return Medicine(
      notificationIDs: ids == null ? null : List<dynamic>.from(ids),
      medicineName: name,
      dosage: _intOrNull(parsedJson['dosage'], 'dosage', parsedJson),
      medicineType: type,
      interval: interval,
      startTime: start,
    );
  }

  static int? _intOrNull(
    Object? value,
    String key,
    Map<String, dynamic> parsedJson,
  ) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Medicine.$key must be an integer', parsedJson);
  }

  static int _requiredInt(
    Object? value,
    String key,
    Map<String, dynamic> parsedJson,
  ) {
    final parsed = _intOrNull(value, key, parsedJson);
    if (parsed == null) {
      throw FormatException('Medicine.$key is required', parsedJson);
    }
    return parsed;
  }
}
