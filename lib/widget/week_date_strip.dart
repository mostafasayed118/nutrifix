import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

/// Horizontal day strip used by the meal, sleep and workout schedule screens.
///
/// Replaces the `calendar_agenda` package: the only behaviour those screens
/// need is "show a window of days, highlight one, report taps", while the
/// package pinned `intl` to a version the Flutter SDK no longer supports.
class WeekDateStrip extends StatefulWidget {
  const WeekDateStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.pastDays = 140,
    this.futureDays = 60,
    this.height = 78,
    this.today,
    this.weekStartsOn,
  }) : assert(
          weekStartsOn == null ||
              (weekStartsOn >= DateTime.monday &&
                  weekStartsOn <= DateTime.sunday),
          'weekStartsOn must be a DateTime weekday constant',
        );

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final int pastDays;
  final int futureDays;
  final double height;

  /// Reference day of the window. Defaults to the wall clock; tests pin it so
  /// they never depend on the machine date.
  final DateTime? today;

  /// When set, the strip shows only the seven-day week containing [today] that
  /// starts on this weekday (`DateTime.sunday` … `DateTime.saturday`) instead
  /// of the rolling [pastDays]/[futureDays] window.
  final int? weekStartsOn;

  @override
  State<WeekDateStrip> createState() => _WeekDateStripState();
}

class _WeekDateStripState extends State<WeekDateStrip> {
  static const double _itemExtent = 58;
  static const int _leadingContext = 3;

  late final DateTime _firstDay;
  late final int _dayCount;
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(widget.today ?? DateTime.now());
    final weekStartsOn = widget.weekStartsOn;
    if (weekStartsOn == null) {
      // Civil days, not 24-hour steps: a daylight-saving day is not 24 hours,
      // so `subtract(Duration(days:))` would shift the window by an hour.
      _firstDay =
          DateTime(today.year, today.month, today.day - widget.pastDays);
      _dayCount = widget.pastDays + widget.futureDays + 1;
    } else {
      // Weekday arithmetic is already civil-day arithmetic, so the offset
      // cannot drift across a daylight-saving switch.
      final offset = (today.weekday - weekStartsOn) % DateTime.daysPerWeek;
      _firstDay = DateTime(today.year, today.month, today.day - offset);
      _dayCount = DateTime.daysPerWeek;
    }
    _controller = ScrollController(
      initialScrollOffset:
          weekStartsOn == null ? _offsetFor(_indexOf(widget.selectedDate)) : 0,
    );
  }

  @override
  void didUpdateWidget(WeekDateStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!DateUtils.isSameDay(oldWidget.selectedDate, widget.selectedDate) &&
        _controller.hasClients) {
      _controller.animateTo(
        _offsetFor(_indexOf(widget.selectedDate))
            .clamp(0.0, _controller.position.maxScrollExtent),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _indexOf(DateTime date) {
    // UTC date-only values keep the difference exact; local midnights can be
    // 23 or 25 elapsed hours apart around a daylight-saving switch.
    final index = DateTime.utc(date.year, date.month, date.day)
        .difference(
          DateTime.utc(_firstDay.year, _firstDay.month, _firstDay.day),
        )
        .inDays;
    return index.clamp(0, _dayCount - 1);
  }

  double _offsetFor(int index) {
    final offset = (index - _leadingContext) * _itemExtent;
    return offset < 0 ? 0 : offset;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekdayFormat = DateFormat.E(locale);
    final fullDateFormat = DateFormat.yMMMMd(locale);
    final selectedIndex = _indexOf(widget.selectedDate);
    // Each cell stacks the weekday over the day number; at 2.0 those two lines
    // need ~28dp more than the designed height.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double stripHeight =
        widget.height + (textScale - 1).clamp(0.0, 1.0) * 30;

    return SizedBox(
      height: stripHeight,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _dayCount,
        itemBuilder: (context, index) {
          final date =
              DateTime(_firstDay.year, _firstDay.month, _firstDay.day + index);
          final selected = index == selectedIndex;
          final ink =
              selected ? context.appColors.onPrimary : context.appColors.black;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Semantics(
              key: ValueKey<String>(
                'week-day-${date.year}-${date.month}-${date.day}',
              ),
              button: true,
              selected: selected,
              label: fullDateFormat.format(date),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onDateSelected(date),
                child: Container(
                  width: _itemExtent - 6,
                  decoration: BoxDecoration(
                    color: selected
                        ? context.appColors.primaryColor1
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        weekdayFormat.format(date),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
