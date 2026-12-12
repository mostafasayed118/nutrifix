import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/helper/learn_more_text.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class LearnMoreSleep extends StatelessWidget {
  const LearnMoreSleep({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(AppLocalizations.of(context).idealSleep),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: mediaQuery.size.height * 0.05,
            horizontal: mediaQuery.size.width * 0.05,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).learnMoreTitle,
                style: TextStyle(
                  color: context.appColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyPoppins,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).learnMoreSubTitle,
                style: TextStyle(
                  color: context.appColors.primaryColor4,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
              const SizedBox(height: 20),
              buildKeyPointText(
                context,
                AppLocalizations.of(context).learnMoreKeyPointsOne,
                AppLocalizations.of(context).learnMoreKeyPointsOneSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                context,
                AppLocalizations.of(context).learnMoreKeyPointsTwo,
                AppLocalizations.of(context).learnMoreKeyPointsTwoSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                context,
                AppLocalizations.of(context).learnMoreKeyPointsThree,
                AppLocalizations.of(context).learnMoreKeyPointsThreeSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                context,
                AppLocalizations.of(context).conclusion,
                AppLocalizations.of(context).learnMoreConclusion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
