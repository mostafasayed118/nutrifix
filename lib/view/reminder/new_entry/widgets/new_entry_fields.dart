import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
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
      cursorColor: AppColor.primaryBorder,
      maxLength: 70,
      controller: controller,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColor.primaryColor4),
        ),
        hintText: l10n.reminderMedicineNameHint,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColor.primaryBorder),
        ),
        border: const UnderlineInputBorder(),
      ),
      style: Theme.of(context).textTheme.titleSmall!.copyWith(
            color: AppColor.primaryText,
            fontFamily: AppStrings.fontFamilyBody,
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
      cursorColor: AppColor.primaryBorder,
      maxLength: 12,
      controller: controller,
      textCapitalization: TextCapitalization.words,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColor.primaryColor4),
        ),
        hintText: l10n.reminderDosageMgHint,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColor.primaryBorder),
        ),
        border: const UnderlineInputBorder(),
      ),
      style: Theme.of(context).textTheme.titleSmall!.copyWith(
            color: AppColor.primaryText,
            fontFamily: AppStrings.fontFamilyBody,
            fontWeight: FontWeight.w600,
            fontSize: Responsive.of(context).resolveFontSize(10),
          ),
    );
  }
}
