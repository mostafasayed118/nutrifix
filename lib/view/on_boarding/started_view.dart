import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';

import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_to_act/slide_to_act.dart';

class StartedView extends ConsumerWidget {
  const StartedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context).size;
    final isPortrait = media.height > media.width;
    final double fontSize = isPortrait ? 40 : 30;
    bool isVisted =
        ref.read(cacheHelperProvider).getData(key: AppStrings.onBoardingkey) ??
            false;

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SizedBox(
        width: media.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            Text(
              AppStrings.welcomeIn,
              style: TextStyle(
                color: AppColor.primaryText,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            Text(
              AppStrings.nutrifix,
              style: TextStyle(
                color: AppColor.primaryText,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 20),
            Image.asset(AppAssets.splashScreen),
            const Spacer(flex: 1),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 15,
                ),
                child: Stack(
                  children: [
                    SlideAction(
                      onSubmit: () {
                        // Go to next screen

                        //! when user visited
                        AppRoutes.navigate(
                          context,
                          isVisted ? AppRoutes.login : AppRoutes.onBoarding,
                        );
                        return null;
                      },
                      sliderRotate: false,
                      borderRadius: 30,
                      elevation: 0,
                      outerColor: AppColor.primaryColor4,
                      innerColor: AppColor.onPrimary,
                      sliderButtonIcon: Image.asset(
                        AppAssets.rightArrowIcon,
                        height: 25,
                      ),
                      child: NormalButton(
                        textColor: AppColor.onPrimary,
                        text: AppStrings.getStarted,
                        onPressed: () {
                          // Go to next screen

                          //! when user visited
                          AppRoutes.navigate(
                            context,
                            isVisted ? AppRoutes.login : AppRoutes.onBoarding,
                          );
                        },
                        backgroundColor: AppColor.primarySurface,
                        widthSize: 344,
                        heightSize: 70,
                        borderColor: AppColor.primarySurface,
                        fontSize: 25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
