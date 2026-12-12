import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/title_subtitle_cell.dart';

/// Height, weight and age summary under the profile header.
class ProfileMeasurementsRow extends StatelessWidget {
  const ProfileMeasurementsRow({
    super.key,
    required this.heightText,
    required this.weightText,
    required this.ageText,
  });

  final String heightText;
  final String weightText;
  final String ageText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: TitleSubtitleCell(
            title: heightText,
            subtitle: l10n.height,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: TitleSubtitleCell(
            title: weightText,
            subtitle: l10n.weight,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: TitleSubtitleCell(
            title: ageText,
            subtitle: l10n.age,
          ),
        ),
      ],
    );
  }
}
