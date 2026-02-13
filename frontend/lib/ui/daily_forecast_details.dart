import 'package:flutter/material.dart';

import '../models/daily_forecast.dart';
import 'status_weather.dart';
import 'weather_formatters.dart';
import 'weather_presenter.dart';

class DailyForecastDetailsPanel extends StatelessWidget {
  const DailyForecastDetailsPanel({super.key, required this.day});

  static const double sectionRadius = 16;

  final DailyForecastDay day;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('daily-forecast-detail-panel'),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DailyForecastDetailsContent(day: day),
      ),
    );
  }
}

class DailyForecastDetailsContent extends StatelessWidget {
  const DailyForecastDetailsContent({super.key, required this.day});

  static const double detailVisualSize = 30;
  static const StatusWeather _statusWeather = StatusWeather();

  final DailyForecastDay day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final summary = _statusWeather.getText(day.weatherCode);
    final dateText = WeatherPresenter.displayDailyDate(day.date, now: now);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(dateText, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            _WeatherVisual(
              weatherCode: day.weatherCode,
              size: detailVisualSize,
            ),
            const SizedBox(width: 8),
            Text(summary, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _TempValue(
              label: 'Low',
              value: WeatherFormatters.formatTemperature(day.temperatureMin),
            ),
            const SizedBox(width: 24),
            _TempValue(
              label: 'High',
              value: WeatherFormatters.formatTemperature(day.temperatureMax),
              emphasize: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _MetricTile(
          icon: Icons.water_drop,
          label: 'Humidity',
          value: WeatherFormatters.formatHumidity(day.humidity),
        ),
        const SizedBox(height: 8),
        _MetricTile(
          icon: Icons.air,
          label: 'Wind',
          value: WeatherFormatters.formatWindSpeed(day.windSpeed),
        ),
      ],
    );
  }
}

Future<void> showDailyForecastDetailsSheet(
  BuildContext context,
  DailyForecastDay day,
) {
  final colorScheme = Theme.of(context).colorScheme;
  final mediaQuery = MediaQuery.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    constraints: BoxConstraints(
      minHeight: 220,
      maxHeight: mediaQuery.size.height * 0.9,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      top: false,
      child: Material(
        color: colorScheme.surface,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 220),
              child: SizedBox(
                width: double.infinity,
                child: DailyForecastDetailsContent(day: day),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$label: $value',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _TempValue extends StatelessWidget {
  const _TempValue({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(
          value,
          style: emphasize
              ? Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)
              : Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.72),
                ),
        ),
      ],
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
      context: WeatherIconContext.detailsPanel,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        assetPath,
        key: const Key('daily-forecast-details-weather-icon'),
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
