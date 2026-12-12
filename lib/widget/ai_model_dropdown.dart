import 'package:material_ui/material_ui.dart';

import 'package:nutrifix/core/models/river_ai_model.dart';
import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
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
        fillColor: context.appColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.appColors.primaryBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.appColors.primaryBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: context.appColors.primaryBorder, width: 1.5),
        ),
      ),
      style: TextStyle(
        color: context.appColors.black,
        fontSize: 14,
        fontFamily: AppConstants.fontFamilyPoppins,
      ),
      icon: Icon(Icons.arrow_drop_down, color: context.appColors.primaryText),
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
