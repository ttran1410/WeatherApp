import 'package:flutter/material.dart';

import '../controllers/current_conditions_controller.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
import 'app_assets.dart';
import 'status_weather.dart';
import 'weather_formatters.dart';
import 'weather_presenter.dart';

class CurrentConditionsCard extends StatelessWidget {
  const CurrentConditionsCard({
    super.key,
    required this.controller,
    required this.selectedCity,
  });

  final CurrentConditionsController controller;
  final CitySuggestion selectedCity;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Card(
          key: const Key('current-conditions-card'),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.thermostat),
                    const SizedBox(width: 8),
                    Text(
                      'Current conditions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (controller.isLoading)
                  Semantics(
                    key: const Key('current-conditions-loading'),
                    liveRegion: true,
                    label: 'Loading current conditions',
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Loading current conditions…',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                else if (controller.errorMessage != null)
                  Semantics(
                    key: const Key('current-conditions-error'),
                    liveRegion: true,
                    label: controller.errorMessage,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('current-conditions-retry'),
                          onPressed: () => controller.loadForCity(selectedCity),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (controller.current != null)
                  _ConditionsContent(
                    current: controller.current!,
                    lastUpdated: controller.lastUpdated,
                  )
                else
                  Text(
                    'Select a city to see the latest conditions.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConditionsContent extends StatelessWidget {
  const _ConditionsContent({required this.current, required this.lastUpdated});

  final CurrentConditions current;
  final DateTime? lastUpdated;
  static const StatusWeather _statusWeather = StatusWeather();

  @override
  Widget build(BuildContext context) {
    final summary = _statusWeather.getText(current.weatherCode);
    return Column(
      key: const Key('current-conditions-data'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label:
                  'Temperature ${WeatherFormatters.formatTemperatureSemantics(current.temperature)}',
              child: Text(
                WeatherFormatters.formatTemperature(current.temperature),
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                _statusWeather.getImageForContext(
                  code: current.weatherCode,
                  context: WeatherIconContext.currentCard,
                  isDay: current.isDay,
                ),
                key: const Key('current-conditions-weather-icon'),
                width: 22,
                height: 22,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    _statusWeather.fallbackIcon(current.weatherCode),
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                summary,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Semantics(
              label: WeatherFormatters.formatWindSpeedSemantics(
                current.windSpeed,
              ),
              child: _MetricChip(
                iconAssetPath: AppAssets.metricWindSpeed,
                iconFallback: Icons.air,
                iconKey: const Key('current-conditions-metric-wind-speed-icon'),
                label: WeatherFormatters.formatWindSpeed(current.windSpeed),
              ),
            ),
            Semantics(
              label: WeatherFormatters.formatWindDirectionSemantics(
                current.windDirection,
              ),
              child: _MetricChip(
                iconAssetPath: AppAssets.metricWindDirection,
                iconFallback: Icons.explore,
                iconKey: const Key(
                  'current-conditions-metric-wind-direction-icon',
                ),
                label: WeatherFormatters.formatWindDirection(
                  current.windDirection,
                ),
              ),
            ),
            if (current.humidity != null)
              Semantics(
                label: WeatherFormatters.formatHumiditySemantics(
                  current.humidity!,
                ),
                child: _MetricChip(
                  iconAssetPath: AppAssets.metricHumidity,
                  iconFallback: Icons.water_drop,
                  iconKey: const Key('current-conditions-metric-humidity-icon'),
                  label:
                      '${WeatherFormatters.formatHumidity(current.humidity!)} humidity',
                ),
              ),
            if (current.isDay != null)
              Semantics(
                label: current.isDay == 1 ? 'Daytime' : 'Nighttime',
                child: _MetricChip(
                  iconAssetPath: current.isDay == 1
                      ? AppAssets.metricDay
                      : AppAssets.metricNight,
                  iconFallback: current.isDay == 1
                      ? Icons.light_mode
                      : Icons.dark_mode,
                  iconKey: const Key(
                    'current-conditions-metric-day-night-icon',
                  ),
                  label: current.isDay == 1 ? 'Day' : 'Night',
                ),
              ),
          ],
        ),
        if (lastUpdated != null) ...[
          const SizedBox(height: 12),
          Text(
            WeatherPresenter.updatedLabel(context, lastUpdated!),
            key: const Key('current-conditions-updated'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.iconAssetPath,
    required this.iconFallback,
    required this.iconKey,
    required this.label,
  });

  final String iconAssetPath;
  final IconData iconFallback;
  final Key iconKey;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconAssetPath,
            key: iconKey,
            width: 16,
            height: 16,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(iconFallback, size: 16);
            },
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
