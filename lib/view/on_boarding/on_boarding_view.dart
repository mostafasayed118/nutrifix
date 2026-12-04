import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/on_boarding_page.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';

class OnBoardingView extends StatefulWidget {
  const OnBoardingView({super.key});

  @override
  State<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends State<OnBoardingView> {
  int selectPage = 0;
  late PageController controller;

  @override
  void initState() {
    super.initState();
    controller = PageController();
    controller.addListener(() {
      final page = controller.page?.round() ?? 0;
      if (page != selectPage) {
        setState(() => selectPage = page);
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  List<Map<String, String>> pageArea = [
    {
      "title": AppStrings.onboardingTitleOne,
      "subtitle": AppStrings.onboardingSubTitleOne,
      "image": AppAssets.onboarding1,
    },
    {
      "title": AppStrings.onboardingTitleTwo,
      "subtitle": AppStrings.onboardingSubTitleTwo,
      "image": AppAssets.onboarding2,
    },
    {
      "title": AppStrings.onboardingTitleThree,
      "subtitle": AppStrings.onboardingSubTitleThree,
      "image": AppAssets.onboarding3,
    },
    {
      "title": AppStrings.onboardingTitleFour,
      "subtitle": AppStrings.onboardingSubTitleFour,
      "image": AppAssets.onboarding4,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: pageArea.length,
            itemBuilder: (context, index) {
              var pageObject = pageArea[index];

              return OnBoardingPage(pageObject: pageObject);
            },
          ),
          // The page art stays full-bleed; the controls must clear the gesture
          // bar on edge-to-edge devices.
          SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton(
                    child: Text(
                      AppStrings.skip,
                      style: TextStyle(
                        fontFamily: AppStrings.fontFamilyPoppins,
                        color: AppColor.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                    onPressed: () {
                      AppRoutes.navigate(context, AppRoutes.createAccount);
                    },
                  ),
                ),
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor1,
                          value: (selectPage + 1) / 4,
                          strokeWidth: 2,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 30,
                        ),
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColor.primarySurface,
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.navigate_next,
                              color: AppColor.onPrimary),
                          onPressed: () {
                            if (selectPage < 3) {
                              selectPage = selectPage + 1;
                              controller.animateToPage(
                                selectPage,
                                duration: const Duration(milliseconds: 1000),
                                curve: Curves.easeInOut,
                              );
                            } else {
                              AppRoutes.navigate(
                                  context, AppRoutes.createAccount);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
