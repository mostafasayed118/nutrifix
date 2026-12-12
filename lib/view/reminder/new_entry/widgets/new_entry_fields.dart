import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Name input of the medicine entry form.
class MedicineNameField extends StatelessWidget {
  const MedicineNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      cursorColor: context.appColors.primaryBorder,
      maxLength: 70,
      controller: controller,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.primaryColor4),
        ),
        hintText: l10n.reminderMedicineNameHint,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.primaryBorder),
        ),
        border: const UnderlineInputBorder(),
      ),
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: context.appColors.primaryText,
            fontFamily: AppConstants.fontFamilyBody,
            fontWeight: FontWeight.w600,
            fontSize: Responsive.of(context).resolveFontSize(10),
          ),
    );
  }
}

/// Optional dosage input of the medicine entry form.
class MedicineDosageField extends StatelessWidget {
  const MedicineDosageField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      cursorColor: context.appColors.primaryBorder,
      maxLength: 12,
      controller: controller,
      textCapitalization: TextCapitalization.words,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.primaryColor4),
        ),
        hintText: l10n.reminderDosageMgHint,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.primaryBorder),
        ),
        border: const UnderlineInputBorder(),
      ),
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: context.appColors.primaryText,
            fontFamily: AppConstants.fontFamilyBody,
            fontWeight: FontWeight.w600,
            fontSize: Responsive.of(context).resolveFontSize(10),
          ),
    );
  }
}
