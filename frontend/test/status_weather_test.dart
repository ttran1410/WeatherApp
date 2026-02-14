import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/ui/app_assets.dart';
import 'package:frontend/ui/status_weather.dart';

class _WeatherCase {
  const _WeatherCase({
    required this.code,
    required this.text,
    required this.dayAsset,
    required this.nightAsset,
    required this.dailyAsset,
  });

  final int code;
  final String text;
  final String dayAsset;
  final String nightAsset;
  final String dailyAsset;
}

String _expectedHeaderClassicAsset(int code, {required bool isDay}) {
  if (code == 0) {
    return isDay
        ? AppAssets.weatherClassicClearDay
        : AppAssets.weatherClassicClearNight;
  }
  if (code == 1 || code == 2 || code == 3) {
    return AppAssets.weatherClassicCloud;
  }
  if (_fogCodes.contains(code)) {
    return AppAssets.weatherClassicFog;
  }
  if (_rainLikeCodes.contains(code)) {
    return AppAssets.weatherClassicRain;
  }
  if (_snowCodes.contains(code)) {
    return AppAssets.weatherClassicSnow;
  }
  if (_thunderCodes.contains(code)) {
    return AppAssets.weatherClassicThunder;
  }
  return AppAssets.weatherClassicFallback;
}

const Set<int> _fogCodes = {45, 48};
const Set<int> _rainLikeCodes = {
  51,
  53,
  55,
  56,
  57,
  61,
  63,
  65,
  66,
  67,
  80,
  81,
  82,
};
const Set<int> _snowCodes = {71, 73, 75, 77, 85, 86};
const Set<int> _thunderCodes = {95, 96, 99};

void main() {
  const statusWeather = StatusWeather();
  const matrix = <_WeatherCase>[
    _WeatherCase(
      code: 0,
      text: 'Clear sky',
      dayAsset: AppAssets.weatherClearDay,
      nightAsset: AppAssets.astroFullMoon,
      dailyAsset: AppAssets.weatherClearDay,
    ),
    _WeatherCase(
      code: 1,
      text: 'Cloudy',
      dayAsset: AppAssets.weatherCloudyDay,
      nightAsset: AppAssets.weatherCloudyNight,
      dailyAsset: AppAssets.weatherCloudyDay,
    ),
    _WeatherCase(
      code: 2,
      text: 'Cloudy',
      dayAsset: AppAssets.weatherCloudyDay,
      nightAsset: AppAssets.weatherCloudyNight,
      dailyAsset: AppAssets.weatherCloudyDay,
    ),
    _WeatherCase(
      code: 3,
      text: 'Overcast',
      dayAsset: AppAssets.weatherOvercast,
      nightAsset: AppAssets.weatherOvercast,
      dailyAsset: AppAssets.weatherOvercast,
    ),
    _WeatherCase(
      code: 45,
      text: 'Fog',
      dayAsset: AppAssets.weatherFogDay,
      nightAsset: AppAssets.astroFogMoon,
      dailyAsset: AppAssets.weatherFogDay,
    ),
    _WeatherCase(
      code: 48,
      text: 'Fog',
      dayAsset: AppAssets.weatherFogDay,
      nightAsset: AppAssets.astroFogMoon,
      dailyAsset: AppAssets.weatherFogDay,
    ),
    _WeatherCase(
      code: 51,
      text: 'Drizzle',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 53,
      text: 'Drizzle',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 55,
      text: 'Drizzle',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 56,
      text: 'Freezing drizzle',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 57,
      text: 'Freezing drizzle',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 61,
      text: 'Rain',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 63,
      text: 'Rain',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 65,
      text: 'Rain',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 66,
      text: 'Freezing rain',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 67,
      text: 'Freezing rain',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 71,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 73,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 75,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 77,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 85,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 86,
      text: 'Snow',
      dayAsset: AppAssets.weatherSnowDay,
      nightAsset: AppAssets.weatherSnowNight,
      dailyAsset: AppAssets.weatherSnowDay,
    ),
    _WeatherCase(
      code: 80,
      text: 'Rain showers',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 81,
      text: 'Rain showers',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 82,
      text: 'Rain showers',
      dayAsset: AppAssets.weatherRainDay,
      nightAsset: AppAssets.weatherRainNight,
      dailyAsset: AppAssets.weatherRainDay,
    ),
    _WeatherCase(
      code: 95,
      text: 'Thunderstorm',
      dayAsset: AppAssets.weatherThunderDay,
      nightAsset: AppAssets.weatherThunderNight,
      dailyAsset: AppAssets.weatherThunderDay,
    ),
    _WeatherCase(
      code: 96,
      text: 'Thunderstorm',
      dayAsset: AppAssets.weatherThunderDay,
      nightAsset: AppAssets.weatherThunderNight,
      dailyAsset: AppAssets.weatherThunderDay,
    ),
    _WeatherCase(
      code: 99,
      text: 'Thunderstorm',
      dayAsset: AppAssets.weatherThunderDay,
      nightAsset: AppAssets.weatherThunderNight,
      dailyAsset: AppAssets.weatherThunderDay,
    ),
  ];

  group('StatusWeather matrix audit', () {
    test('maps every supported weather code to expected text', () {
      for (final row in matrix) {
        expect(
          statusWeather.getText(row.code),
          row.text,
          reason: 'code=${row.code}',
        );
      }
    });

    test(
      'maps every supported weather code to expected day/night and daily assets',
      () {
        for (final row in matrix) {
          expect(
            statusWeather.getImageNow(row.code, 1),
            row.dayAsset,
            reason: 'wrapper current day code=${row.code}',
          );
          expect(
            statusWeather.getImageNow(row.code, 0),
            row.nightAsset,
            reason: 'wrapper current night code=${row.code}',
          );
          expect(
            statusWeather.getImageToday(row.code, 1),
            row.dayAsset,
            reason: 'wrapper hourly day code=${row.code}',
          );
          expect(
            statusWeather.getImageToday(row.code, 0),
            row.nightAsset,
            reason: 'wrapper hourly night code=${row.code}',
          );
          expect(
            statusWeather.getImage7Day(row.code),
            row.dailyAsset,
            reason: 'wrapper daily 7-day code=${row.code}',
          );
          expect(
            statusWeather.getImageNowDaily(row.code),
            row.dailyAsset,
            reason: 'wrapper details day code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.currentCard,
              isDay: 1,
            ),
            row.dayAsset,
            reason: 'context current day code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.currentCard,
              isDay: 0,
            ),
            row.nightAsset,
            reason: 'context current night code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.hourlyCard,
              isDay: 1,
            ),
            row.dayAsset,
            reason: 'context hourly day code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.hourlyCard,
              isDay: 0,
            ),
            row.nightAsset,
            reason: 'context hourly night code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.dailyCard,
            ),
            row.dailyAsset,
            reason: 'context daily default-day code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.detailsPanel,
            ),
            row.dailyAsset,
            reason:
                'context details default-day matches daily code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.sectionHeader,
            ),
            _expectedHeaderClassicAsset(row.code, isDay: true),
            reason: 'context header day code=${row.code}',
          );
          expect(
            statusWeather.getImageForContext(
              code: row.code,
              context: WeatherIconContext.detailsPanel,
              isDay: 0,
            ),
            row.dailyAsset,
            reason:
                'context details day-biased even with isDay code=${row.code}',
          );
        }
      },
    );

    test('overcast is always neutral across all contexts', () {
      expect(statusWeather.getImageNow(3, 1), AppAssets.weatherOvercast);
      expect(statusWeather.getImageNow(3, 0), AppAssets.weatherOvercast);
      expect(statusWeather.getImageToday(3, 1), AppAssets.weatherOvercast);
      expect(statusWeather.getImageToday(3, 0), AppAssets.weatherOvercast);
      expect(statusWeather.getImage7Day(3), AppAssets.weatherOvercast);
      expect(
        statusWeather.getImageForContext(
          code: 3,
          context: WeatherIconContext.detailsPanel,
        ),
        AppAssets.weatherOvercast,
      );
      expect(
        statusWeather.getImageForContext(
          code: 3,
          context: WeatherIconContext.sectionHeader,
        ),
        AppAssets.weatherClassicCloud,
      );
    });

    test('cloudy codes 1/2 remain day-night variant based', () {
      expect(statusWeather.getImageNow(1, 1), AppAssets.weatherCloudyDay);
      expect(statusWeather.getImageNow(1, 0), AppAssets.weatherCloudyNight);
      expect(statusWeather.getImageToday(2, 1), AppAssets.weatherCloudyDay);
      expect(statusWeather.getImageToday(2, 0), AppAssets.weatherCloudyNight);
      expect(statusWeather.getImage7Day(1), AppAssets.weatherCloudyDay);
      expect(statusWeather.getImageNowDaily(2), AppAssets.weatherCloudyDay);
    });

    test(
      'realisticNight style upgrades clear/fog night for current/hourly',
      () {
        expect(statusWeather.getImageNow(0, 0), AppAssets.astroFullMoon);
        expect(statusWeather.getImageToday(0, 0), AppAssets.astroFullMoon);
        expect(statusWeather.getImageNow(45, 0), AppAssets.astroFogMoon);
        expect(statusWeather.getImageToday(48, 0), AppAssets.astroFogMoon);
        expect(statusWeather.getImage7Day(0), AppAssets.weatherClearDay);
      },
    );

    test('standard style keeps baseline night variants', () {
      const standard = StatusWeather(visualStyle: WeatherVisualStyle.standard);
      expect(standard.getImageNow(0, 0), AppAssets.weatherClearNight);
      expect(standard.getImageToday(0, 0), AppAssets.weatherClearNight);
      expect(standard.getImageNow(45, 0), AppAssets.weatherFogNight);
      expect(standard.getImageToday(48, 0), AppAssets.weatherFogNight);
    });

    test('legacy wrappers delegate to context mapping', () {
      expect(
        statusWeather.getImageNow(45, 0),
        statusWeather.getImageForContext(
          code: 45,
          context: WeatherIconContext.currentCard,
          isDay: 0,
        ),
      );
      expect(
        statusWeather.getImageToday(61, 1),
        statusWeather.getImageForContext(
          code: 61,
          context: WeatherIconContext.hourlyCard,
          isDay: 1,
        ),
      );
      expect(
        statusWeather.getImage7Day(95),
        statusWeather.getImageForContext(
          code: 95,
          context: WeatherIconContext.dailyCard,
        ),
      );
      expect(
        statusWeather.getImageNowDaily(0),
        statusWeather.getImageForContext(
          code: 0,
          context: WeatherIconContext.detailsPanel,
        ),
      );
    });

    test('daily and details contexts use same asset for same code', () {
      expect(
        statusWeather.getImageForContext(
          code: 0,
          context: WeatherIconContext.detailsPanel,
        ),
        statusWeather.getImageForContext(
          code: 0,
          context: WeatherIconContext.dailyCard,
        ),
      );
      expect(
        statusWeather.getImageForContext(
          code: 61,
          context: WeatherIconContext.detailsPanel,
        ),
        statusWeather.getImageForContext(
          code: 61,
          context: WeatherIconContext.dailyCard,
        ),
      );
      expect(
        statusWeather.getImageForContext(
          code: 71,
          context: WeatherIconContext.detailsPanel,
        ),
        statusWeather.getImageForContext(
          code: 71,
          context: WeatherIconContext.dailyCard,
        ),
      );
    });
  });

  group('StatusWeather unknown fallback', () {
    test('returns unknown text and default cloud assets', () {
      expect(statusWeather.getText(999), 'Unknown');
      expect(statusWeather.getImageNow(999, 1), AppAssets.weatherDefaultDay);
      expect(statusWeather.getImageNow(999, 0), AppAssets.weatherDefaultNight);
      expect(statusWeather.getImageToday(999, 1), AppAssets.weatherDefaultDay);
      expect(
        statusWeather.getImageToday(999, 0),
        AppAssets.weatherDefaultNight,
      );
      expect(statusWeather.getImage7Day(999), AppAssets.weatherDefaultDay);
      expect(statusWeather.getImageNowDaily(999), AppAssets.weatherDefaultDay);
      expect(
        statusWeather.getImageForContext(
          code: 999,
          context: WeatherIconContext.sectionHeader,
        ),
        AppAssets.weatherClassicFallback,
      );
    });

    test('fallback icon is cloud queue for unknown codes', () {
      expect(statusWeather.fallbackIcon(999), Icons.cloud_queue);
    });
  });
}
