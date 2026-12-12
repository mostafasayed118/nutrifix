import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/medicine_type_column.dart';

/// The four medicine type columns of the entry form.
class MedicineTypeSelector extends StatelessWidget {
  const MedicineTypeSelector({
    super.key,
    required this.l10n,
    required this.selectedType,
  });

  final AppLocalizations l10n;
  final MedicineType selectedType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          //not yet clickable?
          MedicineTypeColumn(
            medicineType: MedicineType.Bottle,
            name: l10n.bottle,
            iconPath: AppAssets.bottleIcon,
            isSelected: selectedType == MedicineType.Bottle,
          ),
          MedicineTypeColumn(
            medicineType: MedicineType.Pill,
            name: l10n.pills,
            iconPath: AppAssets.pillIcon,
            isSelected: selectedType == MedicineType.Pill,
          ),
          MedicineTypeColumn(
            medicineType: MedicineType.Syringe,
            name: l10n.syringe,
            iconPath: AppAssets.syringeIcon,
            isSelected: selectedType == MedicineType.Syringe,
          ),
          MedicineTypeColumn(
            medicineType: MedicineType.Tablet,
            name: l10n.tablet,
            iconPath: AppAssets.tabletIcon,
            isSelected: selectedType == MedicineType.Tablet,
          ),
        ],
      ),
    );
  }
}
