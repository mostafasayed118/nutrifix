import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

/// Confirms a saved or deleted plan.
void showPlanSavedSnackBar(String message) {
  showAppSnackBar(AppStrings.commonSuccess, message);
}

/// Reports a failed save or delete.
void showPlanFailureSnackBar(String message) {
  showAppSnackBar(AppStrings.commonError, message, success: false);
}
