import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/on_boarding_page.dart';

class OnBoardingView extends ConsumerStatefulWidget {
  const OnBoardingView({super.key});

  @override
  ConsumerState<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends ConsumerState<OnBoardingView> {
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

  List<OnboardingPageData> pageArea = [
    OnboardingPageData(
      title: AppStrings.onboardingTitleOne,
      subtitle: AppStrings.onboardingSubTitleOne,
      image: AppAssets.onboarding1,
    ),
    OnboardingPageData(
      title: AppStrings.onboardingTitleTwo,
      subtitle: AppStrings.onboardingSubTitleTwo,
      image: AppAssets.onboarding2,
    ),
    OnboardingPageData(
      title: AppStrings.onboardingTitleThree,
      subtitle: AppStrings.onboardingSubTitleThree,
      image: AppAssets.onboarding3,
    ),
    OnboardingPageData(
      title: AppStrings.onboardingTitleFour,
      subtitle: AppStrings.onboardingSubTitleFour,
      image: AppAssets.onboarding4,
    ),
  ];

  /// Leaving the slides for good (Skip, or Next on the last page) records
  /// that onboarding was seen, so the splash screen goes straight to the
  /// account chooser next launch instead of replaying the slides after an
  /// app kill before sign-in. The write is kicked off without blocking the
  /// navigation on it; it lands within the same frame turn in practice.
  void _finishOnboarding() {
    unawaited(_saveVisited());
    AppRoutes.navigate(context, AppRoutes.createAccount);
  }

  Future<void> _saveVisited() async {
    try {
      await ref.read(cacheHelperProvider).saveData(
            key: AppStrings.onBoardingkey,
            value: true,
          );
    } catch (error) {
      AppLogger.error('OnBoardingView.finish', error);
    }
  }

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
                    onPressed: _finishOnboarding,
                    child: Text(
                      AppStrings.skip,
                      style: TextStyle(
                        fontFamily: AppStrings.fontFamilyPoppins,
                        color: AppColor.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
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
                              _finishOnboarding();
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
