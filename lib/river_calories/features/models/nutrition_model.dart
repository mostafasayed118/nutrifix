import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

class NutritionModelNew {
  final String title;
  final String description;
  final String sugar;
  final String protein;
  final String fibers;
  final String fats;

  NutritionModelNew({
    this.title = '',
    this.description = '',
    this.sugar = '',
    this.protein = '',
    this.fibers = '',
    this.fats = '',
  });

  factory NutritionModelNew.fromMap(Map<String, dynamic> map,
      {AppLocalizations? l10n}) {
    final title = _cleanTitle(_text(map['title']));
    return NutritionModelNew(
      title: title.isEmpty
          ? (l10n ?? AppLocalizationsEn()).aiNutritionInformationTitle
          : title,
      description: _cleanDescription(_text(map['description'])),
      sugar: _text(map['sugar']).trim(),
      protein: _text(map['protein']).trim(),
      fibers: _text(map['fibers']).trim(),
      fats: _text(map['fats']).trim(),
    );
  }

  static NutritionModelNew? fromStoredMap(Object? value) {
    if (value is! Map) return null;
    final title = value['title'];
    final description = value['description'];
    final sugar = value['sugar'];
    final protein = value['protein'];
    final fibers = value['fibers'];
    final fats = value['fats'];
    if (title is! String ||
        description is! String ||
        sugar is! String ||
        protein is! String ||
        fibers is! String ||
        fats is! String) {
      return null;
    }
    return NutritionModelNew(
      title: title,
      description: description,
      sugar: sugar,
      protein: protein,
      fibers: fibers,
      fats: fats,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'description': description,
      'sugar': sugar,
      'protein': protein,
      'fibers': fibers,
      'fats': fats,
    };
  }

  bool get hasMacros =>
      sugar.isNotEmpty ||
      protein.isNotEmpty ||
      fibers.isNotEmpty ||
      fats.isNotEmpty;

  bool get isEmpty => description.isEmpty && !hasMacros;

  static String _text(Object? value) => value is String ? value : '';

  static String _cleanTitle(String value) {
    return value.replaceAll(RegExp(r'[*#]'), '').trim();
  }

  static String _cleanDescription(String value) {
    return value
        .replaceAll(RegExp(r'[*#]'), '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r' *\n *'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
