import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/reminder/medicine_details/extended_info_tab.dart';
import 'package:flutter/material.dart';

class ExtendedSection extends StatelessWidget {
  const ExtendedSection({super.key, this.medicine});
  final Medicine? medicine;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      shrinkWrap: true,
      children: [
        ExtendedInfoTab(
          fieldTitle: l10n.reminderMedicineTypeField,
          fieldInfo: medicine!.medicineType! == 'None'
              ? l10n.reminderNotSpecified
              : medicine!.medicineType!,
        ),
        ExtendedInfoTab(
          fieldTitle: l10n.reminderDoseIntervalTitle,
          fieldInfo: l10n.reminderDoseIntervalInfo(
            medicine!.interval.toString(),
            medicine!.interval == 24
                ? l10n.reminderOneTimeADay
                : l10n.reminderTimesADay((24 / medicine!.interval!).floor()),
          ),
        ),
        ExtendedInfoTab(
          fieldTitle: l10n.reminderStartTimeTitle,
          fieldInfo:
              '${medicine!.startTime![0]}${medicine!.startTime![1]}:${medicine!.startTime![2]}${medicine!.startTime![3]}',
        ),
      ],
    );
  }
}
