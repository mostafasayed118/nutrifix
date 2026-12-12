import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/widget/ai_model_dropdown.dart';
import 'package:nutrifix/widget/custom_input_field.dart';
import 'package:nutrifix/widget/normal_button.dart';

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
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiMealFormTitle),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      body: mealState.isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                    context.appColors.primaryColor1),
                backgroundColor: context.appColors.backgroundColor,
                strokeWidth: 5,
                semanticsLabel: l10n.commonLoading,
                semanticsValue: l10n.commonLoading,
                value: null,
                color: context.appColors.primaryColor1,
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ..._controllers.entries.map((entry) {
                      return CustomInputField(
                        keyboardType:
                            keyboardTypes[entry.key] ?? TextInputType.text,
                        prefix: Icon(
                          _iconMapping[entry.key] ?? Icons.question_mark,
                          color: context.appColors.primaryColor4,
                        ),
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
                      textColor: context.appColors.primaryText,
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
                          showAppSnackBar(
                            l10n.commonError,
                            result.errorMessage,
                            success: false,
                            duration: const Duration(seconds: 3),
                            margin: 20,
                          );
                        }
                      },
                      backgroundColor: context.appColors.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: context.appColors.primaryText,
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
