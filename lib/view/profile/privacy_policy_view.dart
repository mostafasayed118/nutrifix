import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/ui/app_bar.dart';

import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.appColors.black,
            size: 18,
          ),
          onTap: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.privacyTitle,
          style: textTheme.titleLarge?.copyWith(
            color: context.appColors.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppConstants.fontFamilyPoppins,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            Text(
              l10n.privacyIntro,
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 14,
                height: 1.5,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
            const SizedBox(height: 20),
            _section(
              context,
              l10n.privacyDataWeCollect,
              l10n.privacyDataWeCollectBody,
            ),
            _section(
              context,
              l10n.privacyLocalStorage,
              l10n.privacyLocalStorageBody,
            ),
            _section(
              context,
              l10n.privacyAiProcessing,
              l10n.privacyAiProcessingBody,
            ),
            _section(
              context,
              l10n.privacyFirebase,
              l10n.privacyFirebaseBody,
            ),
            _section(
              context,
              l10n.privacyRetention,
              l10n.privacyRetentionBody,
            ),
            _section(
              context,
              l10n.privacyContact,
              l10n.privacyContactBody,
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 14,
              height: 1.5,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
        ],
      ),
    );
  }
}
