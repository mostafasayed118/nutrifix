import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/exercises_set_section.dart';
import '../../widget/icon_title_next_row.dart';
import '../../widget/normal_button.dart';
import '../main_tab/select_view.dart';
import 'exercises_step_details.dart';
import 'workout_schedule_view.dart';

class WorkoutDetailView extends StatefulWidget {
  final Map dObj;
  const WorkoutDetailView({super.key, required this.dObj});

  @override
  State<WorkoutDetailView> createState() => _WorkoutDetailViewState();
}

class _WorkoutDetailViewState extends State<WorkoutDetailView> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final youArr = [
      {"image": "assets/images/barbell.png", "title": l10n.workoutItemBarbell},
      {
        "image": "assets/images/skipping_rope.png",
        "title": l10n.workoutItemSkippingRope,
      },
      {"image": "assets/images/bottle.png", "title": l10n.workoutItemBottle},
    ];

    final metrics = <String>[
      if (widget.dObj["exercises"]?.toString().trim().isNotEmpty ?? false)
        widget.dObj["exercises"].toString(),
      if (widget.dObj["time"]?.toString().trim().isNotEmpty ?? false)
        widget.dObj["time"].toString(),
      if (widget.dObj["duration"] is num)
        l10n.workoutRowDurationMinutes(
          (widget.dObj["duration"] as num).toInt().toString(),
        ),
      if (widget.dObj["calories"] is num)
        l10n.workoutCaloriesBurn((widget.dObj["calories"] as num).toInt()),
    ];
    final schedule = widget.dObj["schedule"]?.toString().trim() ?? '';
    final entryId = (widget.dObj["id"] as num?)?.toInt();

    final exercisesArr = [
      {
        "name": l10n.workoutSetNumber(1),
        "set": [
          {
            "image": "assets/images/warm_up.png",
            "title": l10n.workoutExerciseWarmUp,
            "value": "05:00",
          },
          {
            "image": "assets/images/jumping_jack.png",
            "title": l10n.workoutExerciseJumpingJack,
            "value": "12x",
          },
          {
            "image": "assets/images/skipping.png",
            "title": l10n.workoutExerciseSkipping,
            "value": "15x",
          },
          {
            "image": "assets/images/squats.png",
            "title": l10n.workoutExerciseSquats,
            "value": "20x",
          },
          {
            "image": "assets/images/arm_raises.png",
            "title": l10n.workoutExerciseArmRaises,
            "value": "00:53",
          },
          {
            "image": "assets/images/rest_and_drink.png",
            "title": l10n.workoutExerciseRestAndDrink,
            "value": "02:00",
          },
        ],
      },
      {
        "name": l10n.workoutSetNumber(2),
        "set": [
          {
            "image": "assets/images/incline_push_ups.png",
            "title": l10n.workoutExerciseInclinePushUps,
            "value": "12x",
          },
          {
            "image": "assets/images/push_ups.png",
            "title": l10n.workoutExercisePushUps,
            "value": "15x",
          },
          {
            "image": "assets/images/skipping.png",
            "title": l10n.workoutExerciseSkipping,
            "value": "15x",
          },
          {
            "image": "assets/images/squats.png",
            "title": l10n.workoutExerciseSquats,
            "value": "20x",
          },
          {
            "image": "assets/images/cobra_stretch.png",
            "title": l10n.workoutExerciseCobraStretch,
            "value": "20x",
          },
          {
            "image": "assets/images/rest_and_drink.png",
            "title": l10n.workoutExerciseRestAndDrink,
            "value": "03:00",
          },
        ],
      },
    ];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: AppColor.primaryG1),
      ),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.transparent,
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
                    AppAssets.leftArrowIcon,
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              actions: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SelectView(),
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
                      width: 32,
                      height: 32,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              leadingWidth: 0,
              leading: Container(),
              expandedHeight: media.width * 0.5,
              flexibleSpace: Align(
                alignment: Alignment.center,
                child: Image.asset(
                  AppAssets.personOne,
                  width: media.width * 0.75,
                  height: media.width * 0.8,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ];
        },
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: AppColor.backgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 50,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColor.gray.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(height: media.width * 0.05),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.dObj["title"].toString(),
                                  style: TextStyle(
                                    color: AppColor.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (metrics.isNotEmpty)
                                  Text(
                                    metrics.join(' | '),
                                    style: TextStyle(
                                      color: AppColor.gray,
                                      fontSize: 12,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.workoutFavorite,
                            onPressed: () =>
                                setState(() => _isFavorite = !_isFavorite),
                            icon: Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: _isFavorite ? AppColor.red : AppColor.gray,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: media.width * 0.05),
                      if (schedule.isNotEmpty) ...[
                        IconTitleNextRow(
                          icon: "assets/images/time.png",
                          title: l10n.workoutScheduleWorkout,
                          time: schedule,
                          color: AppColor.primaryColor4.withValues(alpha: 0.4),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const WorkoutScheduleView(),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: media.width * 0.03),
                      ],
                      IconTitleNextRow(
                        icon: "assets/images/difficulty.png",
                        title: l10n.workoutDifficulty,
                        time: l10n.workoutBeginner,
                        color: AppColor.primaryColor1.withValues(alpha: 0.4),
                      ),
                      SizedBox(height: media.width * 0.05),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.workoutYouWillNeed,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                          Text(
                            l10n.workoutItemsCount(youArr.length),
                            style: TextStyle(
                              color: AppColor.gray,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: media.width * 0.5,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemCount: youArr.length,
                          itemBuilder: (context, index) {
                            var yObj = youArr[index] as Map? ?? {};
                            return Container(
                              margin: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: media.width * 0.35,
                                    width: media.width * 0.35,
                                    decoration: BoxDecoration(
                                      color:
                                          AppColor.gray.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      yObj["image"].toString(),
                                      width: media.width * 0.2,
                                      height: media.width * 0.2,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      yObj["title"].toString(),
                                      style: TextStyle(
                                        color: AppColor.black,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        fontFamily:
                                            AppStrings.fontFamilyPoppins,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: media.width * 0.05),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.workoutExercises,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                          Text(
                            l10n.workoutSetsCount(exercisesArr.length),
                            style: TextStyle(
                              color: AppColor.gray,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                        ],
                      ),
                      ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: exercisesArr.length,
                        itemBuilder: (context, index) {
                          var sObj = exercisesArr[index] as Map? ?? {};
                          return ExercisesSetSection(
                            sObj: sObj,
                            onPressed: (obj) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ExercisesStepDetails(
                                    eObj: obj,
                                    entryId: entryId,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      SizedBox(height: media.width * 0.1),
                    ],
                  ),
                ),
                SafeArea(
                  // bottom: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.end,
                    // crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 65,
                          vertical: 20,
                        ),
                        child: NormalButton(
                          textColor: AppColor.primaryText,
                          text: l10n.startWorkout,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ExercisesStepDetails(
                                  eObj: {"title": l10n.workoutExerciseWarmUp},
                                  entryId: entryId,
                                ),
                              ),
                            );
                          },
                          backgroundColor: AppColor.white,
                          widthSize: 200,
                          heightSize: 50,
                          borderColor: AppColor.primaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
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
