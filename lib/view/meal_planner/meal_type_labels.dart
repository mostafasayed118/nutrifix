import 'package:fitness_workout_app_1/l10n/app_localizations.dart';

/// Display label for a stored meal-type identifier.
///
/// The identifiers stay in English because they are persisted with the
/// schedule entry and matched against [MealScheduleEntry.mealTypes]; only the
/// text shown to the user is localized.
String mealTypeLabel(AppLocalizations l10n, String mealType) {
  switch (mealType.toLowerCase()) {
    case 'breakfast':
      return l10n.mealTypeBreakfast;
    case 'lunch':
      return l10n.mealTypeLunch;
    case 'dinner':
      return l10n.mealTypeDinner;
    case 'snack':
      return l10n.mealTypeSnack;
    default:
      return mealType;
  }
}
