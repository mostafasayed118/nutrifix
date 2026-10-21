import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../l10n/app_localizations.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(10),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: AppColor.black,
              size: 18,
            ),
          ),
        ),
        title: Text(
          l10n.privacyTitle,
          style: textTheme.titleLarge?.copyWith(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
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
                color: AppColor.gray,
                fontSize: 14,
                height: 1.5,
                fontFamily: AppStrings.fontFamilyHind,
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
              color: AppColor.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyHind,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              color: AppColor.gray,
              fontSize: 14,
              height: 1.5,
              fontFamily: AppStrings.fontFamilyHind,
            ),
          ),
        ],
      ),
    );
  }
}
