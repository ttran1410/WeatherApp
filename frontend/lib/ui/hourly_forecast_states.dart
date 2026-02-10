import 'package:flutter/material.dart';

import 'hourly_forecast_header.dart';

class HourlyForecastLoadingState extends StatelessWidget {
  const HourlyForecastLoadingState({super.key});

  static const double sectionRadius = 16;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          key: const Key('hourly-forecast-loading'),
          liveRegion: true,
          label: 'Loading hourly forecast',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HourlyForecastHeader(isSkeleton: true),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding: EdgeInsets.only(right: index == 3 ? 0 : 10),
                      child: const _SkeletonHourCard(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HourlyForecastErrorState extends StatelessWidget {
  const HourlyForecastErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  static const double sectionRadius = 16;

  final String error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          key: const Key('hourly-forecast-error'),
          liveRegion: true,
          label: error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HourlyForecastHeader(
                refreshEnabled: onRetry != null,
                onRefresh: onRetry,
              ),
              const SizedBox(height: 12),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('hourly-forecast-retry'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HourlyForecastEmptyState extends StatelessWidget {
  const HourlyForecastEmptyState({
    super.key,
    this.onRefresh,
  });

  static const double sectionRadius = 16;

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HourlyForecastHeader(
              refreshEnabled: onRefresh != null,
              onRefresh: onRefresh,
            ),
            const SizedBox(height: 12),
            const Text(
              'No hourly forecast available.',
              key: Key('hourly-forecast-empty'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonHourCard extends StatelessWidget {
  const _SkeletonHourCard();

  @override
  Widget build(BuildContext context) {
    final Color shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    return SizedBox(
      width: 132,
      height: 142,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 14,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 92,
                height: 12,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const Spacer(),
              Container(
                width: 42,
                height: 18,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 56,
                height: 14,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
