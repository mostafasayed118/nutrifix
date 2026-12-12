import 'package:material_ui/material_ui.dart';

import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class LoaderNew extends StatelessWidget {
  const LoaderNew({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: CircularProgressIndicator(
        valueColor:
            AlwaysStoppedAnimation<Color>(context.appColors.primaryColor1),
        backgroundColor: context.appColors.backgroundColor,
        strokeWidth: 5,
        semanticsLabel: l10n.commonLoading,
        semanticsValue: l10n.commonLoading,
        value: null,
        color: context.appColors.primaryColor1,
      ),
    );
  }
}
