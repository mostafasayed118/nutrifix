import 'package:flutter/material.dart';

import 'package:nutrifix/core/models/river_ai_model.dart';
import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class AiModelDropdown extends StatefulWidget {
  const AiModelDropdown({super.key});

  @override
  State<AiModelDropdown> createState() => _AiModelDropdownState();
}

class _AiModelDropdownState extends State<AiModelDropdown> {
  RiverAiModel _selected = AiModelStore.selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<RiverAiModel>(
      initialValue: _selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.aiModelLabel,
        filled: true,
        fillColor: AppColor.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.primaryBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.primaryBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.primaryBorder, width: 1.5),
        ),
      ),
      style: TextStyle(
        color: AppColor.black,
        fontSize: 14,
        fontFamily: AppStrings.fontFamilyPoppins,
      ),
      icon: Icon(Icons.arrow_drop_down, color: AppColor.primaryText),
      items: RiverAiModel.available
          .map(
            (model) => DropdownMenuItem(
              value: model,
              child: Text(
                model.label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (model) {
        if (model == null) {
          return;
        }
        setState(() => _selected = model);
        AiModelStore.select(model);
      },
    );
  }
}
