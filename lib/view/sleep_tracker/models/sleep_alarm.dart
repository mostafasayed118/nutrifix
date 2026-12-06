const List<String> _weekdayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String formatAlarmTime(int hour, int minute) {
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final paddedHour = hour12.toString().padLeft(2, '0');
  final paddedMinute = minute.toString().padLeft(2, '0');
  return '$paddedHour:$paddedMinute $period';
}

String formatSleepDays(Iterable<int> days) {
  final selected = days.where((day) => day >= 1 && day <= 7).toSet();
  if (selected.isEmpty || selected.length == 7) {
    return 'Every day';
  }
  final sorted = selected.toList()..sort();
  return sorted.map((day) => _weekdayNames[day - 1]).join(', ');
}

class SleepAlarm {
  SleepAlarm({
    required this.id,
    required this.bedHour,
    required this.bedMinute,
    required this.wakeHour,
    required this.wakeMinute,
    List<int>? days,
    this.enabled = true,
    this.vibrate = true,
  }) : days = List<int>.unmodifiable(days ?? const <int>[]);

  final int id;
  final int bedHour;
  final int bedMinute;
  final int wakeHour;
  final int wakeMinute;
  final List<int> days;
  final bool enabled;

  /// Whether the alarm notifications vibrate. Defaults to `true` so alarms
  /// stored before this field existed keep the platform's previous
  /// (vibrating) behaviour.
  final bool vibrate;

  String get bedTimeLabel => formatAlarmTime(bedHour, bedMinute);

  String get wakeTimeLabel => formatAlarmTime(wakeHour, wakeMinute);

  String get daysLabel => formatSleepDays(days);

  int get durationMinutes {
    final bed = bedHour * 60 + bedMinute;
    final wake = wakeHour * 60 + wakeMinute;
    if (wake > bed) {
      return wake - bed;
    }
    return 1440 - bed + wake;
  }

  String get durationLabel =>
      '${durationMinutes ~/ 60} hours | ${durationMinutes % 60} minutes';

  SleepAlarm copyWith({
    int? id,
    int? bedHour,
    int? bedMinute,
    int? wakeHour,
    int? wakeMinute,
    List<int>? days,
    bool? enabled,
    bool? vibrate,
  }) {
    return SleepAlarm(
      id: id ?? this.id,
      bedHour: bedHour ?? this.bedHour,
      bedMinute: bedMinute ?? this.bedMinute,
      wakeHour: wakeHour ?? this.wakeHour,
      wakeMinute: wakeMinute ?? this.wakeMinute,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
      vibrate: vibrate ?? this.vibrate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bedHour': bedHour,
      'bedMinute': bedMinute,
      'wakeHour': wakeHour,
      'wakeMinute': wakeMinute,
      'days': days,
      'enabled': enabled,
      'vibrate': vibrate,
    };
  }

  factory SleepAlarm.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final parsedDays = rawDays is List
        ? rawDays.whereType<num>().map((day) => day.toInt()).toList()
        : <int>[];
    return SleepAlarm(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bedHour: (json['bedHour'] as num?)?.toInt() ?? 0,
      bedMinute: (json['bedMinute'] as num?)?.toInt() ?? 0,
      wakeHour: (json['wakeHour'] as num?)?.toInt() ?? 0,
      wakeMinute: (json['wakeMinute'] as num?)?.toInt() ?? 0,
      days: parsedDays,
      enabled: json['enabled'] as bool? ?? true,
      vibrate: json['vibrate'] as bool? ?? true,
    );
  }
}
