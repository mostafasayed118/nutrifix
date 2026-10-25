import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

class TextValidator {
  static String? validateEmptyText(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationFieldRequired(fieldName);
    }

    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationEmailRequired;
    }

    final emailRegExp = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@([a-zA-Z0-9]+\.)+[a-zA-Z]+$",
    );

    if (!emailRegExp.hasMatch(value)) {
      return AppStrings.validationInvalidEmailAddress;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationPasswordRequired;
    }
    if (value.length < 6) {
      return AppStrings.validationPasswordMinLength;
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return AppStrings.validationPasswordUppercase;
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return AppStrings.validationPasswordLowercase;
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return AppStrings.validationPasswordNumber;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*]'))) {
      return AppStrings.validationPasswordSpecial;
    }
    return null;
  }

  static String? validatecomfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationPasswordRequired;
    }
    if (value.length < 6) {
      return AppStrings.validationPasswordMinLength;
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return AppStrings.validationPasswordUppercase;
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return AppStrings.validationPasswordLowercase;
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return AppStrings.validationPasswordNumber;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*]'))) {
      return AppStrings.validationPasswordSpecial;
    }
    if (value != password) {
      return AppStrings.validationPasswordMismatch;
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationPhoneRequired;
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return AppStrings.validationPhoneMinLength;
    }
    if (value.length < 11) {
      return AppStrings.validationPhoneMinLength;
    }

    if (value.length > 12) {
      return AppStrings.validationPhoneMaxLength;
    }

    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationNameRequired;
    }
    if (value.length < 3) {
      return AppStrings.validationNameMinLength;
    }

    return null;
  }

  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationAgeRequired;
    }
    if (int.tryParse(value) == null) {
      return AppStrings.validationAgeNumber;
    }
    if (int.tryParse(value)! < 16) {
      return AppStrings.validationAgeMin;
    }
    return null;
  }

  static String? validateHeight(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationHeightRequired;
    }
    if (int.tryParse(value) == null) {
      return AppStrings.validationHeightNumber;
    }

    if (int.tryParse(value)! < 50) {
      return AppStrings.validationHeightMin;
    }
    if (int.tryParse(value)! > 250) {
      return AppStrings.validationHeightMax;
    }
    return null;
  }

  static String? validateWeight(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationWeightRequired;
    }
    final int? weight = int.tryParse(value);
    if (weight == null) {
      return AppStrings.validationWeightNumber;
    }
    if (weight <= 0) {
      return AppStrings.validationWeightNumber;
    }
    return null;
  }

  static String? validateDose(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationDoseRequired;
    }
    if (int.tryParse(value) == null) {
      return AppStrings.validationDoseNumber;
    }
    if (int.tryParse(value)! < 1) {
      return AppStrings.validationDoseMin;
    }
    if (int.tryParse(value)! > 10) {
      return AppStrings.validationDoseMax;
    }

    return null;
  }

  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationDateRequired;
    }
    if (int.tryParse(value) == null) {
      return AppStrings.validationDateNumber;
    }

    return null;
  }

  static String? validateCountry(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationCountryRequired;
    }
    if (value.length < 3) {
      return AppStrings.validationCountryMinLength;
    }

    return null;
  }
}
