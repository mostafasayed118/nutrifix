import 'dart:math' as math;

import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/home/workout_trend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class WorkoutProgressCard extends StatefulWidget {
  const WorkoutProgressCard({
    super.key,
    required this.monthly,
    required this.trend,
    required this.onRangeChanged,
    required this.width,
  });

  final bool monthly;
  final WorkoutTrend trend;
  final ValueChanged<bool> onRangeChanged;
  final double width;

  @override
  State<WorkoutProgressCard> createState() => _WorkoutProgressCardState();
}

class _WorkoutProgressCardState extends State<WorkoutProgressCard> {
  List<int> showingTooltipOnSpots = [];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trendSpots = <FlSpot>[
      for (var i = 0; i < widget.trend.values.length; i++)
        FlSpot(i.toDouble(), widget.trend.values[i].toDouble()),
    ];
    final trendMaxY = math.max(4.0, widget.trend.maxValue * 1.25);
    final progressBarsData = [
      LineChartBarData(
        spots: trendSpots,
        isCurved: true,
        barWidth: 4,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [
              AppColor.primaryColor1.withValues(alpha: 0.4),
              AppColor.primaryColor2.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        color: AppColor.primaryColor4.withValues(alpha: 0.4),
      ),
    ];

    final tooltipsOnBar = progressBarsData[0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.workoutProgress,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColor.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppColor.primaryColor1,
                  width: 2,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  value:
                      widget.monthly ? AppStrings.monthly : AppStrings.weekly,
                  items: [AppStrings.weekly, AppStrings.monthly]
                      .map(
                        (name) => DropdownMenuItem(
                          value: name,
                          child: Text(
                            name,
                            style: TextStyle(
                              color: AppColor.primaryColor4,
                              fontSize: 14,
                              fontFamily: AppStrings.fontFamilyHind,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      showingTooltipOnSpots.clear();
                    });
                    widget.onRangeChanged(
                      value == AppStrings.monthly,
                    );
                  },
                  icon: Icon(
                    Icons.expand_more,
                    color: AppColor.primaryText,
                  ),
                  hint: Text(
                    AppStrings.weekly,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColor.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppStrings.fontFamilyHind,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: widget.width * 0.05),
        Container(
          padding: const EdgeInsets.only(left: 15),
          height: widget.width * 0.5,
          width: double.maxFinite,
          child: LineChart(
            LineChartData(
              showingTooltipIndicators: showingTooltipOnSpots.map((
                index,
              ) {
                if (index >= tooltipsOnBar.spots.length) {
                  return const ShowingTooltipIndicators([]);
                }
                return ShowingTooltipIndicators([
                  LineBarSpot(
                    tooltipsOnBar,
                    progressBarsData.indexOf(tooltipsOnBar),
                    tooltipsOnBar.spots[index],
                  ),
                ]);
              }).toList(),
              lineTouchData: LineTouchData(
                enabled: true,
                handleBuiltInTouches: false,
                touchCallback:
                    (FlTouchEvent event, LineTouchResponse? response) {
                  if (response == null || response.lineBarSpots == null) {
                    return;
                  }
                  if (event is FlTapUpEvent) {
                    final spotIndex = response.lineBarSpots!.first.spotIndex;
                    showingTooltipOnSpots.clear();
                    setState(() {
                      showingTooltipOnSpots.add(spotIndex);
                    });
                  }
                },
                mouseCursorResolver:
                    (FlTouchEvent event, LineTouchResponse? response) {
                  if (response == null || response.lineBarSpots == null) {
                    return SystemMouseCursors.basic;
                  }
                  return SystemMouseCursors.click;
                },
                getTouchedSpotIndicator:
                    (LineChartBarData barData, List<int> spotIndexes) {
                  return spotIndexes.map((index) {
                    return TouchedSpotIndicatorData(
                      const FlLine(color: Colors.transparent),
                      FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) =>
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
                  getTooltipColor: (_) => AppColor.primaryColor1,
                  tooltipRoundedRadius: 20,
                  getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                    return lineBarsSpot.map((lineBarSpot) {
                      return LineTooltipItem(
                        l10n.homeMinsAgo(lineBarSpot.x.toInt()),
                        TextStyle(
                          color: AppColor.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: progressBarsData,
              minY: 0,
              maxY: trendMaxY,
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
      ],
    );
  }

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
      style: TextStyle(color: AppColor.gray, fontSize: 12),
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
      fontSize: 12,
      fontWeight: FontWeight.w500,
      fontFamily: AppStrings.fontFamilyHind,
    );
    final index = value.toInt();
    final labels = widget.trend.labels;
    final text = index >= 0 && index < labels.length
        ? Text(labels[index], style: style)
        : const Text('');

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}
