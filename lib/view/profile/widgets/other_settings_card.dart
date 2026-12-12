import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/setting_row.dart';

String _languageLabel(AppLocalizations l10n, String code) {
  return code == 'ar' ? l10n.arabic : l10n.english;
}

class OtherSettingsCard extends StatelessWidget {
  const OtherSettingsCard({
    super.key,
    required this.rows,
    required this.locale,
    required this.isDark,
    required this.onLanguageTap,
    required this.onDarkModeChanged,
  });

  final List<dynamic> rows;
  final Locale locale;
  final bool isDark;
  final VoidCallback onLanguageTap;
  final ValueChanged<bool> onDarkModeChanged;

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
            l10n.other,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: rows.length,
            itemBuilder: (context, index) {
              var iObj = rows[index] as Map? ?? {};
              final String Function(AppLocalizations) label = iObj["label"];
              return SettingRow(
                icon: iObj["image"].toString(),
                title: label(l10n),
                onPressed: () {
                  final onTap = iObj["onTap"];
                  if (onTap is Function) {
                    onTap(context);
                  }
                },
              );
            },
          ),
          SettingRow(
            icon: 'assets/icons/country_icon.png',
            title: '${l10n.language}: '
                '${_languageLabel(l10n, locale.languageCode)}',
            onPressed: onLanguageTap,
          ),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/dark_mode.png',
                  height: 15,
                  width: 15,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    l10n.darkMode,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 12,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                ),
                Switch(
                  value: isDark,
                  activeThumbColor: context.appColors.primaryColor1,
                  onChanged: onDarkModeChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
