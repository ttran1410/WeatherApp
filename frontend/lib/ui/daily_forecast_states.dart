import 'package:flutter/material.dart';

import 'daily_forecast_header.dart';

class DailyForecastLoadingState extends StatelessWidget {
  const DailyForecastLoadingState({
    super.key,
    required this.availableWidth,
    required this.isDesktop,
  });

  static const double sectionRadius = 16;

  final double availableWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final bool isWide = availableWidth > 600;
    final int itemCount = isWide ? 4 : 3;
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          key: const Key('daily-forecast-loading'),
          liveRegion: true,
          label: 'Loading daily forecast',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DailyForecastHeader(isSkeleton: true),
              const SizedBox(height: 12),
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.35,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: itemCount,
                        itemBuilder: (_, __) => const _SkeletonCard(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const SizedBox(width: 320, child: _SkeletonDetailCard()),
                  ],
                )
              else if (isWide)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.35,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: itemCount,
                  itemBuilder: (_, __) => const _SkeletonCard(),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: itemCount,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, __) => const _SkeletonCard(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DailyForecastErrorState extends StatelessWidget {
  const DailyForecastErrorState({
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
          key: const Key('daily-forecast-error'),
          liveRegion: true,
          label: error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DailyForecastHeader(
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
                key: const Key('daily-forecast-retry'),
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

class DailyForecastEmptyState extends StatelessWidget {
  const DailyForecastEmptyState({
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
            DailyForecastHeader(
              refreshEnabled: onRefresh != null,
              onRefresh: onRefresh,
            ),
            const SizedBox(height: 12),
            const Text(
              'No daily forecast available.',
              key: Key('daily-forecast-empty'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  static const double sectionRadius = 16;

  @override
  Widget build(BuildContext context) {
    final Color shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 14,
              width: 70,
              decoration: BoxDecoration(
                color: shade,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(radius: 12, backgroundColor: shade),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  height: 14,
                  width: 42,
                  decoration: BoxDecoration(
                    color: shade,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 12,
                  width: 34,
                  decoration: BoxDecoration(
                    color: shade,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonDetailCard extends StatelessWidget {
  const _SkeletonDetailCard();

  static const double sectionRadius = 16;

  @override
  Widget build(BuildContext context) {
    final Color shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 16,
              width: 140,
              decoration: BoxDecoration(
                color: shade,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 14,
              width: double.infinity,
              decoration: BoxDecoration(
                color: shade,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 42,
              width: double.infinity,
              decoration: BoxDecoration(
                color: shade,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 42,
              width: double.infinity,
              decoration: BoxDecoration(
                color: shade,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
