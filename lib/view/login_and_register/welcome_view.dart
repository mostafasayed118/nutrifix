import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/helper/show_snack_bar.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../../widget/normal_button.dart';

class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var media = MediaQuery.of(context).size;
    final storedName = LocalProfile.read()['fullName']?.toString().trim() ?? '';
    final greeting = storedName.isEmpty
        ? AppStrings.welcome
        : '${AppStrings.welcome}, $storedName';
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          bottom: false,
          child: Container(
            // A minimum keeps the designed full-screen look, and the page
            // scrolls instead of clipping when the text scale grows.
            constraints: BoxConstraints(
              minHeight: media.height - MediaQuery.paddingOf(context).vertical,
            ),
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Text(
                  AppStrings.titleWelcome,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColor.primaryText,
                    fontSize: 25,
                    fontFamily: AppStrings.fontFamilyPoppins,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Lottie.asset(
                  AppAssets.animationWelcome,
                  width: 225,
                  height: 290,
                  fit: BoxFit.fill,
                ),
                const SizedBox(height: 10),
                Text(
                  greeting,
                  style: TextStyle(
                    color: AppColor.primaryColor2,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.subWelcome,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColor.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 50),
                NormalButton(
                  textColor: AppColor.onPrimary,
                  text: AppStrings.goToHome,
                  onPressed: () async {
                    final l10n = AppLocalizations.of(context);
                    final verified = await ref
                        .read(authenticationRepositoryProvider)
                        .refreshEmailVerification();
                    if (!context.mounted) return;
                    if (!verified) {
                      final confirmed = await AppRoutes.navigate<bool>(
                        context,
                        AppRoutes.verifyEmail,
                      );
                      if (!context.mounted) return;
                      if (confirmed != true) {
                        showSnackBar(
                          context,
                          l10n.verificationRequired,
                          AppColor.red,
                        );
                        return;
                      }
                    }
                    AppRoutes.restart(context, AppRoutes.mainTab);
                  },
                  backgroundColor: AppColor.primarySurface,
                  widthSize: 330,
                  heightSize: 61,
                  borderColor: AppColor.primarySurface,
                  fontSize: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
