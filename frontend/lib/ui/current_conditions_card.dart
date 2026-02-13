import 'package:flutter/material.dart';

import '../controllers/current_conditions_controller.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
  const _ConditionsContent({
    required this.current,
    required this.lastUpdated,
  });

  final CurrentConditions current;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final summary = WeatherPresenter.summary(current.weatherCode);
    return Column(
      key: const Key('current-conditions-data'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Temperature ${WeatherFormatters.formatTemperatureSemantics(current.temperature)}',
              child: Text(
                WeatherFormatters.formatTemperature(current.temperature),
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              WeatherPresenter.icon(current.weatherCode),
              color: Theme.of(context).colorScheme.primary,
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
              label: WeatherFormatters.formatWindSpeedSemantics(current.windSpeed),
              child: _MetricChip(
                icon: Icons.air,
                label: WeatherFormatters.formatWindSpeed(current.windSpeed),
              ),
            ),
            Semantics(
              label: WeatherFormatters.formatWindDirectionSemantics(current.windDirection),
              child: _MetricChip(
                icon: Icons.explore,
                label: WeatherFormatters.formatWindDirection(current.windDirection),
              ),
            ),
            if (current.humidity != null)
              Semantics(
                label: WeatherFormatters.formatHumiditySemantics(current.humidity!),
                child: _MetricChip(
                  icon: Icons.water_drop,
                  label: '${WeatherFormatters.formatHumidity(current.humidity!)} humidity',
                ),
              ),
            if (current.isDay != null)
              Semantics(
                label: current.isDay == 1 ? 'Daytime' : 'Nighttime',
                child: _MetricChip(
                  icon: current.isDay == 1 ? Icons.light_mode : Icons.dark_mode,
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
    required this.icon,
    required this.label,
  });

  final IconData icon;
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
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
