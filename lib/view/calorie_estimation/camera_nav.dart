import 'package:flutter/material.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class CameraNavView extends StatelessWidget {
  const CameraNavView({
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

    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          key: const Key('cameraNavBackRoot'),
          onTap: () {
            if (isTabRoot) {
              onTabRootBack?.call();
              return;
            }
            Navigator.pop(context);
          },
        ),
        title: appBarTitle(l10n.cameraNavChooseFeatureTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 15),
            NormalButton(
              textColor: AppColor.primaryText,
              text: AppStrings.progressTracker,
              onPressed: () {
                AppRoutes.navigate(context, AppRoutes.photoProgress);
              },
              backgroundColor: AppColor.white,
              widthSize: media.width * 0.8,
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
              widthSize: media.width * 0.8,
              heightSize: media.height * 0.07,
              borderColor: AppColor.primaryText,
              fontSize: 20,
            ),
          ],
        ),
      ),
    );
  }
}
