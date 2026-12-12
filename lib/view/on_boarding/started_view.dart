import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:slide_to_act/slide_to_act.dart';

class StartedView extends ConsumerWidget {
  const StartedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context).size;
    final isPortrait = media.height > media.width;
    final double fontSize = isPortrait ? 40 : 30;
    bool isVisted =
        ref.read(storageProvider).getRaw(AppConstants.onBoardingkey) as bool? ??
            false;

    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      body: SizedBox(
        width: media.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            Text(
              AppLocalizations.of(context).welcomeIn,
              style: TextStyle(
                color: context.appColors.primaryText,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            Text(
              AppLocalizations.of(context).nutrifix,
              style: TextStyle(
                color: context.appColors.primaryText,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                fontFamily: AppConstants.fontFamilyPoppins,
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
                      outerColor: context.appColors.primaryColor4,
                      innerColor: context.appColors.onPrimary,
                      sliderButtonIcon: Image.asset(
                        AppAssets.rightArrowIcon,
                        height: 25,
                      ),
                      child: NormalButton(
                        textColor: context.appColors.onPrimary,
                        text: AppLocalizations.of(context).getStarted,
                        onPressed: () {
                          // Go to next screen

                          //! when user visited
                          AppRoutes.navigate(
                            context,
                            isVisted ? AppRoutes.login : AppRoutes.onBoarding,
                          );
                        },
                        backgroundColor: context.appColors.primarySurface,
                        widthSize: 344,
                        heightSize: 70,
                        borderColor: context.appColors.primarySurface,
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
