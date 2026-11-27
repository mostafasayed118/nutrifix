import 'package:fitness_workout_app_1/app/app_routes.dart';
import 'package:get/get.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';

class CreateAccount extends StatelessWidget {
  const CreateAccount({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double width = media.width;
    final double height = media.height;

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: width * 0.2),
                Image(
                  width: width * 0.9,
                  image: const AssetImage(AppAssets.createAccount),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      SizedBox(height: width * 0.4),
                      NormalButton(
                        textColor: AppColor.onPrimary,
                        text: AppStrings.createAccount,
                        onPressed: () {
                          Get.toNamed(AppRoutes.register);
                        },
                        backgroundColor: AppColor.primarySurface,
                        widthSize: media.width * 0.9,
                        heightSize: media.height * 0.07,
                        borderColor: AppColor.primarySurface,
                        fontSize: 30,
                      ),
                      SizedBox(height: width * 0.06),
                      NormalButton(
                        textColor: AppColor.primaryText,
                        text: AppStrings.login,
                        onPressed: () {
                          Get.toNamed(AppRoutes.login);
                        },
                        backgroundColor: AppColor.white,
                        widthSize: media.width * 0.9,
                        heightSize: media.height * 0.07,
                        borderColor: AppColor.primaryText,
                        fontSize: 32,
                      ),
                      SizedBox(height: width * 0.08),
                      SizedBox(height: width * 0.08),
                      SizedBox(height: width * 0.04),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
