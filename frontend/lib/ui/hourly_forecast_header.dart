import 'package:flutter/material.dart';

import 'weather_presenter.dart';

class HourlyForecastHeader extends StatelessWidget {
  const HourlyForecastHeader({
    super.key,
    this.isSkeleton = false,
    this.lastUpdated,
    this.onRefresh,
    this.refreshEnabled = false,
  });

  static const double radius = 12;

  final bool isSkeleton;
  final DateTime? lastUpdated;
  final VoidCallback? onRefresh;
  final bool refreshEnabled;

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Container(
      key: const Key('hourly-forecast-header'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer.withOpacity(0.95),
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            'Hourly Forecast',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!isSkeleton) const Spacer(),
          if (!isSkeleton && lastUpdated != null)
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  WeatherPresenter.updatedLabel(context, lastUpdated!),
                  key: const Key('hourly-forecast-updated'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color.withOpacity(0.92),
                  ),
                ),
              ),
            ),
          if (!isSkeleton)
            IconButton(
              onPressed: refreshEnabled ? onRefresh : null,
              icon: Icon(Icons.refresh, size: 18, color: color.withOpacity(0.9)),
              splashRadius: 18,
              tooltip: 'Refresh hourly forecast',
            ),
        ],
      ),
    );
  }
}
