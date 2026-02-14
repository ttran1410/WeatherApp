import 'package:flutter/material.dart';

class WeatherPresenter {
  const WeatherPresenter._();

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String displayDate(String value) {
    final parsed = _parseForecastDate(value);
    if (parsed == null) {
      return value;
    }
    return _formatForecastDate(parsed);
  }

  static String displayDailyDate(String value, {required DateTime now}) {
    final parsed = _parseForecastDate(value);
    if (parsed == null) {
      return value;
    }
    final formatted = _formatForecastDate(parsed);
    if (isForecastDateToday(value, now: now)) {
      return 'Today, $formatted';
    }
    return formatted;
  }

  static bool isForecastDateToday(String value, {required DateTime now}) {
    final parsed = _parseForecastDate(value);
    if (parsed == null) {
      return false;
    }
    return _isSameDay(parsed, now);
  }

  static String updatedLabel(BuildContext context, DateTime timestamp) {
    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final timeText = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(timestamp),
    );
    final sameDay =
        now.year == timestamp.year &&
        now.month == timestamp.month &&
        now.day == timestamp.day;
    if (sameDay) {
      return 'Updated $timeText';
    }
    final dateText = localizations.formatShortDate(timestamp);
    return 'Updated $dateText, $timeText';
  }

  static String displayHourLabel(BuildContext context, DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static DateTime? _parseForecastDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return null;
    }
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static String _formatForecastDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }

  static bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}
