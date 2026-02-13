import 'package:flutter/material.dart';

import '../models/daily_forecast.dart';
import 'status_weather.dart';
import 'weather_formatters.dart';
import 'weather_presenter.dart';

class DailyForecastDayCard extends StatelessWidget {
  const DailyForecastDayCard({
    super.key,
    required this.day,
    required this.index,
    required this.isDesktop,
    required this.isSelected,
    required this.isHovered,
    required this.onActivate,
    required this.onHoverChanged,
  });

  static const double sectionRadius = 16;
  static const double cardMinHeight = 88;
  static const double cardVisualSize = 34;

  final DailyForecastDay day;
  final int index;
  final bool isDesktop;
  final bool isSelected;
  final bool isHovered;
  final VoidCallback onActivate;
  final ValueChanged<bool> onHoverChanged;
  static const StatusWeather _statusWeather = StatusWeather();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = WeatherPresenter.isForecastDateToday(day.date, now: now);
    final dateText = WeatherPresenter.displayDate(day.date);
    final semanticsDateText = isToday ? 'Today, $dateText' : dateText;
    final summary = _statusWeather.getText(day.weatherCode);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final Color cardColor = isSelected
        ? scheme.primary.withOpacity(0.08)
        : isHovered
        ? scheme.surfaceContainerLow
        : scheme.surface;

    return Tooltip(
      message: isDesktop ? 'Select day details' : 'View details',
      child: Semantics(
        key: Key('daily-forecast-card-$index'),
        button: true,
        hint: isDesktop ? 'Select to update details panel' : 'Opens details',
        label:
            '$semanticsDateText. $summary. High ${WeatherFormatters.formatTemperatureSemantics(day.temperatureMax)}. Low ${WeatherFormatters.formatTemperatureSemantics(day.temperatureMin)}.',
        child: ExcludeSemantics(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) {
              if (!isDesktop) return;
              onHoverChanged(true);
            },
            onExit: (_) {
              if (!isDesktop) return;
              onHoverChanged(false);
            },
            child: Card(
              elevation: isDesktop && (isHovered || isSelected) ? 1.5 : 0.5,
              color: cardColor,
              shape: RoundedRectangleBorder(
                side: isSelected
                    ? BorderSide(color: scheme.primary.withOpacity(0.4))
                    : BorderSide.none,
                borderRadius: BorderRadius.circular(sectionRadius),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(sectionRadius),
                onTap: onActivate,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: cardMinHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              if (isToday)
                                Container(
                                  key: Key('daily-forecast-today-badge-$index'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Today',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: scheme.onPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              if (isToday) const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  dateText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _WeatherVisual(
                          weatherCode: day.weatherCode,
                          size: cardVisualSize,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            summary,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'H ${WeatherFormatters.formatTemperature(day.temperatureMax)}',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'L ${WeatherFormatters.formatTemperature(day.temperatureMin)}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: scheme.onSurface.withOpacity(0.7),
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherVisual extends StatelessWidget {
  const _WeatherVisual({required this.weatherCode, required this.size});

  final int weatherCode;
  final double size;
  static const StatusWeather _statusWeather = StatusWeather();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final assetPath = _statusWeather.getImageForContext(
      code: weatherCode,
      context: WeatherIconContext.dailyCard,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        assetPath,
        key: const Key('daily-forecast-card-weather-icon'),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            _statusWeather.fallbackIcon(weatherCode),
            color: color,
            size: size * 0.8,
          );
        },
      ),
    );
  }
}
