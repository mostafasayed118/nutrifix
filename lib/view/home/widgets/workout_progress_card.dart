import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/workout_trend.dart';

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

  WorkoutTrend? _chartTrend;
  List<LineChartBarData> _chartBars = const <LineChartBarData>[];

  /// Rebuilds the chart bars only when the trend actually changes: tooltip
  /// taps also rebuild the card, and the spots/bars were allocated every time.
  void _ensureChartData() {
    if (identical(_chartTrend, widget.trend)) {
      return;
    }
    final trendSpots = <FlSpot>[
      for (var i = 0; i < widget.trend.values.length; i++)
        FlSpot(i.toDouble(), widget.trend.values[i].toDouble()),
    ];
    _chartTrend = widget.trend;
    _chartBars = [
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
              context.appColors.primaryColor1.withValues(alpha: 0.4),
              context.appColors.primaryColor2.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        color: context.appColors.primaryColor4.withValues(alpha: 0.4),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    _ensureChartData();
    final progressBarsData = _chartBars;
    final tooltipsOnBar = progressBarsData[0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context).workoutProgress,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.appColors.primaryColor1,
                  width: 2,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  value: widget.monthly
                      ? AppLocalizations.of(context).monthly
                      : AppLocalizations.of(context).weekly,
                  items: [
                    AppLocalizations.of(context).weekly,
                    AppLocalizations.of(context).monthly
                  ]
                      .map(
                        (name) => DropdownMenuItem(
                          value: name,
                          child: Text(
                            name,
                            style: TextStyle(
                              color: context.appColors.primaryColor4,
                              fontSize: 14,
                              fontFamily: AppConstants.fontFamilyBody,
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
                      value == AppLocalizations.of(context).monthly,
                    );
                  },
                  icon: Icon(
                    Icons.expand_more,
                    color: context.appColors.primaryText,
                  ),
                  hint: Text(
                    AppLocalizations.of(context).weekly,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColors.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyBody,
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
                          color: context.appColors.onPrimary,
                          strokeWidth: 3,
                          strokeColor: context.appColors.primaryColor1,
                        ),
                      ),
                    );
                  }).toList();
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => context.appColors.primaryColor1,
                  tooltipRoundedRadius: 20,
                  getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                    final labels = widget.trend.labels;
                    final values = widget.trend.values;
                    return lineBarsSpot.map((lineBarSpot) {
                      final index = lineBarSpot.spotIndex;
                      if (index < 0 ||
                          index >= labels.length ||
                          index >= values.length) {
                        return null;
                      }
                      return LineTooltipItem(
                        '${labels[index]}: ${values[index]}',
                        TextStyle(
                          color: context.appColors.onPrimary,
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
              maxY: _axisMaxY,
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
                horizontalInterval: _tickInterval,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: context.appColors.gray.withValues(alpha: 0.15),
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

  /// Top of the count axis: whole workouts, with headroom so the peak is not
  /// glued to the top edge.
  double get _axisMaxY => math.max(4.0, widget.trend.maxValue * 1.25);

  /// Distance between two right-axis ticks.
  ///
  /// The axis carries workout counts, so the step is always a whole number:
  /// a maximum of 1-5 still gets several labels instead of one tick every 20.
  double get _tickInterval {
    final rough = _axisMaxY / 4;
    if (_axisMaxY <= 5) {
      return 1;
    }
    if (rough <= 2) {
      return 2;
    }
    if (rough <= 5) {
      return 5;
    }
    if (rough <= 10) {
      return 10;
    }
    if (rough <= 25) {
      return 25;
    }
    return (rough / 25).ceilToDouble() * 25;
  }

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: _tickInterval,
        reservedSize: 40,
      );

  Widget rightTitleWidgets(double value, TitleMeta meta) {
    if (value != value.roundToDouble()) {
      return const SizedBox.shrink();
    }

    return Text(
      value.toInt().toString(),
      style: TextStyle(color: context.appColors.gray, fontSize: 12),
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
      color: context.appColors.gray,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      fontFamily: AppConstants.fontFamilyBody,
    );
    final index = value.toInt();
    final labels = widget.trend.labels;
    final text = index >= 0 && index < labels.length
        ? Text(labels[index], style: style)
        : const Text('');

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}
