import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/setting_row.dart';

/// Account section of the profile: one row per account destination.
class AccountSettingsCard extends StatelessWidget {
  const AccountSettingsCard({super.key, required this.rows});

  final List rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: context.appColors.shadow, blurRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.account,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyKhand,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: rows.length,
            itemBuilder: (context, index) {
              var iObj = rows[index] as Map? ?? {};
              final String Function(AppLocalizations) label = iObj["label"];
              return SettingRow(
                icon: iObj["image"].toString(),
                title: label(l10n),
                onPressed: () {
                  iObj["onTap"](context);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
