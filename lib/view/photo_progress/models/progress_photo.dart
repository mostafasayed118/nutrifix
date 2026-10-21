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

  factory ProgressPhoto.fromJson(Map<String, dynamic> json) {
    return ProgressPhoto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      path: json['path'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      label: json['label'] as String? ?? '',
    );
  }
}

List<ProgressPhoto> latestTwo(List<ProgressPhoto> photos) {
  final sorted = List<ProgressPhoto>.of(photos)
    ..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(2).toList();
}
