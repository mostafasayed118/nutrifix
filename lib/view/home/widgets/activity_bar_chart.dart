import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/view/home/workout_trend.dart';

class ActivityBarChart extends StatelessWidget {
  const ActivityBarChart({
    super.key,
    required this.width,
    required this.trend,
    required this.maxY,
    required this.rangeTarget,
    required this.tooltipTitles,
    required this.touchedIndex,
    required this.onTouched,
  });

  final double width;
  final WorkoutTrend trend;
  final double maxY;
  final int rangeTarget;
  final List<String> tooltipTitles;
  final int touchedIndex;
  final ValueChanged<int> onTouched;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: width * 0.5,
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 0,
      ),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: context.appColors.shadow, blurRadius: 3),
        ],
      ),
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (rangeTarget > 0)
                HorizontalLine(
                  y: rangeTarget.toDouble(),
                  color: context.appColors.primaryColor1.withValues(alpha: 0.5),
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                ),
            ],
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.grey,
              tooltipHorizontalAlignment: FLHorizontalAlignment.right,
              tooltipMargin: 10,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final index = group.x;
                final titles = tooltipTitles;
                final title = index < titles.length ? titles[index] : '';
                final values = trend.values;
                final value = index < values.length ? values[index] : 0;
                return BarTooltipItem(
                  '$title\n',
                  TextStyle(
                    color: context.appColors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  children: <TextSpan>[
                    TextSpan(
                      text: value.toString(),
                      style: TextStyle(
                        color: context.appColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              },
            ),
            touchCallback: (FlTouchEvent event, barTouchResponse) {
              if (!event.isInterestedForInteractions ||
                  barTouchResponse == null ||
                  barTouchResponse.spot == null) {
                onTouched(-1);
                return;
              }
              onTouched(barTouchResponse.spot!.touchedBarGroupIndex);
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) =>
                    _getTitles(context, value, meta),
                reservedSize: 38,
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: _showingGroups(context, maxY),
          gridData: const FlGridData(show: false),
        ),
      ),
    );
  }

  Widget _getTitles(BuildContext context, double value, TitleMeta meta) {
    var style = TextStyle(
      color: context.appColors.gray,
      fontWeight: FontWeight.w500,
      fontSize: 13,
      fontFamily: AppConstants.fontFamilyBody,
    );
    final index = value.toInt();
    final labels = trend.labels;
    final text = index >= 0 && index < labels.length
        ? Text(labels[index], style: style)
        : Text('', style: style);
    return SideTitleWidget(axisSide: meta.axisSide, space: 18, child: text);
  }

  List<BarChartGroupData> _showingGroups(BuildContext context, double maxY) =>
      List.generate(trend.values.length, (i) {
        return _makeGroupData(
          context,
          i,
          trend.values[i].toDouble(),
          i.isEven ? context.appColors.primaryG6 : context.appColors.primaryG7,
          isTouched: i == touchedIndex,
          maxY: maxY,
        );
      });

  BarChartGroupData _makeGroupData(
    BuildContext context,
    int x,
    double y,
    List<Color> barColor, {
    bool isTouched = false,
    double width = 23,
    double maxY = 20,
    List<int> showTooltips = const [],
  }) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: isTouched ? y + 1 : y,
          gradient: LinearGradient(
            colors: barColor,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          width: width,
          borderSide: isTouched
              ? BorderSide(color: context.appColors.primaryColor1)
              : BorderSide(color: context.appColors.onPrimary, width: 0),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: context.appColors.black.withValues(alpha: 0.06),
          ),
        ),
      ],
      showingTooltipIndicators: showTooltips,
    );
  }
}
