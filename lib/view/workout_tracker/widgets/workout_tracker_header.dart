import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

/// App bar of the workout tracker with its back and overflow actions.
class WorkoutTrackerTopBar extends StatelessWidget {
  const WorkoutTrackerTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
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
        AppStrings.workoutTracker,
        style: TextStyle(
          color: AppColor.onPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontFamily: AppStrings.fontFamilyPoppins,
        ),
      ),
      actions: [
        InkWell(
          onTap: () {
            AppRoutes.navigateToSelectView(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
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
    );
  }
}

/// Two-series weekly workout chart in the collapsing header.
class WorkoutChartSliver extends StatelessWidget {
  const WorkoutChartSliver({
    super.key,
    required this.contentWidth,
    required this.weeklyCounts,
    required this.doneCounts,
    required this.chartMaxY,
  });

  final double contentWidth;
  final List<int> weeklyCounts;
  final List<int> doneCounts;
  final double chartMaxY;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      leadingWidth: 0,
      leading: const SizedBox(),
      expandedHeight: (contentWidth * 0.5).clamp(200.0, 320.0),
      flexibleSpace: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: (contentWidth * 0.5).clamp(200.0, 320.0),
        width: double.maxFinite,
        child: LineChart(
          LineChartData(
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: _lineBarsData(),
            minY: 0,
            maxY: chartMaxY,
            titlesData: FlTitlesData(
              show: true,
              leftTitles: const AxisTitles(),
              topTitles: const AxisTitles(),
              bottomTitles: AxisTitles(sideTitles: _bottomTitles),
              rightTitles: AxisTitles(sideTitles: _rightTitles),
            ),
            gridData: FlGridData(
              show: true,
              drawHorizontalLine: true,
              horizontalInterval: 1,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: AppColor.white.withValues(alpha: 0.15),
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
    );
  }

  List<LineChartBarData> _lineBarsData() => [
        _barData(weeklyCounts, AppColor.white, 4),
        _barData(
          doneCounts,
          AppColor.white.withValues(alpha: 0.5),
          2,
        ),
      ];

  LineChartBarData _barData(List<int> counts, Color color, double width) {
    return LineChartBarData(
      isCurved: true,
      color: color,
      barWidth: width,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
      spots: [
        for (var index = 0; index < counts.length; index++)
          FlSpot((index + 1).toDouble(), counts[index].toDouble()),
      ],
    );
  }

  SideTitles get _rightTitles => SideTitles(
        getTitlesWidget: _rightTitleWidgets,
        showTitles: true,
        interval: 1,
        reservedSize: 24,
      );

  Widget _rightTitleWidgets(double value, TitleMeta meta) {
    return Text(
      value.toInt().toString(),
      style: TextStyle(
        color: AppColor.white,
        fontSize: 12,
        fontFamily: AppStrings.fontFamilyBody,
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.center,
    );
  }

  SideTitles get _bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 1,
        getTitlesWidget: _bottomTitleWidgets,
      );

  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: AppColor.white,
      fontSize: 12,
      fontFamily: AppStrings.fontFamilyBody,
      fontWeight: FontWeight.w500,
    );
    Widget text;
    switch (value.toInt()) {
      case 1:
        text = Text(AppStrings.sunday, style: style);
        break;
      case 2:
        text = Text(AppStrings.monday, style: style);
        break;
      case 3:
        text = Text(AppStrings.tuesday, style: style);
        break;
      case 4:
        text = Text(AppStrings.wednesday, style: style);
        break;
      case 5:
        text = Text(AppStrings.thursday, style: style);
        break;
      case 6:
        text = Text(AppStrings.friday, style: style);
        break;
      case 7:
        text = Text(AppStrings.saturday, style: style);
        break;
      default:
        text = const Text('');
        break;
    }

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}
