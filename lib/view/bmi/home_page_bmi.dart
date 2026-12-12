import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/age_selector.dart';
import 'package:nutrifix/widget/height_selector.dart';
import 'package:nutrifix/widget/primary_button.dart';
import 'package:nutrifix/widget/react_button.dart';
import 'package:nutrifix/widget/weight_selector.dart';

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
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          screenWidth: screenWidth,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(AppLocalizations.of(context).titleBmi,
            fontSize: screenWidth * 0.05),
        actions: [
          appBarMoreButton(
            screenWidth: screenWidth,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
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
                                color: context.appColors.gray
                                    .withValues(alpha: 0.9)),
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
                                color: context.appColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          PrimaryButton(
                            onPress: () {
                              bmiConroller.genderHandle(
                                  AppLocalizations.of(context).male);
                            },
                            icon: Icons.male,
                            btnName: AppLocalizations.of(context).male,
                            selected:
                                bmi.gender == AppLocalizations.of(context).male,
                          ),
                          const SizedBox(width: 20),
                          PrimaryButton(
                            onPress: () {
                              bmiConroller.genderHandle(
                                  AppLocalizations.of(context).female);
                            },
                            icon: Icons.female,
                            btnName: AppLocalizations.of(context).female,
                            selected: bmi.gender ==
                                AppLocalizations.of(context).female,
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
                                          color: context.appColors.black,
                                        ),
                                      ),
                                      Text(
                                        '(${l10n.kg})',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: context.appColors.gray,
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
                                          color: context.appColors.black,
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
                        btnName: AppLocalizations.of(context).calculate,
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
