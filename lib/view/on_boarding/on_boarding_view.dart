import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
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
      await ref.read(storageProvider).setRaw(
            AppConstants.onBoardingkey,
            true,
          );
    } catch (error) {
      AppLogger.error('OnBoardingView.finish', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pageArea = <OnboardingPageData>[
      OnboardingPageData(
        title: l10n.onboardingTitleOne,
        subtitle: l10n.onboardingSubTitleOne,
        image: AppAssets.onboarding1,
      ),
      OnboardingPageData(
        title: l10n.onboardingTitleTwo,
        subtitle: l10n.onboardingSubTitleTwo,
        image: AppAssets.onboarding2,
      ),
      OnboardingPageData(
        title: l10n.onboardingTitleThree,
        subtitle: l10n.onboardingSubTitleThree,
        image: AppAssets.onboarding3,
      ),
      OnboardingPageData(
        title: l10n.onboardingTitleFour,
        subtitle: l10n.onboardingSubTitleFour,
        image: AppAssets.onboarding4,
      ),
    ];
    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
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
                      AppLocalizations.of(context).skip,
                      style: TextStyle(
                        fontFamily: AppConstants.fontFamilyPoppins,
                        color: context.appColors.black,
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
                          color: context.appColors.primaryColor1,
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
                          color: context.appColors.primarySurface,
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.navigate_next,
                              color: context.appColors.onPrimary),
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
