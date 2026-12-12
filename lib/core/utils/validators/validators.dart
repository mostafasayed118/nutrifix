import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

class TextValidator {
  static String? validateEmptyText(String? value, String fieldName,
      {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationFieldRequired(fieldName);
    }

    return null;
  }

  static String? validateEmail(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationEmailRequired;
    }

    final emailRegExp = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@([a-zA-Z0-9]+\.)+[a-zA-Z]+$",
    );

    if (!emailRegExp.hasMatch(value)) {
      return strings.validationInvalidEmailAddress;
    }
    return null;
  }

  static String? validatePassword(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationPasswordRequired;
    }
    if (value.length < 6) {
      return strings.validationPasswordMinLength;
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return strings.validationPasswordUppercase;
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return strings.validationPasswordLowercase;
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return strings.validationPasswordNumber;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*]'))) {
      return strings.validationPasswordSpecial;
    }
    return null;
  }

  static String? validatecomfirmPassword(String? value, String password,
      {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationPasswordRequired;
    }
    if (value.length < 6) {
      return strings.validationPasswordMinLength;
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return strings.validationPasswordUppercase;
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return strings.validationPasswordLowercase;
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return strings.validationPasswordNumber;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*]'))) {
      return strings.validationPasswordSpecial;
    }
    if (value != password) {
      return strings.validationPasswordMismatch;
    }
    return null;
  }

  static String? validatePhoneNumber(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationPhoneRequired;
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return strings.validationPhoneMinLength;
    }
    if (value.length < 11) {
      return strings.validationPhoneMinLength;
    }

    if (value.length > 12) {
      return strings.validationPhoneMaxLength;
    }

    return null;
  }

  static String? validateName(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationNameRequired;
    }
    if (value.length < 3) {
      return strings.validationNameMinLength;
    }

    return null;
  }

  static String? validateAge(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationAgeRequired;
    }
    if (int.tryParse(value) == null) {
      return strings.validationAgeNumber;
    }
    if (int.tryParse(value)! < 16) {
      return strings.validationAgeMin;
    }
    return null;
  }

  static String? validateHeight(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationHeightRequired;
    }
    if (int.tryParse(value) == null) {
      return strings.validationHeightNumber;
    }

    if (int.tryParse(value)! < 50) {
      return strings.validationHeightMin;
    }
    if (int.tryParse(value)! > 250) {
      return strings.validationHeightMax;
    }
    return null;
  }

  static String? validateWeight(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationWeightRequired;
    }
    final int? weight = int.tryParse(value);
    if (weight == null) {
      return strings.validationWeightNumber;
    }
    if (weight <= 0) {
      return strings.validationWeightNumber;
    }
    return null;
  }

  static String? validateDose(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationDoseRequired;
    }
    if (int.tryParse(value) == null) {
      return strings.validationDoseNumber;
    }
    if (int.tryParse(value)! < 1) {
      return strings.validationDoseMin;
    }
    if (int.tryParse(value)! > 10) {
      return strings.validationDoseMax;
    }

    return null;
  }

  static String? validateDate(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationDateRequired;
    }
    if (int.tryParse(value) == null) {
      return strings.validationDateNumber;
    }

    return null;
  }

  static String? validateCountry(String? value, {AppLocalizations? l10n}) {
    final strings = l10n ?? AppLocalizationsEn();
    if (value == null || value.isEmpty) {
      return strings.validationCountryRequired;
    }
    if (value.length < 3) {
      return strings.validationCountryMinLength;
    }

    return null;
  }
}
