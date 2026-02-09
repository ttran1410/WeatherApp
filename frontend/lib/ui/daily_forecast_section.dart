import 'package:flutter/material.dart';

import '../controllers/daily_forecast_controller.dart';
import '../models/city_suggestion.dart';
import '../models/daily_forecast.dart';
import 'daily_forecast_day_card.dart';
import 'daily_forecast_details.dart';
import 'daily_forecast_header.dart';
import 'daily_forecast_states.dart';
import 'weather_presenter.dart';

class DailyForecastSection extends StatefulWidget {
  const DailyForecastSection({
    super.key,
    required this.controller,
    required this.selectedCity,
  });

  final DailyForecastController controller;
  final CitySuggestion? selectedCity;

  static const double sectionRadius = 16;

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
            final bool isDesktop = _isDesktop(availableWidth);

            if (widget.controller.isLoading) {
              return DailyForecastLoadingState(
                availableWidth: availableWidth,
                isDesktop: isDesktop,
              );
            }
            if (widget.controller.errorMessage != null) {
              return DailyForecastErrorState(
                error: widget.controller.errorMessage!,
                onRetry: widget.selectedCity == null
                    ? null
                    : () => widget.controller.loadForCity(widget.selectedCity!),
              );
            }
            final days = widget.controller.forecast?.daily ?? const <DailyForecastDay>[];
            if (days.isEmpty) {
              return DailyForecastEmptyState(
                onRefresh: widget.selectedCity == null
                    ? null
                    : () => widget.controller.loadForCity(widget.selectedCity!),
              );
            }

            return _buildContent(
              context,
              days,
              lastUpdated: widget.controller.lastUpdated,
              isDesktop: isDesktop,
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

  Widget _buildContent(
    BuildContext context,
    List<DailyForecastDay> days, {
    required DateTime? lastUpdated,
    required bool isDesktop,
  }) {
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
            DailyForecastHeader(
              isDesktop: isDesktop,
              lastUpdated: lastUpdated,
              refreshEnabled: widget.selectedCity != null,
              onRefresh: widget.selectedCity == null
                  ? null
                  : () => widget.controller.loadForCity(widget.selectedCity!),
            ),
            const SizedBox(height: 12),
            if (isDesktop)
              _buildDesktopLayout(context, days, selectedIndex)
            else
              _buildForecastList(context, days, isDesktop: false),
            if (!isDesktop && lastUpdated != null) ...[
              const SizedBox(height: 12),
              Text(
                WeatherPresenter.updatedLabel(context, lastUpdated),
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
          child: DailyForecastDetailsPanel(day: days[selectedIndex]),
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
            itemBuilder: (context, i) => DailyForecastDayCard(
              day: days[i],
              index: i,
              isDesktop: true,
              isSelected: _safeSelectedIndex(days) == i,
              isHovered: _hoveredDayIndex == i,
              onActivate: () {
                setState(() {
                  _selectedDayIndex = i;
                });
              },
              onHoverChanged: (hovered) {
                setState(() {
                  _hoveredDayIndex = hovered ? i : null;
                });
              },
            ),
          );
        }

        final bool isWide = constraints.maxWidth > 600;
        if (isWide) {
          return GridView.builder(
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
            itemBuilder: (context, i) => DailyForecastDayCard(
              day: days[i],
              index: i,
              isDesktop: false,
              isSelected: false,
              isHovered: false,
              onActivate: () => showDailyForecastDetailsSheet(context, days[i]),
              onHoverChanged: (_) {},
            ),
          );
        }

        return ListView.separated(
          key: const Key('daily-forecast-list'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => DailyForecastDayCard(
            day: days[i],
            index: i,
            isDesktop: false,
            isSelected: false,
            isHovered: false,
            onActivate: () => showDailyForecastDetailsSheet(context, days[i]),
            onHoverChanged: (_) {},
          ),
        );
      },
    );
  }
}
