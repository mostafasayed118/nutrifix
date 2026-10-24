import 'package:flutter/material.dart';

import '../../../core/utils/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class LoaderNew extends StatelessWidget {
  const LoaderNew({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor1),
        backgroundColor: AppColor.backgroundColor,
        strokeWidth: 5,
        semanticsLabel: l10n.commonLoading,
        semanticsValue: l10n.commonLoading,
        value: null,
        color: AppColor.primaryColor1,
      ),
    );
  }
}
