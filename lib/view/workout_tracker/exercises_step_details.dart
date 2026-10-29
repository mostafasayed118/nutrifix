import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';

import '../../core/helper/show_snack_bar.dart';
import '../../core/utils/app_colors.dart';
import '../../widget/normal_button.dart';
import '../../widget/step_detail_row.dart';
import '../main_tab/select_view.dart';
import 'models/workout_schedule_entry.dart';
import 'workout_schedule_store.dart';

class ExercisesStepDetails extends StatefulWidget {
  final Map eObj;
  final int? entryId;
  const ExercisesStepDetails({super.key, required this.eObj, this.entryId});

  @override
  State<ExercisesStepDetails> createState() => _ExercisesStepDetailsState();
}

class _ExercisesStepDetailsState extends State<ExercisesStepDetails> {
  List _buildStepArr(AppLocalizations l10n) => [
        {
          "no": "01",
          "title": l10n.workoutStepSpreadArmsTitle,
          "detail": l10n.workoutStepSpreadArmsDetail,
        },
        {
          "no": "02",
          "title": l10n.workoutStepRestAtToeTitle,
          "detail": l10n.workoutStepRestAtToeDetail,
        },
        {
          "no": "03",
          "title": l10n.workoutStepAdjustFootTitle,
          "detail": l10n.workoutStepAdjustFootDetail,
        },
        {
          "no": "04",
          "title": l10n.workoutStepClappingTitle,
          "detail": l10n.workoutStepClappingDetail,
        },
      ];

  Future<void> _saveCompletion() async {
    await WorkoutScheduleStore.load();
    final entryId = widget.entryId;
    WorkoutScheduleEntry? entry;
    if (entryId != null) {
      for (final item in WorkoutScheduleStore.entries) {
        if (item.id == entryId) {
          entry = item;
          break;
        }
      }
    } else {
      final todayEntries = WorkoutScheduleStore.byDate(DateTime.now());
      if (todayEntries.isNotEmpty) {
        entry = todayEntries.last;
      }
    }
    if (!mounted) {
      return;
    }
    if (entry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).workoutOpenFromSchedule,
          ),
        ),
      );
      return;
    }
    try {
      await WorkoutScheduleStore.update(entry.copyWith(done: true));
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).errorMessage,
        AppColor.red,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final stepArr = _buildStepArr(l10n);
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
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.closeIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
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
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                      "assets/images/Video_Section.png",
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
                    fontFamily: AppStrings.fontFamilyHind,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
                l10n.workoutDescriptionText, // come from api
                trimLines: 4,
                colorClickableText: AppColor.red,
                trimMode: TrimMode.Line,
                trimCollapsedText: l10n.workoutReadMore,
                trimExpandedText: l10n.workoutReadLess,
                style: TextStyle(
                  color: AppColor.gray,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppStrings.fontFamilyHind,
                ),
                moreStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primaryColor4,
                ),
              ),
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
                      fontFamily: AppStrings.fontFamilyHind,
                    ),
                  ),
                ],
              ),
              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: stepArr.length,
                itemBuilder: ((context, index) {
                  var sObj = stepArr[index] as Map? ?? {};

                  return StepDetailRow(
                    sObj: sObj,
                    isLast: stepArr.last == sObj,
                  );
                }),
              ),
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
