import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/generate_plans.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../../geminl_meal/new/views/home_page_meal.dart';
import '../../widget/find_eat_cell.dart';
import '../../widget/normal_button.dart';
// import '../../common_widget/round_button.dart';
import '../main_tab/select_view.dart';
import 'meal_food_details_view.dart';
import 'meal_schedule_store.dart';
import 'meal_schedule_view.dart';
import 'meal_type_labels.dart';
import 'models/meal_schedule_entry.dart';

class MealPlannerView extends StatefulWidget {
  const MealPlannerView({super.key});

  @override
  State<MealPlannerView> createState() => _MealPlannerViewState();
}

class _MealPlannerViewState extends State<MealPlannerView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMealType = 'All';
  String _searchQuery = '';

  List get findEatArr {
    final l10n = AppLocalizations.of(context);
    return [
      {
        "name": l10n.mealTypeBreakfast,
        "image": "assets/images/m_3.png",
        "number": l10n.mealPlannerFoodsCount(120),
      },
      {
        "name": l10n.mealTypeLunch,
        "image": "assets/images/m_4.png",
        "number": l10n.mealPlannerFoodsCount(130),
      },
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    await MealScheduleStore.load();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openMealFoodDetails(Map fObj) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealFoodDetailsView(eObj: fObj),
      ),
    );
    await _loadEntries();
  }

  List<MealScheduleEntry> get _visibleEntries {
    final entries = MealScheduleStore.byDate(DateTime.now());
    final query = _searchQuery.trim().toLowerCase();
    return entries.where((entry) {
      final matchesType =
          _selectedMealType == 'All' || entry.mealType == _selectedMealType;
      final matchesQuery =
          query.isEmpty || entry.foodName.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();
  }

  void _toggleDone(MealScheduleEntry entry) {
    MealScheduleStore.update(entry.copyWith(done: !entry.done));
    setState(() {});
  }

  void _deleteEntry(MealScheduleEntry entry) {
    MealScheduleStore.remove(entry.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final visibleEntries = _visibleEntries;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: Semantics(
          button: true,
          label: l10n.back,
          child: ExcludeSemantics(
            child: InkWell(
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
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          l10n.mealPlanner,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'Khand',
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.mealPlannerMoreOptions,
            child: ExcludeSemantics(
              child: InkWell(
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
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.mealPlannerNutritionTitle,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Khand',
                        ),
                      ),
                      Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          // gradient: LinearGradient(colors: TColor.primaryG1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: AppColor.primaryColor1,
                            width: 1.5,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            items: [l10n.weekly, l10n.monthly]
                                .map(
                                  (name) => DropdownMenuItem(
                                    value: name,
                                    child: Text(
                                      name,
                                      style: TextStyle(
                                        color: AppColor.primaryColor4,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {},
                            icon: Icon(
                              Icons.expand_more,
                              color: AppColor.primaryText,
                            ),
                            hint: Text(
                              l10n.weekly,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColor.primaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    padding: const EdgeInsets.only(left: 15),
                    height: media.width * 0.5,
                    width: double.maxFinite,
                    child: LineChart(
                      LineChartData(
                        // showingTooltipIndicators:
                        //     showingTooltipOnSpots.map((index) {
                        //   return ShowingTooltipIndicators([
                        //     LineBarSpot(
                        //       tooltipsOnBar,
                        //       lineBarsData.indexOf(tooltipsOnBar),
                        //       tooltipsOnBar.spots[index],
                        //     ),
                        //   ]);
                        // }).toList(),
                        lineTouchData: LineTouchData(
                          enabled: true,
                          handleBuiltInTouches: false,
                          touchCallback: (
                            FlTouchEvent event,
                            LineTouchResponse? response,
                          ) {
                            // if (response == null || response.lineBarSpots == null) {
                            //   return;
                            // }
                            // if (event is FlTapUpEvent) {
                            //   final spotIndex =
                            //       response.lineBarSpots!.first.spotIndex;
                            //   showingTooltipOnSpots.clear();
                            //   setState(() {
                            //     showingTooltipOnSpots.add(spotIndex);
                            //   });
                            // }
                          },
                          mouseCursorResolver: (
                            FlTouchEvent event,
                            LineTouchResponse? response,
                          ) {
                            if (response == null ||
                                response.lineBarSpots == null) {
                              return SystemMouseCursors.basic;
                            }
                            return SystemMouseCursors.click;
                          },
                          getTouchedSpotIndicator: (
                            LineChartBarData barData,
                            List<int> spotIndexes,
                          ) {
                            return spotIndexes.map((index) {
                              return TouchedSpotIndicatorData(
                                const FlLine(color: Colors.transparent),
                                FlDotData(
                                  show: true,
                                  getDotPainter:
                                      (spot, percent, barData, index) =>
                                          FlDotCirclePainter(
                                    radius: 3,
                                    color: AppColor.onPrimary,
                                    strokeWidth: 3,
                                    strokeColor: AppColor.primaryColor1,
                                  ),
                                ),
                              );
                            }).toList();
                          },
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) => AppColor.secondaryColor1,
                            tooltipRoundedRadius: 20,
                            getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                              return lineBarsSpot.map((lineBarSpot) {
                                return LineTooltipItem(
                                  l10n.mealPlannerMinsAgo(
                                    lineBarSpot.x.toInt(),
                                  ),
                                  TextStyle(
                                    color: AppColor.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: lineBarsData1,
                        minY: -0.5,
                        maxY: 110,
                        titlesData: FlTitlesData(
                          show: true,
                          leftTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(sideTitles: bottomTitles),
                          rightTitles: AxisTitles(sideTitles: rightTitles),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawHorizontalLine: true,
                          horizontalInterval: 25,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: AppColor.gray.withValues(alpha: 0.15),
                              strokeWidth: 2,
                            );
                          },
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: Colors.transparent),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.mealPlannerDailySchedule,
                          style: TextStyle(
                            color: AppColor.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          height: 30,
                          child: NormalButton(
                            textColor: AppColor.primaryText,
                            text: l10n.check,
                            onPressed: () {
                              //Go to next page
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const MealScheduleView(),
                                ),
                              );
                            },
                            backgroundColor: AppColor.white,
                            widthSize: 68,
                            heightSize: 28,
                            borderColor: AppColor.primaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.mealPlannerTodayMeals,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          // gradient: LinearGradient(colors: TColor.primaryG1),
                          border: Border.all(
                            color: AppColor.primaryColor1,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedMealType,
                            items: <String>[
                              'All',
                              ...MealScheduleEntry.mealTypes,
                            ]
                                .map(
                                  (name) => DropdownMenuItem(
                                    value: name,
                                    child: Text(
                                      name == 'All'
                                          ? l10n.mealPlannerFilterAll
                                          : mealTypeLabel(l10n, name),
                                      style: TextStyle(
                                        color: AppColor.primaryColor4,
                                        fontSize: 14,
                                        fontFamily:
                                            AppStrings.fontFamilyPoppins,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) {
                                return;
                              }
                              setState(() {
                                _selectedMealType = value;
                              });
                            },
                            icon: Icon(
                              Icons.expand_more,
                              color: AppColor.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: AppColor.shadow, blurRadius: 2),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColor.gray,
                          size: 22,
                        ),
                        hintText: l10n.mealSearchMeals,
                        hintStyle: TextStyle(
                          color: AppColor.gray.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: media.width * 0.03),
                  if (visibleEntries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          l10n.mealPlannerEmptyToday,
                          style: TextStyle(
                            color: AppColor.gray,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: visibleEntries.length,
                      itemBuilder: (context, index) {
                        final entry = visibleEntries[index];
                        return _MealScheduleTile(
                          entry: entry,
                          onToggleDone: () => _toggleDone(entry),
                          onDelete: () => _deleteEntry(entry),
                        );
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealPlannerFindSomethingToEat,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
            ),
            SizedBox(
              height: media.width * 0.6,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: findEatArr.length,
                itemBuilder: (context, index) {
                  var fObj = findEatArr[index] as Map? ?? {};
                  return InkWell(
                    onTap: () {
                      _openMealFoodDetails(fObj);
                    },
                    child: FindEatCell(
                      fObj: fObj,
                      index: index,
                      onSelect: () => _openMealFoodDetails(fObj),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealPlannerPlanGenerator,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: media.width * 0.37,
                child: PlanGeneratorWidget(
                  titleText: l10n.mealPlannerPlanGenerator,
                  subTitleText: l10n.mealPlannerCustomizedPlans,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return const MealHomePage();
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }

  List<LineChartBarData> get lineBarsData1 => [lineChartBarData1_1];

  LineChartBarData get lineChartBarData1_1 => LineChartBarData(
        isCurved: true,
        color: AppColor.primaryColor4,
        barWidth: 2,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
            radius: 3,
            color: AppColor.onPrimary,
            strokeWidth: 1,
            strokeColor: AppColor.secondaryColor5,
          ),
        ),
        belowBarData: BarAreaData(show: false),
        spots: const [
          FlSpot(1, 35),
          FlSpot(2, 70),
          FlSpot(3, 40),
          FlSpot(4, 80),
          FlSpot(5, 25),
          FlSpot(6, 70),
          FlSpot(7, 35),
        ],
      );

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: 20,
        reservedSize: 40,
      );

  Widget rightTitleWidgets(double value, TitleMeta meta) {
    String text;
    switch (value.toInt()) {
      case 0:
        text = '0%';
        break;
      case 20:
        text = '20%';
        break;
      case 40:
        text = '40%';
        break;
      case 60:
        text = '60%';
        break;
      case 80:
        text = '80%';
        break;
      case 100:
        text = '100%';
        break;
      default:
        return Container();
    }

    return Text(
      text,
      style: TextStyle(
        color: AppColor.gray,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        fontFamily: AppStrings.fontFamilyPoppins,
      ),
      textAlign: TextAlign.center,
    );
  }

  SideTitles get bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 1,
        getTitlesWidget: bottomTitleWidgets,
      );

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: AppColor.gray,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      fontFamily: AppStrings.fontFamilyPoppins,
    );
    final l10n = AppLocalizations.of(context);
    Widget text;
    switch (value.toInt()) {
      case 1:
        text = Text(l10n.sunday, style: style);
        break;
      case 2:
        text = Text(l10n.monday, style: style);
        break;
      case 3:
        text = Text(l10n.tuesday, style: style);
        break;
      case 4:
        text = Text(l10n.wednesday, style: style);
        break;
      case 5:
        text = Text(l10n.thursday, style: style);
        break;
      case 6:
        text = Text(l10n.friday, style: style);
        break;
      case 7:
        text = Text(l10n.saturday, style: style);
        break;
      default:
        text = const Text('');
        break;
    }

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}

class _MealScheduleTile extends StatelessWidget {
  const _MealScheduleTile({
    required this.entry,
    required this.onToggleDone,
    required this.onDelete,
  });

  final MealScheduleEntry entry;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: AppColor.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.primaryColor4.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant,
              color: AppColor.primaryText,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.foodName,
                  style: TextStyle(
                    color: entry.done ? AppColor.gray : AppColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyPoppins,
                    decoration: entry.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${mealTypeLabel(l10n, entry.mealType)} | "
                  "${entry.calories} ${l10n.mealKcalUnit}",
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: entry.done
                ? l10n.mealPlannerMarkAsNotDone
                : l10n.mealPlannerMarkAsDone,
            onPressed: onToggleDone,
            icon: Icon(
              entry.done ? Icons.check_circle : Icons.check_circle_outline,
              color: entry.done ? AppColor.primaryText : AppColor.gray,
            ),
          ),
          IconButton(
            tooltip: l10n.mealPlannerDeleteMeal,
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: AppColor.gray),
          ),
        ],
      ),
    );
  }
}
