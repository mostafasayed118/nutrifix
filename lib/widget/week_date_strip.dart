import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/utils/app_colors.dart';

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
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final int pastDays;
  final int futureDays;
  final double height;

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
    final today = DateUtils.dateOnly(DateTime.now());
    _firstDay = today.subtract(Duration(days: widget.pastDays));
    _dayCount = widget.pastDays + widget.futureDays + 1;
    _controller = ScrollController(
      initialScrollOffset: _offsetFor(_indexOf(widget.selectedDate)),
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
    final index = DateUtils.dateOnly(date).difference(_firstDay).inDays;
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

    return SizedBox(
      height: widget.height,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _dayCount,
        itemBuilder: (context, index) {
          final date = _firstDay.add(Duration(days: index));
          final selected = index == selectedIndex;
          final ink = selected ? AppColor.onPrimary : AppColor.black;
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
                    color:
                        selected ? AppColor.primaryColor1 : Colors.transparent,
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
