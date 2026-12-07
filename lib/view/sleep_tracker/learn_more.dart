import 'package:flutter/material.dart';
import 'package:nutrifix/core/helper/learn_more_text.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';

class LearnMoreSleep extends StatelessWidget {
  const LearnMoreSleep({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const SleepTrackerView();
                },
              ),
            );
          },
        ),
        title: appBarTitle(AppStrings.idealSleep),
        actions: [
          appBarMoreButton(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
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
                AppStrings.learnMoreTitle,
                style: TextStyle(
                  color: AppColor.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.learnMoreSubTitle,
                style: TextStyle(
                  color: AppColor.primaryColor4,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
              const SizedBox(height: 20),
              buildKeyPointText(
                AppStrings.learnMoreKeyPointsOne,
                AppStrings.learnMoreKeyPointsOneSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                AppStrings.learnMoreKeyPointsTwo,
                AppStrings.learnMoreKeyPointsTwoSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                AppStrings.learnMoreKeyPointsThree,
                AppStrings.learnMoreKeyPointsThreeSub,
              ),
              const SizedBox(height: 10),
              buildKeyPointText(
                AppStrings.conclusion,
                AppStrings.learnMoreConclusion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
