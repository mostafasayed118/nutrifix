import 'package:intl/intl.dart';

String getTime(int value, {String formatStr = "hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.format(
    DateTime.fromMillisecondsSinceEpoch(value * 60 * 1000, isUtc: true),
  );
}

String getStringDateToOtherFormate(
  String dateStr, {
  String inputFormatStr = "dd/MM/yyyy hh:mm aa",
  String outFormatStr = "hh:mm a",
}) {
  var format = DateFormat(outFormatStr);
  return format.format(stringToDate(dateStr, formatStr: inputFormatStr));
}

DateTime stringToDate(String dateStr, {String formatStr = "hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.parse(dateStr);
}

String dateToString(DateTime date, {String formatStr = "dd/MM/yyyy hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.format(date);
}

/// True when [a] and [b] fall on the same civil calendar day.
///
/// Compares the calendar components, so a 23- or 25-hour daylight-saving day
/// still counts as one day.
bool isSameCivilDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// True when [day] is the civil day right after [now]'s civil day.
bool isTomorrowRelativeTo(DateTime day, DateTime now) =>
    isSameCivilDay(day, DateTime(now.year, now.month, now.day + 1));

/// True when [day] is the civil day right before [now]'s civil day.
bool isYesterdayRelativeTo(DateTime day, DateTime now) =>
    isSameCivilDay(day, DateTime(now.year, now.month, now.day - 1));

extension DateHelpers on DateTime {
  bool get isToday => isSameCivilDay(this, DateTime.now());

  bool get isTomorrow => isTomorrowRelativeTo(this, DateTime.now());
}
