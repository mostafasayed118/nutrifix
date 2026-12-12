import 'dart:convert';

/// One exercise as returned by the WGER API, normalized for the app.
///
/// WGER payloads are loose (category and muscle entries arrive as maps
/// or bare ids, descriptions carry HTML, images are a list), so the
/// parsing here is deliberately tolerant: unknown shapes degrade to
/// empty values instead of throwing. The verbatim JSON is kept in
/// [rawJson] because that is what the Drift cache stores.
class WgerExercise {
  const WgerExercise({
    required this.id,
    required this.name,
    this.descriptionText = '',
    this.categoryName = '',
    this.muscleNames = const <String>[],
    this.equipmentNames = const <String>[],
    this.imageUrl,
    required this.rawJson,
  });

  final int id;
  final String name;

  /// Description with HTML tags stripped, ready to display.
  final String descriptionText;

  final String categoryName;
  final List<String> muscleNames;
  final List<String> equipmentNames;

  /// The main image URL, or the first image when none is marked main.
  final String? imageUrl;

  /// The verbatim API payload, JSON-encoded.
  final String rawJson;

  factory WgerExercise.fromJson(Map<String, dynamic> json) {
    return WgerExercise(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      descriptionText: _plainText(json['description']?.toString() ?? ''),
      categoryName: _entryName(json['category']),
      muscleNames: _entryNames(json['muscles']),
      equipmentNames: _entryNames(json['equipment']),
      imageUrl: _imageUrl(json['images']),
      rawJson: jsonEncode(json),
    );
  }

  static String _plainText(String html) {
    return html
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// A category/muscle/equipment entry is either a map with a `name`
  /// or a bare id; only the named form can be shown.
  static String _entryName(Object? entry) {
    if (entry is Map) {
      return entry['name']?.toString() ?? '';
    }
    return '';
  }

  static List<String> _entryNames(Object? entries) {
    if (entries is! List) {
      return const <String>[];
    }
    return entries.map(_entryName).where((name) => name.isNotEmpty).toList();
  }

  static String? _imageUrl(Object? images) {
    if (images is! List) {
      return null;
    }
    String? first;
    for (final image in images) {
      if (image is Map) {
        final url = image['image']?.toString();
        if (url == null || url.isEmpty) {
          continue;
        }
        if (image['is_main'] == true) {
          return url;
        }
        first ??= url;
      } else if (image is String && image.isNotEmpty) {
        first ??= image;
      }
    }
    return first;
  }
}
