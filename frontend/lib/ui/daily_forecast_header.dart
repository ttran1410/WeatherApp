import 'package:flutter/material.dart';

import 'app_assets.dart';
import 'weather_presenter.dart';

class DailyForecastHeader extends StatelessWidget {
  const DailyForecastHeader({
    super.key,
    this.isSkeleton = false,
    this.isDesktop = false,
    this.lastUpdated,
    this.onRefresh,
    this.refreshEnabled = false,
  });

  static const double radius = 12;

  final bool isSkeleton;
  final bool isDesktop;
  final DateTime? lastUpdated;
  final VoidCallback? onRefresh;
  final bool refreshEnabled;

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Container(
      key: const Key('daily-forecast-header'),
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
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              AppAssets.forecastHeader,
              width: 20,
              height: 20,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.calendar_month, size: 18, color: color);
              },
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '10-Day Forecast',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!isSkeleton) const Spacer(),
          if (!isSkeleton && isDesktop && lastUpdated != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                WeatherPresenter.updatedLabel(context, lastUpdated!),
                key: const Key('daily-forecast-updated'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withOpacity(0.92),
                ),
              ),
            ),
          if (!isSkeleton)
            IconButton(
              onPressed: refreshEnabled ? onRefresh : null,
              icon: Icon(Icons.refresh, size: 18, color: color.withOpacity(0.9)),
              splashRadius: 18,
              tooltip: 'Refresh forecast',
            ),
        ],
      ),
    );
  }
}
