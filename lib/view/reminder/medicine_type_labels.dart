import 'package:nutrifix/l10n/app_localizations.dart';

/// The localized label for a stored medicine type.
///
/// Medicines persist the enum name (`Pill`, `Bottle`, ...) so storage stays
/// locale-independent; anything user-visible must go through this mapping
/// instead of showing the raw stored value.
String medicineTypeLabel(AppLocalizations l10n, String? storedType) {
  switch (storedType?.trim().toLowerCase()) {
    case 'bottle':
      return l10n.bottle;
    case 'pill':
    case 'pills':
      return l10n.pills;
    case 'syringe':
      return l10n.syringe;
    case 'tablet':
      return l10n.tablet;
    case 'none':
    case '':
    case null:
      return l10n.reminderNotSpecified;
    default:
      return storedType!;
  }
}
