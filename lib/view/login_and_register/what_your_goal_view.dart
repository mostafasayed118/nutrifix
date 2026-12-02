import 'package:carousel_slider/carousel_slider.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:get/get.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:flutter/material.dart';

import '../../widget/normal_button.dart';

class WhatYourGoalView extends StatelessWidget {
  WhatYourGoalView({super.key});

  final List<Map<String, String>> goalArray = [
    {
      'image': AppAssets.whatYourGoalImageOne,
      'title': AppStrings.whatYourGoalTitleOne,
      'subtitle': AppStrings.whatYourGoalSubTitleOne,
    },
    {
      'image': AppAssets.whatYourGoalImageTwo,
      'title': AppStrings.whatYourGoalTitleTwo,
      'subtitle': AppStrings.whatYourGoalSubTitleTwo,
    },
    {
      'image': AppAssets.whatYourGoalImageThree,
      'title': AppStrings.whatYourGoalTitleThree,
      'subtitle': AppStrings.whatYourGoalSubTitleThree,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: CarouselSlider(
                items: goalArray
                    .map(
                      (goalObject) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: AppColor.primaryG1,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: media.width * 0.1,
                          horizontal: 25,
                        ),
                        alignment: Alignment.center,
                        child: FittedBox(
                          child: Column(
                            children: [
                              Image.asset(
                                goalObject['image']!,
                                width: media.width * 0.5,
                                fit: BoxFit.fitWidth,
                              ),
                              SizedBox(height: media.width * 0.05),
                              Text(
                                goalObject['title']!,
                                style: TextStyle(
                                  color: AppColor.onPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: AppStrings.fontFamilyPoppins,
                                ),
                              ),
                              Container(
                                width: media.width * 0.1,
                                height: 1,
                                color: AppColor.onPrimary,
                              ),
                              SizedBox(height: media.width * 0.03),
                              Text(
                                goalObject['subtitle']!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColor.onPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: AppStrings.fontFamilyBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
                carouselController: CarouselSliderController(),
                options: CarouselOptions(
                  autoPlay: false,
                  enlargeCenterPage: true,
                  viewportFraction: 0.7,
                  aspectRatio: 0.74,
                  initialPage: 0,
                ),
              ),
            ),
            // Header and CTA are anchored to the top and bottom edges instead
            // of sharing one full-height Column with a Spacer, so a large text
            // scale can never overflow the page.
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                width: media.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: media.width * 0.03),
                    Text(
                      AppStrings.whatYourGoal,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.primaryText,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                    Text(
                      AppStrings.whatYourGoalSub,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.primaryColor2,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                width: media.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: media.width * 0.05),
                    NormalButton(
                      textColor: AppColor.onPrimary,
                      text: AppStrings.confirm,
                      onPressed: () {
                        Get.offNamed(AppRoutes.welcome);
                      },
                      backgroundColor: AppColor.primarySurface,
                      widthSize: 330,
                      heightSize: 61,
                      borderColor: AppColor.primarySurface,
                      fontSize: 32,
                    ),
                    SizedBox(height: media.width * 0.05),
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
