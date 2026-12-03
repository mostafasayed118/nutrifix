import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/widget/age_selector.dart';
import 'package:nutrifix/widget/height_selector.dart';
import 'package:nutrifix/widget/primary_button.dart';
import 'package:nutrifix/widget/react_button.dart';
import 'package:nutrifix/widget/weight_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePageBmi extends ConsumerWidget {
  const HomePageBmi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BmiState bmi = ref.watch(bmiProvider);
    final BMIController bmiConroller = ref.read(bmiProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final profileName =
        LocalProfile.read()['fullName']?.toString().trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            height: screenWidth * 0.1,
            width: screenWidth * 0.1,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: screenWidth * 0.08,
              height: screenWidth * 0.08,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          AppStrings.titleBmi,
          style: TextStyle(
            color: AppColor.black,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: screenWidth * 0.1,
              width: screenWidth * 0.1,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: screenWidth * 0.08,
                height: screenWidth * 0.08,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final double scale = MediaQuery.textScalerOf(context).scale(1.0);
            // The selector cards grow with the text scale, and the page has to
            // keep its Expanded layout, so give it the extra height and scroll.
            final double contentHeight =
                viewport.maxHeight + (scale - 1).clamp(0.0, 1.0) * 260;
            return SingleChildScrollView(
              child: SizedBox(
                height: contentHeight,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            l10n.bmiWelcome,
                            style: TextStyle(
                                color: AppColor.gray.withValues(alpha: 0.9)),
                          ),
                        ],
                      ),
                      if (profileName.isNotEmpty)
                        Row(
                          children: [
                            Text(
                              profileName,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryText,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          PrimaryButton(
                            onPress: () {
                              bmiConroller.genderHandle(AppStrings.male);
                            },
                            icon: Icons.male,
                            btnName: AppStrings.male,
                            selected: bmi.gender == AppStrings.male,
                          ),
                          const SizedBox(width: 20),
                          PrimaryButton(
                            onPress: () {
                              bmiConroller.genderHandle(AppStrings.female);
                            },
                            icon: Icons.female,
                            btnName: AppStrings.female,
                            selected: bmi.gender == AppStrings.female,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const HeightSelector(),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${l10n.weight} ',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColor.black,
                                        ),
                                      ),
                                      Text(
                                        '(${l10n.kg})',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColor.gray,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const WeightSelector(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        l10n.age,
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColor.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const AgeSelector(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      MyReactButton(
                        onPress: () {
                          bmiConroller.calculatorBMI();
                          AppRoutes.navigate(context, AppRoutes.bmiResult);
                        },
                        btnName: AppStrings.calculate,
                        icon: Icons.done_all_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
