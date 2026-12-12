// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/main_info_tab.dart';
import 'package:nutrifix/widget/medicine_icon.dart';

class MainSection extends StatelessWidget {
  const MainSection({super.key, this.medicine});
  final Medicine? medicine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final medicine = this.medicine;
    if (medicine == null) {
      return const SizedBox.shrink();
    }
    final String medicineName = medicine.getName;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        MedicineIcon(medicine: medicine),
        SizedBox(width: (MediaQuery.of(context).size.width * 0.02)),
        Column(
          children: [
            Hero(
              tag: medicineName,
              child: Material(
                color: Colors.transparent,
                child: MainInfoTab(
                  fieldTitle: l10n.reminderMedicineNameTitle,
                  fieldInfo: medicineName,
                ),
              ),
            ),
            MainInfoTab(
              fieldTitle: l10n.reminderDosageFieldTitle,
              fieldInfo: medicine.dosage == 0
                  ? l10n.reminderNotSpecified
                  : "${medicine.dosage} mg",
            ),
          ],
        ),
      ],
    );
  }
}
