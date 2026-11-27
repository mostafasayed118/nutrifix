import 'package:fitness_workout_app_1/app/app_routes.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';

class SelectView extends StatelessWidget {
  const SelectView({
    super.key,
    this.isTabRoot = false,
    this.onTabRootBack,
  });

  final bool isTabRoot;
  final VoidCallback? onTabRootBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var media = MediaQuery.of(context).size;
    final buttonWidth = Responsive.of(context).isCompact
        ? media.width * 0.8
        : (media.width * 0.8 > 320 ? 320.0 : media.width * 0.8);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          key: Key(
            isTabRoot ? 'selectViewBackRoot' : 'selectViewBackPushed',
          ),
          onTap: () {
            if (isTabRoot) {
              onTabRootBack?.call();
              return;
            }
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.commonSelectPage, // this will be changed
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: CenteredContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.home,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.home);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.workoutTracker,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.workoutTracker);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.mealPlanner,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.mealPlanner);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.sleepTracker,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.sleepTracker);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.progressTracker,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.photoProgress);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.caloriesEstimation,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.caloriesEstimation);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
                const SizedBox(height: 15),

                //HomePageReminder
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.reminder,
                  onPressed: () {
                    AppRoutes.navigate(context, AppRoutes.homeReminder);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: buttonWidth,
                  heightSize: media.height * 0.07,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
