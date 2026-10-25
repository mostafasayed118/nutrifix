import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/settings/ai_consent.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../l10n/app_localizations.dart';
import '../../view/main_tab/select_view.dart';
import '../../widget/ai_model_dropdown.dart';
import '../../widget/normal_button.dart';
import '../viewmodels/workout_plan_viewmodel.dart';
import '../widgets/custom_input_field_workout.dart';
import 'workout_plan_result.dart';

class WorkoutPlanForm extends StatefulWidget {
  const WorkoutPlanForm({super.key});

  @override
  State<WorkoutPlanForm> createState() => _WorkoutPlanFormState();
}

class _WorkoutPlanFormState extends State<WorkoutPlanForm> {
  late final WorkoutPlanViewModel workoutPlanViewModel =
      Get.isRegistered<WorkoutPlanViewModel>()
          ? Get.find<WorkoutPlanViewModel>()
          : Get.put(WorkoutPlanViewModel());

  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    'Age': TextEditingController(),
    'Height': TextEditingController(),
    'Weight': TextEditingController(),
    'Goal': TextEditingController(),
    'Fitness Level': TextEditingController(),
    'Days': TextEditingController(),
    'Hours': TextEditingController(),
    'Health Condition': TextEditingController(),
    'Routine': TextEditingController(),
  };
  final Map<String, String> _iconMapping = {
    'Age': AppAssets.iconCalendarWeek,
    'Height': AppAssets.heightIcon,
    'Weight': AppAssets.weightIcon,
    'Goal': AppAssets.iconActivity,
    'Fitness Level': AppAssets.iconLevel,
    'Days': AppAssets.iconCalendarWeek,
    'Hours': AppAssets.iconHours,
    'Health Condition': AppAssets.iconMedicalInsurance,
    'Routine': AppAssets.iconRepeat,
  };
  final Map<String, TextInputType> keyboardTypes = {
    'Age': TextInputType.number,
    'Height': TextInputType.number,
    'Weight': TextInputType.number,
    'Goal': TextInputType.text,
    'Fitness Level': TextInputType.text,
    'Days': TextInputType.number,
    'Hours': TextInputType.number,
    'Health Condition': TextInputType.text,
    'Routine': TextInputType.text,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fieldLabels = <String, String>{
      'Age': l10n.age,
      'Height': l10n.height,
      'Weight': l10n.weight,
      'Goal': l10n.aiWorkoutFieldGoal,
      'Fitness Level': l10n.aiWorkoutFieldFitnessLevel,
      'Days': l10n.aiWorkoutFieldDays,
      'Hours': l10n.aiWorkoutFieldHours,
      'Health Condition': l10n.aiWorkoutFieldHealthCondition,
      'Routine': l10n.aiWorkoutFieldRoutine,
    };
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Get.back();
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
          l10n.aiWorkoutFormTitle,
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const SelectView();
                  },
                ),
              );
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
      body: Obx(() {
        if (workoutPlanViewModel.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor1),
              backgroundColor: AppColor.backgroundColor,
              strokeWidth: 5,
              semanticsLabel: l10n.commonLoading,
              semanticsValue: l10n.commonLoading,
              value: null,
              color: AppColor.primaryColor1,
            ),
          );
        }
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ..._controllers.entries.map((entry) {
                  return CustomInputFieldWorkout(
                    label: fieldLabels[entry.key] ?? entry.key,
                    controller: entry.value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n.aiWorkoutFieldRequired(
                          fieldLabels[entry.key] ?? entry.key,
                        );
                      }
                      return null;
                    },
                    iconPath: _iconMapping[entry.key] ?? '',
                    keyboardType:
                        keyboardTypes[entry.key] ?? TextInputType.text,
                  );
                }),
                const SizedBox(height: 20),
                const AiModelDropdown(),
                const SizedBox(height: 20),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: l10n.aiWorkoutGenerateButton,
                  onPressed: () async {
                    if (!await AiConsent.ensureAccepted(context)) return;
                    if (!mounted) return;
                    final form = _formKey.currentState;
                    if (form == null || !form.validate()) return;
                    final inputs = _controllers.map(
                      (key, value) => MapEntry(key, value.text),
                    );
                    await workoutPlanViewModel.generateWorkoutPlan(inputs);
                    if (!mounted) return;
                    if (workoutPlanViewModel.workoutPlan.value != null) {
                      Get.to(WorkoutPlanResult());
                    } else if (workoutPlanViewModel
                        .errorMessage.value.isNotEmpty) {
                      Get.snackbar(
                        l10n.commonError,
                        workoutPlanViewModel.errorMessage.value,
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColor.red,
                        colorText: AppColor.onPrimary,
                        duration: const Duration(seconds: 4),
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
        );
      }),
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
