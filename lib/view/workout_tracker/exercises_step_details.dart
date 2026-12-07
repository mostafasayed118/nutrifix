import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/finished_workout_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/step_detail_row.dart';
import 'package:readmore/readmore.dart';

class ExercisesStepDetails extends ConsumerStatefulWidget {
  final Map eObj;
  final int? entryId;
  const ExercisesStepDetails({super.key, required this.eObj, this.entryId});

  @override
  ConsumerState<ExercisesStepDetails> createState() =>
      _ExercisesStepDetailsState();
}

class _ExercisesStepDetailsState extends ConsumerState<ExercisesStepDetails> {
  /// Steps come from the exercise data when provided; the same generic
  /// steps must never be shown for every exercise as if they applied.
  List<ExerciseStep> _stepArr() {
    final raw = widget.eObj["steps"];
    if (raw is! List) {
      return const [];
    }
    return <ExerciseStep>[
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map)
          ExerciseStep(
            number: (i + 1).toString().padLeft(2, '0'),
            title: (raw[i] as Map)["title"]?.toString() ?? '',
            detail: (raw[i] as Map)["detail"]?.toString() ?? '',
          ),
    ];
  }

  Future<void> _saveCompletion() async {
    final repository = ref.read(workoutScheduleProvider);
    await repository.load();
    final entryId = widget.entryId;
    WorkoutScheduleEntry? entry;
    if (entryId != null) {
      for (final item in repository.entries) {
        if (item.id == entryId) {
          entry = item;
          break;
        }
      }
    }
    // No fallback to some other entry: without the originating entry id we
    // cannot know which workout the user just finished, so marking an
    // arbitrary one done would corrupt the schedule.
    if (!mounted) {
      return;
    }
    if (entry == null) {
      showAppMessage(
        AppLocalizations.of(context).workoutOpenFromSchedule,
        success: false,
      );
      return;
    }
    final completed = entry.copyWith(done: true);
    try {
      await repository.update(completed);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => FinishedWorkoutView(entry: completed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final stepArr = _stepArr();
    final description = widget.eObj["description"]?.toString().trim() ?? '';
    final mediaImage = widget.eObj["image"]?.toString().trim() ?? '';
    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          icon: Image.asset(
            AppAssets.closeIcon,
            width: 30,
            height: 30,
            fit: BoxFit.contain,
          ),
          onTap: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mediaImage.isNotEmpty) ...[
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: media.width,
                      height: media.width * 0.42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: AppColor.primaryG1,
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Image.asset(
                        mediaImage,
                        width: media.width,
                        height: media.width * 0.43,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Container(
                      width: media.width,
                      height: media.width * 0.43,
                      decoration: BoxDecoration(
                        color: AppColor.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
              ],
              Text(
                widget.eObj["title"].toString(),
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
              if (widget.eObj["value"]?.toString().trim().isNotEmpty ??
                  false) ...[
                const SizedBox(height: 4),
                Text(
                  widget.eObj["value"].toString(),
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: 13,
                    fontFamily: AppStrings.fontFamilyBody,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (description.isNotEmpty) ...[
                const SizedBox(height: 15),
                Text(
                  l10n.workoutDescriptions,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 4),
                ReadMoreText(
                  description,
                  trimLines: 4,
                  colorClickableText: AppColor.red,
                  trimMode: TrimMode.Line,
                  trimCollapsedText: l10n.workoutReadMore,
                  trimExpandedText: l10n.workoutReadLess,
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                  moreStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColor.primaryColor4,
                  ),
                ),
              ],
              if (stepArr.isNotEmpty) ...[
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.workoutHowToDoIt,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                    Text(
                      l10n.workoutStepsCount(stepArr.length),
                      style: TextStyle(
                        color: AppColor.gray,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                  ],
                ),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: stepArr.length,
                  itemBuilder: ((context, index) {
                    final step = stepArr[index];

                    return StepDetailRow(
                      step: step,
                      isLast: stepArr.last == step,
                    );
                  }),
                ),
              ],
              SizedBox(height: media.height * 0.02),
              NormalButton(
                textColor: AppColor.primaryText,
                text: l10n.save,
                onPressed: _saveCompletion,
                backgroundColor: AppColor.white,
                widthSize: 315,
                heightSize: 60,
                borderColor: AppColor.primaryText,
                fontSize: 32,
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}
