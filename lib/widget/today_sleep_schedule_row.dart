import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

/// Typed data for one today-sleep-schedule row.
class TodaySleepScheduleData {
  const TodaySleepScheduleData({
    this.image = '',
    this.name = '',
    this.time = '',
    this.duration = '',
  });

  final String image;
  final String name;
  final String time;
  final String duration;

  factory TodaySleepScheduleData.fromMap(Map<String, dynamic> map) {
    return TodaySleepScheduleData(
      image: map['image']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
    );
  }
}

class TodaySleepScheduleRow extends StatefulWidget {
  final TodaySleepScheduleData sObj;

  const TodaySleepScheduleRow({super.key, required this.sObj});

  @override
  State<TodaySleepScheduleRow> createState() => _TodaySleepScheduleRowState();
}

class _TodaySleepScheduleRowState extends State<TodaySleepScheduleRow> {
  bool positiveNotification = false;

  /// Formats the stored alarm time for display; an empty or unparseable
  /// value renders as-is instead of throwing (the old map rendering parsed
  /// the literal `null` text and crashed).
  String _formattedTime(String raw) {
    if (raw.trim().isEmpty) {
      return '';
    }
    try {
      return getStringDateToOtherFormate(raw);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: context.appColors.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          const SizedBox(width: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: widget.sObj.image.isEmpty
                ? const SizedBox(width: 40, height: 40)
                : Image.asset(
                    widget.sObj.image,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.sObj.name,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: isSmallScreen ? 12 : 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                    Text(
                      " | ${_formattedTime(widget.sObj.time)}",
                      style: TextStyle(
                        color: context.appColors.gray,
                        fontSize: isSmallScreen ? 10 : 12,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.sObj.duration,
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: isSmallScreen ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                key: const ValueKey('today-sleep-toggle-hit'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(
                  () => positiveNotification = !positiveNotification,
                ),
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Transform.scale(
                      scale: isSmallScreen ? 0.5 : 0.7,
                      child: CustomAnimatedToggleSwitch<bool>(
                        current: positiveNotification,
                        values: const [false, true],
                        dif: 0.0,
                        indicatorSize: const Size.square(30.0),
                        animationDuration: const Duration(milliseconds: 900),
                        animationCurve: Curves.linear,
                        onChanged: (b) =>
                            setState(() => positiveNotification = b),
                        iconBuilder: (context, local, global) {
                          return const SizedBox();
                        },
                        defaultCursor: SystemMouseCursors.click,
                        onTap: () {
                          setState(() {
                            positiveNotification = !positiveNotification;
                          });
                        },
                        iconsTappable: false,
                        wrapperBuilder: (context, global, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 10.0,
                                right: 10.0,
                                height: 30.0,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: positiveNotification
                                        ? context.appColors.primaryColor1
                                        : context.appColors.gray
                                            .withValues(alpha: 0.3),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(50.0),
                                    ),
                                  ),
                                ),
                              ),
                              child,
                            ],
                          );
                        },
                        foregroundIndicatorBuilder: (context, global) {
                          return SizedBox.fromSize(
                            size: const Size(10, 10),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: context.appColors.white,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(50.0),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.appColors.shadow,
                                    spreadRadius: 0.05,
                                    blurRadius: 1.1,
                                    offset: const Offset(0.0, 0.8),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
