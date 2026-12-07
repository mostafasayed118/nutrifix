import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/workout_tracker/exercises_step_details.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_view.dart';
import 'package:nutrifix/widget/icon_title_next_row.dart';
import 'package:nutrifix/widget/normal_button.dart';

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
    // Equipment/exercises/difficulty come from the scheduled entry when the
    // creating flow recorded them; nothing is invented when they are absent.
    final equipment = widget.dObj["equipment"] is List
        ? (widget.dObj["equipment"] as List)
            .map((item) => item.toString())
            .where((item) => item.trim().isNotEmpty)
            .toList()
        : const <String>[];
    final difficulty = widget.dObj["difficulty"]?.toString().trim() ?? '';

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

    final exerciseList = widget.dObj["exerciseList"] is List
        ? [
            for (final item in widget.dObj["exerciseList"] as List)
              if (item is Map) Map<String, dynamic>.from(item),
          ]
        : const <Map<String, dynamic>>[];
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
                      if (difficulty.isNotEmpty) ...[
                        IconTitleNextRow(
                          icon: "assets/images/difficulty.png",
                          title: l10n.workoutDifficulty,
                          time: difficulty,
                          color: AppColor.primaryColor1.withValues(alpha: 0.4),
                        ),
                        SizedBox(height: media.width * 0.05),
                      ],
                      if (equipment.isNotEmpty) ...[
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
                              l10n.workoutItemsCount(equipment.length),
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
                            itemCount: equipment.length,
                            itemBuilder: (context, index) {
                              return Container(
                                margin: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: media.width * 0.35,
                                      width: media.width * 0.35,
                                      decoration: BoxDecoration(
                                        color: AppColor.gray
                                            .withValues(alpha: 0.05),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.fitness_center,
                                        size: media.width * 0.2,
                                        color: AppColor.primaryText,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        equipment[index],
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
                      ],
                      if (exerciseList.isNotEmpty) ...[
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
                          ],
                        ),
                        ListView.builder(
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: exerciseList.length,
                          itemBuilder: (context, index) {
                            final exercise = exerciseList[index];
                            return ListTile(
                              leading: const Icon(Icons.fitness_center),
                              title: Text(exercise["name"]?.toString() ?? ''),
                              trailing: (exercise["detail"]
                                          ?.toString()
                                          .trim()
                                          .isNotEmpty ??
                                      false)
                                  ? Text(exercise["detail"].toString())
                                  : null,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ExercisesStepDetails(
                                      eObj: exercise,
                                      entryId: entryId,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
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
