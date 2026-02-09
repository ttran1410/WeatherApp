import 'package:flutter/material.dart';

import '../controllers/daily_forecast_controller.dart';
import '../models/city_suggestion.dart';
import '../models/daily_forecast.dart';
import 'app_assets.dart';

class DailyForecastSection extends StatefulWidget {
  const DailyForecastSection({
    super.key,
    required this.controller,
    required this.selectedCity,
  });

  final DailyForecastController controller;
  final CitySuggestion? selectedCity;

  static const double sectionRadius = 16;
  static const double headerRadius = 12;
  static const double cardMinHeight = 88;
  static const double cardVisualSize = 34;
  static const double detailVisualSize = 30;

  @override
  State<DailyForecastSection> createState() => _DailyForecastSectionState();
}

class _DailyForecastSectionState extends State<DailyForecastSection> {
  static const double _desktopBreakpoint = 1024;
  int _selectedDayIndex = 0;
  int? _hoveredDayIndex;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final double availableWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width;
            if (widget.controller.isLoading) {
              return _buildLoading(context, availableWidth);
            }
            if (widget.controller.errorMessage != null) {
              return _buildError(context, widget.controller.errorMessage!);
            }
            if (widget.controller.forecast == null ||
                widget.controller.forecast!.daily.isEmpty) {
              return _buildEmpty(context);
            }
            return _buildContent(
              context,
              widget.controller.forecast!.daily,
              widget.controller.lastUpdated,
              availableWidth: availableWidth,
            );
          },
        );
      },
    );
  }

  bool _isDesktop(double width) => width >= _desktopBreakpoint;

  int _safeSelectedIndex(List<DailyForecastDay> days) {
    if (days.isEmpty) return 0;
    final int max = days.length - 1;
    if (_selectedDayIndex < 0) return 0;
    if (_selectedDayIndex > max) return max;
    return _selectedDayIndex;
  }

  Widget _buildLoading(BuildContext context, double availableWidth) {
    final bool isWide = availableWidth > 600;
    final bool isDesktop = _isDesktop(availableWidth);
    final int itemCount = isWide ? 4 : 3;
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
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
              _buildSectionHeader(context, isSkeleton: true),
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
                        itemBuilder: (_, __) => _buildSkeletonCard(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(width: 320, child: _buildSkeletonDetailCard(context)),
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
                  itemBuilder: (_, __) => _buildSkeletonCard(context),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: itemCount,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, __) => _buildSkeletonCard(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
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
              _buildSectionHeader(context),
              const SizedBox(height: 12),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('daily-forecast-retry'),
                onPressed: widget.selectedCity != null
                    ? () => widget.controller.loadForCity(widget.selectedCity!)
                    : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context),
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

  Widget _buildContent(
    BuildContext context,
    List<DailyForecastDay> days,
    DateTime? lastUpdated,
    {required double availableWidth}
  ) {
    final bool isDesktop = _isDesktop(availableWidth);
    final int selectedIndex = _safeSelectedIndex(days);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          key: const Key('daily-forecast-data'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              context,
              isDesktop: isDesktop,
              lastUpdated: lastUpdated,
            ),
            const SizedBox(height: 12),
            if (isDesktop)
              _buildDesktopLayout(context, days, selectedIndex)
            else
              _buildForecastList(context, days, isDesktop: false),
            if (!isDesktop && lastUpdated != null) ...[
              const SizedBox(height: 12),
              Text(
                _formatUpdated(context, lastUpdated),
                key: const Key('daily-forecast-updated'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    List<DailyForecastDay> days,
    int selectedIndex,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildForecastList(context, days, isDesktop: true),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 320,
          child: _buildDesktopDetailsPanel(context, days[selectedIndex]),
        ),
      ],
    );
  }

  Widget _buildForecastList(
    BuildContext context,
    List<DailyForecastDay> days, {
    required bool isDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktop) {
          final int crossAxisCount = constraints.maxWidth > 900 ? 2 : 1;
          return GridView.builder(
            key: const Key('daily-forecast-grid-desktop'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 2.6,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: days.length,
            itemBuilder: (context, i) => _buildDayCard(
              context,
              days[i],
              i,
              isDesktop: true,
              isSelected: _safeSelectedIndex(days) == i,
              onActivate: () {
                setState(() {
                  _selectedDayIndex = i;
                });
              },
            ),
          );
        }

        final bool isWide = constraints.maxWidth > 600;
        return isWide
            ? GridView.builder(
                key: const Key('daily-forecast-grid'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.35,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: days.length,
                itemBuilder: (context, i) => _buildDayCard(
                  context,
                  days[i],
                  i,
                  isDesktop: false,
                  isSelected: false,
                  onActivate: () => _showDetails(context, days[i]),
                ),
              )
            : ListView.separated(
                key: const Key('daily-forecast-list'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _buildDayCard(
                  context,
                  days[i],
                  i,
                  isDesktop: false,
                  isSelected: false,
                  onActivate: () => _showDetails(context, days[i]),
                ),
              );
      },
    );
  }

  Widget _buildDayCard(
    BuildContext context,
    DailyForecastDay day,
    int index, {
    required bool isDesktop,
    required bool isSelected,
    required VoidCallback onActivate,
  }) {
    final dateText = _formatDisplayDate(day.date);
    final summary = _weatherSummary(day.weatherCode);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isHovered = _hoveredDayIndex == index;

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
            '$dateText. $summary. High ${day.temperatureMax.toStringAsFixed(0)} degrees. Low ${day.temperatureMin.toStringAsFixed(0)} degrees.',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            if (!isDesktop) return;
            setState(() {
              _hoveredDayIndex = index;
            });
          },
          onExit: (_) {
            if (!isDesktop) return;
            setState(() {
              _hoveredDayIndex = null;
            });
          },
          child: Card(
            elevation: isDesktop && (isHovered || isSelected) ? 1.5 : 0.5,
            color: cardColor,
            shape: RoundedRectangleBorder(
              side: isSelected
                  ? BorderSide(color: scheme.primary.withOpacity(0.4))
                  : BorderSide.none,
              borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(
                DailyForecastSection.sectionRadius,
              ),
              onTap: onActivate,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DailyForecastSection.cardMinHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Flexible(
                        child: Semantics(
                          label: 'Date $dateText',
                          child: Text(
                            dateText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildWeatherVisual(
                        context,
                        day.weatherCode,
                        size: DailyForecastSection.cardVisualSize,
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
                            'H ${day.temperatureMax.toStringAsFixed(0)}°',
                            semanticsLabel:
                                'High ${day.temperatureMax.toStringAsFixed(0)} degrees',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'L ${day.temperatureMin.toStringAsFixed(0)}°',
                            semanticsLabel:
                                'Low ${day.temperatureMin.toStringAsFixed(0)} degrees',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    bool isSkeleton = false,
    bool isDesktop = false,
    DateTime? lastUpdated,
  }) {
    final Color color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Container(
      key: const Key('daily-forecast-header'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DailyForecastSection.headerRadius),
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
                _formatUpdated(context, lastUpdated),
                key: const Key('daily-forecast-updated'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withOpacity(0.92),
                ),
              ),
            ),
          if (!isSkeleton)
            IconButton(
              onPressed: widget.selectedCity == null
                  ? null
                  : () => widget.controller.loadForCity(widget.selectedCity!),
              icon: Icon(Icons.refresh, size: 18, color: color.withOpacity(0.9)),
              splashRadius: 18,
              tooltip: 'Refresh forecast',
            ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context) {
    final Color shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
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

  Widget _buildSkeletonDetailCard(BuildContext context) {
    final Color shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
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

  Widget _buildDesktopDetailsPanel(BuildContext context, DailyForecastDay day) {
    return Card(
      key: const Key('daily-forecast-detail-panel'),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DailyForecastSection.sectionRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildDetailsContent(context, day),
      ),
    );
  }

  String _weatherSummary(int code) {
    if (code == 0) return 'Clear sky';
    if (code >= 1 && code <= 3) return 'Partly cloudy';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 57) return Icons.grain;
    if (code >= 61 && code <= 67) return Icons.umbrella;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95 && code <= 99) return Icons.flash_on;
    return Icons.cloud_queue;
  }

  String? _weatherAsset(int code) {
    if (code == 0) return AppAssets.weatherClearDay;
    if (code >= 1 && code <= 3) return AppAssets.weatherCloudyDay;
    if (code >= 45 && code <= 48) return AppAssets.weatherFogDay;
    if (code >= 51 && code <= 57) return AppAssets.weatherRainDay;
    if (code >= 61 && code <= 67) return AppAssets.weatherRainDay;
    if (code >= 71 && code <= 77) return AppAssets.weatherSnowDay;
    if (code >= 80 && code <= 82) return AppAssets.weatherRainDay;
    if (code >= 95 && code <= 99) return AppAssets.weatherThunderDay;
    return AppAssets.weatherDefault;
  }

  Widget _buildWeatherVisual(
    BuildContext context,
    int code, {
    required double size,
  }) {
    final color = Theme.of(context).colorScheme.primary;
    final assetPath = _weatherAsset(code);
    if (assetPath == null) {
      return Icon(_weatherIcon(code), color: color, size: size * 0.8);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(_weatherIcon(code), color: color, size: size * 0.8);
        },
      ),
    );
  }

  String _formatDisplayDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return value;
    }
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[parsed.weekday - 1];
    final month = months[parsed.month - 1];
    return '$weekday, $month ${parsed.day}';
  }

  String _formatUpdated(BuildContext context, DateTime timestamp) {
    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final timeText = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(timestamp),
    );
    final sameDay =
        now.year == timestamp.year &&
        now.month == timestamp.month &&
        now.day == timestamp.day;
    if (sameDay) {
      return 'Updated $timeText';
    }
    final dateText = localizations.formatShortDate(timestamp);
    return 'Updated $dateText, $timeText';
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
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

  Widget _buildTempValue(
    BuildContext context, {
    required String label,
    required String value,
    bool emphasize = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(
          value,
          style: emphasize
              ? Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)
              : Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.72),
                ),
        ),
      ],
    );
  }

  Widget _buildDetailsContent(BuildContext context, DailyForecastDay day) {
    final summary = _weatherSummary(day.weatherCode);
    final dateText = _formatDisplayDate(day.date);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateText,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildWeatherVisual(
              context,
              day.weatherCode,
              size: DailyForecastSection.detailVisualSize,
            ),
            const SizedBox(width: 8),
            Text(
              summary,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildTempValue(
              context,
              label: 'High',
              value: '${day.temperatureMax.toStringAsFixed(0)}°',
              emphasize: true,
            ),
            const SizedBox(width: 24),
            _buildTempValue(
              context,
              label: 'Low',
              value: '${day.temperatureMin.toStringAsFixed(0)}°',
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildMetricTile(
          context,
          icon: Icons.water_drop,
          label: 'Humidity',
          value: '${day.humidity.toStringAsFixed(0)}%',
        ),
        const SizedBox(height: 8),
        _buildMetricTile(
          context,
          icon: Icons.air,
          label: 'Wind',
          value: '${day.windSpeed.toStringAsFixed(1)} m/s',
        ),
      ],
    );
  }

  void _showDetails(BuildContext context, DailyForecastDay day) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: _buildDetailsContent(context, day),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
