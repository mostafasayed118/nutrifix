import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/extended_info_tab.dart';
import 'package:nutrifix/view/reminder/medicine_type_labels.dart';

class ExtendedSection extends StatelessWidget {
  const ExtendedSection({super.key, this.medicine});
  final Medicine? medicine;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final med = medicine;
    final interval = med?.getInterval ?? 0;
    final start = med?.getStartTime ?? '';
    final startText = start.length == 4
        ? '${start[0]}${start[1]}:${start[2]}${start[3]}'
        : start;
    return ListView(
      shrinkWrap: true,
      children: [
        ExtendedInfoTab(
          fieldTitle: l10n.reminderMedicineTypeField,
          fieldInfo: medicineTypeLabel(l10n, med?.getType),
        ),
        ExtendedInfoTab(
          fieldTitle: l10n.reminderDoseIntervalTitle,
          fieldInfo: l10n.reminderDoseIntervalInfo(
            interval.toString(),
            interval == 24
                ? l10n.reminderOneTimeADay
                : interval > 0
                    ? l10n.reminderTimesADay((24 / interval).floor())
                    : '',
          ),
        ),
        ExtendedInfoTab(
          fieldTitle: l10n.reminderStartTimeTitle,
          fieldInfo: startText,
        ),
      ],
    );
  }
}
