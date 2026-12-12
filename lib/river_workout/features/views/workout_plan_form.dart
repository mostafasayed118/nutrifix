import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:nutrifix/widget/ai_model_dropdown.dart';
import 'package:nutrifix/widget/custom_input_field.dart';
import 'package:nutrifix/widget/normal_button.dart';

class WorkoutPlanForm extends ConsumerStatefulWidget {
  const WorkoutPlanForm({super.key});

  @override
  ConsumerState<WorkoutPlanForm> createState() => _WorkoutPlanFormState();
}

class _WorkoutPlanFormState extends ConsumerState<WorkoutPlanForm> {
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
    final WorkoutPlanState workoutState = ref.watch(workoutPlanProvider);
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
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiWorkoutFormTitle),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      body: workoutState.isLoading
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
                        label: fieldLabels[entry.key] ?? entry.key,
                        controller: entry.value,
                        requireValidator: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.aiWorkoutFieldRequired(
                              fieldLabels[entry.key] ?? entry.key,
                            );
                          }
                          return null;
                        },
                        prefix: Image.asset(
                          _iconMapping[entry.key] ?? '',
                          width: MediaQuery.sizeOf(context).width * 0.06,
                          height: MediaQuery.sizeOf(context).width * 0.06,
                          fit: BoxFit.contain,
                        ),
                        keyboardType:
                            keyboardTypes[entry.key] ?? TextInputType.text,
                      );
                    }),
                    const SizedBox(height: 20),
                    const AiModelDropdown(),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: context.appColors.primaryText,
                      text: l10n.aiWorkoutGenerateButton,
                      onPressed: () async {
                        if (!await AiConsent.ensureAccepted(context)) return;
                        if (!mounted) return;
                        final form = _formKey.currentState;
                        if (form == null || !form.validate()) return;
                        final inputs = _controllers.map(
                          (key, value) => MapEntry(key, value.text),
                        );
                        await ref
                            .read(workoutPlanProvider.notifier)
                            .generateWorkoutPlan(inputs);
                        if (!mounted || !context.mounted) return;
                        final WorkoutPlanState result =
                            ref.read(workoutPlanProvider);
                        if (result.plan != null) {
                          AppRoutes.navigate(
                              context, AppRoutes.workoutPlanResult);
                        } else if (result.errorMessage.isNotEmpty) {
                          showAppSnackBar(
                            l10n.commonError,
                            result.errorMessage,
                            success: false,
                            duration: const Duration(seconds: 4),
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
