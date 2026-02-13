import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_assets.dart';

enum WeatherIconContext {
  currentCard,
  hourlyCard,
  dailyCard,
  detailsPanel,
  sectionHeader,
}

enum WeatherVisualStyle { standard, realisticNight }

class StatusWeather {
  const StatusWeather({this.visualStyle = WeatherVisualStyle.realisticNight});

  final WeatherVisualStyle visualStyle;

  String getImageNow(int weather, int? isDay) {
    return getImageForContext(
      code: weather,
      context: WeatherIconContext.currentCard,
      isDay: isDay,
    );
  }

  String getImageToday(int weather, int? isDay) {
    return getImageForContext(
      code: weather,
      context: WeatherIconContext.hourlyCard,
      isDay: isDay,
    );
  }

  String getImageNowDaily(int? weather) {
    return getImageForContext(
      code: weather ?? -1,
      context: WeatherIconContext.detailsPanel,
    );
  }

  String getImage7Day(int? weather) {
    return getImageForContext(
      code: weather ?? -1,
      context: WeatherIconContext.dailyCard,
    );
  }

  String getImageForContext({
    required int code,
    required WeatherIconContext context,
    int? isDay,
  }) {
    if (context == WeatherIconContext.sectionHeader) {
      return _getClassicImage(code, true);
    }

    if (context == WeatherIconContext.detailsPanel ||
        context == WeatherIconContext.dailyCard) {
      return _getCardImage(code, true, context: context);
    }

    final bool useDay = _isDaytime(isDay);
    return _getCardImage(code, useDay, context: context);
  }

  String getText(int? weather) {
    final code = weather ?? -1;
    if (code == 0) return 'Clear sky';
    if (code == 1 || code == 2) return 'Cloudy';
    if (code == 3) return 'Overcast';
    if (_fogCodes.contains(code)) return 'Fog';
    if (_drizzleCodes.contains(code)) return 'Drizzle';
    if (_freezingDrizzleCodes.contains(code)) return 'Freezing drizzle';
    if (_rainCodes.contains(code)) return 'Rain';
    if (_freezingRainCodes.contains(code)) return 'Freezing rain';
    if (_rainShowersCodes.contains(code)) return 'Rain showers';
    if (_snowCodes.contains(code)) return 'Snow';
    if (_thunderCodes.contains(code)) return 'Thunderstorm';

    _logUnknownCode(code, context: 'text');
    return 'Unknown';
  }

  IconData fallbackIcon(int? weather) {
    final code = weather ?? -1;
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud;
    if (_fogCodes.contains(code)) return Icons.foggy;
    if (_drizzleCodes.contains(code)) return Icons.grain;
    if (_freezingDrizzleCodes.contains(code)) return Icons.grain;
    if (_rainCodes.contains(code)) return Icons.umbrella;
    if (_freezingRainCodes.contains(code)) return Icons.umbrella;
    if (_rainShowersCodes.contains(code)) return Icons.grain;
    if (_snowCodes.contains(code)) return Icons.ac_unit;
    if (_thunderCodes.contains(code)) return Icons.flash_on;
    return Icons.cloud_queue;
  }

  bool _isDaytime(int? isDay) {
    if (isDay == null) {
      return true;
    }
    return isDay == 1;
  }

  String _getCardImage(
    int weather,
    bool isDaytime, {
    required WeatherIconContext context,
  }) {
    if (weather == 0) {
      if (!isDaytime && _useDetailedNightAssets(context)) {
        return AppAssets.astroFullMoon;
      }
      return isDaytime
          ? AppAssets.weatherClearDay
          : AppAssets.weatherClearNight;
    }
    if (weather == 3) {
      return AppAssets.weatherOvercast;
    }
    if (weather == 1 || weather == 2) {
      return isDaytime
          ? AppAssets.weatherCloudyDay
          : AppAssets.weatherCloudyNight;
    }
    if (_fogCodes.contains(weather)) {
      if (!isDaytime && _useDetailedNightAssets(context)) {
        return AppAssets.astroFogMoon;
      }
      return isDaytime ? AppAssets.weatherFogDay : AppAssets.weatherFogNight;
    }
    if (_drizzleCodes.contains(weather) ||
        _freezingDrizzleCodes.contains(weather) ||
        _rainCodes.contains(weather) ||
        _freezingRainCodes.contains(weather) ||
        _rainShowersCodes.contains(weather)) {
      return isDaytime ? AppAssets.weatherRainDay : AppAssets.weatherRainNight;
    }
    if (_snowCodes.contains(weather)) {
      return isDaytime ? AppAssets.weatherSnowDay : AppAssets.weatherSnowNight;
    }
    if (_thunderCodes.contains(weather)) {
      return isDaytime
          ? AppAssets.weatherThunderDay
          : AppAssets.weatherThunderNight;
    }

    _logUnknownCode(weather, context: 'image');
    return isDaytime
        ? AppAssets.weatherDefaultDay
        : AppAssets.weatherDefaultNight;
  }

  bool _useDetailedNightAssets(WeatherIconContext context) {
    if (visualStyle != WeatherVisualStyle.realisticNight) {
      return false;
    }
    return context == WeatherIconContext.currentCard ||
        context == WeatherIconContext.hourlyCard;
  }

  String _getClassicImage(int weather, bool isDaytime) {
    if (weather == 0) {
      return isDaytime
          ? AppAssets.weatherClassicClearDay
          : AppAssets.weatherClassicClearNight;
    }
    if (weather == 3 || weather == 1 || weather == 2) {
      return AppAssets.weatherClassicCloud;
    }
    if (_fogCodes.contains(weather)) {
      return AppAssets.weatherClassicFog;
    }
    if (_drizzleCodes.contains(weather) ||
        _freezingDrizzleCodes.contains(weather) ||
        _rainCodes.contains(weather) ||
        _freezingRainCodes.contains(weather) ||
        _rainShowersCodes.contains(weather)) {
      return AppAssets.weatherClassicRain;
    }
    if (_snowCodes.contains(weather)) {
      return AppAssets.weatherClassicSnow;
    }
    if (_thunderCodes.contains(weather)) {
      return AppAssets.weatherClassicThunder;
    }

    _logUnknownCode(weather, context: 'classic-image');
    return AppAssets.weatherClassicFallback;
  }

  void _logUnknownCode(int code, {required String context}) {
    debugPrint('StatusWeather unknown weather code=$code for $context');
  }

  static const Set<int> _fogCodes = {45, 48};
  static const Set<int> _drizzleCodes = {51, 53, 55};
  static const Set<int> _freezingDrizzleCodes = {56, 57};
  static const Set<int> _rainCodes = {61, 63, 65};
  static const Set<int> _freezingRainCodes = {66, 67};
  static const Set<int> _rainShowersCodes = {80, 81, 82};
  static const Set<int> _snowCodes = {71, 73, 75, 77, 85, 86};
  static const Set<int> _thunderCodes = {95, 96, 99};
}
