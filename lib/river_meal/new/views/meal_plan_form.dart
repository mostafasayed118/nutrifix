import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../core/settings/ai_consent.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widget/ai_model_dropdown.dart';
import '../../../widget/normal_button.dart';
import '../viewmodels/meal_plan_viewmodel.dart';
import '../widgets/custom_input_field_meal.dart';

// Form to input user details for generating a meal plan
class MealPlanForm extends ConsumerStatefulWidget {
  const MealPlanForm({super.key});

  @override
  ConsumerState<MealPlanForm> createState() => _MealPlanFormState();
}

class _MealPlanFormState extends ConsumerState<MealPlanForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    'Age': TextEditingController(),
    'Height': TextEditingController(),
    'Weight': TextEditingController(),
    'gender': TextEditingController(),
    'Activity Level': TextEditingController(),
    'Medical Condition': TextEditingController(),
    'Allergies': TextEditingController(),
    'Medication': TextEditingController(),
    'Fitness Goal': TextEditingController(),
    'Stress Level': TextEditingController(),
    'Sleep Pattern': TextEditingController(),
    'Smoker Status': TextEditingController(),
    'Alcohol Status': TextEditingController(),
  };

  final Map<String, IconData> _iconMapping = {
    'Age': Icons.calendar_today,
    'Height': Icons.height,
    'Weight': Icons.line_weight,
    'gender': Icons.person,
    'Activity Level': Icons.directions_run,
    'Medical Condition': Icons.local_hospital,
    'Allergies': Icons.warning,
    'Medication': Icons.medical_services,
    'Fitness Goal': Icons.flag,
    'Stress Level': Icons.mood,
    'Sleep Pattern': Icons.bedtime,
    'Smoker Status': Icons.smoking_rooms,
    'Alcohol Status': Icons.local_bar,
  };
  final Map<String, TextInputType> keyboardTypes = {
    'Age': TextInputType.number,
    'Height': TextInputType.number,
    'Weight': TextInputType.number,
    'gender': TextInputType.text,
    'Activity Level': TextInputType.text,
    'Medical Condition': TextInputType.text,
    'Allergies': TextInputType.text,
    'Medication': TextInputType.text,
    'Fitness Goal': TextInputType.text,
    'Stress Level': TextInputType.text,
    'Sleep Pattern': TextInputType.text,
    'Smoker Status': TextInputType.text,
    'Alcohol Status': TextInputType.text,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final MealPlanState mealState = ref.watch(mealPlanProvider);
    final fieldLabels = <String, String>{
      'Age': l10n.age,
      'Height': l10n.height,
      'Weight': l10n.weight,
      'gender': l10n.aiMealFieldGender,
      'Activity Level': l10n.aiMealFieldActivityLevel,
      'Medical Condition': l10n.aiMealFieldMedicalCondition,
      'Allergies': l10n.aiMealFieldAllergies,
      'Medication': l10n.aiMealFieldMedication,
      'Fitness Goal': l10n.aiMealFieldFitnessGoal,
      'Stress Level': l10n.aiMealFieldStressLevel,
      'Sleep Pattern': l10n.aiMealFieldSleepPattern,
      'Smoker Status': l10n.aiMealFieldSmokerStatus,
      'Alcohol Status': l10n.aiMealFieldAlcoholStatus,
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            AppRoutes.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.aiMealFormTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: mealState.isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColor.primaryColor1),
                backgroundColor: AppColor.backgroundColor,
                strokeWidth: 5,
                semanticsLabel: l10n.commonLoading,
                semanticsValue: l10n.commonLoading,
                value: null,
                color: AppColor.primaryColor1,
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ..._controllers.entries.map((entry) {
                      return CustomInputFieldMeal(
                        keyboardType:
                            keyboardTypes[entry.key] ?? TextInputType.text,
                        iconData:
                            _iconMapping[entry.key] ?? Icons.question_mark,
                        label: fieldLabels[entry.key] ?? entry.key,
                        controller: entry.value,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.aiMealFieldRequired(
                              fieldLabels[entry.key] ?? entry.key,
                            );
                          }
                          return null;
                        },
                      );
                    }),
                    const SizedBox(height: 20),
                    const AiModelDropdown(),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: AppColor.primaryText,
                      text: l10n.aiMealGenerateButton,
                      onPressed: () async {
                        if (!await AiConsent.ensureAccepted(context)) return;
                        if (!mounted) return;
                        final form = _formKey.currentState;
                        if (form == null || !form.validate()) return;
                        final inputs = _controllers.map(
                          (key, value) => MapEntry(key, value.text),
                        );
                        await ref
                            .read(mealPlanProvider.notifier)
                            .generateMealPlan(inputs);
                        if (!mounted || !context.mounted) return;
                        final MealPlanState result = ref.read(mealPlanProvider);
                        if (result.plan != null) {
                          AppRoutes.navigate(context, AppRoutes.mealPlanResult);
                        } else if (result.errorMessage.isNotEmpty) {
                          Get.snackbar(
                            l10n.commonError,
                            result.errorMessage,
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColor.red,
                            colorText: AppColor.onPrimary,
                            duration: const Duration(seconds: 3),
                            isDismissible: true,
                            shouldIconPulse: true,
                            borderRadius: 15,
                            dismissDirection: DismissDirection.horizontal,
                            margin: const EdgeInsets.all(20),
                            animationDuration: const Duration(seconds: 1),
                            forwardAnimationCurve: Curves.easeOutBack,
                            icon: Icon(
                              Icons.error,
                              color: AppColor.onPrimary,
                              size: 30,
                            ),
                          );
                        }
                      },
                      backgroundColor: AppColor.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: AppColor.primaryText,
                      fontSize: 22,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
