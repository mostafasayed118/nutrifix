class ProgressPhoto {
  ProgressPhoto({
    required this.id,
    required this.path,
    required this.date,
    this.label = '',
  });

  final int id;
  final String path;
  final DateTime date;
  final String label;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'path': path,
      'date': date.toIso8601String(),
      'label': label,
    };
  }

  /// Parses a stored photo.
  ///
  /// Throws a [FormatException] on a missing required field or a wrong-typed
  /// value; the snapshot entry store catches per entry and drops it. `label` stays
  /// optional because it was added after the first entries were persisted,
  /// and a numeric-string `id` from older JSON is normalized to an int.
  factory ProgressPhoto.fromJson(Map<String, dynamic> json) {
    final id = _intOrNull(json['id']);
    if (id == null) {
      throw FormatException(
        'ProgressPhoto.id is required and must be an integer',
        json,
      );
    }
    final path = json['path'];
    if (path is! String) {
      throw FormatException(
        'ProgressPhoto.path is required and must be a string',
        json,
      );
    }
    final rawDate = json['date'];
    final date = rawDate is String ? DateTime.tryParse(rawDate) : null;
    if (date == null) {
      throw FormatException(
        'ProgressPhoto.date is required and must be an ISO-8601 string',
        json,
      );
    }
    final rawLabel = json['label'];
    if (rawLabel != null && rawLabel is! String) {
      throw FormatException('ProgressPhoto.label must be a string', json);
    }
    return ProgressPhoto(
      id: id,
      path: path,
      date: date,
      label: rawLabel is String ? rawLabel : '',
    );
  }

  static int? _intOrNull(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}

List<ProgressPhoto> latestTwo(List<ProgressPhoto> photos) {
  final sorted = List<ProgressPhoto>.of(photos)
    ..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(2).toList();
}
