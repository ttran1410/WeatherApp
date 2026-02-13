import 'package:flutter/material.dart';

import 'app_assets.dart';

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

  static String summary(int code) {
    if (code == 0) return 'Clear sky';
    if (code >= 1 && code <= 3) return 'Partly cloudy';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static IconData icon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 57) return Icons.grain;
    if (code >= 61 && code <= 67) return Icons.umbrella;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95 && code <= 99) return Icons.flash_on;
    return Icons.cloud_queue;
  }

  static String asset(int code) {
    if (code == 0) return AppAssets.weatherClearDay;
    if (code >= 1 && code <= 3) return AppAssets.weatherCloudyDay;
    if (code >= 45 && code <= 48) return AppAssets.weatherFogDay;
    if (code >= 51 && code <= 57) return AppAssets.weatherRainDay;
    if (code >= 61 && code <= 67) return AppAssets.weatherRainDay;
    if (code >= 71 && code <= 77) return AppAssets.weatherSnowDay;
    if (code >= 80 && code <= 82) return AppAssets.weatherRainDay;
    if (code >= 95 && code <= 99) return AppAssets.weatherThunderDay;
    return AppAssets.weatherDefault;
  }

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
    final sameDay = now.year == timestamp.year &&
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
