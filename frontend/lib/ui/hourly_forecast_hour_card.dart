import 'package:flutter/material.dart';

import '../models/hourly_forecast.dart';
import 'app_assets.dart';
import 'status_weather.dart';
import 'weather_formatters.dart';

class HourlyForecastHourCard extends StatelessWidget {
  const HourlyForecastHourCard({
    super.key,
    required this.point,
    required this.index,
    required this.hourLabel,
    required this.isNow,
  });

  static const double sectionRadius = 16;
  static const double cardWidth = 132;
  static const double cardHeight = 142;

  final HourlyForecastPoint point;
  final int index;
  final String hourLabel;
  final bool isNow;
  static const StatusWeather _statusWeather = StatusWeather();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final summary = _statusWeather.getText(point.weatherCode);
    final temperature = WeatherFormatters.formatTemperature(point.temperature);
    final precipLabel = WeatherFormatters.formatPrecipProbability(
      point.precipitationProbability,
    );

    final cardColor = scheme.surface;
    final borderColor = isNow ? scheme.primary : scheme.outlineVariant;

    final semanticsParts = <String>[
      hourLabel,
      summary,
      '$temperature temperature',
      if (point.precipitationProbability > 0)
        '$precipLabel precipitation probability',
    ];

    return Semantics(
      key: Key('hourly-forecast-card-$index'),
      label: semanticsParts.join('. '),
      child: SizedBox(
        width: cardWidth,
        height: cardHeight,
        child: Card(
          elevation: isNow ? 2.0 : 0.5,
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sectionRadius),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isNow)
                      Container(
                        key: Key('hourly-forecast-now-badge-$index'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Now',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    if (isNow) const SizedBox(width: 6),
                    if (!isNow)
                      Expanded(
                        child: Text(
                          hourLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        _statusWeather.getImageForContext(
                          code: point.weatherCode,
                          context: WeatherIconContext.hourlyCard,
                          isDay: point.isDay,
                        ),
                        key: Key('hourly-forecast-weather-icon-$index'),
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            _statusWeather.fallbackIcon(point.weatherCode),
                            color: scheme.primary,
                            size: 20,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  temperature,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (point.precipitationProbability > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    key: Key('hourly-forecast-precip-$index'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppAssets.metricPrecipitationProbability,
                          key: Key('hourly-forecast-precip-icon-$index'),
                          width: 12,
                          height: 12,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.water_drop, size: 12);
                          },
                        ),
                        const SizedBox(width: 4),
                        Text(
                          precipLabel,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
