import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

/// Confirms a saved or deleted plan.
void showPlanSavedSnackBar(String message, {AppLocalizations? l10n}) {
  showAppSnackBar((l10n ?? AppLocalizationsEn()).commonSuccess, message);
}

/// Reports a failed save or delete.
void showPlanFailureSnackBar(String message, {AppLocalizations? l10n}) {
  showAppSnackBar((l10n ?? AppLocalizationsEn()).commonError, message,
      success: false);
}
